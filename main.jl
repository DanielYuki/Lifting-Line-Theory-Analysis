include("llt.jl")

# Create plots directory if it doesn't exist
plots_dir = joinpath(@__DIR__, "plots")
if !isdir(plots_dir)
    mkdir(plots_dir)
    println("Created 'plots' directory at: $plots_dir")
else
    println("Using existing 'plots' directory at: $plots_dir")
end

# Wing configurations for comparative study
const WING1 = (AR=10.0, λ=0.8, name="High AR, Low Taper")
const WING2 = (AR=8.0,  λ=0.4, name="Lower AR, High Taper")
const α0 = 2.0      # Geometric angle of attack [deg]
const αL0 = -3.0    # Zero-lift angle of attack [deg]
const clα = 2π      # 2D lift slope

# ========================================
# Example 1: Basic Performance Comparison
# ========================================
println("\n=== Example 1: Wing Performance at α = 2° ===")
y1, cl1, CL1, Γ1, αi1, cdi1, CDi1, b1 = llt(12, WING1.λ, WING1.AR, α0, αL0, clα)
y2, cl2, CL2, Γ2, αi2, cdi2, CDi2, b2 = llt(12, WING2.λ, WING2.AR, α0, αL0, clα)

e1 = CL1^2 / (π * WING1.AR * CDi1)
e2 = CL2^2 / (π * WING2.AR * CDi2)

println("$(WING1.name): CL = $(round(CL1, digits=4)), CDi = $(round(CDi1, digits=6)), e = $(round(e1, digits=4))")
println("$(WING2.name): CL = $(round(CL2, digits=4)), CDi = $(round(CDi2, digits=6)), e = $(round(e2, digits=4))")

# ========================================
# Example 2: Validate Against Theory
# ========================================
println("\n=== Example 2: Analytical vs Numerical Validation ===")
α_eff = (α0 - αL0) * π / 180

for (wing, CL_num, CDi_num) in [(WING1, CL1, CDi1), (WING2, CL2, CDi2)]
    α_lift_slope = 2π / (1 + 2/wing.AR)
    CL_theory = α_lift_slope * α_eff
    CDi_theory = CL_theory^2 / (π * wing.AR)
    
    CL_error = abs(CL_num - CL_theory) / CL_theory * 100
    CDi_error = abs(CDi_num - CDi_theory) / CDi_theory * 100
    
    println("\n$(wing.name):")
    println("  Theory:    CL = $(round(CL_theory, digits=4)), CDi = $(round(CDi_theory, digits=6))")
    println("  Numerical: CL = $(round(CL_num, digits=4)), CDi = $(round(CDi_num, digits=6))")
    println("  Error:     CL = $(round(CL_error, digits=2))%, CDi = $(round(CDi_error, digits=2))%")
end

# ========================================
# Example 3: Design Point Analysis
# ========================================
println("\n=== Example 3: Finding Angle for Target CL = 0.5 ===")

# Extract lift slopes from numerical data
a1 = CL1 / (α0 - αL0) * 180 / π
a2 = CL2 / (α0 - αL0) * 180 / π

α1_CL05 = αL0 + 0.5/a1 * 180/π
α2_CL05 = αL0 + 0.5/a2 * 180/π

println("$(WING1.name) requires α = $(round(α1_CL05, digits=3))° for CL = 0.5")
println("$(WING2.name) requires α = $(round(α2_CL05, digits=3))° for CL = 0.5")

# Verify by running at calculated angles
y1, cl1, CL1_new, Γ1, αi1, cdi1, CDi1, _ = llt(12, WING1.λ, WING1.AR, α1_CL05, αL0, clα)
y2, cl2, CL2_new, Γ2, αi2, cdi2, CDi2, _ = llt(12, WING2.λ, WING2.AR, α2_CL05, αL0, clα)

println("Verification: $(WING1.name) achieves CL = $(round(CL1_new, digits=4))")
println("Verification: $(WING2.name) achieves CL = $(round(CL2_new, digits=4))")

