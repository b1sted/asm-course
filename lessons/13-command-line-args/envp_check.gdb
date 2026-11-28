# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Find FOO=bar anywhere in envp: GDB may inject PWD and SHLVL at the front.
set pagination off
set debuginfod enabled off
unset environment
set environment FOO=bar
break envp_ready
run alpha beta

set $p = (char **)$r10
set $found = 0
while *$p != 0
    if $_streq(*$p, "FOO=bar")
        printf "found: %s\n", *$p
        set $found = 1
    end
    set $p = $p + 1
end
if $found != 1
    printf "missing: FOO=bar\n"
end
