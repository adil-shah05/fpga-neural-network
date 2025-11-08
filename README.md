# Neural Network Accelerator on FPGA

Hardware implementation of a neural network inference engine on Lattice iCE40 FPGA (Alchitry Cu board).

## Overview

This project demonstrates AI hardware acceleration by training a neural network in PyTorch and deploying it on FPGA hardware for real-time inference.

**Key Features:**
- PyTorch model training with fixed-point quantization
- Hardware inference engine in Verilog
- Single-layer neural network (4 inputs → 2 outputs)
- Pattern classification with visual LED feedback

## Architecture
```
PyTorch Training → Weight Export → FPGA Synthesis → Hardware Inference
                    (Fixed-point)    (Verilog)       (Real-time)
```

**Hardware Pipeline:**
1. Load input pattern (4 values)
2. Multiply-accumulate operations (MAC units)
3. Compute 2 output neurons
4. Display classification result on LEDs

## Usage

### 1. Train Neural Network
```bash
python train_export.py
# Outputs: weights.vh (Verilog parameters)
```

### 2. Build FPGA Bitstream
```bash
make
# Outputs: nn_single_layer.bin
```

### 3. Program FPGA
```bash
# Use Alchitry Loader or:
iceprog nn_single_layer.bin
```

### 4. Observe Results
- **Pattern A** (HIGH-LOW-HIGH-LOW) → Bottom 4 LEDs light up
- **Pattern B** (LOW-HIGH-LOW-HIGH) → Top 4 LEDs light up
- Auto-cycles between patterns every 1 second

## Technical Details

**Neural Network:**
- Architecture: Single layer, 4 inputs → 2 outputs
- Training: PyTorch with CrossEntropyLoss
- Quantization: 8-bit fixed-point arithmetic

**FPGA Implementation:**
- Logic cells used: ~500 / 7,680
- Clock: 100 MHz
- Latency: ~10 clock cycles per inference
- Power: Efficient fixed-point operations

**Weight Conversion:**
- Float32 → INT8 fixed-point (scale=64)
- Two's complement representation for negatives

## Results

Successfully classifies two distinct input patterns with 100% accuracy in hardware:
- Pattern A → Class 0 (neuron 0 activation)
- Pattern B → Class 1 (neuron 1 activation)

## Project Motivation

This project demonstrates understanding of:
- **AI/ML fundamentals:** Training and inference pipelines
- **Hardware acceleration:** Why FPGAs are used for AI workloads
- **Fixed-point arithmetic:** Practical deployment constraints
- **Digital design:** State machines, datapath design
- **Hardware-software co-design:** Training in software, inference in hardware