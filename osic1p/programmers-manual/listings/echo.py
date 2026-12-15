#!/usr/bin/env python3
"""echo.py PORT -- the chat server NETCAT talks to in the rig.

Listens on 127.0.0.1:PORT. Each connection gets a greeting line, then every line it
sends comes back as "ECHO: " and the line in capitals. Lines end in CR, LF or both, and
the replies end in CR LF. Serves one connection at a time, until killed.
"""
import socket
import sys


def serve(conn):
    conn.sendall(b"HELLO FROM THE SERVER.\r\n")
    pending = b""
    while True:
        data = conn.recv(256)
        if not data:
            return
        pending += data.replace(b"\r\n", b"\r").replace(b"\n", b"\r")
        while b"\r" in pending:
            line, pending = pending.split(b"\r", 1)
            print("line:", line, flush=True)
            conn.sendall(b"ECHO: " + line.upper() + b"\r\n")


def main():
    port = int(sys.argv[1])
    srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind(("127.0.0.1", port))
    srv.listen(1)
    while True:
        conn, peer = srv.accept()
        print("connect", peer, flush=True)
        try:
            serve(conn)
        except OSError as err:
            print("error", err, flush=True)
        finally:
            conn.close()
            print("closed", flush=True)


if __name__ == "__main__":
    main()
