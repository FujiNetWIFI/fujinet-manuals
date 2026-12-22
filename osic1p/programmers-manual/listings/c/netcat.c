/*
 * NETCAT.C -- a TCP connection on N1 through fujinet-lib: what you
 * type goes out a line at a time, what comes back goes on the screen.
 * An empty line hangs up.
 *
 * tcpbin.com's port 4242 sends back each line it gets. Its lines end
 * in LF, the C1P's in CR LF, so N1 opens with translation 2: the
 * FujiNet turns CR LF into LF going out, and LF into CR LF coming back.
 *
 * cc65's osic1p conio has no constructor: until clrscr() its screen
 * pointer is 0, so clrscr() comes first.
 */
#include <string.h>
#include <conio.h>
#include <fujinet-network.h>

#define PASSES 40     /* keyboard looks between network looks */

static const char spec[] = "N1:TCP://TCPBIN.COM:4242";
static char line[60];
static uint8_t buf[256];

/* What came in: CR starts a line, LF is dropped (conio's LF only
   moves down a row). */
static void show(uint8_t *data, int16_t count)
{
  int16_t i;

  for (i = 0; i < count; i++) {
    if (data[i] == '\r')
      cputs("\r\n");
    else if (data[i] != '\n')
      cputc(data[i]);
  }
}

int main(void)
{
  uint16_t waiting;
  uint8_t connected, error, len = 0, passes = 0;
  char key;

  clrscr();
  cputs("NETCAT IN C\r\n");
  network_init();
  if (network_open(spec, 12, 2) != FN_ERR_OK) {  /* read+write, LF */
    cputs("CAN'T CONNECT.\r\n");
    return 1;
  }
  cputs("CONNECTED.\r\n");

  for (;;) {
    if (kbhit()) {
      key = cgetc();
      if (key == '\r') {
        cputs("\r\n");
        if (!len)
          break;                      /* an empty line hangs up */
        line[len++] = '\r';
        line[len++] = '\n';
        network_write(spec, line, len);
        len = 0;
      } else if (len < sizeof line - 2) {
        line[len++] = key;
        cputc(key);
      }
    }
    /* A network call takes a while, and a key let go meanwhile is
       never seen: look at the keyboard more often than the network. */
    if (++passes < PASSES)
      continue;
    passes = 0;
    if (network_status(spec, &waiting, &connected, &error) != FN_ERR_OK)
      break;
    if (waiting) {
      if (waiting > sizeof buf)
        waiting = sizeof buf;
      show(buf, network_read(spec, buf, waiting));
    }
    else if (!connected) {
      cputs("\r\nTHE OTHER END HUNG UP.");
      break;
    }
  }
  cputs("HANGING UP.\r\n");
  network_close(spec);
  cputs("NETCAT DONE");
  for (;;)
    kbhit();                  /* stop here, still reading the keys */
}
