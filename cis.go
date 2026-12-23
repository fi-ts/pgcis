package pgcis

import (
	"errors"
	"fmt"
	"log"
	"strconv"
	"strings"
	"time"

	"github.com/fi-ts/colevi"
	"k8s.io/client-go/util/exec"
)

const (
	// ExitDisabled is being used by collector scripts to signal, that
	// this particular test is not applicable/disabled
	ExitDisabled = 42

	VERSION = "v0.0.10"
)

// Res stores result template strings to be used for rendering
type Res struct {
	pass, fail, dis string
}

// Cis wraps the colevi.Runner along with peripheral config
type Cis struct {
	client     *Client
	runner     *colevi.Runner
	version    int
	cisversion string
	ns         string
	results    Res
	ignoreP    func(string) bool
}

// UnsupportedVersionError will  be thrown  when a  CIS report  for an
// unsupported version is being requested.
type UnsupportedVersionError struct {
	version int
}

func (e *UnsupportedVersionError) Error() string {
	return fmt.Sprintf("version %d is not supported", e.version)
}

// RenderResult stores output of RenderBenchmark()
type RenderResult struct {
	Output, PdfFile, JsonFile string
}

// NewCis  returns a  new  Cis  object. Do  not  reuse  it on  another
// instance, create a new one for every version.
//
// client stores the kubernetes client config and rest config, create it yourself
// version is the major postgres version under test
// ns is the namespace of the instance under test
func NewCis(client *Client, version int, ns string) (*Cis, error) {
	_, ok := cisVersions[version]
	if !ok {
		return nil, &UnsupportedVersionError{version: version}
	}

	return &Cis{
		client:     client,
		version:    version,
		ns:         ns,
		cisversion: cisVersions[version],
		results:    Res{pass: "passed", fail: "failed", dis: "not applicable"},
	}, nil
}

// WithIgnoreP allows you  to setup a func to  ignore certain benchmark
// checks.  The func will be called with the names of each check after
// collection is done.
func (c *Cis) WithIgnoreP(f func(name string) bool) *Cis {
	c.ignoreP = f

	return c
}

// RunBenchmark executes the benchmark  check collector scripts on the
// master|replica pods of a given test instance.
func (c *Cis) RunBenchmark() error {
	cols := loadCollectors(c.version)

	master, err := getPod(c.client, c.ns, "master")
	if err != nil {
		return err
	}

	replica, err := getPod(c.client, c.ns, "replica")
	if err != nil {
		return err
	}

	stor, err := getPvc(c.client, c.ns, master)
	if err != nil {
		return err
	}

	resnames := Res{pass: "passed", fail: "failed", dis: "not applicable"}
	collectors := []colevi.Collector{}

	for _, col := range cols {
		kp := NewKubepipe(c.client, master.Name, replica.Name, "postgres", c.ns, "")

		kp.SetCmd([]string{"bash"})

		rc := colevi.NewRunCollector().
			WithPipe(kp).
			WithCode(col.Code). // will be fed into bash's STDIN as script
			WithTimeout(30).
			WithIgnoreWarnings(true).
			WithData(
				colevi.NewCollectorData().
					WithName(col.Name).
					WithResultStrings(resnames.pass, resnames.fail, resnames.dis).
					WithTitle(title(col.Name)))

		collectors = append(collectors, rc)
	}

	c.runner = colevi.NewRunner().
		WithCollectors(collectors).
		WithEnv(
			[]string{
				"PostgreSQLVersion=" + strconv.Itoa(c.version),
				"ExitDisabled=" + strconv.Itoa(ExitDisabled),
				"PVC=" + stor.claim,
				"StorageClass=" + stor.class,
			},
		).
		WithResultStrings("passed", "failed")

	if c.ignoreP != nil {
		c.runner.WithIgnoreP(c.ignoreP)
	}

	c.runner.Execute()

	// we need to check for exit 42 ourselfes, because colevi has no access to exec.CodeExitError
	for _, col := range c.runner.Collectors {
		err := col.Data().Error
		var e exec.CodeExitError
		if errors.As(err, &e) {
			if e.Code == ExitDisabled {
				col.SetDisabled(true)
				col.SetSuccess(true)
			}
		}
	}

	// re-calculate stats, because we modified the results above
	c.runner.Genstats()

	return nil
}

// RenderBenchmark renders the  benchmark results into a  PDF file. It
// uses a golang template tpl as input and renders it using typst.
func (c *Cis) RenderBenchmark(outputdir string) (RenderResult, error) {
	res := RenderResult{}

	p := &pie{pngfile: "pie.png"}

	if err := p.PieChart(
		[]float64{
			float64(c.runner.ResultPassed()),
			float64(c.runner.ResultFailed()),
			float64(c.runner.ResultDisabled()),
		},
		[]string{c.results.pass, c.results.fail, c.results.dis},
		fmt.Sprintf("Degree of fulfilment (%s)", c.runner.ResultPercent()),
	); err != nil {
		return res, err
	}
	defer func() {
		if err := p.Close(); err != nil {
			log.Fatalf("failed to remove %s: %s", p.pngfile, err)
		}
	}()

	renderer, err := NewRenderer(
		typstTemplate,
		c.runner,
		map[string]string{
			"Date":              time.Now().Format("20060201"),
			"CIS-Version":       c.cisversion,
			"PostgreSQLVersion": strconv.Itoa(c.version),
		},
		c.cisversion,
		c.version,
	)
	if err != nil {
		return res, err
	}

	if err := renderer.Render(outputdir); err != nil {
		res.Output = renderer.Output

		return res, err
	}

	if err := renderer.RenderJson(outputdir); err != nil {
		res.Output += renderer.Output

		return res, err
	}

	res.Output = renderer.Output
	res.PdfFile = renderer.PDF
	res.JsonFile = renderer.JSON

	return res, nil
}

// GetStats returns cis benchmark statistics data
func (c *Cis) GetStats() *colevi.Stats {
	return c.runner.GetStats()
}

func title(t string) string {
	return strings.ReplaceAll(t, "-", " ")
}
