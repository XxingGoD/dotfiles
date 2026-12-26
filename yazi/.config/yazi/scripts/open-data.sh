#!/bin/sh
# Keep the file path out of SQL and query the source without copying its rows.
export YAZI_DATA="$1"
shift
case "${YAZI_DATA##*.}" in
  [cCtT][sS][vV]) reader=read_csv ;;
  [jJ][sS][oO][nN]) reader=read_json ;;
  [pP][aA][rR][qQ][uU][eE][tT]) reader=read_parquet ;;
  [xX][lL][sS][xX]) reader=st_read; set -- -cmd 'LOAD spatial;' ;;
  *) exit 1 ;;
esac
exec duckdb "$@" -cmd "CREATE VIEW data AS FROM $reader(getenv('YAZI_DATA'));"
