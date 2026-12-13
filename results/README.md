# Verification record

| Item | Status |
|---|---|
| Original Vivado screenshot | Observed idle serial line, empty FIFO (report p. 2); no passing transfer demonstrated |
| Original Arduino LCD photo | Received text visible (report p. 13) |
| Revised RTL test execution | Pending: no HDL simulator available in packaging environment; package installation attempt did not complete |
| Revised Arduino compile/upload | Pending: no Arduino toolchain or hardware available |
| FPGA synthesis/timing/hardware | Not performed |

Run `make test` locally or view the GitHub Actions workflow after pushing. Successful testbenches will each emit a PASS line; any failure must be investigated. The source files and tests were newly authored, not extracted from an original source archive. No numerical measured data or simulation logs have been fabricated.
