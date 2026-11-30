"""Exercise the real pool without opening network connections."""

from unittest.mock import MagicMock

import pytest
import pymysql
from dbutils.pooled_db import TooManyConnections

from db_mysql import MySQLPool


@pytest.fixture
def pool(monkeypatch):
    raw = MagicMock()
    raw.ping.return_value = None
    monkeypatch.setattr(pymysql, "connect", lambda **kwargs: raw)
    return MySQLPool(1, autocommit=False), raw


def test_dictionary_and_tuple_cursors(pool):
    pool, raw = pool
    conn = pool.get_connection()
    conn.cursor()
    raw.cursor.assert_called_with(pymysql.cursors.Cursor)
    conn.cursor(dictionary=True)
    raw.cursor.assert_called_with(pymysql.cursors.DictCursor)
    conn.ping(reconnect=True)
    raw.ping.assert_called_with(reconnect=True)
    conn.close()


def test_close_rolls_back_and_returns_connection(pool):
    pool, raw = pool
    conn = pool.get_connection()
    with pytest.raises(TooManyConnections):
        pool.get_connection()
    raw.rollback.reset_mock()
    conn.close()
    raw.rollback.assert_called_once()
    conn.close()  # Repeated close must not release the slot twice.
    with pool.get_connection() as reused:
        reused.commit()
    raw.commit.assert_called_once()
    raw.close.assert_not_called()


def test_context_exception_returns_connection(pool):
    pool, raw = pool
    with pytest.raises(ValueError):
        with pool.get_connection():
            raise ValueError("abort")
    with pool.get_connection():
        pass
    assert raw.rollback.call_count >= 2
