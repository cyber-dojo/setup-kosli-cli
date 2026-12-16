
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

It only installs the CLI. A job's Kosli credentials come from
`cyber-dojo/kosli-credentials`, in the step straight before the job's Kosli
steps, so the five-minute token is fresh when used.

`make test` runs the tests in `tests/`, which read `action.yml` with `yq`
(on your PATH, or the image `test.env` pins, run in docker).
