###############################################################
# Contacts.tcl is a script that determines which residues of the
# the N-terminal helix of TACO1 and the residues of the A-tRNA 
# are in contact when TACO1 Trp63 and the A-tRNA C70 are less than 2.5 nm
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
# Perequisites: VMD
#
# Inputs: 
#  minconf.pdb -> from minimization.py
#  taco_trajectory.dcd -> from production.py 
#
# Output -> contacts.txt, each line contains residue contacts for each # trajectory frame
###############################################################

set min_pdb [lindex $argv 0]
set trajectory [lindex $argv 1]
set run [lindex $argv 2]

proc gen_contacts {min_pdb trajectory run} {

    # the min_pdb is the minimized structure to load the traj into
    # the trajectory is the trajectory

    set traj [mol new $min_pdb]

    # Loop over output-run-* folders
    set folder [format "%s/output-run-%d" $trajectory $run]
    mol addfile "$folder/taco_trajectory.dcd" waitfor all mol $traj

    # My atom selections
    set ribosome [atomselect $traj "resid 6931 to 6997"]
    set nterm    [atomselect $traj "resid 1 to 26"]

    # Distance-gating atoms (by index)
    set atom1_index 10
    set atom2_index 70094
    set atom1 [atomselect $traj "index $atom1_index"]
    set atom2 [atomselect $traj "index $atom2_index"]

    # Mapping info: index → resid
    set nterm_id [$nterm get index]
    set rib_id   [$ribosome get index]

    set nterm_rs [$nterm get resid]
    set rib_rs   [$ribosome get resid]

    # taco (nterm)
    set taco_map [open "taco_mapping.txt" w]
    for {set i 0} {$i < [llength $nterm_id]} {incr i} {
        set idx [lindex $nterm_id $i]
        set rs  [lindex $nterm_rs $i]
        puts $taco_map "$idx\t$rs"
        set taco_dict($idx) $rs
    }
    close $taco_map

    # ribosome
    set rib_map [open "rib_mapping.txt" w]
    for {set i 0} {$i < [llength $rib_id]} {incr i} {
        set idx [lindex $rib_id $i]
        set rs  [lindex $rib_rs $i]
        puts $rib_map "$idx\t$rs"
        set rib_dict($idx) $rs
    }
    close $rib_map

    set nframes [molinfo $traj get numframes]

    set fout [open "contacts.txt" a]

    for {set x 0} {$x < $nframes} {incr x} {

        $ribosome frame $x
        $nterm frame $x
        $atom1 frame $x
        $atom2 frame $x

        # distance between atom1 and atom2 (Å)
        set pos1 [lindex [$atom1 get {x y z}] 0]
        set pos2 [lindex [$atom2 get {x y z}] 0]
        set dist [veclength [vecsub $pos1 $pos2]]

        # only compute contacts if distance < 2.5 nm (25 Å)
        if {$dist < 25.0} {

            # Find contacts within 10 Å
            set contacts [measure contacts 10 $ribosome $nterm]

            set rib_list   [lindex $contacts 0]
            set nterm_list [lindex $contacts 1]

            set frame_contacts {}

            foreach r $rib_list n $nterm_list {
                set res_r $rib_dict($r)
                set res_n $taco_dict($n)
                lappend frame_contacts "$res_r-$res_n"
            }

            set unique_contacts [lsort -unique $frame_contacts]
            set line [join $unique_contacts " "]

            puts $fout $line
        }
    }

    close $fout
    puts "Finished contacts.txt"
}

gen_contacts $min_pdb $trajectory $run

