#!/usr/bin/env python3
"""tcpd.py [PORT] -- the rig's TCP server, on 127.0.0.1:PORT (7000).

Greets each caller with a line, then answers every line it is sent with the
same line in capitals: enough for a terminal to show both directions.
"""
import socketserver
import sys


class H(socketserver.StreamRequestHandler):
    def handle(self):
        self.wfile.write(b"HELLO FROM THE RIG\r\n")
        for line in self.rfile:
            print("tcpd: %r" % line, flush=True)
            self.wfile.write(b"YOU SAID: " + line.strip().upper() + b"\r\n")


class S(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True


port = int(sys.argv[1]) if len(sys.argv) > 1 else 7000
S(("127.0.0.1", port), H).serve_forever()
