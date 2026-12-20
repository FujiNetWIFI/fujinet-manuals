/*
 * fdrig -- a headless Color Computer running FujiDOS, for the manual.
 *
 * One process: libfujinet.so (the FujiNet Go CoCo desktop's runtime)
 * listening for the Becker port on a spare TCP port, and the desktop's
 * XRoar core joined to it as an external FujiNet.  The spare port keeps
 * clear of any FujiNet already on 65504, and the process keeps the
 * host's network, so N: files reach the internet.
 *
 * Commands, one per line on stdin:
 *   t TEXT        type TEXT on the CoCo keyboard (no ENTER); lower case
 *                 goes through SHIFT-0 and back
 *   l TEXT        type TEXT, then ENTER
 *   k KEYSYM      tap an X11 keysym (hex), e.g. k ff0d
 *   K KEYSYM      tap it with SHIFT held
 *   d KEYSYM / u KEYSYM   press / release
 *   w MS          wait
 *   s FILE        write the 512 bytes at $0400 to FILE, print the screen
 *   m ADDR N      hex dump (ADDR hex)
 *   p FILE        write the frame as PPM
 *   o MS          wait until the screen ends in an OK prompt (or MS)
 *   r             reset
 *   x             say "." (a sync point for the driver)
 *   q             quit
 *
 * Usage: fdrig RIGDIR coco2|coco3 PORT
 */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#include "cocodebug.h"
#include "cocosession.h"

typedef int (*start_fn)(const char *, const char *, const char *,
                        const char *, int);
typedef int (*log_fn)(char *, int);

static void nap(int ms)
{
    struct timespec ts = { ms / 1000, (long)(ms % 1000) * 1000000L };
    nanosleep(&ts, NULL);
}

static cocosession *S;

static void tap(uint32_t ks, int shift)
{
    if (shift) cocosession_key(S, 1, 0xFFE1, 0, 0, 1), nap(30);
    cocosession_key(S, 1, ks, ks < 0x100 ? ks : 0, 0, shift);
    nap(45);
    cocosession_key(S, 0, ks, ks < 0x100 ? ks : 0, 0, shift);
    nap(45);
    if (shift) cocosession_key(S, 0, 0xFFE1, 0, 0, 0), nap(30);
}

/* The desktop's keyboard is positional: a host key strikes the CoCo key
 * in its place.  Type a CoCo character by its key and SHIFT. */
static int lower; /* SHIFT-0 lower-case mode */

static void coco_char(int ch)
{
    static const char *shifted = "!\"#$%&'()";
    const char *p;
    int key = ch, shift = 0;

    if (ch >= 'a' && ch <= 'z') {
        if (!lower) { tap('0', 1); lower = 1; }
        key = ch;
    } else if (ch >= 'A' && ch <= 'Z') {
        if (lower) { tap('0', 1); lower = 0; }
        key = ch + 32;
    } else if ((p = strchr(shifted, ch)) && ch) {
        key = '1' + (int)(p - shifted); shift = 1;
    } else switch (ch) {
        case ':': key = '-'; break;
        case '*': key = '-'; shift = 1; break;
        case '-': key = '='; break;
        case '=': key = '='; shift = 1; break;
        case '+': key = ';'; shift = 1; break;
        case '<': key = ','; shift = 1; break;
        case '>': key = '.'; shift = 1; break;
        case '?': key = '/'; shift = 1; break;
        case '@': key = '['; break;
        default: break;
    }
    tap((uint32_t)key, shift);
}

static int screen(uint8_t *buf)
{
    cocodebug *d = cocosession_debugger(S);
    int n, i;
    cocodebug_set_engaged(d, 1);
    cocodebug_pause(d);
    for (i = 0; i < 200 && !cocodebug_is_paused(d); i++) nap(5);
    n = cocodebug_read(d, 0x0400, buf, 512);
    cocodebug_resume(d);
    return n;
}

static char vdgchar(uint8_t b)
{
    if (b >= 0x80) return '#';
    b &= 0x3F;
    return (char)(b < 0x20 ? b + 0x40 : b);
}

static void print_screen(const uint8_t *buf)
{
    for (int r = 0; r < 16; r++) {
        char line[40];
        for (int c = 0; c < 32; c++) {
            uint8_t b = buf[r * 32 + c];
            char ch = vdgchar(b);
            /* lower case = inverse video (0x00-0x3F) */
            if (b < 0x40 && ch >= 'A' && ch <= 'Z') ch += 32;
            line[c] = ch;
        }
        line[32] = 0;
        printf("|%s|\n", line);
    }
}

/* the last non-blank row reads OK and the cursor row follows it */
static int at_ok(const uint8_t *buf)
{
    for (int r = 15; r >= 0; r--) {
        const uint8_t *row = buf + r * 32;
        int blank = 1;
        for (int c = 0; c < 32; c++)
            if (row[c] != 0x60 && row[c] != 0x8F && row[c] != 0x80 &&
                (row[c] & 0x80) == 0) { blank = 0; break; }
        if (blank) continue;
        return row[0] == 0x4F && row[1] == 0x4B && row[2] == 0x60;
    }
    return 0;
}

