# pgcis usage example

This example uses  pgcis to generate a CIS Benchmark  report. It works
on the commandline and requires that you are properly authenticated to
a k8s cluster context.

## Requirements

- [typst](https://github.com/typst/typst/) must be locally installed
- the environment variable `KUBECONIG` must be set

## Build

`go build .`

## Run

- set k8s cluster context
- switch default namespace to a postgres instance maintained by [postgreslet](https://github.com/fi-ts/postgreslet)
- run: `./example 17` where `17` is the major postgres version under test
