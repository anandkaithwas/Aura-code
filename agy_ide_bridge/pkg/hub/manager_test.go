package hub

import (
	"testing"
	"time"
)

func TestHubReadinessRequiresCsrfToken(t *testing.T) {
	tests := []struct {
		name      string
		token     string
		waited    time.Duration
		wantState string
		wantError string
	}{
		{name: "missing token", token: "", wantState: HubStatusStarting},
		{name: "whitespace token", token: "  \t", wantState: HubStatusStarting},
		{name: "just before the timeout", token: "", waited: hubCsrfTimeout - 1, wantState: HubStatusStarting},
		{name: "token never came", token: "", waited: hubCsrfTimeout, wantState: HubStatusError, wantError: hubCsrfMissingError},
		{name: "token present", token: "csrf-value", wantState: HubStatusOnline},
		{name: "token came late", token: "csrf-value", waited: 2 * hubCsrfTimeout, wantState: HubStatusOnline},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			state, message := hubReadinessStatus(tt.token, tt.waited)
			if state != tt.wantState || message != tt.wantError {
				t.Fatalf("got (%q, %q), want (%q, %q)", state, message, tt.wantState, tt.wantError)
			}
		})
	}
}

func TestHubWithoutCsrfTokenLeavesStarting(t *testing.T) {
	m := &HubManager{}
	if state, _ := m.readinessLocked(); state != HubStatusStarting {
		t.Fatalf("first check = %q, want starting", state)
	}
	m.csrfWaitSince = time.Now().Add(-hubCsrfTimeout)
	if state, _ := m.readinessLocked(); state != HubStatusError {
		t.Fatalf("after the timeout = %q, want error", state)
	}
	m.csrfToken = "csrf-value"
	if state, _ := m.readinessLocked(); state != HubStatusOnline || !m.csrfWaitSince.IsZero() {
		t.Fatalf("with a token = %q (wait reset: %t), want online", state, m.csrfWaitSince.IsZero())
	}
}
