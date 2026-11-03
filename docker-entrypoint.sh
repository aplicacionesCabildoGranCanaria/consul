#!/bin/sh -x

### BEGIN LAUDE MANAGED

# USER_UID=$(stat -c %u /var/www/consul/Gemfile)
# USER_GID=$(stat -c %g /var/www/consul/Gemfile)
#
# export USER_UID
# export USER_GID
#
# usermod -u "$USER_UID" consul 2> /dev/null
# groupmod -g "$USER_GID" consul 2> /dev/null
# usermod -g "$USER_GID" consul 2> /dev/null
#
# chown -R -h "$USER_UID" "$BUNDLE_PATH"
# chgrp -R -h "$USER_GID" "$BUNDLE_PATH"

### END LAUDE MANAGED

# Remove a potentially pre-existing server.pid for Rails.
set -e

if [ -f tmp/pids/server.pid ]; then
  rm tmp/pids/server.pid
fi

### BEGIN LAUDE MANAGED

if [ ! -f config/database.yml ]; then
  cp -p config/database.yml.example config/database.yml
fi

if [ ! -f config/secrets.yml ]; then
  cp -p config/secrets.yml.example config/secrets.yml
fi

bundle exec rake db:prepare
if [ "$RAILS_ENV" != "test" ]; then
  bundle exec rake assets:precompile
  bundle exec rake consul:execute_release_tasks
fi

chown -R consul:consul log tmp

### END LAUDE MANAGED

# Then exec the container's main process (what's set as CMD in the Dockerfile).
/usr/bin/sudo -EH -u consul "$@"