int main(int argc, char **argv)
{
    char root[512], cfg[600], sd[600], data[600], lib[600];
    cocosession_paths paths;
    cocosession_start_opts opts;
    void *h;
    start_fn start;
    char line[4096];
    int port;

    if (argc < 4) {
        fprintf(stderr, "usage: fdrig RIGDIR coco2|coco3 PORT\n");
        return 2;
    }
    port = atoi(argv[3]);
    snprintf(root, sizeof root, "%s/fujinet", argv[1]);
    snprintf(cfg, sizeof cfg, "%s/fnconfig.ini", root);
    snprintf(sd, sizeof sd, "%s/SD", root);
    snprintf(data, sizeof data, "%s/data", root);
    snprintf(lib, sizeof lib, "%s/libfujinet.so", argv[1]);
    setenv("FUJINET_RUNTIME_ROOT", root, 1);

    h = dlopen(lib, RTLD_NOW | RTLD_LOCAL);
    if (!h) { fprintf(stderr, "dlopen: %s\n", dlerror()); return 1; }
    start = (start_fn)dlsym(h, "fujinet_desktop_start_runtime");
    if (!start || !start(root, cfg, sd, data, port)) {
        fprintf(stderr, "FujiNet runtime did not start\n");
        return 1;
    }
    nap(1500); /* the DriveWire listener comes up a second late */

    memset(&paths, 0, sizeof paths);
    char cdir[600], ddir[600];
    snprintf(cdir, sizeof cdir, "%s/session-config", argv[1]);
    snprintf(ddir, sizeof ddir, "%s/session-data", argv[1]);
    paths.config_dir = cdir;
    paths.data_dir = ddir;
    paths.fujinet_lib = "";
    S = cocosession_new(&paths);
    if (!S) return 1;
    cocosession_default_opts(S, &opts);
    opts.machine = strcmp(argv[2], "coco2") ? COCOSESSION_MACHINE_COCO3
                                           : COCOSESSION_MACHINE_COCO2;
    opts.tv_input = COCOSESSION_TV_SVIDEO;
    opts.enable_fujinet = 0;
    opts.external_fujinet = 1;
    snprintf(opts.fujinet_addr, sizeof opts.fujinet_addr, "127.0.0.1:%d", port);
    opts.enable_audio = 0;
    opts.enable_gamepad = 0;
    if (cocosession_start(S, &opts) != 0) {
        fprintf(stderr, "start: %s\n", cocosession_last_error(S));
        return 1;
    }
    printf("ready\n");
    fflush(stdout);

    while (fgets(line, sizeof line, stdin)) {
        size_t n = strlen(line);
        uint8_t buf[512];
        while (n && (line[n - 1] == '\n' || line[n - 1] == '\r')) line[--n] = 0;
        if (!n) continue;
        char *arg = line[1] ? line + 2 : line + 1;
        switch (line[0]) {
        case 't':
        case 'l':
            for (char *p = arg; *p; p++) coco_char((uint8_t)*p);
            if (lower) { tap('0', 1); lower = 0; }
            if (line[0] == 'l') tap(0xFF0D, 0);
            break;
        case 'k': tap((uint32_t)strtoul(arg, NULL, 16), 0); break;
        case 'K': tap((uint32_t)strtoul(arg, NULL, 16), 1); break;
        case 'd': cocosession_key(S, 1, (uint32_t)strtoul(arg, NULL, 16), 0, 0, 0); break;
        case 'u': cocosession_key(S, 0, (uint32_t)strtoul(arg, NULL, 16), 0, 0, 0); break;
        case 'w': nap(atoi(arg)); break;
        case 's':
            if (screen(buf) == 512) {
                FILE *f = fopen(arg, "wb");
                if (f) { fwrite(buf, 1, 512, f); fclose(f); }
                print_screen(buf);
            } else printf("screen read failed\n");
            break;
        case 'm': {
            unsigned a, c;
            uint8_t mb[256];
            cocodebug *d = cocosession_debugger(S);
            if (sscanf(arg, "%x %u", &a, &c) != 2 || c > 256) break;
            cocodebug_set_engaged(d, 1);
            cocodebug_pause(d);
            for (int i = 0; i < 200 && !cocodebug_is_paused(d); i++) nap(5);
            int got = cocodebug_read(d, (uint16_t)a, mb, (int)c);
            cocodebug_resume(d);
            for (int i = 0; i < got; i++)
                printf("%02X%s", mb[i], (i % 16 == 15) ? "\n" : " ");
            printf("\n");
            break;
        }
        case 'p': {
            static uint32_t fb[COCOSESSION_FB_MAX_WIDTH * COCOSESSION_FB_MAX_HEIGHT];
            uint64_t ser = 0;
            int fw, fh;
            if (cocosession_copy_frame(S, fb, &ser, &fw, &fh)) {
                FILE *f = fopen(arg, "wb");
                if (f) {
                    fprintf(f, "P6\n%d %d\n255\n", fw, fh);
                    for (int i = 0; i < fw * fh; i++) {
                        uint8_t px[3] = { (uint8_t)(fb[i] >> 16),
                                          (uint8_t)(fb[i] >> 8), (uint8_t)fb[i] };
                        fwrite(px, 1, 3, f);
                    }
                    fclose(f);
                }
            }
            break;
        }
        case 'o': {
            int lim = atoi(arg), t = 0, ok = 0;
            while (t < lim) {
                if (screen(buf) == 512 && at_ok(buf)) { ok = 1; break; }
                nap(100);
                t += 100;
            }
            printf(ok ? "ok %d\n" : "timeout %d\n", t);
            break;
        }
        case 'r': cocosession_reset(S); break;
        case 'x': printf(".\n"); break;
        case 'q': goto out;
        }
        fflush(stdout);
    }
out:
    cocosession_stop(S);
    cocosession_free(S);
    fflush(stdout);
    _exit(0);
}
