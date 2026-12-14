#!/usr/bin/env bash
set -euo pipefail

# Usage:
# Find-LastValidOffset.sh --InstanceId xxx --RepoId xxx --BuildRecordId xxx [--Region cn-shanghai] [--PageSize 100] [--StartOffset 0]

InstanceId=""
RepoId=""
BuildRecordId=""
Region="cn-shanghai"
Profile=""
PageSize=100
StartOffset=0

while [[ $# -gt 0 ]]; do
    case "$1" in
        --InstanceId) InstanceId="$2"; shift 2 ;;
        --RepoId) RepoId="$2"; shift 2 ;;
        --BuildRecordId) BuildRecordId="$2"; shift 2 ;;
        --Region) Region="$2"; shift 2 ;;
        --Profile) Profile="$2"; shift 2 ;;
        --PageSize) PageSize="$2"; shift 2 ;;
        --StartOffset) StartOffset="$2"; shift 2 ;;
        *) echo "Unknown argument: $1" >&2; exit 1 ;;
    esac
done

if [[ -z "$InstanceId" || -z "$RepoId" || -z "$BuildRecordId" ]]; then
    echo "Missing mandatory parameters: --InstanceId --RepoId --BuildRecordId" >&2
    exit 1
fi

currentOffset="$StartOffset"
lastValidOffset=""
totalLines=0

while true; do
    echo -e "\033[36m>>> Query offset = $currentOffset\033[0m"
    args=(cr list-repo-build-record-log --instance-id "$InstanceId" --repo_id "$RepoId" --build-record-id "$BuildRecordId" --offset "$currentOffset" --region "$Region")
    if [[ -n "$Profile" ]]; then args+=(--profile "$Profile"); fi
    cliResult=$(aliyun "${args[@]}")
    pageCount=$(echo "$cliResult" | jq -r '.TotalCount')
    echo "    Records on this page: $pageCount"
    if [[ "$pageCount" -le 0 ]]; then
        echo -e "\n\033[33m[STOP] Empty page received.\033[0m"
        break
    fi
    lastValidOffset="$currentOffset"
    totalLines=$(( totalLines + pageCount ))
    currentOffset=$(( currentOffset + PageSize ))
done

echo -e "\n\033[32m=== Result ===\033[0m"
if [[ -n "$lastValidOffset" ]]; then
    echo "Last valid offset (n): $lastValidOffset"
    echo "Total log lines: $totalLines"
else
    echo "No log records found."
    echo "Total log lines: 0"
fi