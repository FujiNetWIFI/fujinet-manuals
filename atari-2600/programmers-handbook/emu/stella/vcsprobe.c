/*
 * vcsprobe -- run a 2600 image in the Go 2600 desktop's Stella core, with its
 * FujiNet, and script it: the handbook's bench for every program.
 *
 *   vcsprobe OUTDIR LIBFUJINET RUNTIME_SRC token...
 *
 * With CART=image.bin in the environment the image is loaded at once, as a
 * cartridge in the slot; without it the session boots the baked CONFIG.
 *
 *   U D L R F   a stick step or FIRE (held 80 ms, then 450 ms settle)
 *   G           FIRE held 400 ms
 *   X Z         SELECT, RESET
 *   wN          wait N ms
 *   vNAME       the current frame, OUTDIR/NAME.ppm
 *   VNAME       two consecutive frames, NAME_a.ppm and NAME_b.ppm: the
 *               36-column kernel draws half of every glyph a frame
 *   QS          S seconds of frame lengths: every frame should be 262 lines
 *   Maddr,n     n bytes of the console's view of memory, in hex
 *   T           the FujiNet trace and the status cells
 *   Ccmd        stop, run one Stella debugger command (e.g. "Cpc 1000"), resume
 *
 * Built by emu/stella/build.sh against a Go 2600 desktop tree (FRONTEND=none).
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#include "a2600debug.h"
#include "a2600session.h"

static uint32_t frame_buf[A2600SESSION_FB_WIDTH * A2600SESSION_FB_MAX_HEIGHT];
static const char *outdir;

static void sleep_ms(int millis)
{
    struct timespec spec = { millis / 1000, (long)(millis % 1000) * 1000000L };
    nanosleep(&spec, NULL);
}

static double now_s(void)
{
    struct timespec spec;
    clock_gettime(CLOCK_MONOTONIC, &spec);
    return spec.tv_sec + spec.tv_nsec / 1e9;
}

static void save_ppm(const char *name, int height)
{
    char path[1024];
    FILE *file;
    snprintf(path, sizeof path, "%s/%s.ppm", outdir, name);
    file = fopen(path, "wb");
    if (!file) return;
    fprintf(file, "P6\n%d %d\n255\n", A2600SESSION_FB_WIDTH, height);
    for (int idx = 0; idx < A2600SESSION_FB_WIDTH * height; idx++) {
        uint8_t pixel[3] = { (uint8_t)(frame_buf[idx] >> 16), (uint8_t)(frame_buf[idx] >> 8), (uint8_t)frame_buf[idx] };
        fwrite(pixel, 1, 3, file);
    }
    fclose(file);
    printf("SHOT %s %d lines\n", name, height);
}

static void step(a2600session *session, int act, int hold)
{
    a2600session_press(session, A2600_TARGET_PORT(0, act), 1);
    sleep_ms(hold);
    a2600session_press(session, A2600_TARGET_PORT(0, act), 0);
    sleep_ms(450);
}

/* Stop, run whole frames, snapshot the back buffer: a stopped core is the only
 * way to get two consecutive frames. */
static void frames(a2600session *session, const char *name, int count)
{
    a2600debug *dbg = a2600session_debugger(session);
    char frame_name[128];
    a2600debug_stop(dbg);
    for (int idx = 0; idx < 200 && !a2600debug_is_stopped(dbg); idx++) sleep_ms(2);
    for (int frame = 0; frame < count; frame++) {
        a2600debug_frame(dbg, 1);
        int height = a2600debug_frame_snapshot(dbg, frame_buf, 1);
        if (count == 1) snprintf(frame_name, sizeof frame_name, "%s", name);
        else snprintf(frame_name, sizeof frame_name, "%s_%c", name, 'a' + frame);
        save_ppm(frame_name, height);
    }
    a2600debug_resume(dbg);
}

static void frame_stats(a2600session *session, double secs)
{
    a2600debug *dbg = a2600session_debugger(session);
    a2600debug_tia tia;
    int hist[400] = {0}, seen = 0, missed = 0, last = -1;
    double start = now_s();
    while (now_s() - start < secs) {
        a2600debug_tia_get(dbg, &tia);
        if (tia.frame_count != last) {
            if (last >= 0) {
                int lines = tia.scanlines_last;
                missed += tia.frame_count - last - 1;
                seen++;
                if (lines >= 0 && lines < 400) hist[lines]++;
            }
            last = tia.frame_count;
        }
        sleep_ms(2);
    }
    printf("FRAMES %d sampled, %d unsampled:", seen, missed);
    for (int idx = 0; idx < 400; idx++) if (hist[idx]) printf(" %d lines x%d", idx, hist[idx]);
    printf("\n");
}

static void dump(a2600session *session, const char *arg)
{
    unsigned addr = 0, count = 16;
    uint8_t buf[4096];
    sscanf(arg, "%x,%u", &addr, &count);
    if (count > sizeof buf) count = sizeof buf;
    a2600debug_read(a2600session_debugger(session), (uint16_t)addr, buf, (int)count);
    for (unsigned idx = 0; idx < count; idx++)
        printf("%s%02X%s", idx % 16 ? "" : "MEM ", buf[idx], (idx % 16) == 15 || idx == count - 1 ? "\n" : " ");
}

