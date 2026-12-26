package greeting

import "testing"

func TestForGreetsByName(t *testing.T) {
	if got := For("world"); got != "Hello, world!" {
		t.Errorf("For(%q) = %q, want %q", "world", got, "Hello, world!")
	}
}
