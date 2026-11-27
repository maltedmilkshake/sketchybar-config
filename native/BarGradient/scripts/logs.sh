#!/bin/bash

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

tail -f "$PROJECT_DIR/bargradient.log"