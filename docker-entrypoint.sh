#!/bin/sh
set -e

# convenient for a single-instance deployment (matches this project's scope).
# For a scaled-out production deployment with multiple app instances starting
# concurrently, run migrations as a separate release step instead — applying
# them from every instance on every boot risks migrations racing each other.
npx prisma migrate deploy

exec node build
