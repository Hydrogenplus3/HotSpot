#!/usr/bin/env bash

# Remove results from previous simulations
rm -f *.init
rm -f outputs/*

# Create outputs directory if it doesn't exist
mkdir outputs

# HotSpot's grid model is capable of modeling stacked 3-D chips. To be
# able to do that, one has to specify what is called the 'Layer
# Configuration File' (LCF). An LCF specifies the set of vertical layers
# to be modeled including its physical properties (thickness,
# conductivity etc.) and the floorplan of the die in that layer.

# Let us now look at an example of how to model stacked 3-D chips. Let
# us use a simple, 3-block floorplan file 'floorplan1.flp' in addition to
# the more detailed original 'floorplan2.flp'. In the chip we will model, layer 0 is
# power dissipating silicon with a floorplan of 'floorplan1.flp', followed
# by a layer of non-dissipating (passive) TIM. This is then followed by
# another layer of active silicon with a floorplan of 'floorplan2.flp' and
# another layer of passive TIM. Such a layer configuration is described
# in 'example.lcf'. Note that the floorplan files of all layers are specified
# in the LCF instead of via the command line
../../hotspot -c example.config -p example.ptrace -grid_layer_file example.lcf -materials_file example.materials -model_type grid -detailed_3D on -steady_file outputs/example.steady -grid_steady_file outputs/example.grid.steady

# Copy steady-state results over to initial temperatures
cp outputs/example.steady example.init

# Transient simulation
../../hotspot -c example.config -p example.ptrace -grid_layer_file example.lcf -materials_file example.materials -model_type grid -detailed_3D on -o outputs/example.ttrace -grid_transient_file outputs/example.grid.ttrace

# ### Visualization Scripts
# echo "===> 3D Layer Visualization"
# ../../scripts/3Dfig.pl example.lcf

# echo "===> Split Layer Data of Steady Grid"
# ../../scripts/split_grid_steady.py outputs/example.grid.steady 6 64 64
# #分割后生成的每个文件名和后缀如下 <grid_steady_prefix>_layer<layer_num>.grid.steady
# ../../scripts/grid_thermal_map.py floorplan2.flp outputs/example_layer2.grid.steady 64 64 outputs/layer2_steady.png
# ../../scripts/grid_thermal_map.pl floorplan2.flp outputs/example_layer2.grid.steady 64 64 > outputs/layer2_steady.svg

# # 如果做瞬态分析，也可以用:
echo "===> Split Layer Data of Transient Grid"
../../scripts/split_grid_transient.py outputs/example.grid.ttrace 2 6 64 64
#分割后生成的每个文件名和后缀如下 {grid_transient_prefix}_{trace_num}_layer{layer_num}.grid.ttrace
../../scripts/grid_thermal_map.py floorplan2.flp outputs/example_0.000000_layer2.grid.ttrace 64 64 outputs/trace1_layer2_transient.png
../../scripts/grid_thermal_map.pl floorplan2.flp outputs/example_0.000000_layer2.grid.ttrace 64 64 > outputs/trace1_layer2_transient.svg
# ../../scripts/grid_thermal_map.py floorplan2.flp outputs/example_0.010000_layer2.grid.ttrace 64 64 outputs/trace2_layer2_transient.png
# ../../scripts/grid_thermal_map.pl floorplan2.flp outputs/example_0.010000_layer2.grid.ttrace 64 64 > outputs/trace2_layer2_transient.svg

# echo "===> Floor Plan .fig Visualization"
# ../../scripts/tofig.pl floorplan1.flp > FP1.fig
# ../../scripts/tofig.pl floorplan2.flp > FP2.fig

# echo "===> Floor Plan PNG Visualization"
# ../../scripts/visualize_floorplan.py floorplan1.flp floorplan1.png
# ../../scripts/visualize_floorplan.py floorplan2.flp floorplan2.png

echo "===> Pipeline Finished! 所有结果保存在 outputs/ 文件夹中."