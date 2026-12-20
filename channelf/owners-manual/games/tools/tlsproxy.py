#!/usr/bin/env python3
"""tlsproxy.py TLSDIR NAME=PORT ... -- HTTPS on 127.0.0.1:443, passed on to local HTTP servers.

The card games call their servers at https://NAME/. In the rig NAME resolves to the loopback;
this answers there with TLSDIR's certificate (tools/mkcerts.sh) and forwards each request,
method, path, headers and body, to http://127.0.0.1:PORT, then returns its answer whole.
"""
import http.client
import http.server
import ssl
import sys

tlsdir = sys.argv[1]
routes = dict(a.split("=", 1) for a in sys.argv[2:])


class Proxy(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def relay(self):
        host = (self.headers.get("Host") or "").split(":")[0]
        port = routes.get(host)
        if port is None:
            self.send_error(502, "no route for " + host)
            return
        n = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(n) if n else None
        c = http.client.HTTPConnection("127.0.0.1", int(port), timeout=60)
        hdrs = {k: v for k, v in self.headers.items() if k.lower() not in ("connection",)}
        c.request(self.command, self.path, body=body, headers=hdrs)
        r = c.getresponse()
        data = r.read()
        self.send_response(r.status)
        for k, v in r.getheaders():
            if k.lower() not in ("transfer-encoding", "connection", "content-length"):
                self.send_header(k, v)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)
        print("%s %s %s -> %d, %d bytes" % (host, self.command, self.path, r.status, len(data)),
              flush=True)

    do_GET = do_POST = do_PUT = do_DELETE = relay

    def log_message(self, *args):
        pass


ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain(tlsdir + "/cert.pem", tlsdir + "/key.pem")
srv = http.server.ThreadingHTTPServer(("127.0.0.1", 443), Proxy)
srv.socket = ctx.wrap_socket(srv.socket, server_side=True)
srv.serve_forever()
