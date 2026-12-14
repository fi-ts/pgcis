package pgcis

import (
	"bytes"
	"context"
	"fmt"
	"io"
	"strings"

	corev1 "k8s.io/api/core/v1"
	"k8s.io/client-go/kubernetes/scheme"
	"k8s.io/client-go/tools/remotecommand"
)

// Kubepipe implements  colevi.Pipe. It uses k8s  client-go go execute
// commands in a k8s postgres pod's container. You need to supply both
// master and replica pod names.
type Kubepipe struct {
	client                             *Client
	pod, replica, container, ns, input string
	stderr                             io.Writer
	cmd, env                           []string
	//nolint:containedctx
	ctx context.Context
}

func NewKubepipe(c *Client, master, replica, container, ns, input string) *Kubepipe {
	k := &Kubepipe{
		client:    c,
		container: container,
		ns:        ns,
		pod:       master,
		replica:   replica,
		input:     input,
	}

	return k
}

func (k *Kubepipe) SetContext(c context.Context) {
	k.ctx = c
}

func (k *Kubepipe) SetStdin(s string) {
	k.input = s

	// Some collector  scripts may have to use the  replica instead of
	// the  master pod. The  manual nachweis  call fills those  as ENV
	// from Makefile, here we check if the USEREPLICA flag is set in a
	// collector script and change the pod to be used if true.
	if strings.Contains(s, "USEREPLICA=1") {
		k.pod = k.replica
	}
}

func (k *Kubepipe) SetStderr(w io.Writer) {
	k.stderr = w
}

func (k *Kubepipe) SetEnv(e []string) {
	k.env = e
}

func (k *Kubepipe) SetCmd(c []string) {
	k.cmd = c
}

// Output runs the configured collector command by piping it into bash
// on a k8s pod in container postgres.
func (k *Kubepipe) Output() ([]byte, error) {
	req := k.client.Clientset.CoreV1().RESTClient().Post().
		Resource("pods").
		Namespace(k.ns).
		Name(k.pod).
		SubResource("exec")

	req.VersionedParams(&corev1.PodExecOptions{
		Command:   k.cmd,
		Container: k.container,
		Stdin:     true,
		Stdout:    true,
		Stderr:    true,
		TTY:       false,
	}, scheme.ParameterCodec)

	exec, err := remotecommand.NewSPDYExecutor(k.client.RestConfig, "POST", req.URL())
	if err != nil {
		return nil, fmt.Errorf("failed to k8s exec command: %w", err)
	}

	// prepend env into the script
	w := strings.Builder{}
	for _, e := range k.env {
		w.WriteString(e)
		w.WriteString("\n")
	}
	w.WriteString(k.input)

	stdin := bytes.NewBufferString(w.String())
	var out bytes.Buffer

	err = exec.StreamWithContext(k.ctx, remotecommand.StreamOptions{
		Stdout: &out,
		Stderr: k.stderr,
		Stdin:  stdin,
	})

	return out.Bytes(), err
}
