############################################################################
# minimize.py performs energy minimization of TACO1 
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
# Prerequisites: OpenSMOG libraries v1.3, Python (>=3.6) and OpenMM (8.2.0)
#
# Before running production.py you MUST run minimize.py first
#
# Usage:
# >python minimize.py <REP NUM>
#  REP NUM : Which replica is this run. Used for organization.
#
# After running
# Input:
#  TACO1_elec.top
#  TACO1_elec_in.gro
#  TACO1_elec.xml (or TACO1_elec_0.5.xml, TACO1_elec_0.xml, depending on the model choice)
#
# Output: 
#  checkpoint
#  mintraj.dcd
#  minconf.pdb
#  additional log files
############################################################################

from OpenSMOG import SBM
import sys
from openmm import *
from openmm.app import *
from openmm.unit import *
import pathlib
inputdir=pathlib.Path(__file__).parent.resolve()

rep = sys.argv[1]

kappa = 1.03
SMOG_topfile=f"{inputdir}/TACO1_elec.top"

# initial configuration
gro =f"{inputdir}/TACO1_elec_in.gro"

#Original xml file
SMOG_xmlfile=f"{inputdir}/TACO1_elec.xml"
#moderate flexibility
#SMOG_xmlfile=f"{inputdir}/TACO1_elec_0.5.xml"

#high flexibility
#SMOG_xmlfile=f"{inputdir}/TACO1_elec_0.xml"

SMOG_grofile = gro

#Naming Scheme

SMOG_name="min"
SMOG_grofile=gro
savename='in'+'/rep-'+rep+'/output-'+SMOG_name
os.makedirs(savename, exist_ok=True)

#Choose some basic runtime settings.  We will call our system taco 
SMOGrun = SBM(name='taco', time_step=0.002, collision_rate=1.0, r_cutoff=0.65, temperature=0.5, pbc=False)

#Select a platform and GPU IDs (if needed)
#We will use OpenCL. If you want to perform CPU-only calculations, set platform to 'CPU'.
SMOGrun.setup_openmm(platform='opencl',GPUindex='default')

#Decide where to save your data (here, output_NAME)
SMOGrun.saveFolder(savename)

#Load your force field data
SMOGrun.loadSystem(Grofile=SMOG_grofile, Topfile=SMOG_topfile, Xmlfile=SMOG_xmlfile)

print(SMOGrun.system.getNumParticles())

original_customnonbonded=SMOGrun.system.getForce(9)

coulomb_force = CustomNonbondedForce("(27.787097*q1*q2/80)*(exp(-k*r))*((1/r)-(1/cutoff))")
coulomb_force.addPerParticleParameter("q")  # charge for particle i
coulomb_force.addGlobalParameter('k',float(kappa))
coulomb_force.setNonbondedMethod(CustomNonbondedForce.CutoffNonPeriodic)
coulomb_force.setCutoffDistance(2*nanometer)
coulomb_force.addGlobalParameter('cutoff', 2)

for i in range(original_customnonbonded.getNumExclusions()):
    exclusion_id = original_customnonbonded.getExclusionParticles(i)
    coulomb_force.addExclusion(exclusion_id[0],exclusion_id[1])

atom_charges=[]

for i in range(SMOGrun.system.getNumParticles()):
        atom_charge=original_customnonbonded.getParticleParameters(i)[0]
        atom_charges.append(atom_charge)

with open("charges_log.txt","w") as f:
    for i in range(len(atom_charges)):
            value = atom_charges[i]
            f.write(f"atom {i}:charge {value} \n")

for i in range(SMOGrun.system.getNumParticles()):
    charge = atom_charges[i]
    coulomb_force.addParticle([charge])

origatoms = list(range(0, 1842))
newatoms = list(range(1842, 183906))

coulomb_force.addInteractionGroup(origatoms, newatoms)

SMOGrun.forcesDict['Nonbonded'+SMOGrun.name] = coulomb_force
coulomb_force.setForceGroup(SMOGrun.forceCount)
SMOGrun.forceCount +=1

SMOGrun.system.addForce(coulomb_force)

#Create the context, and prepare the simulation to run

SMOGrun.createSimulation()

# Perform L-BFGS energy minimization, save minimization
SMOGrun.minimize(tolerance=0.01, reportInterval=100, minTrajectory='mintraj.dcd')
SMOGrun.saveState(f"{savename}/min.state")
f = open("minconf.pdb", "w")
pdbfile.PDBFile.writeFile(SMOGrun.Top.topology,SMOGrun.simulation.context.getState(getPositions=True).getPositions(),file=f)
f.close()

