######
# heatmap.gp takes in the probobility of each residue contact pair
# and puts it in a heat map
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
# Prerquisites: GNUplot
#
# To run this analysis you need to generate the probabilities from
# probablility.py
# run this script: gnuplot heatmap.gp
# 
#input: contacts_#_probability.txt
#output: contactmap_#.png
#########
print "Enter rep number:"
n = system("read x; echo $x")

set terminal pngcairo size 800,1000
set output sprintf("contactmap_%s.png", n)

set title "Contact Probability Heatmap"
set xlabel "N-terminal Residue"
set ylabel "A-tRNA Residue"
set cblabel "Probability"
set palette rgb 33,13,10
set view map

unset key

# grid range
set xrange [62:87]
set yrange [1:76]

set xtics 62,1,87 nomirror
set ytics 0,2,76 nomirror

filename = sprintf("contacts_%s_probability.txt", n)

plot filename using 2:1:3 with image
