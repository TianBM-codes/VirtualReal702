"""PyMySQL connections with bounded pooling and the application's cursor API."""

import pymysql
from dbutils.pooled_db import PooledDB


class MySQLPool:
    def __init__(self, pool_size, **kwargs):
        self._pool = PooledDB(
            creator=pymysql,
            mincached=pool_size,
            maxcached=pool_size,
            maxconnections=pool_size,
            maxshared=0,
            blocking=False,
            reset=True,  # Roll back unfinished work before returning a connection.
            ping=1,  # Check stale connections on checkout.
            **kwargs,
        )

    def get_connection(self):
        return MySQLConnection(self._pool.connection())


class MySQLConnection:
    def __init__(self, raw):
        self._raw = raw

    def cursor(self, dictionary=False):
        cursor_class = pymysql.cursors.DictCursor if dictionary else pymysql.cursors.Cursor
        return self._raw.cursor(cursor_class)

    def __getattr__(self, name):
        return getattr(self._raw, name)

    def __enter__(self):
        return self

    def __exit__(self, *exc):
        self.close()
