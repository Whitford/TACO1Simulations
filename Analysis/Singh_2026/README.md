# Analysis Files

## Contact map

- contacts.tcl
    - inputs:min\_pdb, trajectory, run number
    - output: contacts\_#.txt 
- contacts.bash: runs a loop to submit contacts.tcl for each trajectory
    - input: path to files, run\_count.txt, contacts.tcl
- probability.py: reads contacts_#.txt and calulates probability of contacts
    - input: contacts\_#.txt, mapping.txt
    - ouputs: contacts\_#\_probability.txt 
- heatmap.gp: makes the final heat map 
    - input final\_1\_prob.txt
    - output: contactmap\_1.png

## Time Trace and Log Probability

- distance.bash: bash script that runs the distance.tcl script
    - input: path to files, run\_count.txt,distance.tcl
- distance.tcl: Script that calulates the distance between TRP63 of TACO1 and C70 of the A-tRNA for every frame
    - input: minimized pdb, trajectory files
    - output: distance.dat
- timetrace.gp: takes distance.dat and graphs a timetrace using gnuplot
    - input: distance-#.dat
    - output: timetrace-#.png
- log\_probability.gp 
    - input: distance.dat
    - output: log\_probability.svg


    
 
