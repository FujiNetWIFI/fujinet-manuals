#!/usr/bin/env python3
"""udpd.py [PORT] -- the rig's UDP server, on 127.0.0.1:PORT (7001).

Answers every datagram with "ECHO: " and the datagram, to the address it came
from: the other end of the UDP examples.
"""
import socket
import sys

port = int(sys.argv[1]) if len(sys.argv) > 1 else 7001
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.bind(("127.0.0.1", port))
while True:
    data, peer = s.recvfrom(1024)
    print("udpd: %r from %s:%d" % (data, peer[0], peer[1]), flush=True)
    s.sendto(b"ECHO: " + data, peer)
