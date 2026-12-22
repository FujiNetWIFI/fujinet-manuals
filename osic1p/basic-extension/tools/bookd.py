#!/usr/bin/env python3
"""bookd.py PORT -- the book's stand-ins for the web services its examples use, on
127.0.0.1 in the rig's namespace (where icanhazip.com, ip-api.com and httpbin.org
name 127.0.0.1). The answers have the real services' shapes; the addresses are
documentation addresses (RFC 5737).

  /          (icanhazip.com)  the caller's address, one line
  /json/     (ip-api.com)     where that address is, in JSON
  /headers   (httpbin.org)    the request's headers, in JSON
  /post      (httpbin.org)    the form that was POSTed, in JSON
  /basic-auth/USER/PASS (httpbin.org)  401 unless the login is USER, PASS
"""
import base64
import http.server
import json
import sys
import urllib.parse

ADDRESS = "203.0.113.42"


class Handler(http.server.BaseHTTPRequestHandler):
    def reply(self, body, ctype="application/json"):
        data = body.encode()
        self.send_response(200)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def headers_seen(self):
        """The request's headers, names as httpbin.org shows them (X-Fujinet)."""
        return {"-".join(part.capitalize() for part in name.split("-")): value
                for name, value in self.headers.items()}

    def do_GET(self):
        host = (self.headers.get("Host") or "").split(":")[0].lower()
        path = self.path.split("?")[0].lower()
        if host == "icanhazip.com":
            return self.reply(ADDRESS + "\n", "text/plain")
        if host == "ip-api.com" and path.startswith("/json"):
            return self.reply(json.dumps({
                "status": "success", "country": "United States", "countryCode": "US",
                "region": "TX", "regionName": "Texas", "city": "Dallas", "zip": "75201",
                "lat": 32.7831, "lon": -96.8067, "timezone": "America/Chicago",
                "isp": "Example Networks", "query": ADDRESS}))
        if host == "httpbin.org" and path == "/headers":
            return self.reply(json.dumps({"headers": self.headers_seen()}, indent=2))
        if host == "httpbin.org" and path.startswith("/basic-auth/"):
            user, _sep, password = self.path.split("?")[0][len("/basic-auth/"):].partition("/")
            want = "Basic " + base64.b64encode(("%s:%s" % (user, password)).encode()).decode()
            if self.headers.get("Authorization") != want:
                self.send_response(401)
                self.send_header("WWW-Authenticate", 'Basic realm="Fake Realm"')
                self.send_header("Content-Length", "0")
                self.end_headers()
                return None
            return self.reply(json.dumps({"authenticated": True, "user": user}, indent=2))
        self.send_error(404)

    def do_POST(self):
        size = int(self.headers.get("Content-Length", "0") or 0)
        body = self.rfile.read(size).decode("latin-1")
        print("POST %s %r" % (self.path, body), flush=True)
        form = {key: values[0] for key, values in urllib.parse.parse_qs(body).items()}
        return self.reply(json.dumps({"form": form, "data": body,
                                      "headers": self.headers_seen()}, indent=2))


if __name__ == "__main__":
    http.server.ThreadingHTTPServer(("127.0.0.1", int(sys.argv[1])), Handler).serve_forever()
