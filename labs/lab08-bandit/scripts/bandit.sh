#!/bin/bash
if [ $# -ne 1 ]; then
echo "Usage: $0 level "
exit 1
fi
if ! [[ $1 =~ ^[0-9]+$ ]]; then
echo "Level must be a number"
exit 1
fi
ssh "bandit$1@bandit.labs.overthewire.org" -p 2220
