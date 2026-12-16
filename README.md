
A composite workflow to setup the Kosli CLI.  
A wrapper for `kosli-dev/setup-cli-action` allowing its version bumping in one place.  
The input.version defaults to `latest`  
Typical use is with other standard job setup steps:

```yml
name: Main

...

jobs:
  setup:
    runs-on: ubuntu-latest
    steps:
      ...
      - uses: cyber-dojo/harden-runner@main
      - uses: cyber-dojo/setup-kosli-cli@main
      - uses: cyber-dojo/pinned-checkout@main

      ...
```

With the input `kosli_service_account` it also supplies the job's Kosli
credentials, so the job needs no Kosli secret. It exchanges the job's GitHub
identity token for a five-minute Kosli token, one per host in `KOSLI_HOST`,
and exports it as `KOSLI_API_TOKEN` to the job's later steps. The service
account needs a trust rule admitting the job on every host, and the job needs
`id-token: write`. No `env:` block may set `KOSLI_API_TOKEN`, since one could
hide the exported token.

```yml
jobs:
  unit-tests:
    runs-on: ubuntu-latest
    permissions:
      id-token: write
      contents: read
    steps:
      ...
      - uses: cyber-dojo/setup-kosli-cli@main
        with:
          kosli_service_account: ci-reporter
```

`make test` runs the tests in `tests/`, which read `action.yml` with `yq`
(on your PATH, or the image `test.env` pins, run in docker).
