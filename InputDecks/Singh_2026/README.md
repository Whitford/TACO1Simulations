# Running TACO1 Simulations
This directory contains the input files required to simulate TACO1 with the original contact strength for the N-terminal helix, as well as the moderate and high flexibility models with reduced contact strength.


## Input files 
TACO1\_elec.top: The top file used for all simulations

TACO1\_gro.top: The gro file used for all simulations

min.bash: This file was used to submit the minimization.py script

minimization.py: This file runs SMOGrun.minimize with the xml, gro and top files provided. 
    - only leave one xml uncommented, depending on which simulation you want to run.

production.bash: This file was used to submit the production.py script to run for 100 segments

production.py: This file runs the simulation from the minimized structure, and runs 10,000,000 steps before saving the state. This file was  in 100 chunks for a total of 1,000,000,000 timesteps 
    - only leave one xml uncommented, depending on which simulation you want to run.

## XML inputs
The xml file with the original contact strength for the N-terminal helix: TACO1\_elec.xml

The xml file with the contact strength scaled by 0.5: TACO1\_elec\_0.5.xml

The cml file with the contact strength scaled by 0: TACO1\_elec\_0.xml
