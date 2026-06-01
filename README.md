# Cache Memory Simulator

**Computer Organization & Assembly Language Lab | Spring 2026**

---

## Overview

An assembly-based educational tool that simulates cache memory behavior, demonstrating address mapping, hit/miss detection, and performance analysis for different cache architectures.

## Features

- Interactive mode for manual address entry
- Test pattern mode (sequential, random, localized access)
- Three cache types: Direct Mapped, Fully Associative, 2-Way Set Associative
- Real-time hit/miss feedback
- Performance statistics (hit rate, miss rate, memory usage)
- Cache state visualization

## Tech Stack

- **Language**: x86 Assembly (MASM)
- **Library**: Irvine32
- **IDE**: Visual Studio 2022
- **Platform**: Windows (x86)

## System Configuration

| Parameter | Value |
|-----------|-------|
| Cache Size | 64 bytes |
| Block Size | 8 bytes |
| Number of Blocks | 8 |
| Memory Size | 256 bytes |
| Address Range | 0-255 |

## Installation

### Prerequisites
1. Visual Studio 2022 with "Desktop development with C++"
2. Irvine32 library installed at `C:\Irvine`

### Setup
```bash
git clone https://github.com/your-username/COAL-Cache-Memory-Simulator.git
