#!/bin/bash
set -e

cd /home/${{ vars.SERVER_USERNAME }}/app/devboard/devboard-tracker

echo "Pulling latest Docker images..."
docker compose pull

echo "Starting containers..."
docker compose up -d

echo "Cleaning unused images..."
docker image prune -f

echo "Deployment completed!"