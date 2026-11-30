# Direct-Mapped Read Cache

[Interactive demo](https://thinh-2149.github.io/direct-mapped-read-cache/) · [Verification runs](../../actions)

An 8-bit address splits into a 4-bit tag, 2-bit index and 2-bit byte offset. Each of the four lines stores four bytes. A miss refills four accepted memory responses, holding its memory address until memory_valid is asserted. The design uses synchronous active-high reset on the rising clock edge.

## Block diagram

```mermaid
flowchart LR
  A["Byte address"]
  B["Tag and index"]
  C["Four cache lines"]
  D["Hit or memory refill"]
  A --> B --> C --> D
```

## Signal interface

| Signal | Direction | Behavior |
| --- | --- | --- |
| request, address | Input | Read request and byte address |
| ready, response, hit, data | Output | Request acceptance and read response |
| memory_request, memory_address | Output | Refill request and address |
| memory_valid, memory_data | Input | Refill beat validity and value |

## Verification

Cold miss, same-line hit, index conflict, waits during refill, and the last address.

The live demo uses an interactive browser model. Its recorded testbench sample table uses the Icarus Verilog VCD. GitHub Actions retains the full VCD, sample JSON, and Yosys synthesis log.

## Reproduce locally

With Icarus Verilog, Yosys and Node.js installed, run the following from this directory.

```sh
iverilog -g2012 -s test -o simulation rtl.sv test.sv
vvp simulation
yosys -p 'read_verilog -sv rtl.sv; synth -top circuit; check -assert; stat'
node build.cjs
```

Open `dist/index.html` to see the demo with recorded RTL samples. The checked-in `index.html` also opens offline.
