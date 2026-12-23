# Error Detection and Injection using Verilog

## Overview
This project implements digital error detection and error injection techniques using Verilog HDL.

## Modules

- **Parity_bit.v** – Parity generation and checking.
- **crc16_generate.v** – CRC-16 generation.
- **crc16_checker.v** – CRC-16 error checking.
- **one_bit_error_injector.v** – Single-bit error injection.
- **random_bit_error_injector.v** – Random-bit error injection.

## Testbench

`tb_all.v` contains the testbench used to verify the project modules.

## Simulation Files

The `.wcfg` files contain waveform configuration settings for viewing simulation results in Vivado.

## Tools Used

- Verilog HDL
- Xilinx Vivado

## Project Purpose

To explore digital error detection and injection techniques and understand how parity and CRC-based mechanisms help detect transmission errors.
