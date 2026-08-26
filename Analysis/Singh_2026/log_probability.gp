####
# log_probability.gp takes in distances.dat, generates bins in order 
# to get the negative log probability of the distances between the 
# n-terminal tail of TACO1 and A-tRNA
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
# In order to run this code you must first generate distances.dat
# from the file distances.tcl
#
# run the script: gnuplot log_probability.gp

# input:distances.dat
# output: log_probability.svg
#####
binwidth = 0.5
bin(x,width) = width*floor(x/width) + width/2.0
kBT = 0.593   # kcal/mol at 300 K

# binned probabilities
set table "binned_dist.dat"
plot "distances.dat" using (bin($1,binwidth)):(1.0/binwidth) smooth freq notitle
unset table

# normalize and convert to free energy
stats "binned_dist.dat" using 2 nooutput
Pmax1 = STATS_max

# convert P(r) → F(r) = -ln(P/Pmax)
set table "log_probability.dat"
plot "binned_dist.dat" using 1:(-log($2/Pmax1)) notitle
unset table


# shift so minimum F = 0
stats "log_probability.dat" using 2 nooutput
Fmin1 = STATS_min

# plot for dist
set terminal svg size 800,600 enhanced
set output "log_probability.svg"

set xlabel "Distance (Å)"
set ylabel "-ln(P/Pmax)"
set border 3
set tics out nomirror
set xrange [5:55]
plot "log_probability.dat" using 1:($2-Fmin1) with lines lw 2 lc rgb "black" notitle

unset output

