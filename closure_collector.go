package pgcis

import "github.com/fi-ts/colevi"

// ClosureCollector implements colevi.Collector
//
// Use:
//
//	collectors = append(collectors, NewClosureCollector(
//	  "some client-go test",
//	  func() (string, error) {
//		return "lgtm", nil
//	  },
//
// ))

// ClosureCollector  implements colevi.Collector.  It does  not run  a
// shell command, but provides a way  to use a go function (a closure)
// as colevi collector.
type ClosureCollector struct {
	*colevi.CollectorData
	closure func() (string, error)
}

func NewClosureCollector(name string, f func() (string, error)) *ClosureCollector {
	return &ClosureCollector{
		closure: f,
		CollectorData: colevi.NewCollectorData().
			WithResultStrings("passed", "failed", "not applicable").
			WithName(name).
			WithTitle(name),
	}
}

func (cc *ClosureCollector) Execute(env []string) {
	output, err := cc.closure()

	if err != nil {
		cc.Success = false
		cc.ErrorString = err.Error()
		cc.Error = err

		return
	}

	cc.Output = output
	cc.Success = true
}

func (cc *ClosureCollector) Data() *colevi.CollectorData {
	return cc.CollectorData
}

func (cc *ClosureCollector) WithProgressItem(item colevi.ProgressItem) {}

func (cc *ClosureCollector) BreakLongLines() {}

func (cc *ClosureCollector) SetSuccess(s bool) {}

func (cc *ClosureCollector) SetDisabled(d bool) {}
