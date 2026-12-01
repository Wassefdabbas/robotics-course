#!/usr/bin/env bash

if [ -d "robot_ws" ]; then
    backup="robot_ws_backup_$(date +%Y-%m-%d_%H-%M-%S).tar.gz"
    tar -czf "$backup" robot_ws && echo "Backup created: $backup"
else
    echo "Error: directory robot_ws does not exist" >&2
    exit 1
fi