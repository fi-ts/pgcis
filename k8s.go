package pgcis

import (
	"context"
	"errors"
	"fmt"

	corev1 "k8s.io/api/core/v1"
	metav1 "k8s.io/apimachinery/pkg/apis/meta/v1"
	"k8s.io/client-go/kubernetes"
	_ "k8s.io/client-go/plugin/pkg/client/auth"
	"k8s.io/client-go/rest"
)

// Storage wraps k8s pvc and class
type Storage struct {
	claim, class string
}

// Client wraps k8s Config and Clientset
type Client struct {
	RestConfig *rest.Config
	Clientset  *kubernetes.Clientset
}

// getPod returns the first pod matching the spilo-role role in namespace ns
func getPod(c *Client, ns, role string) (*corev1.Pod, error) {
	pods, err := c.Clientset.CoreV1().Pods(ns).List(context.TODO(), metav1.ListOptions{
		LabelSelector: "spilo-role=" + role,
	})
	if err != nil {
		return nil, fmt.Errorf("failed to get %s pod: %w", role, err)
	}

	if len(pods.Items) == 0 {
		//nolint:err113
		return nil, fmt.Errorf("failed to find %s pod", role)
	}

	return &pods.Items[0], nil
}

// getPvc returns the Storage config of a PVC of pod in namespace ns
func getPvc(c *Client, ns string, pod *corev1.Pod) (*Storage, error) {
	var claim string
	var class string

	for _, vol := range pod.Spec.Volumes {
		if vol.Name == "pgdata" {
			claim = vol.PersistentVolumeClaim.ClaimName

			break
		}
	}

	if claim == "" {
		//nolint:err113
		return nil, errors.New("failed to find a PVC attached to 'pgdata'")
	}

	pvcs, err := c.Clientset.CoreV1().PersistentVolumeClaims(ns).List(context.TODO(), metav1.ListOptions{})
	if err != nil {
		return nil, fmt.Errorf("failed to get pvc list: %w", err)
	}

	for _, pvc := range pvcs.Items {
		if pvc.Name == claim {
			class = *pvc.Spec.StorageClassName
		}
	}

	if class == "" {
		//nolint:err113
		return nil, fmt.Errorf("failed to find storage class for claim %s", claim)
	}

	return &Storage{claim: claim, class: class}, nil
}
