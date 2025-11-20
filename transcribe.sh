#!/bin/zsh
set -euo pipefail

#LOG="$HOME/Desktop/whisper_debug.log"
#exec >>"$LOG" 2>&1
#echo "[$(date)] Starting $(basename "$0") with input: $1"

IN="$1"
STEM="${IN##*/}"; STEM="${STEM%.*}"
OUTDIR="${HOME}/Desktop"

MODEL_NAME="${2:-large-v3-turbo}"   # optional model name argument, defaults to large-v3-turbo
MODELDIR="${HOME}/.cache/whisper.cpp/models"
MODEL="${MODELDIR}/ggml-${MODEL_NAME}.bin"
VADMODEL="${MODELDIR}/ggml-silero-v5.1.2.bin"

BIN="/opt/homebrew/bin/whisper-cli"
FFMPEG="/opt/homebrew/bin/ffmpeg"

# --- ensure unique filename ---
BASEOUT="$OUTDIR/$STEM"
OUTFILE="$BASEOUT"
i=1
while [[ -e "${OUTFILE}.txt" ]]; do
  OUTFILE="${BASEOUT}-${i}"
  ((i++))
done

# --- detect extension ---
EXT="${IN##*.}"
EXT="${EXT:l}"   # lowercase for comparison

echo "Using model: $MODEL_NAME"
echo "Output: ${OUTFILE}.txt"

# --- helper: run whisper ---
run_whisper() {
  "$BIN" \
    -m "$MODEL" \
    -f "$1" \
    -otxt \
    -of "$OUTFILE" \
    --max-context 0 \
    --entropy-thold 2.8 \
    --vad \
    --vad-model "$VADMODEL"
}

# --- main logic ---
case "$EXT" in
  wav|flac|mp3|ogg)
    echo "Processing directly with whisper-cli..."
    run_whisper "$IN"
    ;;
  *)
    echo "Converting $EXT to WAV via ffmpeg pipe..."
    "$FFMPEG" -hide_banner -loglevel error -nostats -i "$IN" -ar 16000 -ac 1 -f wav - | \
      run_whisper -
    ;;
esac

