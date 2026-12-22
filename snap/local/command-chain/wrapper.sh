#!/bin/bash
# Wrapper script to launch AnycubicSlicerNext
# Don't pass --datadir: with it, 2.0.0.7 starts its logger with an empty path and exits.
exec "$SNAP/usr/bin/AnycubicSlicerNext" "$@"
