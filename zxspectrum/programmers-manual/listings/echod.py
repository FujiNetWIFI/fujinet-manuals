#!/usr/bin/env python3
"""echod.py PORT -- the listings' echo server, on 127.0.0.1: every byte back as it came,
but letters in capitals, so a program's screen shows the answer apart from what was typed."""
import socketserver
import sys


class Echo(socketserver.BaseRequestHandler):
    def handle(self):
        while True:
            data = self.request.recv(1024)
            if not data:
                return
            self.request.sendall(data.upper())


socketserver.ThreadingTCPServer.allow_reuse_address = True
socketserver.ThreadingTCPServer(("127.0.0.1", int(sys.argv[1])), Echo).serve_forever()
