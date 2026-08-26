#########
# probability.py generates the probability of each contact from 
# contact-#.txt to use in the heat map
#
# Written by Raven Gallenstein
#
# Simulations are described in: 
# Structural basis of TACO1 function in mitochondrial translation elongation
# Vivek Singh, Raven Gallenstein, George Wanes, Dmitri Igorevich Shiriaev, 
# Evgeniia Shcherbinina, Shreekara Gopalakrishna, Kuerbannisha Amahong,
# Udayan Mohanty, Aishe A. Sarshad, Paul C. Whitford, Anas Khawaja, Joanna Rorbach
# 2026
#
# Prerequisites : Python
#
# To run this analysis you need contact-#.txt generated from 
# contacts.tcl and the mapping.txt file in this folder.
#
# inputs: contacts_#.txt, mapping.txt
# outputs: contacts_#_probability.txt
##########
filenumber = input("Enter file number:")
filename = "contacts_"+filenumber+".txt"
output_file = "contacts_"+filenumber+"_probability.txt"


n_frames = 0

with open(filename, "r") as f:
    residue_pairs = []
    for line in f:
        n_frames +=1
        line = line.strip()
        if line:
            residue_pairs.extend(line.split())

pair_counts = {}

# Count occurrences
for pair in residue_pairs:
    y, x = pair.split("-")
    #every time a pair occures add one to the dictonary
    pair_counts[pair] = pair_counts.get(pair, 0) + 1

#conversion to fix residue numbering of the tRNA
maps = {}
with open("mapping.txt", "r") as f:
    for line in f:
        old_y, new_y = line.split()
        maps[old_y] = new_y

# Fixed grid ranges
y_range = range(6921, 6988)  # 6988 inclusive
x_range = range(1, 27)       # 26 inclusive


with open(output_file, "w") as out:
    for y in y_range:
        for x in x_range:
            key = f"{y}-{x}"
            count = pair_counts.get(key, 0)
            prob = count / n_frames

            output_y = maps.get(str(y), str(y))

            out.write(f"{output_y} {x + 61} {prob:.4f}\n")
print(f"Results saved to {output_file}")

