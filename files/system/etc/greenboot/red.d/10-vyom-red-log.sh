#!/usr/bin/env bash
mkdir -p /var/lib/vyom-sentinel
echo "$(date -Iseconds) RED BOOT DETECTED — preparing automatic rollback if retries exhaust" >> /var/lib/vyom-sentinel/sentinel.log
