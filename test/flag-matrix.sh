#!/usr/bin/env bash
# Kompiliert alle Pilot- und Prüfprogramme mit verschiedenen Compiler-Einstellungen (Sensitivitätsanalyse zu E3).
# Flags ändern nur das Kompilieren, nicht das Verhalten zur Runtime. Deshalb wird nur kompiliert.
# Ergebnis je Datei und Einstellung: ok / warn / error, dazu die erste Meldung.
# Achtung: Der Exit-Code von `scala-cli compile` war unzuverlässig, deshalb wird die Ausgabe ausgewertet.
# Aufruf: test/flag-matrix.sh > test/flag-matrix-result.tsv
set -u
cd "$(dirname "$0")"

WCONF='-Wconf:msg=(unused.*value|discarded.*value|pure.*statement):error'
declare -a NAMES=(none value-discard nonunit-statement strictEquality kyo-set kyo-set+strictEquality)
declare -a OPTS=(
  ""
  "-O -Wvalue-discard -O $WCONF"
  "-O -Wnonunit-statement -O $WCONF"
  "-O -language:strictEquality"
  "-O -Wvalue-discard -O -Wnonunit-statement -O $WCONF"
  "-O -Wvalue-discard -O -Wnonunit-statement -O $WCONF -O -language:strictEquality"
)

printf "file\tconfig\tresult\tmessage\n"
for f in taxonomy-pilot/*/*.scala error-kinds-check/*/*.scala; do
  for i in "${!NAMES[@]}"; do
    tmp=$(mktemp -d)
    cp "$f" "$tmp/"
    # shellcheck disable=SC2086
    out=$(cd "$tmp" && scala-cli compile . ${OPTS[$i]} 2>&1 | sed 's/\x1b\[[0-9;]*m//g')
    rm -rf "$tmp"
    if echo "$out" | grep -q "Compilation failed\|Error compiling"; then res=error
    elif echo "$out" | grep -q "^\[warn\]"; then res=warn
    else res=ok; fi
    msg=$(echo "$out" | grep -E "^\[(error|warn)\] [^ .]" | head -1 | sed 's/^\[[a-z]*\] //' | cut -c1-120)
    printf "%s\t%s\t%s\t%s\n" "$f" "${NAMES[$i]}" "$res" "$msg"
  done
done
