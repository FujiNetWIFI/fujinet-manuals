/*
 * WEATHER.C -- fetch a JSON document over HTTP and let the FujiNet's
 * JSON parser pick fields out of it: the Model I never sees the JSON.
 *
 *   OPEN   N1:HTTP://host/path, mode 4 (read)
 *   PARSE  the FujiNet reads the whole reply and parses it
 *   QUERY  /now/temp, /days/0/day ... each answer is plain text
 */
#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include <conio.h>
#include <fujinet-network.h>

static char url[96] = "N1:HTTP://";
static char line[64];
static char query[32];
static char value[64];

/* One field: the query's answer, or "?" when it has none, in upper
   case: a stock Model I has no lower case to show. */
static const char *field(const char *path)
{
  char *ch;

  if (network_json_query(url, path, value) <= 0)
    strcpy(value, "?");
  for (ch = value; *ch; ch++)
    *ch = toupper(*ch);
  return value;
}

int main(void)
{
  uint8_t day;

  clrscr();
  printf("WEATHER: JSON, PARSED BY THE FUJINET\n");
  network_init();
  printf("FROM (HOST/PATH)? ");
  fgets(line, sizeof line, stdin);
  line[strcspn(line, "\r\n")] = 0;
  strcat(url, line);

  if (network_open(url, 4, 0) != FN_ERR_OK) {      /* 4: read */
    printf("THE FUJINET COULDN'T OPEN IT.\n");
    return 1;
  }
  if (network_json_parse(url) != FN_ERR_OK) {
    printf("THAT ISN'T JSON.\n");
    network_close(url);
    return 1;
  }

  printf("\n%s\n", field("/place"));
  printf("NOW:  %s, ", field("/now/sky"));
  printf("%s DEGREES, ", field("/now/temp"));
  printf("WIND %s\n\n", field("/now/wind"));

  for (day = 0; day < 3; day++) {
    sprintf(query, "/days/%u/day", day);
    printf("%-10s", field(query));
    sprintf(query, "/days/%u/sky", day);
    printf("%-8s", field(query));
    sprintf(query, "/days/%u/high", day);
    printf("HIGH %s  ", field(query));
    sprintf(query, "/days/%u/low", day);
    printf("LOW %s\n", field(query));
  }
  network_close(url);
  printf("\nWEATHER DONE.\n");
  return 0;
}