int main(int argc, char **argv)
{
    char cfg[1024], data[1024], logbuf[1 << 16];
    a2600session_paths paths;
    a2600session_start_opts opts;
    a2600session *session;
    int waited = 0;
    const char *cart = getenv("CART");

    if (argc < 4) {
        fprintf(stderr, "usage: vcsprobe OUTDIR LIBFUJINET RUNTIME_SRC token...\n");
        return 2;
    }
    outdir = argv[1];
    snprintf(cfg, sizeof cfg, "%s/cfg", outdir);
    snprintf(data, sizeof data, "%s/data", outdir);
    memset(&paths, 0, sizeof paths);
    paths.config_dir = cfg; paths.data_dir = data;
    paths.fujinet_lib = argv[2]; paths.fujinet_runtime_src = argv[3];
    session = a2600session_new(&paths);
    a2600session_default_opts(session, &opts);
    opts.enable_audio = 0; opts.enable_gamepad = 0; opts.enable_fujinet = 1;
    if (a2600session_start(session, &opts) != 0 || !a2600session_fujinet_running(session)) {
        printf("start: %s\n", a2600session_last_error(session));
        return 1;
    }
    while (waited < 15000 && a2600session_cart_link_up(session) != 1) { sleep_ms(50); waited += 50; }
    printf("LINK up after %d ms\n", waited);
    if (cart) {
        if (a2600session_load_cart(session, cart) != 0) {
            printf("load %s: %s\n", cart, a2600session_last_error(session));
            return 1;
        }
        printf("CART %s\n", cart);
    }
    sleep_ms(2500);

    for (int arg = 4; arg < argc; arg++) {
        const char *token = argv[arg];
        switch (token[0]) {
        case 'U': step(session, A2600_ACT_JOY_UP, 80); break;
        case 'D': step(session, A2600_ACT_JOY_DOWN, 80); break;
        case 'L': step(session, A2600_ACT_JOY_LEFT, 80); break;
        case 'R': step(session, A2600_ACT_JOY_RIGHT, 80); break;
        case 'F': step(session, A2600_ACT_JOY_FIRE, 80); break;
        case 'G': step(session, A2600_ACT_JOY_FIRE, 400); break;
        case 'X': a2600session_switch_pulse(session, A2600_SW_SELECT); sleep_ms(400); break;
        case 'Z': a2600session_switch_pulse(session, A2600_SW_RESET); sleep_ms(400); break;
        case 'w': sleep_ms(atoi(token + 1)); break;
        case 'v': frames(session, token + 1, 1); break;
        case 'V': frames(session, token + 1, 2); break;
        case 'Q': frame_stats(session, atof(token + 1)); break;
        case 'M': dump(session, token + 1); break;
        case 'C': {
            a2600debug *dbg = a2600session_debugger(session);
            char reply[4096] = "";
            a2600debug_stop(dbg);
            for (int tries = 0; tries < 500 && !a2600debug_is_stopped(dbg); tries++) sleep_ms(2);
            a2600debug_command(dbg, token + 1, reply, sizeof reply);
            printf("DBG %s: %s\n", token + 1, reply);
            a2600debug_resume(dbg);
            break;
        }
        case 'T': {
            static a2600_fuji_packet trace[16];
            a2600debug *dbg = a2600session_debugger(session);
            uint8_t cells[32];
            int packets = a2600debug_fujinet_trace(dbg, trace, 16);
            for (int idx = 0; idx < packets; idx++) printf("TR %s x%u\n", trace[idx].text, trace[idx].repeat);
            a2600debug_read(dbg, 0x1F00, cells, 32);
            printf("STATUS ACKSEQ=%02X STAT=%02X ERR=%02X RCMD=%02X RXLEN=%d BOOT=%02X/%d/%02X MAGIC=%c%c TEXTGEN=%02X BANK=%02X FLAGS=%02X BLITGEN=%02X\n",
                   cells[0], cells[1], cells[2], cells[3], cells[4] | cells[5] << 8, cells[6], cells[7], cells[8],
                   cells[9], cells[10], cells[13], cells[14], cells[15], cells[25]);
            break;
        }
        default: printf("unknown token %s\n", token); break;
        }
        fflush(stdout);
    }

    logbuf[0] = '\0';
    a2600session_fujinet_copy_log(session, logbuf, sizeof logbuf);
    {
        char path[1024];
        FILE *file;
        snprintf(path, sizeof path, "%s/fujinet.log", outdir);
        file = fopen(path, "w");
        if (file) { fputs(logbuf, file); fclose(file); }
    }
    fflush(stdout);
    a2600session_stop(session);
    a2600session_free(session);
    _exit(0);   /* libfujinet's static destructors crash at exit after N: use */
}
