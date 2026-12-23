package pgcis

import (
	"bytes"
	"context"
	"fmt"
	"log"
	"os"
	"os/exec"
	"path"
	tpl "text/template"

	"github.com/fi-ts/colevi"
)

// Renderer is a custom Typst renderer. It uses a colevi.Runner to fill template vars.
type Renderer struct {
	Version    string // module version
	CisVersion string // CIS Benchmark version, see versions.go
	PgVersion  int    // postgres major version
	Runner     *colevi.Runner
	Env        map[string]string
	source     string // compiled typst file
	Output     string // tmp typst output
	PDF        string // pdf output after typst rendering
	JSON       string // json output after json rendering
}

// NewRenderer returns a new Renderer. values of the env arg
func NewRenderer(template string, run *colevi.Runner, env map[string]string, cisversion string, pgversion int) (*Renderer, error) {
	r := &Renderer{
		Runner:     run,
		Env:        env,
		Version:    VERSION,
		CisVersion: cisversion,
		PgVersion:  pgversion,
	}

	source, err := r.GetTemplate(template)
	if err != nil {
		return nil, err
	}

	r.source = source

	return r, nil
}

// GetTemplate processes the go typst template and fills it with the benchmark results
func (r *Renderer) GetTemplate(raw string) (string, error) {
	tmpl := tpl.New("template")

	tmpl, err := tmpl.Parse(raw)
	if err != nil {
		return "", fmt.Errorf("failed to parse template: %w", err)
	}

	buf := bytes.Buffer{}

	err = tmpl.Execute(&buf, r)
	if err != nil {
		return "", fmt.Errorf("failed to execute template: %w", err)
	}

	return buf.String(), nil
}

// Render renders the benchmark results into a PDF file
func (r *Renderer) Render(outputdir string) error {
	typstfile := "generated.typ"

	fd, err := os.Create(typstfile)
	if err != nil {
		return fmt.Errorf("failed to create typst file %s: %w", typstfile, err)
	}
	defer func() {
		if err := fd.Close(); err != nil {
			log.Fatal(err)
		}
	}()

	_, err = fmt.Fprint(fd, r.source)
	if err != nil {
		return fmt.Errorf("failed to write typst to file %s: %w", typstfile, err)
	}

	pdffile := path.Join(outputdir, fmt.Sprintf("PostgreSQL-CIS-Benchmark-Report-%d-%s.pdf", r.PgVersion, r.CisVersion))

	typstcmd := exec.CommandContext(
		context.Background(),
		"typst",
		"compile",
		typstfile,
		pdffile,
	)

	errbuf := &bytes.Buffer{}
	typstcmd.Stderr = errbuf

	out, err := typstcmd.Output()
	if err != nil {
		return fmt.Errorf("failed to render typst to pdf: %w, error:\n%s", err, typstcmd.Stderr)
	}

	// cleanup
	err = os.Remove(typstfile)
	if err != nil {
		return fmt.Errorf("failed to delete file %s: %w", typstfile, err)
	}

	r.Output = string(out)
	r.PDF = pdffile

	return nil
}
