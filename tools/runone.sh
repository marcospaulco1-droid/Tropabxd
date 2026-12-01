#!/usr/bin/env bash
# Uma run de jogo pelo pipeline: porta de maquina quieta, pipeline, gravacao de tela (regra 31).
#   tools/runone.sh <N> <arvore> '<switches>' [args extras do pipeline, ex.: -ReserveThreads 0]
# Exige runs/state/nota-<N>.txt (regra 2). A porta fica em runs/state/porta-<N>.txt; se a maquina
# nao ficar quieta em 1500 s a run nao e lancada (sai com 2) - run sob carga nao se compara com nada.
cd /d/VIctoryWorkspace || exit 1
N=$1; T=$2; SW=$3; shift 3
MAX=${MAXSECONDS:-300}   # series de reproducao de queda param cedo (a queda e' aos ~110 s de mundo)
python tools/quietgate.py --max-fora 20 --espera 1500 > "runs/state/porta-$N.txt" 2>&1
GATE=$?
echo "porta ($N): exit $GATE | $(tail -c 240 "runs/state/porta-$N.txt" | tr '\n' ' ')"
if [ $GATE -ne 0 ]; then echo "PORTA FECHADA: run $N nao lancada"; exit 2; fi
BEFORE=$(ls -d runs/2026* | sort)
( powershell -NoProfile -ExecutionPolicy Bypass -Command "& 'D:\VIctoryWorkspace\pipeline.ps1' -Tree $T -Mode play -NoBuild -MaxSeconds $MAX -Switches '$SW' -Note (Get-Content 'D:\VIctoryWorkspace\runs\state\nota-$N.txt' -Raw) $*" 2>&1 | cut -c1-200 ) &
sleep 12
RUN=$(ls -d runs/2026* | sort | grep -vxF "$BEFORE" | tail -1)
echo "run $N: $RUN"
if [ -n "$RUN" ] && [ -d "$RUN" ]; then
  python tools/screenrec.py --out "$RUN/screenrec" --espera 150 --depois 35 --segundos 150 --fps 10 --escala 0.5 --afinidade 0xC00
fi
wait
echo "--- $N fim ---"
grep -E "veredito|fps no mundo" "$RUN/summary.txt" 2>/dev/null | cut -c1-300
