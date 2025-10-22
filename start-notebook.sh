#!/usr/bin/env bash
# start-notebook.sh - Start a Jupyter Notebook server with sensible defaults
# Usage: ./start-notebook.sh [--port PORT] [--ip IP] [--dir DIR] [--no-browser] [--token TOKEN]

set -euo pipefail

# Defaults
PORT=${PORT:-8888}
IP=${IP:-0.0.0.0}
DIR=${DIR:-.}
NO_BROWSER=false
TOKEN=${TOKEN:-}

print_help() {
  cat <<EOF
Usage: $0 [options]

Options:
  --port PORT       Port to listen on (default: ${PORT})
  --ip IP           IP address to bind (default: ${IP})
  --dir DIR         Notebook directory (default: current directory)
  --no-browser      Don't open a browser
  --token TOKEN     Token for notebook login (if empty, Jupyter will generate one)
  -h, --help        Show this help message

Examples:
  PORT=8889 ./start-notebook.sh --dir notebooks --no-browser
  ./start-notebook.sh --port 9999 --token mytoken
EOF
}

# Parse args
while [[ $# -gt 0 ]]; do
  case "$1" in
    --port)
      PORT="$2"; shift 2;;
    --ip)
      IP="$2"; shift 2;;
    --dir)
      DIR="$2"; shift 2;;
    --no-browser)
      NO_BROWSER=true; shift 1;;
    --token)
      TOKEN="$2"; shift 2;;
    -h|--help)
      print_help; exit 0;;
    *)
      echo "Unknown option: $1" >&2; print_help; exit 2;;
  esac
done

# Resolve DIR to absolute path if possible
if command -v realpath >/dev/null 2>&1; then
  NOTEBOOK_DIR=$(realpath "${DIR}")
else
  NOTEBOOK_DIR=$(cd "${DIR}" 2>/dev/null && pwd || echo "${DIR}")
fi

echo "Starting Jupyter Notebook"
echo "  directory: ${NOTEBOOK_DIR}"
echo "  ip:        ${IP}"
echo "  port:      ${PORT}"
echo "  no-browser:${NO_BROWSER}"

# Build command
CMD=(jupyter notebook "--notebook-dir=${NOTEBOOK_DIR}" "--ip=${IP}" "--port=${PORT}")
if [ "$NO_BROWSER" = true ]; then
  CMD+=(--no-browser)
fi
if [ -n "${TOKEN}" ]; then
  CMD+=("--NotebookApp.token=${TOKEN}")
fi

# If running in a container or CI, don't try to open browser
if [ -n "${CI:-}" ] || [ -n "${DOCKER_CONTAINER:-}" ]; then
  CMD+=(--no-browser)
fi

# Execute
exec "${CMD[@]}"
