#!/usr/bin/env python3
"""httpd.py [PORT] -- the rig's web server, on 127.0.0.1:PORT (8080).

GET serves www/; POST and PUT answer with what they were sent and keep it, so
a GET of the same path returns it; DELETE forgets it. GET /headers answers with
the request's headers, GET /slow after two seconds. Everything is logged to
stderr, which pgshoot.sh keeps in servers.log.
"""
import os
import sys
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "www")
STORE = {}


class H(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def send(self, code, body, ctype="text/plain"):
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)

    def do_GET(self):
        path = self.path.split("?")[0]
        if path in STORE:
            return self.send(200, STORE[path])
        if path == "/headers":
            body = "".join("%s: %s\n" % kv for kv in self.headers.items())
            return self.send(200, body.encode())
        if path == "/slow":
            time.sleep(2)
            return self.send(200, b"SLOW BUT SURE\n")
        f = os.path.normpath(os.path.join(ROOT, path.lstrip("/")))
        if f.startswith(ROOT) and os.path.isfile(f):
            ctype = "application/json" if f.endswith(".json") else (
                "text/xml" if f.endswith(".xml") else "text/plain")
            return self.send(200, open(f, "rb").read(), ctype)
        self.send(404, b"NOT FOUND\n")

    do_HEAD = do_GET

    def body(self):
        n = int(self.headers.get("Content-Length") or 0)
        return self.rfile.read(n) if n else b""

    def do_POST(self):
        data = self.body()
        STORE[self.path] = data
        self.send(200, b"GOT " + str(len(data)).encode() + b": " + data)

    do_PUT = do_POST

    def do_DELETE(self):
        STORE.pop(self.path, None)
        self.send(200, b"DELETED\n")


port = int(sys.argv[1]) if len(sys.argv) > 1 else 8080
ThreadingHTTPServer(("127.0.0.1", port), H).serve_forever()
