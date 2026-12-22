/*
 * WEATHER.C -- fetch a JSON document over HTTPS and let the FujiNet's
 * JSON parser pick fields out of it: the C1P never sees the JSON.
 * The document is this book's own WEATHER.JSON, on GitHub.
 *
 *   OPEN   N1:HTTPS://host/path, mode 4 (read)
 *   PARSE  the FujiNet reads the whole reply and parses it
 *   QUERY  /now/temp, /days/0/day ... each answer is plain text
 */
#include <stdio.h>
#include <string.h>
#include <conio.h>
#include <fujinet-network.h>

static const char url[] = "N1:HTTPS://raw.githubusercontent.com/"
  "FujiNetWIFI/fujinet-manuals/main/osic1p/programmers-manual/"
  "listings/www/WEATHER.JSON";
static char path[24];
static char query[MAX_JSON_QUERY_LEN];  /* fujinet-lib sends all 256 */
static char value[40];

/* One field: the query's answer, or "?" when it has none. */
static const char *field(const char *where)
{
  strcpy(query, where);
  if (network_json_query(url, query, value) <= 0)
    strcpy(value, "?");
  return value;
}

int main(void)
{
  uint8_t day;

  clrscr();
  cputs("WEATHER, BY JSON\r\n\r\n");
  network_init();
  if (network_open(url, 4, 0) != FN_ERR_OK) {      /* 4: read */
    cputs("COULDN'T OPEN IT.\r\n");
    return 1;
  }
  if (network_json_parse(url) != FN_ERR_OK) {
    cputs("THAT ISN'T JSON.\r\n");
    network_close(url);
    return 1;
  }

  cprintf("%s\r\n", field("/place"));
  cprintf("NOW  %s, ", field("/now/sky"));
  cprintf("%s F\r\n", field("/now/temp"));
  cprintf("WIND %s\r\n\r\n", field("/now/wind"));

  for (day = 0; day < 3; day++) {
    sprintf(path, "/days/%u/day", day);
    cprintf("%-11s", field(path));
    sprintf(path, "/days/%u/sky", day);
    cprintf("%-7s", field(path));
    sprintf(path, "/days/%u/high", day);
    cprintf("%s/", field(path));
    sprintf(path, "/days/%u/low", day);
    cprintf("%s\r\n", field(path));
  }
  network_close(url);
  cputs("\r\nWEATHER DONE");
  for (;;)
    kbhit();                  /* stop here, still reading the keys */
}
