###############################################################
# distance.tcl generates the distance between TACO1 Trp63
# and A-tRNA C70 for every frame of the tajectory
#
# Written by Raven Gallenstein (gallenst@bc.edu) 
#  and modified by Paul Whitford (p.whitford@northeastern.edu)
#
# Simulations are described in: 
# Structural basis of TACO1 function in mitochondrial translation elongation
# Vivek Singh, Raven Gallenstein, George Wanes, Dmitri Igorevich Shiriaev, 
# Evgeniia Shcherbinina, Shreekara Gopalakrishna, Kuerbannisha Amahong,
# Udayan Mohanty, Aishe A. Sarshad, Paul C. Whitford, Anas Khawaja, Joanna Rorbach
# 2026
#
# Prerequisites: VMD 
#
# Inputs: 
#  minconf.pdb -> from minimization.py and min.bash
#  taco_trajectory.dcd -> from production.py
#
# Output -> distance.txt, each line contains distance between
#  TACO1 Trp63 and A-tRNA C70
###############################################################

proc distance {pdb_file traj_root run} {

    mol new $pdb_file type pdb waitfor all
    # adjust filename pattern if needed
    set traj_file [format "%s/run_%d.dcd" $traj_root $run]
    mol addfile $traj_file type dcd waitfor all
    # atom selections (VMD indices are 0-based)
    set a1 [atomselect top "index 7"]
    set a2 [atomselect top "index 1834"]
    set nframes [molinfo top get numframes]

    set fp [open "dist_1.dat" a]
    for {set i 0} {$i < $nframes} {incr i} {
        $a1 frame $i
        $a2 frame $i
        set d [veclength [vecsub [$a1 get {x y z}] [$a2 get {x y z}]]]
        puts $fp $d
    }
    close $fp
    mol delete top
}

set pdb_file  [lindex $argv 0]
set traj_root [lindex $argv 1]
set run       [lindex $argv 2]
distance $pdb_file $traj_root $run
quit
