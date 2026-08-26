This file provides step-by-step instructions for how to generate the
structural model and force field used in:
Structural basis of TACO1 function in mitochondrial translation elongation
Vivek Singh, Raven Gallenstein, George Wanes, Dmitri Igorevich Shiriaev, 
Evgeniia Shcherbinina, Shreekara Gopalakrishna, Kuerbannisha Amahong,
Udayan Mohanty, Aishe A. Sarshad, Paul C. Whitford, Anas Khawaja, Joanna Rorbach
2026

Written by Raven Gallenstein (gallenst@bc.edu) 
 and modified by Paul Whitford (p.whitford@northeastern.edu)


## Making the Template
From the SMOG2 website (https://www.smog-server.org/smog2/template\_repo/) download AA\_ions\_Wang22.v1
Rename folder and all files inside from  AA\_ions\_Wang22 --> AA\_charged\_Singh26

### Editing the .sif file
Inside the folder AA\_charged\_Singh26.v1 open AA\_charged\_Singh26.v1.sif

Under   <!-- Custom Potential Info --> edit the OpenSMOGparameters to the following only
"C6,C12,C18"

Under   <!-- Custom Potential Info --> edit the OpenSMOGpotential to be the following 
"(1-2\*select(C18,1,0))*C12*(1/r^12-1/r_c^12)+C18\*(1/r^18-1/r_c^18)"

Save the file

### Editing the .extras file
Using the following awk command print the C6,C12,C18 terms to make a new .extras file  
awk '{print $1,$2,$3,$4,$5,$6,$7,$8}' AA\_charged\_Singh26.v1.extras > AA\_charged\_Singh26.v1.extras

### Editing the .map file
Add the following lines to the .map file
    + rename MG BMG
    + rename ZN BZN
    + rename K BK

### Editing the .B file
A harmonic angle needs to be defined for the aminoacyl-tRNA. Add it to the <angle> section
    + <angle func="angle_harmonic(115.000, 80)">
          <bType>C</bType>
          <bType>OS</bType>
          <bType>CT</bType>
          </angle>

## Building the Model
The following two files were the original files placed in the main directory
    - monosome\_TACO1\_real\_space\_refined\_006-coot-1\_full\_TACO1.pdb 
    - TACO1\_AF_-Q9BSH4\_fitted.pdb

All structure/FF building and editing will be done in ./scratch_build

### Manaul edits
Copy monosome\_TACO1\_real\_space\_refined\_006-coot-1\_full\_TACO1.pdb into the directory ./scratch\_build/base\_model aand name it taco1\_edited.pdb 

There are three Mg ions that end up overlapping with various atoms in the strucure, below are the IDs for each of them. These lines need to be deleted. 
  + HETATMA1SR5,HETATMA1SRV,HETATMA1SR9 

All PTMs and Ligands where removed
  - Atom C41 from B8T
  - Atom O3P on chains w,x,y,A,B
  - Atom CM1 from chain A and B
  - Atoms C1A,C2A,OAC from chain K
  - Atoms CM,CT,OT in Residue AYA
  - Atoms CM, CT, ON from Residue THC
  - Remove all atoms from D1E
  - Remove all atoms from FES
  - Remove all ATP,GDP,NAD,SPD
  - From begging of nucleic chains remove OP1,OP2,P

### Making Base\_model 

In ./scratch\_build/base\_model run smog2
    smog\_adjustPDB -i taco1\_edited.pdb -o taco1\_adjusted.pdb -map /workdir/AA\_charged\_Singh26.v1/AA\_charged\_Singh26.v1.map -removewater -insertTER

Take taco1\_adjusted.pdb make a copy keeping just taco1 name taco1\_only.pdb
  + you need to delete reside 1 (77) from this taco1\_only.pdb, since that residue will come from the alpha fold
  + add END to the end of the file

Next copy TACO1\_AF_-Q9BSH4\_fitted.pdb into new folder ./scratch\_build/alpha\_fold and name taco1\_alpha.pdb

in ./scratch\_build/base\_model
  + cp taco1\_only.pdb taco1+tail\_only.pdb 
  + into top of taco1+tail\_only.pdb cp residues 52-77 from taco1\_alpha.pdb

In ./scratch\_build/base\_model run smog2
  + smog\_adjustPDB -i taco1+tail\_only.pdb -map ../../AA\_charged\_Singh26.v1/AA\_charged\_Singh26.v1.map -o taco+tail\_only.adjusted -renumber -sort


In ./scratch\_build/base\_model 
  + cp ./scratch\_build/base\_model/taco1\_adjusted.pdb ./scratch\_build/base\_model/full\_taco1.pdb

Open file full\_taco1.pdb
  + delete the first chain which is TACO1
  + copy and paste in taco+tail\_only.adjusted.pdb as new first chain
  + rename in the first chain to have all the same chain id
  + in the small subunit rename chain from A to a -->easier to seperate it from the large subunit for visulization

This is now the complete base model

### Generating contacts and dihedrals from the Alpha fold structure

Since the tail was not in the original cryo-EM structure we will be using the internal contacts and dihedrals from the alpha fold model and copying them into our main model

In ./scratch\_build/alpha\_fold run smog2
  + smog\_adjustPDB -i taco1\_alpha.pdb -o taco1\_alpha.adjusted.pdb -renumber -sort -map ../../AA\_charged\_Singh26.v1/AA\_charged\_Singh26.v1.map 

In ./scratch\_build/alpha\_fold run smog2 to generate FF
  + smog2 -i taco1\_alpha.adjusted.pdb -t ../../AA\_charged\_Singh26.v1/ -dname taco1\_alpha.adjusted -center -boxbuffer 50 -OpenSMOG

The only contacts needed are the contacts between the tail we added (res 52-77) and the rest of TACO1 
  + Make file modify\_alpha.ndx --> [tail] 1-207 and [rest] 208-1912

In ./scratch\_build/alpha\_fold run smog\_modifyXML
  + smog\_modifyXML -OpenSMOG taco1\_alpha.adjusted.xml -n modify\_alpha.ndx -OpenSMOGout taco\_alpha.adjusted.removedcontacts.xml
  + Remove contacts between
    + [tail] (0) and [tail] (0) 
    + [rest] (1) and [rest] (1)

### Generating the final model

Copy the base models full\_taco1.pdb into ./scratch\_build

Before generating the FF, move tail (index 1-207, res 1-26) far away to reduce clashes from the extra extended tail 

In ./scratch\_build run smog2
  + smog2 -i full\_taco1.pdb -t ../AA\_charged\_Singh26.v1/ -dname full\_taco1\_elec -deleteshortcontact -center -boxbuffer 50 -OpenSMOG -warn 2
  + the warning should be about a charge error due to the Valine in chain B
  + the other warning regards the the total charge of the system, which is off because of the previous error

Create file modify\_full.ndx
  + 0-[tail] 1-207  
  + 1-[not\_tail]- 208-183975
  + 2-[domain1] 1-611
  + 3-[linker]612-626
  + 4-[rest]627-183975
  + 5-[truncated] 70-183975

In ./scratch\_build run smog\_modifyXML
  + smog\_modifyXML -OpenSMOG full\_taco1\_elec.xml -n modify\_full.ndx -OpenSMOGout full\_taco1\_elec\_rem\_tail\_con.xml
    + remove contacts between 0 and 1

Manual edits to full\_taco1\_elec\_rem\_tail\_con.xml
  + remove dihedrals between SER 211 and ARG 197
  + add dihedrals SER 211 and ARG 197 from the alpha fold taco\_alpha.adjusted.removedcontacts.xml
  + add in remaining contacts from alpha fold taco\_alpha.adjusted.removedcontacts.xml into the new xml

In ./scratch\_build run smog\_modifyXML
  + smog\_modifyXML -OpenSMOG full\_taco1\_elec\_rem\_tail\_con.xml -n modify\_full.ndx -OpenSMOGout full\_taco1\_elec.modified.xml
    + remove 2(domain1)-3(linker),2(domain1)-4(rest),3(linker)-4(rest) contacts
    + remove 3 (linker)  dihedrals

NOTE: full\_taco1\_elec.modified.xml,full\_taco1\_elec.gro,full\_taco1\_elec.top is the untruncated FF

### Truncating the FF for the simulations

In ./scratch\_build use smog\_extract
  + smog\_extract -f full\_taco1\_elec.top -g full\_taco1\_elec.gro -n modify\_full.ndx -OpenSMOG full\_taco1\_elec.modified.xml -of TACO1\_elec.top -og TACO1\_elec.gro -OpenSMOGout TACO1\_elec.xml

Using the flipped\_in alpha fold structure align domains 2 and 3 with domains 2 and 3 of the cryoEM structure and then copy paste the coordinates into a copy of TACO1\_elec.gro called TACO1\_elec\_in.gro

+ TACO1\_elec.xml,TACO1\_elec.top  TACO1\_elec\_in.gro are the final production files	 
