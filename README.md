[![GoDoc](https://godoc.org/github.com/fi-ts/pgcis?status.svg)](https://godoc.org/github.com/fi-ts/pgcis)

# pgcis - Golang module to check a PostgreSQL on kubernetes against CIS benchmarks

This module can  be used to collect evidence from  systems in parallel
and  generate a  PDF report.  [typst](https://github.com/typst/typst/)
must be installed.

## Supported CIS benchmark versions

| PostgreSQL Version | CIS Benchmark Version | Release Date |
|--------------------|-----------------------|--------------|
|                 15 | v1.2.0                | 2025/12      |
|                 16 | v1.1.0                | 2025/12      |
|                 17 | v1.1.0                | 2025/12      |
|                 18 | v1.0.1                | 2026/03      |

[Detailed list (account required)](https://workbench.cisecurity.org/community/24/benchmarks?status=draft%7Caccepted&sortBy=version&type=desc)

## Execute the CIS Benchmark manually

It is also possible to execute the test locally. To do this you need to
fulfil the following conditions:

- install [nachweis](https://github.com/fi-ts/nachweis)
- install [yq](https://github.com/mikefarah/yq)
- on some service cluster (preferrably a test cluster) create a new postgres instance with 3 replicas
- switch context to the cluster and set default namespace to the newly created instance
- execute `make`

## Example

See [the example](_example/) how to use this module.

# Report bugs

[Please open an issue](https://github.com/fi-ts/pgcis/issues). Thanks!

# License

This work is licensed under the terms of the MIT license.

# Author and Copyleft

- Copyleft © 2026 Finanz Informatik Technologie Service GmbH & Co KG
