package hub

import "testing"

func TestHubReadinessRequiresCsrfToken(t *testing.T) {
	tests := []struct {
		name      string
		token     string
		wantState string
		wantError bool
	}{
		{name: "missing token", token: "", wantState: HubStatusStarting, wantError: true},
		{name: "whitespace token", token: "  \t", wantState: HubStatusStarting, wantError: true},
		{name: "token present", token: "csrf-value", wantState: HubStatusOnline, wantError: false},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			state, message := hubReadinessStatus(tt.token)
			if state != tt.wantState {
				t.Fatalf("state = %q, want %q", state, tt.wantState)
			}
			if got := message != ""; got != tt.wantError {
				t.Fatalf("has error = %t, want %t (message %q)", got, tt.wantError, message)
			}
		})
	}
}
