package pgcis

import (
	"bytes"
	"context"
	"fmt"
	"log"
	"os"
	"os/exec"
	tpl "text/template"

	"github.com/fi-ts/colevi"
)

// Renderer is a custom Typst renderer. It uses a colevi.Runner to fill template vars.
type Renderer struct {
	Template, Version string
	Runner            *colevi.Runner
	Env               map[string]string
	source            string // compiled typst file
	Output            string // typst output
}

// NewRenderer returns a new Renderer. values of the env arg
func NewRenderer(template string, run *colevi.Runner, env map[string]string) (*Renderer, error) {
	r := &Renderer{
		Runner:  run,
		Env:     env,
		Version: VERSION,
	}

	source, err := r.GetTemplate(template)
	if err != nil {
		return nil, err
	}

	r.source = source

	return r, nil
}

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

func (r *Renderer) Render(pdffile string) error {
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

	return nil
}
