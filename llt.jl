using Plots

"""
    llt(N, λ, AR, α0, αL0, clα)

Simplified Lifting Line Theory implementation.

# Arguments
- `N::Int`: Number of spanwise elements
- `λ::Float64`: Taper ratio (tip_chord/root_chord)
- `AR::Float64`: Aspect ratio (span²/area)
- `α0::Float64`: Geometric angle of attack [degrees]
- `αL0::Float64`: Zero-lift angle of attack [degrees]
- `clα::Float64`: 2D lift slope (typically 2π)

# Returns
- `y`: Spanwise positions
- `cl`: Local lift coefficients
- `CL`: Total lift coefficient
- `Γ`: Circulation distribution
- `αi`: Induced angles of attack [radians]
- `cdi`: Local induced drag coefficients
- `CDi`: Total induced drag coefficient
- `b`: Semi-span
"""
function llt(N, λ, AR, α0, αL0, clα)
    # Discretization
    step = π / (N + 1)
    θ = range(step, π - step, length=N)
    
    # Wing geometry
    root_chord = 2 / (λ + 1) / sqrt(AR)
    semi_span = root_chord * (1 + λ) / 2 * AR
    
    # Spanwise positions (y-coordinates)
    y = -semi_span * cos.(θ) / 2
    
    # Effective angle of attack at each section [radians]
    α_eff = (α0 - αL0) * π / 180
    
    # Local chord distribution
    chord = root_chord * (1 .+ abs.(y) / semi_span * 2 * (λ - 1))
    
    # Build coefficient matrix
    B = zeros(N, N)
    for j in 1:N
        for i in 1:N
            B[j, i] = 4 * semi_span * sin(i * θ[j]) / (clα * chord[j]) + 
                      i * sin(i * θ[j]) / sin(θ[j])
        end
    end
    
    # Solve for Fourier coefficients
    A = B \ fill(α_eff, N)
    
    # Calculate circulation distribution
    Γ = [2 * semi_span * sum(A[j] * sin(j * θ[i]) for j in 1:N) for i in 1:N]
    
    # Local lift coefficients
    cl = 2 * Γ ./ chord
    
    # Induced angles of attack
    αi = [sum(A[j] * j * sin(j * θ[i]) / sin(θ[i]) for j in 1:N) for i in 1:N]
    
    # Total coefficients
    CL = A[1] * π * AR
    CDi = π * AR * sum(i * A[i]^2 for i in 1:N)
    
    # Local induced drag coefficients
    cdi = cl .* αi
    
    return y, cl, CL, Γ, αi, cdi, CDi, semi_span
end