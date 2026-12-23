package main

/*
 * This example program uses pgcis to create a CIS benchmark report on
 * a given postgres instance and major version.
 */

import (
	"fmt"
	"os"
	"strconv"

	"github.com/fi-ts/pgcis"
	"k8s.io/client-go/kubernetes"
	"k8s.io/client-go/tools/clientcmd"
)

// getDefaultNamespace returns the current  default namespace. The env
// var KUBECONFIG must be properly set.
func getDefaultNamespace() (string, error) {
	kubeconfig := os.Getenv("KUBECONFIG")

	config, err := clientcmd.LoadFromFile(kubeconfig)
	if err != nil {
		return "", fmt.Errorf("failed to load k8s config: %s", err)
	}

	ns := config.Contexts[config.CurrentContext].Namespace

	if len(ns) == 0 {
		ns = "default"
	}

	return ns, nil
}

// getClient returns a new  pgcis.Client containing k8s restconfig and
// clientset
func getClient() (*pgcis.Client, error) {
	kubeconfig := os.Getenv("KUBECONFIG")

	config, err := clientcmd.BuildConfigFromFlags("", kubeconfig)
	if err != nil {
		return nil, fmt.Errorf("failed to get k8s config: %s", err)
	}

	clientset, err := kubernetes.NewForConfig(config)
	if err != nil {
		return nil, fmt.Errorf("failed to get clientset: %s", err)
	}

	return &pgcis.Client{
		RestConfig: config,
		Clientset:  clientset,
	}, nil
}

// cis runs the benchmark and generates the output pdf report
func cis(version int) error {
	// get namespace
	ns, err := getDefaultNamespace()
	if err != nil {
		return err
	}

	// get k8s client config from ENV
	client, err := getClient()
	if err != nil {
		return err
	}

	// new cis benchmark instance
	cisbench, err := pgcis.NewCis(client, version, ns)
	if err != nil {
		return err
	}

	// actually run the benchmark tests
	if err := cisbench.RunBenchmark(); err != nil {
		return err
	}

	// render the pdf report
	res, err := cisbench.RenderBenchmark(".")
	if err != nil {
		return fmt.Errorf("failed to render CIS benchmark: %s, typst output: %s", err, res.Output)
	}

	fmt.Println("CIS report pdf generated:", res.PdfFile)
	fmt.Println("CIS report json generated:", res.JsonFile)

	return nil
}

func main() {
	if len(os.Args) < 1 {
		fmt.Fprintln(os.Stderr, "Usage: example <postgres major version>")
		os.Exit(1)
	}

	v, err := strconv.Atoi(os.Args[1])
	if err != nil {
		fmt.Fprintln(os.Stderr, "argument must be a number")
		os.Exit(1)
	}

	if err := cis(v); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}
