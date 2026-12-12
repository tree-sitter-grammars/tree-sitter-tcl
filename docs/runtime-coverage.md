# Existing-corpus Tcl runtime coverage

Prerequisite for independent parser fixes, based on upstream `90e87ed`;
no grammar changes. CI runs the native Tcl suite on Linux.

**Expanded corpus:** 99 cases.
**Native baseline:** 70/70 original cases mapped: 60 runtime-asserted, 10 expected-error.
**Not yet native-mapped:** 29 expanded cases.

[Grouped scripts](../test/runtime/) name each original baseline corpus case explicitly
and execute its bytes in a fresh Tcl process, preserving whitespace and EOF.
The runner rejects duplicate or unknown mappings, checks stdout, and rejects native
coverage below the original 60/10 baseline while allowing added corpus cases.
Expanded cases without native mappings are reported rather than counted as baseline coverage.

Assertions cover values, argument boundaries, command order and side effects.
Negative cases require exact Tcl error codes/messages: eight malformed inputs,
plus the original procedure's undefined local `hi` and multi-argument `puts`.
Those runtime errors are not parser failures. Custom fixture commands record
arguments or execute bodies; native commands are not replaced with no-op stubs.

```sh
npm run test:tcl
uvx --from tclint==0.9.0 tclint test/runtime
```

Both pass with Tcl 8.6.14 / tclint 0.9.0 on Linux.
Existing parser **70/70** and separate highlighting **120/120** checks also pass.
