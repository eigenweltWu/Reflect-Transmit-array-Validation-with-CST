# Patch Reflectarray

## Requirements

- Matlab Version >= 2020b;
- CST Studio Version >= 2021.

## Unit Cell Simulation

<div align="center">

<img src=https://github.com/user-attachments/assets/41a7b40b-e47c-48d8-aae5-339657eb4686 width=30% />

**Dielectric Constant:** 1.2;

**Center Frequency: 3.5 GHz**

**Dielectric Thickness:** 2 mm;

**Z_max:** 0.5 $\lambda$ = 42.8 mm;

**Length Unit:** mm;

**Phase Unit:** degree.
    
|Phase|Period|Metal size|File Name|
|:---:|:---:|:---:|:---:|
|0|50|35|0_deg.cst|
|45|50|34.5|45_deg.cst|
|90|50|33.8|90_deg.cst|
|135|50|31.6|135_deg.cst|
|180|50|0|180_deg.cst|
|225|50|38|225_deg.cst|
|270|50|36.2|270_deg.cst|
|315|50|35.5|315_deg.cst|

</div>

**These simulation files ended with '.cst' will be imported as sub-projects. Please remember to generate the corresponding folders before running the script.**

## Array CST Validation

This script is used to validate the corresponding far-field pattern of given codebook in CST.

### Feed Settings
If you are going to use a horn antenna as the excitation, you need to prepare for the following parameters first. Notice the alignment of antenna polarization and unit-cell polarization.
<img width="3672" height="1845" alt="image" src="https://github.com/user-attachments/assets/8948ab81-a3d8-4c74-8a04-6572bcb68171" />

### Method

1. Set the path of unit cell files.
```matlab
rootpath = [pwd,'\'];
path = ["0_deg.cst","90_deg.cst","180_deg.cst","270_deg.cst",...
    "45_deg.cst", "135_deg.cst", "225_deg.cst", "315_deg.cst"];
```

2. Set the simulation frequencies (Unit: GHz).
```matlab
freq_min = 1;
freq_max = 5;
```

3.  Set the incident angle of excitation (Unit: degree).[Only Plane Wave port supported.]
```matlab
phi_planewave = 0;
theta_planewave = -25;
```

4. Set the z-direction of incident wave.
   `dir_plane` could either be positive, negative or zero. When `dir_plane==0`, both the two opposite ports above and below the array will be generated.
```matlab
dir_planewave = -1; %+z or -z
```

5. Set the polarization of excitation under normal incidence (in square coordinate, Unit: degree). [Only Plane Wave port supported.]
```matlab
pol_planewave = [1,0,0];
```

6. Set the distance of port from the array (unit: mm). [Only Waveguide port supported.]
```matlab
z_planewave = 1000;
```

7. Set the excitation port type. You can choose `Waveguide`(Horn antenna) or `Planewave`(RCS simulation).
```matlab
porttype = "Waveguide"
```

8. Set the parameters of the horn antenna. (unit: mm). You can turn to Feed Settings for reference. [Only Waveguide port supported.]
```matlab
waveguide_width = 79.77;
waveguide_height = 39.88;
waveguide_length = 101.62;
aperture_width = 234.69;
aperture_height = 171.91;
flare_length = 60;
metal_thickness = 0.508;
```

5. Set the codebook. The codes correspond to the indexes of `path` array.
```matlab
codebook = [1,2,3,4,5,6,7,8;...
  1,2,3,4,5,6,7,8;...
  1,2,3,4,5,6,7,8;...
  1,2,3,4,5,6,7,8];
```

6. Set the period between elements.

The periods bewteen elements consist of 2 directions, respectively x-direction and y-direction. For a $M\times N$ array, the size of x-direcion period array should be $M \times (N-1)$ while the size of y-direction period array should be $(M-1)\times N$. The name of the two arrays should be `period_x` and `period_y`.

If the periods are uniform, you can use function `func_generateUniformPeriod(codebook, period)` to generate the period distance array, that is:

```matlab
[period_x, period_y] = func_generateUniformPeriod(codebook,50);
```

(Periodical distance is 50 mm).

7. Run the script.

8. After the CST File is generated, **remember to set the *Background* and *Monitors*.**