# ========================================
# Visualization: Spanwise Distributions
# ========================================
println("\n=== Generating Spanwise Distribution Plots ===")

p1 = plot(y1, cl1/CL1_new, label=WING1.name, lw=2, xlabel="Span position y", 
         ylabel="cl/CL", title="Local Lift Distribution", legend=:best, size=(800,600))
plot!(p1, y2, cl2/CL2_new, label=WING2.name, lw=2, ls=:dash)
savefig(p1, "plots/cl_ratio.png")

p2 = plot(y1, Γ1, label=WING1.name, lw=2, xlabel="Span position y", 
         ylabel="Circulation Γ", title="Circulation Distribution", legend=:best, size=(800,600))
plot!(p2, y2, Γ2, label=WING2.name, lw=2, ls=:dash)
savefig(p2, "plots/gamma.png")

p3 = plot(y1, cdi1/CDi1, label=WING1.name, lw=2, xlabel="Span position y", 
         ylabel="cdi/CDi", title="Induced Drag Distribution", legend=:best, size=(800,600))
plot!(p3, y2, cdi2/CDi2, label=WING2.name, lw=2, ls=:dash)
savefig(p3, "plots/cdi.png")

p4 = plot(y1, αi1, label=WING1.name, lw=2, xlabel="Span position y", 
         ylabel="Induced angle αi [rad]", title="Induced Angle Distribution", legend=:best, size=(800,600))
plot!(p4, y2, αi2, label=WING2.name, lw=2, ls=:dash)
savefig(p4, "plots/alpha_i.png")

# ========================================
# Analysis: Numerical Convergence Study
# ========================================
println("\n=== Analysis: Effect of Discretization (N) on Solution ===")

function convergence_study(wing_params, α_target)
    N_values = [5, 12, 201]
    results = []
    
    println("\n$(wing_params.name):")
    for N in N_values
        y, cl, CL, Γ, _, _, _, _ = llt(N, wing_params.λ, wing_params.AR, α_target, αL0, clα)
        push!(results, (N=N, y=y, cl=cl, CL=CL, Γ=Γ))
        println("  N=$N elements → CL = $(round(CL, digits=4))")
    end
    
    # Circulation convergence plot
    p_gamma = plot(results[3].y, results[3].Γ, label="N=201 (converged)", lw=2, 
                   xlabel="Span position y", ylabel="Circulation Γ", 
                   title="$(wing_params.name): Convergence Study", legend=:best)
    plot!(p_gamma, results[2].y, results[2].Γ, label="N=12 (typical)", lw=1, ls=:dash, marker=:circle, ms=4)
    plot!(p_gamma, results[1].y, results[1].Γ, label="N=5 (coarse)", lw=1, ls=:dot, marker=:square, ms=5)
    
    # Lift distribution convergence plot
    p_cl = plot(results[3].y, results[3].cl/results[3].CL, label="N=201 (converged)", lw=2,
                xlabel="Span position y", ylabel="cl/CL", 
                title="$(wing_params.name): Lift Distribution Convergence", legend=:best)
    plot!(p_cl, results[2].y, results[2].cl/results[2].CL, label="N=12 (typical)", lw=1, ls=:dash, marker=:circle, ms=4)
    plot!(p_cl, results[1].y, results[1].cl/results[1].CL, label="N=5 (coarse)", lw=1, ls=:dot, marker=:square, ms=5)
    
    return p_gamma, p_cl
end

p_g1, p_cl1 = convergence_study(WING1, α1_CL05)
savefig(p_g1, "plots/wing1_gamma_compare_N.png")
savefig(p_cl1, "plots/wing1_cl_ratio_compare_N.png")

p_g2, p_cl2 = convergence_study(WING2, α2_CL05)
savefig(p_g2, "plots/wing2_gamma_compare_N.png")
savefig(p_cl2, "plots/wing2_cl_ratio_compare_N.png")

println("\n✓ Analysis complete! 8 plots saved to 'plots/' directory.")