#!/usr/bin/gnuplot

# ======================================================================
# Comprehensive GNUplot script for Cahn-Hilliard 2D Simulation
# Handles initial configuration, final configuration, and animation
# ======================================================================

# Check if the operation type was provided as an argument
if (!exists("operation")) operation = "all"  # Default to all operations

# Common settings
set palette defined (-1 "blue", 0 "white", 1 "red")
set cbrange [-1:1]
set xlabel "x"
set ylabel "y"
set colorbox
set grid

# ==== INITIAL CONFIGURATION PLOTS ====
if (operation eq "all" || operation eq "initial") {
    print "Generating initial configuration plots..."
    
    # 3D Surface Plot
    set terminal png size 600,600 enhanced font 'Verdana,12'
    set output "initial_configuration_3D.png"
    set title "Initial Configuration of Cahn-Hilliard Simulation (3D View)"
    set zlabel "m(x,y)" rotate by 90
    set view 45, 30, 1, 1
    set pm3d at s
    splot 'ini_conf_2D.dat' using 1:2:3 with pm3d title "Initial Phase Field"
    
    # 2D Heat Map
    set terminal png size 600,600 enhanced font 'Verdana,12'
    set output "initial_configuration_2D.png"
    set title "Initial Configuration of Cahn-Hilliard Simulation (Top View)"
    set view map
    set pm3d at s
    splot 'ini_conf_2D.dat' using 1:2:3 with pm3d title "Initial Phase Field"
    
    # Contour Plot
    set terminal png size 600,600 enhanced font 'Verdana,12'
    set output "initial_configuration_contour.png"
    set title "Initial Configuration - Contour Plot"
    set contour base
    set cntrparam levels 20
    set view map
    unset surface
    splot 'ini_conf_2D.dat' using 1:2:3 with lines title "Initial Phase Field"
    
    print "Initial configuration plots complete."
}

# ==== FINAL CONFIGURATION PLOTS ====
if (operation eq "all" || operation eq "final") {
    print "Generating final configuration plots..."
    
    # 3D Surface Plot
    set terminal png size 600,600 enhanced font 'Verdana,12'
    set output "final_configuration_3D.png"
    set title "Final Configuration of Cahn-Hilliard Simulation (3D View)"
    set zlabel "m(x,y)" rotate by 90
    set view 45, 30, 1, 1
    set pm3d at s
    splot 'fin_conf_2D.dat' using 1:2:3 with pm3d title "Final Phase Field"
    
    # 2D Heat Map
    set terminal png size 600,600 enhanced font 'Verdana,12'
    set output "final_configuration_2D.png"
    set title "Final Configuration of Cahn-Hilliard Simulation (Top View)"
    set view map
    set pm3d at s
    splot 'fin_conf_2D.dat' using 1:2:3 with pm3d title "Final Phase Field"
    
    # Contour Plot
    set terminal png size 800,600 enhanced font 'Verdana,12'
    set output "final_configuration_contour.png"
    set title "Final Configuration - Contour Plot"
    set contour base
    set cntrparam levels 20
    set view map
    unset surface
    splot 'fin_conf_2D.dat' using 1:2:3 with lines title "Final Phase Field"
    
    print "Final configuration plots complete."
}

# ==== ANIMATION ====
if (operation eq "all" || operation eq "animate") {
    print "Generating animation..."
    
    # Animation settings
    set terminal gif animate delay 10 size 800,600 enhanced font 'Verdana,12'
    set output "cahn_hilliard_evolution.gif"
    
    # Determine number of frames
    # This assumes frame files are named frame_0000.dat, frame_0001.dat, etc.
    n_frames = system("ls -1 frame_*.dat 2>/dev/null | wc -l") + 0
    
    if (n_frames == 0) {
        print "No frame files found. Make sure to run the modified Fortran code first."
        exit
    }
    
    print sprintf("Found %d frames for animation.", n_frames)
    
    # Common settings for all frames
    set title "Cahn-Hilliard Phase Separation"
    set view map
    set pm3d at s
    
    # Animation loop
    do for [i=0:n_frames-1] {
        frame_str = sprintf("%04d", i)
        filename = sprintf("frame_%s.dat", frame_str)
        
        # Check if file exists
        if (system(sprintf("test -f %s && echo 1 || echo 0", filename)) == 0) {
            print sprintf("Warning: Frame file %s not found. Skipping.", filename)
            continue
        }
        
        # Update the title to show progress
        set title sprintf("Cahn-Hilliard Phase Separation (Frame %d/%d)", i, n_frames-1)
        
        # Plot this frame
        splot filename using 1:2:3 with pm3d notitle
    }
    
    print "Animation complete."
}

