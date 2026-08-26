#######
# timetrace.gp is a script that plots the distance from distance.dat
# over the course of the simulation 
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
# Prerequisits : GNUplot
#
# To run this analysis you should have the distance.dat file from the
# trajectory, renammed based on which run
# ex: run 1-> mv distance.dat distance-1.dat 
#
# input: distance-#.dat
# output: timetrace-#.png
#########
idx = ARG1
filename = sprintf("distance-%s.dat", idx)

steps_per_line = 2
steps_per_ms   = 1e6 / 2.0
dt_step_ms     = 1.0 / steps_per_ms
dt_line_ms     = steps_per_line * dt_step_ms

set terminal pngcairo size 1000,700 enhanced font "Arial,24"
set output sprintf("timetrace-%d.png", idx+5)

set xlabel "Time (ms)"
set ylabel "r (Å)"
set title sprintf("Timetrace Rep-%d", idx+5)
set xrange[0:2]
set yrange[0:70]
unset key

plot filename using ($0 * dt_line_ms):1 with lines lw 5.0 lc rgb "black" title filename

unset output

