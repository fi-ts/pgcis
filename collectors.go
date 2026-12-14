package pgcis

// Collector stores a collector loaded from disk
type Collector struct {
	Code, Name string
	Version    int
}

// loadCollectors   loads    all   collector   scripts    defined   in
// static_collectors.go for the given version
func loadCollectors(version int) []*Collector {
	cols := []*Collector{}

	for _, col := range staticCollectors {
		if col.Version == version {
			cols = append(cols, col)
		}
	}

	return cols
}
