#!/usr/bin/env python3
"""dialer.py [PORT] -- calls the FujiNet when it listens on 127.0.0.1:PORT (6502).

Tries every half second; once through, sends a line, prints what it is sent,
and keeps the call up for a minute: the other end of NET_ACCEPT's examples.
"""
import socket
import sys
import time

port = int(sys.argv[1]) if len(sys.argv) > 1 else 6502
while True:
    try:
        s = socket.create_connection(("127.0.0.1", port), timeout=2)
        break
    except OSError:
        time.sleep(0.5)
print("dialer: connected", flush=True)
s.sendall(b"KNOCK KNOCK\r\n")
s.settimeout(1)
end = time.time() + 60
while time.time() < end:
    try:
        data = s.recv(256)
        if not data:
            print("dialer: hung up", flush=True)
            break
        print("dialer: got %r" % data, flush=True)
    except socket.timeout:
        pass
    except ConnectionResetError:
        print("dialer: hung up (reset)", flush=True)
        break
