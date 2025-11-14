# Lifting Line Theory Analysis

A streamlined implementation of **Prandtl's Lifting Line Theory (LLT)** for aerodynamic analysis of finite wings using Julia. This tool compares two wing configurations through comprehensive aerodynamic calculations including lift distribution, induced drag, and numerical convergence studies.

## Overview

The Lifting Line Theory is a fundamental method in aerodynamics for predicting the characteristics of finite wings. Developed by Ludwig Prandtl in 1918, it reduces the three-dimensional wing problem to a spanwise analysis by representing the wing as a lifting line with distributed circulation.

## Mathematical Foundation

### Core Equations

- **Lift Coefficient**: `CL = A₁ × π × AR`
- **Induced Drag Coefficient**: `CDi = Σ(i × Aᵢ²) × π × AR`
- **Local Lift Coefficient**: `cl = 2Γ / (V × c)`
- **Span Efficiency Factor**: `e = CL² / (π × AR × CDi)`

### Wing Geometry

- **Chord Distribution**: `c(y) = c₀ × (1 + |2y/b| × (λ - 1))`
- **Semi-span**: `b = c₀ × (1+λ)/2 × AR`
- **Root Chord**: `c₀ = 2 / ((λ+1) × √AR)`

Where:
- `AR`: Aspect Ratio (span²/area)
- `λ`: Taper Ratio (tip chord/root chord)
- `y`: Spanwise coordinate
- `c₀`: Root chord length

## Wing Configurations

### Wing 1: High Aspect Ratio, Low Taper
- **Aspect Ratio**: 10.0
- **Taper Ratio**: 0.8
- **Characteristics**: Higher efficiency, more elliptic loading

### Wing 2: Lower Aspect Ratio, High Taper
- **Aspect Ratio**: 8.0
- **Taper Ratio**: 0.4
- **Characteristics**: More tapered planform, different loading distribution

## Analysis Examples

### Example 1: Basic Performance Comparison
Compares both wings at α = 2° to evaluate:
- Total lift coefficient (CL)
- Induced drag coefficient (CDi)
- Span efficiency factor (e)

### Example 2: Analytical Validation
Validates numerical LLT implementation against simplified analytical theory:
- Compares numerical vs analytical predictions
- Calculates error percentages
- Ensures implementation accuracy

### Example 3: Design Point Analysis
Determines required angles of attack for target CL = 0.5:
- Extracts lift slopes from numerical data
- Calculates design angles
- Verifies results by running simulations

### Convergence Study
Investigates solution convergence with different discretizations (N = 5, 12, 201):
- Shows how solution improves with more vortex elements
- Demonstrates N=12 provides good accuracy for most applications
- N=201 represents near-continuous solution

## Generated Outputs

The analysis automatically generates 8 visualization plots in the `plots/` directory:

### Comparative Distributions (CL = 0.5)
1. **cl_ratio.png**: Normalized local lift coefficient (cl/CL vs span)
2. **gamma.png**: Circulation distribution (Γ vs span)
3. **cdi.png**: Normalized induced drag distribution (cdi/CDi vs span)
4. **alpha_i.png**: Induced angle of attack distribution (αᵢ vs span)

### Convergence Analysis
5. **wing1_gamma_compare_N.png**: Wing 1 circulation convergence
6. **wing1_cl_ratio_compare_N.png**: Wing 1 lift distribution convergence
7. **wing2_gamma_compare_N.png**: Wing 2 circulation convergence
8. **wing2_cl_ratio_compare_N.png**: Wing 2 lift distribution convergence

## Project Structure

```
.
├── llt.jl          # Core LLT implementation
├── main.jl         # Analysis script with examples
├── plots/          # Generated visualization outputs (auto-created)
└── README.md       # This file
```

## Installation & Usage

### Prerequisites
- Julia 1.10.4 or later ([download here](https://julialang.org))
- Plots.jl package

### Setup

1. **Install Julia** from [julialang.org](https://julialang.org)

2. **Install Plots.jl**:
   ```bash
   julia -e 'using Pkg; Pkg.add("Plots")'
   ```

3. **Clone or download** this repository

### Running the Analysis

1. Navigate to the project directory:
   ```bash
   cd /path/to/lifting-line-theory
   ```

2. Start Julia and run:
   ```julia
   include("main.jl")
   ```

   Or run directly from terminal:
   ```bash
   julia main.jl
   ```

### Expected Output

The script will:
- Print performance metrics and validation results to console
- Automatically create a `plots/` directory if it doesn't exist
- Generate 8 PNG visualization files in `plots/`
- Show convergence analysis for both wing configurations

## Core Function

### `llt(N, λ, AR, α0, αL0, clα)`

Main lifting line theory function implementing the Fourier series method.

**Parameters:**
- `N`: Number of spanwise vortex elements (discretization)
- `λ`: Taper ratio (tip chord / root chord)
- `AR`: Aspect ratio (span² / wing area)
- `α0`: Geometric angle of attack [degrees]
- `αL0`: Zero-lift angle of attack [degrees]
- `clα`: 2D airfoil lift slope (typically 2π for thin airfoils)

**Returns:**
- `y`: Spanwise positions
- `cl`: Local lift coefficient distribution
- `CL`: Total wing lift coefficient
- `Γ`: Circulation distribution
- `αi`: Induced angle of attack distribution [radians]
- `cdi`: Local induced drag coefficient distribution
- `CDi`: Total induced drag coefficient
- `b`: Semi-span length

## Technical Implementation

### Numerical Method
- **Vortex Lattice Method** with Fourier series expansion
- Solves linear system: `B × A = α_effective`
- Uses collocation points at `θⱼ = jπ/(N+1)`
- Implements Prandtl's fundamental equation for finite wings

### Key Features
- Clean, readable Julia code
- Vectorized operations for performance
- Comprehensive documentation
- Automatic plot generation
- Console output for tracking analysis progress

## Physical Insights

The results demonstrate fundamental aerodynamic principles:

- **Elliptic loading** minimizes induced drag for a given lift
- **Wing taper** affects load distribution and efficiency
- **Aspect ratio** strongly influences induced drag
- **Numerical discretization** impacts solution accuracy
- **Span efficiency factor** quantifies deviation from ideal elliptic loading

## References

- Prandtl, L. (1918). *Tragflügeltheorie*. Nachrichten von der Gesellschaft der Wissenschaften zu Göttingen
- Anderson, J.D. (2016). *Fundamentals of Aerodynamics* (6th ed.). McGraw-Hill
- Katz, J., & Plotkin, A. (2001). *Low-Speed Aerodynamics* (2nd ed.). Cambridge University Press

## License

This project is provided for educational and research purposes.
