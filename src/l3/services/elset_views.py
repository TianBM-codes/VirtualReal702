"""Immutable per-instance ELSET views. Fetch metadata, faces or edges independently."""
import json
import os
import struct
import zlib

import numpy as np

from . import cache_store
from .mesh_edge_service import edge_source, _surface_h5


def _path(idx, instance, view):
    ws = idx.workspace
    src = edge_source(ws, instance)
    # Drop selection names, retain geometry, sets and render signatures.
    key = ("elset_views_v1", view[:4], view[5:], src, cache_store.file_sig(src),
           cache_store.file_sig(_surface_h5(ws, instance)))
    return cache_store._entry_path(ws, cache_store.MODEL_BUCKET, "views", key, ".pack")


def _write(f, data):
    data = memoryview(data).cast("B")
    offset = f.tell()
    f.write(data)
    return offset, len(data), zlib.crc32(data)


def _read(f, entry):
    offset, size, crc = entry
    f.seek(offset)
    data = f.read(size)
    if len(data) != size or zlib.crc32(data) != crc:
        raise ValueError("Invalid view record")
    return data


def _index(f, path):
    # LRU touches change mtime on every hit. Atomic replacements change inode.
    st = os.fstat(f.fileno())
    key = ("view_index", path, st.st_ino, st.st_size)
    index = cache_store.small_get(key, intermediate=True)
    if index is cache_store.MISS:
        f.seek(-20, os.SEEK_END)
        entry = struct.unpack("<QQI", f.read(20))
        if sum(entry[:2]) != f.tell() - 20:
            raise ValueError("Invalid view directory")
        index = json.loads(_read(f, entry))
        cache_store.small_put(key, index)
    return index


def lookup(idx, instance, view, name, kind):
    if not cache_store.disk_enabled() or view is None:
        return None
    path = _path(idx, instance, view)
    try:
        with open(path, "rb") as f:
            record = _index(f, path).get(name)
            if record is None:
                return None
            if kind == "legend":
                value = record[kind]
            elif kind == "faces":
                raw = _read(f, record[kind])
                mask = np.frombuffer(raw, dtype=np.uint8)
                if record["sparse"]:
                    mask = np.zeros(view[-2], dtype=np.uint8)
                    mask[np.frombuffer(raw, dtype=np.uint32)] = 1
                else:
                    mask = np.unpackbits(mask, count=view[-2])
                value = record["legend"], mask
            else:
                if record[kind] is None:
                    return None
                raw = _read(f, record[kind])
                value = np.frombuffer(zlib.decompress(raw), dtype=np.int32).reshape(-1, 2)

    except FileNotFoundError:
        return None
    except (OSError, ValueError, KeyError, zlib.error, struct.error, OverflowError):
        cache_store._drop(path)
        return None
    cache_store._touch(path)
    cache_store._require_entry(idx.workspace, path)
    return value


def prepare(idx, instance, view, records):
    """Stream records into one atomic file. Reuse a complete pack on repeat imports."""
    if not cache_store.disk_enabled():
        return 0
    path = _path(idx, instance, view)
    try:
        with open(path, "rb") as f:
            count = len(_index(f, path))
        cache_store._touch(path)
        cache_store._require_entry(idx.workspace, path)
        return count
    except FileNotFoundError:
        pass
    except (OSError, ValueError, struct.error, OverflowError):
        cache_store._drop(path)

    index = {}

    def write_edges(f, edges):
        if edges is None:
            return None
        return _write(f, zlib.compress(np.ascontiguousarray(edges, dtype=np.int32).ravel(), 1))

    def write(f):
        for name, legend, faces, mesh, outline in records:
            sparse = np.count_nonzero(faces) * 32 < len(faces)
            selection = np.flatnonzero(faces).astype(np.uint32) if sparse else np.packbits(faces)
            mesh_record = write_edges(f, mesh)
            index[name] = {
                "sparse": sparse,
                "legend": legend,
                "faces": _write(f, selection),
                "mesh": mesh_record,
                "outline": mesh_record if np.array_equal(mesh, outline) else write_edges(f, outline),
            }
        directory = _write(f, json.dumps(index, separators=(",", ":")).encode())
        f.write(struct.pack("<QQI", *directory))
        if not cache_store._fits(f.tell()):
            raise OSError("ELSET view pack exceeds disk budget")

    if cache_store._atomic_write(path, write):
        cache_store._require_entry(idx.workspace, path)
        cache_store._evict_after_write(idx.workspace)
        return len(index)
    return 0
