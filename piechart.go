package pgcis

import (
	"fmt"
	"os"

	"github.com/go-analyze/charts"
)

type pie struct {
	pngfile string
}

// PieChart writes  a png image  to the current directory  which shows
// the result stats as pie chart.
//
// We are  using the grafana  theme as this  uses green for  the first
// column. Therefore put the number of passed tests first into stats.
func (p *pie) PieChart(stats []float64, names []string, title string) error {
	opt := charts.NewPieChartOptionWithData(stats)
	opt.Title = charts.TitleOption{
		Text:      title,
		Offset:    charts.OffsetCenter,
		FontStyle: charts.NewFontStyleWithSize(10),
	}
	opt.Padding = charts.NewBoxEqual(20)
	opt.Legend = charts.LegendOption{
		SeriesNames: names,
		Show:        new(false),
		FontStyle:   charts.NewFontStyleWithSize(9),
	}

	opt.Theme = charts.GetTheme(charts.ThemeGrafana).
		WithBackgroundColor(charts.ColorWhite).
		WithTextColor(charts.ColorBlack)

	pt := charts.NewPainter(
		charts.PainterOptions{
			OutputFormat: charts.ChartOutputPNG,
			Width:        450,
			Height:       300,
		})

	if err := pt.PieChart(opt); err != nil {
		return fmt.Errorf("failed to generate pie chart: %w", err)
	} else if buf, err := pt.Bytes(); err != nil {
		return fmt.Errorf("failed to retrieve bytes from chart buffer: %w", err)
	} else if err = os.WriteFile(p.pngfile, buf, 0600); err != nil {
		return fmt.Errorf("failed to write pie chart png: %w", err)
	}

	return nil
}

func (p *pie) Close() error {
	if !fileExists(p.pngfile) {
		return nil
	}

	if err := os.Remove(p.pngfile); err != nil {
		return fmt.Errorf("failed to delete temporary png file %s: %w", p.pngfile, err)
	}

	return nil
}

func fileExists(filename string) bool {
	info, err := os.Stat(filename)
	if err != nil {
		// return false on any error
		return false
	}

	return !info.IsDir()
}
