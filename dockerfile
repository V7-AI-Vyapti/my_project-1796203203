FROM node:22-alpine

WORKDIR /workspace

RUN corepack enable && corepack prepare pnpm@9 --activate

ENV NODE_ENV="development"

COPY . .

# The platform workspace does not list generated/*. This image builds one app,
# so include that app next to packages/* for this install only.
RUN printf '%s\n' \
  "packages:" \
  "  - 'packages/*'" \
  "  - 'apps/*'" \
  "  - 'generated/my_project-1796203203'" \
  > pnpm-workspace.yaml
RUN pnpm install --no-frozen-lockfile
RUN pnpm turbo build --filter=my_project-1796203203...
RUN printf '%s\n' \
  '#!/bin/sh' \
  'set -e' \
  'cd /workspace' \
  'if [ "${GENERATED_PROJECT_RUN_FIXTURES:-true}" = "true" ]; then' \
  '  if pnpm --filter "my_project-1796203203" exec test -f dist/scripts/ingest-fixtures.js; then' \
  '    pnpm --filter "my_project-1796203203" run ingest:fixtures:prod' \
  '  else' \
  '    echo "Skipping fixtures: dist/scripts/ingest-fixtures.js not found (did nest build emit src/scripts?)"' \
  '  fi' \
  'fi' \
  'exec "$@"' \
  > /usr/local/bin/generated-project-entrypoint \
  && chmod +x /usr/local/bin/generated-project-entrypoint

EXPOSE 3000

ENTRYPOINT ["/usr/local/bin/generated-project-entrypoint"]
CMD ["pnpm", "--filter", "my_project-1796203203", "run", "start:prod"]
