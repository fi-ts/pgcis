package pgcis

var (
	//  cisVersions maps  postgres  version to  current supported  CIS
	//  Benchmark version.  It's hardcoded,  but those  versions don't
	//  change often  and  we need  to adjust  collectors  to new  CIS
	// versions anyway.
	cisVersions = map[int]string{
		0:  "v1.0.0",
		15: "v1.2.0",
		16: "v1.1.0",
		17: "v1.1.0",
		18: "v1.0.1",
	}
)

// VersionSupported returns if a postgres version is supported
func VersionSupported(v int) bool {
	_, ok := cisVersions[v]

	return ok
}
