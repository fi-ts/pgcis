# Collector scripts for our CIS Postgres Benchmark tests

We maintain one check script for each CIS check. Such scripts shall be
as simple  as possible. Avoid  using `kubectl` in those  scripts. They
will be run inside a postgres container.

Primaryly the scripts are located in  the `base` directory. As long as
a script must  execute the same test for all  versions, place it there
and  symlink it  to  the  version sub  directory.  Otherwise place  it
directly into the sub directory.
