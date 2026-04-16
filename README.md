# Verilog Traffic Light Controller

<p align="center">
  <img src="./docs/assets/repo-hero.svg" alt="Verilog Traffic Light Controller hero banner" width="100%">
</p>

<p align="center">
  <strong>A polished FPGA remake of a Verilog course project</strong><br>
  基于课程作业重构的 FPGA 交通信号灯控制器展示项目
</p>

<p align="center">
  <img src="https://img.shields.io/badge/HDL-Verilog-0F766E?style=for-the-badge" alt="Verilog">
  <img src="https://img.shields.io/badge/Design-FSM-2563EB?style=for-the-badge" alt="FSM">
  <img src="https://img.shields.io/badge/Board-Basys%203-EA580C?style=for-the-badge" alt="Basys 3">
  <img src="https://img.shields.io/badge/Tool-Vivado-CA8A04?style=for-the-badge" alt="Vivado">
  <img src="https://img.shields.io/badge/Status-Reconstructed-16A34A?style=for-the-badge" alt="Reconstructed">
  <img src="https://img.shields.io/badge/License-MIT-111827?style=for-the-badge" alt="MIT License">
</p>

<p align="center">
  <a href="./docs/social-preview.md">Social Preview Copy</a>
  |
  <a href="./docs/publish-checklist.md">Publish Checklist</a>
</p>

This repository is a public-facing reconstruction of a 2024 Verilog HDL course project.  
It keeps the original controller interface and the observed traffic-light behavior from the report, while presenting the work in a cleaner, more reusable, and more portfolio-friendly form.

这个仓库是对 2024 年 Verilog HDL 课程作业的公开展示版重构。  
它保留了原实验中的接口设计与交通灯行为逻辑，同时用更规范的工程结构、文档组织和展示方式重新整理，适合发布到 GitHub 作为项目作品。

## Recommended Repository Name

`verilog-traffic-light-controller`

If you want a slightly more board-specific alternative, `basys3-traffic-light-controller` also works well.

## Project Preview

<p align="center">
  <img src="./docs/assets/state-diagram-2.png" alt="State diagram" width="560">
</p>

## Highlights

- Rebuilt around a clear finite-state-machine traffic controller
- Preserves the original course-project interface: `clk`, `rst_n`, `sw`, `hwy[2:0]`, `cntry[2:0]`
- Includes a reusable core module and a Basys 3 demo wrapper
- Includes a self-checking Verilog testbench for simulation
- Includes Basys 3 pin constraints reconstructed from the original report
- Includes project assets such as state diagrams, pin mapping, RTL view, and a custom hero banner

## Repository Structure

```text
.
|-- constraints/
|   `-- basys3_traffic_light_controller.xdc
|-- docs/
|   |-- social-preview.md
|   `-- assets/
|       |-- pin-mapping.png
|       |-- repo-hero.svg
|       |-- rtl-view.png
|       |-- state-diagram-1.png
|       `-- state-diagram-2.png
|-- sim/
|   `-- .gitkeep
|-- src/
|   |-- traffic_light_controller.v
|   `-- traffic_light_controller_basys3.v
|-- tb/
|   `-- traffic_light_controller_tb.v
|-- .gitignore
`-- README.md
```

## Design Overview

The controller models a simple two-road intersection:

- `sw = 0`: vehicles are present on the highway, so the highway remains the preferred direction
- `sw = 1`: no vehicle is waiting on the highway, so the controller eventually gives the country road a green phase

The reconstructed FSM contains four main states:

1. `HWY_GREEN / CNTRY_RED`
2. `HWY_YELLOW / CNTRY_RED`
3. `HWY_RED / CNTRY_GREEN`
4. `HWY_RED / CNTRY_YELLOW`

The design uses hold timers to avoid immediate switching.  
This keeps the logic simple, readable, and close to the behavior described in the original report.

## State Diagrams

<p align="center">
  <img src="./docs/assets/state-diagram-1.png" alt="State diagram 1" width="340">
  <img src="./docs/assets/state-diagram-2.png" alt="State diagram 2" width="420">
</p>

## RTL and Hardware Mapping

### RTL View

<p align="center">
  <img src="./docs/assets/rtl-view.png" alt="RTL view" width="620">
</p>

### Pin Mapping

<p align="center">
  <img src="./docs/assets/pin-mapping.png" alt="Pin mapping" width="560">
</p>

The Basys 3 LED mapping reconstructed from the report is:

| Function | Pin |
| --- | --- |
| Highway green | `U16` |
| Highway yellow | `E19` |
| Highway red | `U19` |
| Country green | `V19` |
| Country yellow | `W18` |
| Country red | `U15` |

The switch input uses `SW0`, and the wrapper module maps `BTNC` to reset.

## Module Interface

Core module: [`src/traffic_light_controller.v`](./src/traffic_light_controller.v)

| Signal | Direction | Description |
| --- | --- | --- |
| `clk` | input | System clock |
| `rst_n` | input | Active-low reset |
| `sw` | input | Traffic request input |
| `hwy[2:0]` | output | Highway light bus |
| `cntry[2:0]` | output | Country-road light bus |

Light encoding:

| Value | Meaning |
| --- | --- |
| `3'b001` | Green |
| `3'b010` | Yellow |
| `3'b100` | Red |

Bit meaning:

- `bit 0`: green
- `bit 1`: yellow
- `bit 2`: red

## Simulation

Testbench: [`tb/traffic_light_controller_tb.v`](./tb/traffic_light_controller_tb.v)

The testbench checks:

- reset behavior
- highway-priority default behavior while `sw = 0`
- transition to `HWY_YELLOW -> CNTRY_GREEN` when `sw = 1`
- transition back through `CNTRY_YELLOW -> HWY_GREEN` when `sw` returns to `0`
- one-hot validity of both output light buses

Example Icarus Verilog commands:

```powershell
iverilog -g2005-sv -o sim/traffic_light_controller_tb.out src/traffic_light_controller.v tb/traffic_light_controller_tb.v
vvp sim/traffic_light_controller_tb.out
```

If waveform dumping is enabled by the simulator, the testbench writes:

```text
sim/traffic_light_controller_tb.vcd
```

## Vivado / Basys 3 Usage

For board bring-up in Vivado:

- use [`src/traffic_light_controller.v`](./src/traffic_light_controller.v) as the reusable controller core
- use [`src/traffic_light_controller_basys3.v`](./src/traffic_light_controller_basys3.v) as the Basys 3 top module
- use [`constraints/basys3_traffic_light_controller.xdc`](./constraints/basys3_traffic_light_controller.xdc) as the constraint file

Expected demo behavior:

- `SW0 = 0`: highway green remains on, country road remains red
- `SW0 = 1`: after the configured delay, highway goes yellow then red, and the country road turns green
- `SW0` returns to `0`: after the configured delay, the country road goes yellow and the highway returns to green

## Reconstruction Note

- This repository is a faithful engineering reconstruction, not a full recovery of the original Vivado project files
- The original course report documents are intentionally not included in the public-facing repository
- Where the report was ambiguous, the implementation follows the simplest FSM consistent with the written description and board-validation captions

## Attribution

Reconstructed and curated for GitHub presentation by **Wei Yi / 魏沂**.

## Verification Status

- Source files, testbench, constraints, and documentation are prepared
- A fresh simulator run was not executed in this environment because `iverilog`, `vvp`, and `vivado` are not currently installed
- The project is ready to simulate locally once a Verilog toolchain is available

## License

This project is released under the [MIT License](./LICENSE).