# ==== COMPARISON PLOT (INITIAL VS FINAL) ====
if (operation eq "all" || operation eq "compare") {
    print "Generating comparison plot..."
    
    # Set up a multiplot with 2 panels
    set terminal png size 1600,600 enhanced font 'Verdana,12'
    set output "initial_vs_final_comparison.png"
    
    set multiplot layout 1,2 title "Cahn-Hilliard Phase Separation: Initial vs Final State"
    
    # Left panel: Initial state
    set title "Initial Configuration"
    set view map
    set pm3d at s
    splot 'ini_conf_2D.dat' using 1:2:3 with pm3d notitle
    
    # Right panel: Final state
    set title "Final Configuration"
    set view map
    set pm3d at s
    splot 'fin_conf_2D.dat' using 1:2:3 with pm3d notitle
    
    unset multiplot
    
    print "Comparison plot complete."
}

# ==== INTERACTIVE VISUALIZATION ====
if (operation eq "interactive") {
    print "Starting interactive visualization..."
    
    # Set up interactive terminal
    set terminal wxt size 800,600 enhanced font 'Verdana,12' persist
    
    # Menu for interactive exploration
    print "Interactive Mode Options:"
    print "1: View Initial Configuration"
    print "2: View Final Configuration"
    print "3: Play Animation"
    print "4: Compare Initial and Final"
    print "5: Exit"
    
    do {
        print "Enter option (1-5): "
        option = system("read -n 1 option; echo $option")
        
        if (option eq "1") {
            set title "Initial Configuration of Cahn-Hilliard Simulation"
            set view map
            set pm3d at s
            splot 'ini_conf_2D.dat' using 1:2:3 with pm3d title "Initial Phase Field"
        } 
        else if (option eq "2") {
            set title "Final Configuration of Cahn-Hilliard Simulation"
            set view map
            set pm3d at s
            splot 'fin_conf_2D.dat' using 1:2:3 with pm3d title "Final Phase Field"
        }
        else if (option eq "3") {
            n_frames = system("ls -1 frame_*.dat 2>/dev/null | wc -l") + 0
            if (n_frames == 0) {
                print "No frame files found!"
            } else {
                print sprintf("Playing animation with %d frames...", n_frames)
                do for [i=0:n_frames-1] {
                    frame_str = sprintf("%04d", i)
                    filename = sprintf("frame_%s.dat", frame_str)
                    set title sprintf("Cahn-Hilliard Phase Separation (Frame %d/%d)", i, n_frames-1)
                    splot filename using 1:2:3 with pm3d notitle
                    pause 0.1  # Controls the animation speed
                }
            }
        }
        else if (option eq "4") {
            set multiplot layout 1,2 title "Cahn-Hilliard: Initial vs Final"
            set title "Initial Configuration"
            set view map
            set pm3d at s
            splot 'ini_conf_2D.dat' using 1:2:3 with pm3d notitle
            set title "Final Configuration"
            splot 'fin_conf_2D.dat' using 1:2:3 with pm3d notitle
            unset multiplot
        }
        else if (option eq "5") {
            print "Exiting interactive mode."
            break
        }
        else {
            print "Invalid option. Please try again."
        }
    } while (1)
}

print "All requested visualization tasks complete."

# Usage instructions (displayed when run without arguments)
if (operation eq "help") {
    print "=== Cahn-Hilliard Visualization Script Usage ==="
    print "Run with: gnuplot -e \"operation='<option>'\" cahn_hilliard_vis.gp"
    print ""
    print "Options:"
    print "  all        - Generate all static visualizations and animation"
    print "  initial    - Generate only initial configuration plots"
    print "  final      - Generate only final configuration plots"
    print "  animate    - Generate only the animation"
    print "  compare    - Generate comparison between initial and final states"
    print "  interactive - Start interactive visualization mode"
    print "  help       - Show this help message"
    print ""
    print "Example: gnuplot -e \"operation='animate'\" cahn_hilliard_vis.gp"
}
