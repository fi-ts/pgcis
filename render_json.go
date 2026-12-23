package pgcis

import (
	"encoding/json"
	"fmt"
	"log"
	"os"
	"path"
)

type Jcollector struct {
	Title  string `json:"title"`
	Result string `json:"result"`
	Output string `json:"output"`
	Error  string `json:"error"`
}

type Jresult struct {
	Env            map[string]string `json:"env"`
	Version        string            `json:"version"`
	CisVersion     string            `json:"cisversion"`
	PosgresVersion int               `json:"postgresversion"`
	Result         string            `json:"result"`
	ResultPercent  string            `json:"resultpercent"`
	Collectors     []*Jcollector     `json:"collectors"`
}

// RenderJson renders the benchmark results into a JSON file
func (r *Renderer) RenderJson(outputdir string) error {
	jsonfile := path.Join(outputdir, fmt.Sprintf("PostgreSQL-CIS-Benchmark-Report-%d-%s.json", r.PgVersion, r.CisVersion))

	fd, err := os.Create(jsonfile)
	if err != nil {
		return fmt.Errorf("failed to create json file %s: %w", jsonfile, err)
	}
	defer func() {
		if err := fd.Close(); err != nil {
			log.Fatal(err)
		}
	}()

	res := Jresult{
		Env:            r.Env,
		Version:        r.Version,
		CisVersion:     r.CisVersion,
		PosgresVersion: r.PgVersion,
		Result:         r.Runner.Result(),
		ResultPercent:  r.Runner.ResultPercent(),
	}

	cols := []*Jcollector{}

	for _, col := range r.Runner.Collectors {
		jc := Jcollector{
			Title:  col.GetTitle(),
			Result: col.GetResult(),
			Output: col.GetOutput(),
			Error:  col.GetErrorString(),
		}

		cols = append(cols, &jc)
	}

	res.Collectors = cols

	raw, err := json.MarshalIndent(&res, "", "  ")
	if err != nil {
		return fmt.Errorf("failed to marshal JSON report: %w", err)
	}

	_, err = fd.Write(raw)
	if err != nil {
		return fmt.Errorf("failed to write JSON report to %s: %w", jsonfile, err)
	}

	r.JSON = jsonfile

	return nil
}
