"""
estimate_hourly_od retries a write whose connection dropped (2026-12-08: the
Cloud SQL connector reset the connection at 14.5M of 17.4M rows and the whole
weekly rebuild failed). Only connection errors are retried.
"""
import pytest

pytest.importorskip("pandas")
pytest.importorskip("sqlalchemy")
psycopg2 = pytest.importorskip("psycopg2")

from sqlalchemy.exc import DBAPIError, OperationalError, ProgrammingError  # noqa: E402

from pipelines.hourly_od_estimation import estimate_hourly_od as m  # noqa: E402


class Engine:
    def __init__(self):
        self.disposed = 0

    def dispose(self):
        self.disposed += 1


def flaky(errors, result="done"):
    calls = []

    def work():
        calls.append(1)
        if errors:
            raise errors.pop(0)
        return result

    return work, calls


def run(engine, work, **kw):
    waits = []
    kw.setdefault("wait", 5)
    value = m.run_with_retries(engine, work, log=lambda s: None, sleep=waits.append, **kw)
    return value, waits


def test_a_reset_connection_is_run_again_on_a_fresh_one():
    engine = Engine()
    work, calls = flaky([psycopg2.OperationalError("connection reset by peer")])
    value, waits = run(engine, work)
    assert value == "done" and len(calls) == 2
    assert engine.disposed == 1 and waits == [5]


def test_a_dropped_connection_wrapped_by_sqlalchemy_is_retried():
    engine = Engine()
    dropped = OperationalError("COPY", {}, psycopg2.OperationalError("server closed the connection unexpectedly"))
    work, calls = flaky([dropped])
    assert run(engine, work)[0] == "done" and len(calls) == 2


def test_an_invalidated_connection_is_retried():
    engine = Engine()
    invalidated = DBAPIError("INSERT", {}, Exception("gone"), connection_invalidated=True)
    work, calls = flaky([invalidated])
    assert run(engine, work)[0] == "done" and len(calls) == 2


@pytest.mark.parametrize("error", [
    ProgrammingError("SELECT", {}, Exception("syntax error")),
    ValueError("bad ratio"),
])
def test_other_errors_are_raised_at_once(error):
    engine = Engine()
    work, calls = flaky([error])
    with pytest.raises(type(error)):
        run(engine, work)
    assert len(calls) == 1 and engine.disposed == 0


def test_it_gives_up_after_the_last_attempt():
    engine = Engine()
    work, calls = flaky([psycopg2.OperationalError("reset")] * 3)
    with pytest.raises(psycopg2.OperationalError):
        run(engine, work, attempts=3)
    assert len(calls) == 3 and engine.disposed == 2
