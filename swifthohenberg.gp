# Gnuplot script for visualizing Swift-Hohenberg equation patterns
# Set terminal for output
set terminal pngcairo enhanced font "Arial,12" size 1200,900
set output "swift_hohenberg_visualization.png"

# Set plot parameters
set title "Swift-Hohenberg Equation: Pattern Formation at Nt=100" font "Arial,16"
set xlabel "X Position" font "Arial,14"
set ylabel "Y Position" font "Arial,14"
set cblabel "Field Value" font "Arial,14"
set view map
set size square
set palette defined (-1 "blue", 0 "white", 1 "red")
set cbrange [-0.5:0.5]

# Plot initial configuration
set output "initial_pattern_swift_hohenberg.png"
set title "Initial Random Configuration" font "Arial,16"
splot 'ini_conf.dat' using 1:2:3 with pm3d title ""

# Plot final configuration
set output "final_pattern_swift_hohenberg.png"
set title "Final Pattern Formation" font "Arial,16"
splot 'fin_conf.dat' index 9 using 1:2:3 with pm3d title ""

# Create an animation of the evolution
set output "swift_hohenberg_evolution.gif"
set terminal gif animate delay 20 size 800,600
set title "Swift-Hohenberg Pattern Evolution"
do for [i=0:9] {
    splot 'fin_conf.dat' index i using 1:2:3 with pm3d title sprintf("Time step: %d", i*500)
}

print "Plotting completed. Check the output files."
