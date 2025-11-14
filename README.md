# Lifting Line Theory Analysis

This project implements the **Prandtl Lifting Line Theory (LLT)** for aerodynamic analysis of aircraft wings using Julia programming language. The code analyzes two wing configurations and performs comprehensive aerodynamic calculations including lift distribution, drag coefficients, and convergence studies.

## Overview

The Lifting Line Theory is a fundamental method in aerodynamics for predicting the aerodynamic characteristics of finite wings. Developed by Ludwig Prandtl in 1918, it reduces the three-dimensional wing problem to a two-dimensional problem by representing the wing as a single lifting line.

## Mathematical Foundation

### Core Equations

The implementation solves the following key aerodynamic relationships:

- **Lift Coefficient (CL)**: `CL = A[1] * π * AR`
- **Induced Drag Coefficient (CDi)**: `CDi = Σ(i * A[i]²) * π * AR`
- **Local Lift Coefficient (cl)**: `cl = 2Γ / (V * c)`
- **Span Efficiency Factor (e)**: `e = CL² / (π * AR * CDi)`

### Wing Geometry

- **Chord Distribution**: `c(y) = c₀ * (1 + |2y/b| * (λ - 1))`
- **Semi-span (b)**: `b = c₀ * (1+λ)/2 * AR`
- **Root Chord (c₀)**: `c₀ = 2 / ((λ+1) * √AR)`

Where:
- `AR`: Aspect Ratio
- `λ`: Taper Ratio
- `y`: Spanwise coordinate
- `c₀`: Root chord

## Wing Configurations

The code analyzes two wing configurations:

### Wing 1
- **Aspect Ratio (AR)**: 10.0
- **Taper Ratio (λ)**: 0.8
- **Geometric Twist**: 0° (torsion = 0)

### Wing 2
- **Aspect Ratio (AR)**: 8.0
- **Taper Ratio (λ)**: 0.4
- **Geometric Twist**: 0° (torsion = 0)

## Analysis Questions/Sections

### Question 4: Basic Aerodynamic Analysis
- Calculates lift coefficient (CL) and induced drag coefficient (CDi)
- Computes span efficiency factor (e) for both wings
- Uses reference angles: α₀ = 2.0°, α_L₀ = -3.0°

### Question 5: Analytical vs Numerical Comparison
- Compares analytical predictions with numerical LLT results
- Calculates theoretical CL and CDi using simplified formulas
- Validates numerical implementation accuracy

### Question 6: Lift Slope Calculation
- Determines lift slope (dCL/dα) for both wings
- Calculates zero-lift angle of attack
- α₁, α₂ = angles where CL = 0

### Question 7: Stall Angle Analysis
- Analyzes wing performance near stall conditions
- Uses calculated lift slopes for accurate predictions

### Question 8: Numerical Convergence Study
- Investigates solution convergence with discretization (N)
- Tests N = 5, 12, and 201 vortex elements
- Focuses on CL = 0.5 condition for both wings

## Key Functions

### `llt(N, λ, AR, α₀, α_L₀, clα)`

Main lifting line theory function that returns:
- `y`: Spanwise positions
- `cl`: Local lift coefficients
- `CL`: Total lift coefficient
- `Γ`: Circulation distribution
- `αi`: Induced angle of attack
- `cdi`: Local induced drag coefficients
- `CDi`: Total induced drag coefficient
- `b`: Semi-span length

**Parameters:**
- `N`: Number of vortex elements (discretization)
- `λ`: Taper ratio
- `AR`: Aspect ratio
- `α₀`: Geometric angle of attack (degrees)
- `α_L₀`: Zero-lift angle of attack (degrees)
- `clα`: 2D lift slope (typically 2π)

## Generated Outputs

The code generates several visualization files:

1. **cl_ratio.png**: Local lift coefficient distribution (cl/CL vs y)
2. **gamma.png**: Circulation distribution (Γ vs y)
3. **cdi.png**: Local induced drag coefficient (cdi/CDi vs y)
4. **alpha_i.png**: Induced angle of attack (αi vs y)

### Convergence Analysis Plots
5. **wing1_gamma_compare_N.png**: Wing 1 circulation convergence
6. **wing1_cl_ratio_compare_N.png**: Wing 1 lift distribution convergence
7. **wing2_gamma_compare_N.png**: Wing 2 circulation convergence
8. **wing2_cl_ratio_compare_N.png**: Wing 2 lift distribution convergence

## Technical Implementation

### Numerical Method
- Uses **Vortex Lattice Method** with Fourier series expansion
- Solves system of linear equations: `B * A = αs`
- Employs collocation points at θⱼ = jπ/(N+1)

### Convergence Analysis
- Demonstrates convergence as N increases
- Shows that N=12 provides good accuracy for most applications
- N=201 represents near-continuous solution

## Dependencies

- **Julia 1.10.4**: Programming language and runtime
- **Plots.jl**: For data visualization and plotting

## How to Run

### Prerequisites
1. Install Julia 1.10.4 or later from [julialang.org](https://julialang.org)
2. Install the Plots.jl package:
   ```bash
   julia -e 'using Pkg; Pkg.add("Plots")'
   ```

### Running the Analysis
1. Open a terminal and navigate to the project directory:
   ```bash
   cd /path/to/file
   ```

2. Start Julia:
   ```bash
   julia
   ```

3. Run the analysis:
   ```julia
   include("llt.jl")
   include("main.jl")
   ```

### Expected Output
The script will execute all analysis sections and generate 8 PNG plot files:
- `cl_ratio.png`
- `gamma.png`
- `cdi.png`
- `alpha_i.png`
- `wing1_gamma_compare_N.png`
- `wing1_cl_ratio_compare_N.png`
- `wing2_gamma_compare_N.png`
- `wing2_cl_ratio_compare_N.png`

Results will also be displayed in the Julia REPL console.

## Usage

The main script automatically executes all aerodynamic analyses. To run individual analyses or modify parameters, edit the `main.jl` file directly.

## Physical Interpretation

The results demonstrate key aerodynamic principles:
- **Elliptic loading** provides optimal lift distribution
- **Wing taper** affects induced drag and span efficiency
- **Aspect ratio** influences overall aerodynamic efficiency
- **Numerical discretization** impacts solution accuracy

## References

- Prandtl, L. (1918). *Tragflügeltheorie*. Nachrichten von der Gesellschaft der Wissenschaften zu Göttingen.
- Anderson, J.D. (2011). *Fundamentals of Aerodynamics*. McGraw-Hill.
- Katz, J., & Plotkin, A. (2001). *Low-Speed Aerodynamics*. Cambridge University Press.
