# Agent Container Filter

This is an operating constraint, not the filter's output specification.
The NanoClaw runtime owns the filter and its co-shipped deploy callers.
Read the contract in the runtime checkout at the revision being operated,
alongside the filter, callers and their regression tests.

Exclude persistent infrastructure before signaling agent containers. Stop
if enumeration fails. The lookup grants no permission to signal, stop or
deploy anything.
