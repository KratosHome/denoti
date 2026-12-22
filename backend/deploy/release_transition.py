"""Use the same promotion and recovery sequence in the drill and production."""


class RolledBack(RuntimeError):
    """Promotion failed and the previous image passed its health checks."""


def switch(previous, candidate, activate, verify):
    try:
        activate(candidate)
        verify(candidate)
    except Exception as failure:
        activate(previous)
        verify(previous)
        raise RolledBack() from failure
