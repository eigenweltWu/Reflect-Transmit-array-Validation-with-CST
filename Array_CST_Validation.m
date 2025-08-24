clear;
rootpath = [pwd,'\'];
path = ["0_deg.cst","90_deg.cst","180_deg.cst","270_deg.cst",...
    "45_deg.cst", "135_deg.cst", "225_deg.cst", "315_deg.cst"];
freq_min = 1;
freq_max = 5;
phi_planewave = 0;
theta_planewave = 0;
dir_planewave = 0; %+z or -z or both
pol_planewave = [0,1,0];
z_planewave = 1000;
porttype = "Waveguide"; % Planewave or Waveguide
waveguide_width = 79.77;
waveguide_height = 39.88;
waveguide_length = 101.62;
aperture_width = 234.69;
aperture_height = 171.91;
flare_length = 60;
metal_thickness = 0.508;
% 注意：当前版本在waveguide模式下缺少通过极化处理喇叭方向的适配，完全依赖waveguide和aperture相关参数！
codebook = [3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2;...
    1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4;...
    4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3;...
    3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2;...
    2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1;...
    1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4;...
    1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4;...
    2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1;...
    3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2;...
    4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3;...
    1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4;...
    3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2];
[period_x, period_y] = func_generateUniformPeriod(codebook,50);

%-------------------------------------------------
M = length(codebook(:,1));
N = length(codebook(1,:));
compname = string(zeros(length(path),1));

cst = actxserver('CSTStudio.application');
mws = invoke(cst, 'FileNew');
comp = invoke(mws, 'Component');

if(min(codebook(:))) == 0
    codebook = codebook + 1;
end
filecnt = zeros(1,length(path));
sCommand = '';
sCommand = func_create_sCommand(sCommand, 'Solver.FrequencyRange "%s", "%s"', num2str(freq_min), num2str(freq_max));
invoke(mws, 'AddToHistory', 'define frequency range', sCommand);
sCommand = '';
sCommand = 'With Boundary';
sCommand = func_create_sCommand(sCommand, '.Xmin "%s"', 'expanded open');
sCommand = func_create_sCommand(sCommand, '.Xmax "%s"', 'expanded open');
sCommand = func_create_sCommand(sCommand, '.Ymin "%s"', 'expanded open');
sCommand = func_create_sCommand(sCommand, '.Ymax "%s"', 'expanded open');
sCommand = func_create_sCommand(sCommand, '.Zmin "%s"', 'expanded open');
sCommand = func_create_sCommand(sCommand, '.Zmax "%s"', 'expanded open');
sCommand = func_create_sCommand(sCommand, '.Xsymmetry "%s"', 'none');
sCommand = func_create_sCommand(sCommand, '.Ysymmetry "%s"', 'none');
sCommand = func_create_sCommand(sCommand, '.Zsymmetry "%s"', 'none');
sCommand = func_create_sCommand(sCommand, '.ApplyInAllDirections "%s"', 'False');
sCommand = func_create_sCommand(sCommand, '.OpenAddSpaceFactor "%s"', '0.5');
sCommand = func_create_sCommand(sCommand, 'End With');
invoke(mws, 'AddToHistory', 'define boundaries', sCommand);

% Transformation
disp('Doing Transformation...');
if length(codebook(:,1)) ~= length(period_x(:,1)) ||...
    length(codebook(1,:)) ~= length(period_x(1,:))+1
    fprintf("Warning: Invalid x periods are found.(%d,%d)",...
        length(period_x(:,1)),length(period_x(1,:)));
end
if length(codebook(:,1)) ~= length(period_y(:,1))+1 ||...
    length(codebook(1,:)) ~= length(period_y(1,:))
    fprintf("Warning: Invalid y periods are found.(%d,%d)",...
        length(period_y(:,1)),length(period_y(1,:)));
end

for m = 1:M
    sCommand = ['Component.New "',['Row',int2str(m)],'"'];
    invoke(mws, 'AddToHistory', ['New Component "Row', int2str(m),'"'], sCommand);
    for n = 1:N
        % 获取当前位置对应的 codebook 索引（假设 codebook 存储的是 path 的索引）
        cb_index = codebook(m,n);
        filecnt(cb_index) = filecnt(cb_index) + 1;
        current_path = path(cb_index);  % 定位到具体单元文件
        
        % 单独导入当前位置的单元
        disp(['Importing ', char(current_path), ' for position (', int2str(m), ',', int2str(n), ')']);
        res = invoke(mws, 'ImportSubProject', strcat(rootpath, current_path), 'True');
        disp(res);
        sname = split(current_path, '.cst');
        if ~invoke(comp,'DoesExist',sname(1))
            sname(1) = strcat(sname(1), '_', int2str(filecnt(cb_index)-1));
        else
            sprintf("Existed:%s", sname(1));
        end

        sCommand = '';
        sCommand = func_create_sCommand(sCommand, 'Component.Rename "%s", "%s/%s"', sname(1),...
            ['Row',int2str(m)],['Row', int2str(m), '_', int2str(n)]);
        invoke(mws, 'AddToHistory', ['Rename', int2str(m), '_', int2str(n)], sCommand);
        
        % 计算坐标偏移（原逻辑保留）
        distcol = 0;
        distrow = 0;
        if n > 1 
            distcol = sum(period_x(m,(1:n-1))); % x 方向累计间距
        end
        if m > 1 
            distrow = sum(period_y((1:m-1),n)); % y 方向累计间距
        end
        
        % 执行坐标变换（原逻辑保留，调整名称为当前导入的单元名）
        sCommand = 'With Transform';
        sCommand = func_create_sCommand(sCommand, '.Reset');
        sCommand = func_create_sCommand(sCommand, '.Name "%s/%s"',['Row',int2str(m)],['Row', int2str(m), '_', int2str(n)]); 
        sCommand = func_create_sCommand(sCommand, '.Vector "%f","%f","%f"', distcol, distrow, 0);
        sCommand = func_create_sCommand(sCommand, '.MultipleObjects "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.Destination "%s"', ['Row', int2str(m)]);
        sCommand = func_create_sCommand(sCommand, '.Material "%s"', '');
        sCommand = func_create_sCommand(sCommand, '.Transform "Shape", "Translate"');
        sCommand = func_create_sCommand(sCommand, "End With");
        invoke(mws, 'AddToHistory', ['Transform Row', int2str(m), '_', int2str(n)], sCommand);

        if invoke(mws,'SelectTreeItem',['Lumped Elements\',char(sname(1))])
            sCommand = '';
            sCommand = func_create_sCommand(sCommand, 'LumpedElement.RenameFolder "%s", "%s"', sname(1),...
                ['Row', int2str(m), '_', int2str(n)]);
            invoke(mws, 'AddToHistory', ['Rename lumped folder', int2str(m), '_', int2str(n)], sCommand);

            sCommand = 'With Transform';
            sCommand = func_create_sCommand(sCommand, '.Reset');
            sCommand = func_create_sCommand(sCommand, '.Name "%s"',['Row', int2str(m), '_', int2str(n)]); 
            sCommand = func_create_sCommand(sCommand, '.Vector "%f","%f","%f"', distcol, distrow, 0);
            sCommand = func_create_sCommand(sCommand, '.MultipleObjects "%s"', 'False');
            sCommand = func_create_sCommand(sCommand, '.Destination "%s"', ['Row', int2str(m)]);
            sCommand = func_create_sCommand(sCommand, '.Transform "LumpedElement", "Translate"');
            sCommand = func_create_sCommand(sCommand, "End With");
            invoke(mws, 'AddToHistory', ['Transform Lumped Element', int2str(m), '_', int2str(n)], sCommand);
        end
    end
end

disp('Setting Excitation...');
st = sin(theta_planewave/180*pi);
ct = cos(theta_planewave/180*pi);
sp = sin(phi_planewave/180*pi);
cp = cos(phi_planewave/180*pi);

% PlaneWave
if porttype == "Planewave"
    sCommand = "With Planewave";
    sCommand = func_create_sCommand(sCommand, '.Reset');
    sCommand = func_create_sCommand(sCommand, '.Normal "%f","%f","%f"',-st*cp,...
        st*sp,sign(dir_planewave)*ct);
    sCommand = func_create_sCommand(sCommand, '.EVector "%f","%f","%f"', pol_planewave(1),...
        pol_planewave(2), pol_planewave(3));
    sCommand = func_create_sCommand(sCommand, '.Polarization "%s"',"Linear");
    sCommand = func_create_sCommand(sCommand, '.ReferenceFrequency "%f"', (freq_min+freq_max)/2);
    sCommand = func_create_sCommand(sCommand, '.PhaseDifference "%f"',-90.0);
    sCommand = func_create_sCommand(sCommand, '.CircularDirection "%s"', "Left");
    sCommand = func_create_sCommand(sCommand, '.AxialRatio "%f"', 1.0);
    sCommand = func_create_sCommand(sCommand, '.SetUserDecouplingPlane "%s"', "False");
    sCommand = func_create_sCommand(sCommand, '.Store');
    sCommand = func_create_sCommand(sCommand, 'End With');
    invoke(mws, 'AddToHistory', 'define Plane Wave', sCommand);
% Horn
elseif porttype == "Waveguide"
    portcnt = 1;
    unit_period_x = period_x(1,1);
    unit_period_y = period_y(1,1);
    x_pos = (length(codebook(:,1))-1)/2*unit_period_x;
    y_pos = (length(codebook(1,:))-1)/2*unit_period_y;
    wavelength_c = 0.3/((freq_min+freq_max)/2)*1000; %mm
    
    func_register_par(mws,'waveguide_width',waveguide_width);
    func_register_par(mws,'waveguide_height',waveguide_height);
    func_register_par(mws,'waveguide_length',waveguide_length);
    func_register_par(mws,'aperture_width',aperture_width);
    func_register_par(mws,'aperture_height',aperture_height);
    func_register_par(mws,'flare_length',flare_length);
    func_register_par(mws,'metal_thickness',metal_thickness);
    
    sCommand = '';
    sCommand = 'With Brick';
    sCommand = func_create_sCommand(sCommand, '.Reset');
    sCommand = func_create_sCommand(sCommand, '.Name "%s"', 'waveguide');
    sCommand = func_create_sCommand(sCommand, '.Component "%s"', 'Horn');
    sCommand = func_create_sCommand(sCommand, '.Material "%s"', 'PEC');
    sCommand = func_create_sCommand(sCommand, '.Xrange "%s", "%s"', '-waveguide_width/2', 'waveguide_width/2');
    sCommand = func_create_sCommand(sCommand, '.Yrange "%s", "%s"', '-waveguide_height/2', 'waveguide_height/2');
    sCommand = func_create_sCommand(sCommand, '.Zrange "%s", "%s"', '0', 'waveguide_length');
    sCommand = func_create_sCommand(sCommand, '.Create');
    sCommand = func_create_sCommand(sCommand, 'End With');
    invoke(mws, 'AddToHistory', 'define brick: Horn:waveguide', sCommand);
    sCommand = '';
    sCommand = 'WCS.ActivateWCS "local"';
    sCommand = func_create_sCommand(sCommand, 'With WCS');
    sCommand = func_create_sCommand(sCommand, '.SetNormal "%s", "%s", "%s"', '0', '0', '1');
    sCommand = func_create_sCommand(sCommand, '.SetOrigin "%s", "%s", "%s"', '0', '0', 'waveguide_length');
    sCommand = func_create_sCommand(sCommand, '.SetUVector "%s", "%s", "%s"', '1', '0', '0');
    sCommand = func_create_sCommand(sCommand, 'End With');
    invoke(mws, 'AddToHistory', 'set waveguide wcs', sCommand);
    sCommand = '';
    sCommand = 'With Rectangle';
    sCommand = func_create_sCommand(sCommand, '.Reset');
    sCommand = func_create_sCommand(sCommand, '.Name "%s"', 'waveguide');
    sCommand = func_create_sCommand(sCommand, '.Curve "%s"', 'curve1');
    sCommand = func_create_sCommand(sCommand, '.Xrange "%s", "%s"', '-waveguide_width/2', 'waveguide_width/2');
    sCommand = func_create_sCommand(sCommand, '.Yrange "%s", "%s"', '-waveguide_height/2', 'waveguide_height/2');
    sCommand = func_create_sCommand(sCommand, '.Create');
    sCommand = func_create_sCommand(sCommand, 'End With');
    invoke(mws, 'AddToHistory', 'define curve rectangle: curve1:waveguide', sCommand);
    sCommand = '';
    sCommand = 'WCS.ActivateWCS "local"';
    sCommand = func_create_sCommand(sCommand, 'With WCS');
    sCommand = func_create_sCommand(sCommand, '.SetNormal "%s", "%s", "%s"', '0', '0', '1');
    sCommand = func_create_sCommand(sCommand, '.SetOrigin "%s", "%s", "%s"', '0', '0', 'waveguide_length+flare_length');
    sCommand = func_create_sCommand(sCommand, '.SetUVector "%s", "%s", "%s"', '1', '0', '0');
    sCommand = func_create_sCommand(sCommand, 'End With');
    invoke(mws, 'AddToHistory', 'set flare wcs', sCommand);
    sCommand = '';
    sCommand = 'With Rectangle';
    sCommand = func_create_sCommand(sCommand, '.Reset');
    sCommand = func_create_sCommand(sCommand, '.Name "%s"', 'flare');
    sCommand = func_create_sCommand(sCommand, '.Curve "%s"', 'curve1');
    sCommand = func_create_sCommand(sCommand, '.Xrange "%s", "%s"', '-aperture_width/2', 'aperture_width/2');
    sCommand = func_create_sCommand(sCommand, '.Yrange "%s", "%s"', '-aperture_height/2', 'aperture_height/2');
    sCommand = func_create_sCommand(sCommand, '.Create');
    sCommand = func_create_sCommand(sCommand, 'End With');
    invoke(mws, 'AddToHistory', 'define curve rectangle: curve1:flare', sCommand);
    sCommand = '';
    sCommand = 'With LoftCurves';
    sCommand = func_create_sCommand(sCommand, '.Reset');
    sCommand = func_create_sCommand(sCommand, '.Name "%s"', 'flare');
    sCommand = func_create_sCommand(sCommand, '.Component "%s"', 'Horn');
    sCommand = func_create_sCommand(sCommand, '.Material "%s"', 'PEC');
    sCommand = func_create_sCommand(sCommand, '.Solid "%s"', 'True');
    sCommand = func_create_sCommand(sCommand, '.MinimizeTwist "%s"', 'True');
    sCommand = func_create_sCommand(sCommand, '.DeleteCurves "%s"', 'True');
    sCommand = func_create_sCommand(sCommand, '.AddCurve "%s"', 'curve1:waveguide');
    sCommand = func_create_sCommand(sCommand, '.AddCurve "%s"', 'curve1:flare');
    sCommand = func_create_sCommand(sCommand, '.Create');
    sCommand = func_create_sCommand(sCommand, 'End With');
    invoke(mws, 'AddToHistory', 'define curveloft: Horn:flare', sCommand);
    sCommand = '';
    sCommand = func_create_sCommand(sCommand, 'Pick.PickFaceFromId "%s", "%s"', 'Horn:flare', '1');
    sCommand = func_create_sCommand(sCommand, 'Pick.PickFaceFromId "%s", "%s"', 'Horn:flare', '2');
    sCommand = func_create_sCommand(sCommand, 'Solid.ShellAdvanced "%s", "%s", "%s", "%s"', 'Horn:flare', 'Inside', 'metal_thickness', 'True');
    invoke(mws, 'AddToHistory', 'shell object: Horn:flare', sCommand);
    sCommand = '';
    sCommand = func_create_sCommand(sCommand, 'Pick.PickFaceFromId "%s", "%s"', 'Horn:waveguide', '1');
    sCommand = func_create_sCommand(sCommand, 'Pick.PickFaceFromId "%s", "%s"', 'Horn:waveguide', '2');
    sCommand = func_create_sCommand(sCommand, 'Solid.ShellAdvanced "%s", "%s", "%s", "%s"', 'Horn:waveguide', 'Inside', 'metal_thickness', 'True');
    invoke(mws, 'AddToHistory', 'shell object: Horn:waveguide', sCommand);
    sCommand = '';
    sCommand = 'WCS.ActivateWCS "global"';
    invoke(mws, 'AddToHistory', 'activate global coordinates', sCommand);
    
    if dir_planewave < 0
        sCommand = 'Component.Rename "Horn", "Horn_negative"';
        invoke(mws, 'AddToHistory', 'rename component: Horn to: Horn_negative', sCommand);
    elseif dir_planewave > 0
        sCommand = 'Component.Rename "Horn", "Horn_positive"';
        invoke(mws, 'AddToHistory', 'rename component: Horn to: Horn_positive', sCommand);
    else
        sCommand = '';
        sCommand = 'With Transform';
        sCommand = func_create_sCommand(sCommand, '.Reset');
        sCommand = func_create_sCommand(sCommand, '.Name "%s"', 'Horn');
        sCommand = func_create_sCommand(sCommand, '.Vector "%s", "%s", "%s"', '0', '0', '0');
        sCommand = func_create_sCommand(sCommand, '.UsePickedPoints "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.InvertPickedPoints "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.MultipleObjects "%s"', 'True');
        sCommand = func_create_sCommand(sCommand, '.GroupObjects "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.Repetitions "%s"', '1');
        sCommand = func_create_sCommand(sCommand, '.MultipleSelection "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.Destination "%s"', '');
        sCommand = func_create_sCommand(sCommand, '.Material "%s"', '');
        sCommand = func_create_sCommand(sCommand, '.AutoDestination "%s"', 'True');
        sCommand = func_create_sCommand(sCommand, '.Transform "%s", "%s"', 'Shape', 'Translate');
        sCommand = func_create_sCommand(sCommand, 'End With');
        invoke(mws, 'AddToHistory', 'transform: translate Horn', sCommand);
        sCommand = '';
        sCommand = func_create_sCommand(sCommand, 'Component.Rename "%s", "%s"', 'Horn', 'Horn_negative');
        invoke(mws, 'AddToHistory', 'rename component: Horn to: Horn_negative', sCommand);
        sCommand = '';
        sCommand = func_create_sCommand(sCommand, 'Component.Rename "%s", "%s"', 'Horn_1', 'Horn_positive');
        invoke(mws, 'AddToHistory', 'rename component: Horn_1 to: Horn_positive', sCommand);
    end
    
    if dir_planewave <= 0
        sCommand = '';
        sCommand = 'With Transform';
        sCommand = func_create_sCommand(sCommand, '.Reset');
        sCommand = func_create_sCommand(sCommand, '.Name "%s"', 'Horn_negative');
        sCommand = func_create_sCommand(sCommand, '.Origin "%s"', 'CommonCenter');
        sCommand = func_create_sCommand(sCommand, '.Center "%s", "%s", "%s"', '0', '0', '0');
        sCommand = func_create_sCommand(sCommand, '.Angle "%s", "%s", "%s"', '180', '0', '0');
        sCommand = func_create_sCommand(sCommand, '.MultipleObjects "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.GroupObjects "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.Repetitions "%s"', '1');
        sCommand = func_create_sCommand(sCommand, '.MultipleSelection "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.AutoDestination "%s"', 'True');
        sCommand = func_create_sCommand(sCommand, '.Transform "%s", "%s"', 'Shape', 'Rotate');
        sCommand = func_create_sCommand(sCommand, 'End With');
        invoke(mws, 'AddToHistory', 'rotate horn negative', sCommand);
        sCommand = '';
        sCommand = 'With Transform';
        sCommand = func_create_sCommand(sCommand, '.Reset');
        sCommand = func_create_sCommand(sCommand, '.Name "%s"', 'Horn_negative');
        sCommand = func_create_sCommand(sCommand, '.Vector "%s", "%s", "%s"', num2str(x_pos), num2str(y_pos), num2str(z_planewave));
        sCommand = func_create_sCommand(sCommand, '.UsePickedPoints "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.InvertPickedPoints "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.MultipleObjects "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.GroupObjects "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.Repetitions "%s"', '1');
        sCommand = func_create_sCommand(sCommand, '.MultipleSelection "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.AutoDestination "%s"', 'True');
        sCommand = func_create_sCommand(sCommand, '.Transform "%s", "%s"', 'Shape', 'Translate');
        sCommand = func_create_sCommand(sCommand, 'End With');
        invoke(mws, 'AddToHistory', 'Translate horn negative to incident', sCommand);
        sCommand = '';
        sCommand = 'With Port';
        sCommand = func_create_sCommand(sCommand, '.Reset');
        sCommand = func_create_sCommand(sCommand, '.PortNumber "%s"', num2str(portcnt));
        sCommand = func_create_sCommand(sCommand, '.Label "%s"', '');
        sCommand = func_create_sCommand(sCommand, '.Folder "%s"', '');
        sCommand = func_create_sCommand(sCommand, '.NumberOfModes "%s"', '1');
        sCommand = func_create_sCommand(sCommand, '.AdjustPolarization "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.PolarizationAngle "%s"', '0.0');
        sCommand = func_create_sCommand(sCommand, '.ReferencePlaneDistance "%s"', '0');
        sCommand = func_create_sCommand(sCommand, '.TextSize "%s"', '50');
        sCommand = func_create_sCommand(sCommand, '.TextMaxLimit "%s"', '1');
        sCommand = func_create_sCommand(sCommand, '.Coordinates "%s"', 'Free');
        sCommand = func_create_sCommand(sCommand, '.Orientation "%s"', 'zmax');
        sCommand = func_create_sCommand(sCommand, '.PortOnBound "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.ClipPickedPortToBound "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.Xrange "%s-waveguide_width/2", "%s+waveguide_width/2"', num2str(x_pos), num2str(y_pos));
        sCommand = func_create_sCommand(sCommand, '.Yrange "%s-waveguide_height/2", "%s+waveguide_height/2"', num2str(x_pos), num2str(y_pos));
        sCommand = func_create_sCommand(sCommand, '.Zrange "%s+flare_length+waveguide_length", "%s+flare_length+waveguide_length"',num2str(z_planewave), num2str(z_planewave));
        sCommand = func_create_sCommand(sCommand, '.XrangeAdd "%s", "%s"', '0.0', '0.0');
        sCommand = func_create_sCommand(sCommand, '.YrangeAdd "%s", "%s"', '0.0', '0.0');
        sCommand = func_create_sCommand(sCommand, '.ZrangeAdd "%s", "%s"', '0.0', '0.0');
        sCommand = func_create_sCommand(sCommand, '.SingleEnded "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.WaveguideMonitor "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.Create');
        sCommand = func_create_sCommand(sCommand, 'End With');
        invoke(mws, 'AddToHistory', 'Define Waveguide Port: Horn_negative', sCommand);
        portcnt = portcnt + 1;
    end
    if dir_planewave >= 0
        sCommand = '';
        sCommand = 'With Transform';
        sCommand = func_create_sCommand(sCommand, '.Reset');
        sCommand = func_create_sCommand(sCommand, '.Name "%s"', 'Horn_positive');
        sCommand = func_create_sCommand(sCommand, '.Vector "%s", "%s", "%s"', '0', '0', '-waveguide_length-flare_length');
        sCommand = func_create_sCommand(sCommand, '.UsePickedPoints "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.InvertPickedPoints "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.MultipleObjects "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.GroupObjects "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.Repetitions "%s"', '1');
        sCommand = func_create_sCommand(sCommand, '.MultipleSelection "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.AutoDestination "%s"', 'True');
        sCommand = func_create_sCommand(sCommand, '.Transform "%s", "%s"', 'Shape', 'Translate');
        sCommand = func_create_sCommand(sCommand, 'End With');
        invoke(mws, 'AddToHistory', 'translate horn positive', sCommand);
        sCommand = '';
        sCommand = 'With Transform';
        sCommand = func_create_sCommand(sCommand, '.Reset');
        sCommand = func_create_sCommand(sCommand, '.Name "%s"', 'Horn_positive');
        sCommand = func_create_sCommand(sCommand, '.Vector "%s", "%s", "%s"', num2str(x_pos), num2str(y_pos), num2str(-z_planewave));
        sCommand = func_create_sCommand(sCommand, '.UsePickedPoints "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.InvertPickedPoints "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.MultipleObjects "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.GroupObjects "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.Repetitions "%s"', '1');
        sCommand = func_create_sCommand(sCommand, '.MultipleSelection "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.AutoDestination "%s"', 'True');
        sCommand = func_create_sCommand(sCommand, '.Transform "%s", "%s"', 'Shape', 'Translate');
        sCommand = func_create_sCommand(sCommand, 'End With');
        invoke(mws, 'AddToHistory', 'Translate horn positive to incident', sCommand);
        sCommand = '';
        sCommand = 'With Port';
        sCommand = func_create_sCommand(sCommand, '.Reset');
        sCommand = func_create_sCommand(sCommand, '.PortNumber "%s"', num2str(portcnt));
        sCommand = func_create_sCommand(sCommand, '.Label "%s"', '');
        sCommand = func_create_sCommand(sCommand, '.Folder "%s"', '');
        sCommand = func_create_sCommand(sCommand, '.NumberOfModes "%s"', '1');
        sCommand = func_create_sCommand(sCommand, '.AdjustPolarization "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.PolarizationAngle "%s"', '0.0');
        sCommand = func_create_sCommand(sCommand, '.ReferencePlaneDistance "%s"', '0');
        sCommand = func_create_sCommand(sCommand, '.TextSize "%s"', '50');
        sCommand = func_create_sCommand(sCommand, '.TextMaxLimit "%s"', '1');
        sCommand = func_create_sCommand(sCommand, '.Coordinates "%s"', 'Free');
        sCommand = func_create_sCommand(sCommand, '.Orientation "%s"', 'zmin');
        sCommand = func_create_sCommand(sCommand, '.PortOnBound "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.ClipPickedPortToBound "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.Xrange "%s-waveguide_width/2", "%s+waveguide_width/2"', num2str(x_pos), num2str(y_pos));
        sCommand = func_create_sCommand(sCommand, '.Yrange "%s-waveguide_height/2", "%s+waveguide_height/2"', num2str(x_pos), num2str(y_pos));
        sCommand = func_create_sCommand(sCommand, '.Zrange "%s-flare_length-waveguide_length", "%s-flare_length-waveguide_length"',num2str(-z_planewave), num2str(-z_planewave));
        sCommand = func_create_sCommand(sCommand, '.XrangeAdd "%s", "%s"', '0.0', '0.0');
        sCommand = func_create_sCommand(sCommand, '.YrangeAdd "%s", "%s"', '0.0', '0.0');
        sCommand = func_create_sCommand(sCommand, '.ZrangeAdd "%s", "%s"', '0.0', '0.0');
        sCommand = func_create_sCommand(sCommand, '.SingleEnded "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.WaveguideMonitor "%s"', 'False');
        sCommand = func_create_sCommand(sCommand, '.Create');
        sCommand = func_create_sCommand(sCommand, 'End With');
        invoke(mws, 'AddToHistory', 'Define Waveguide Port: Horn_positive', sCommand);
        portcnt = portcnt + 1;
    end
end

units = invoke(mws,'Units');
invoke(units,'Geometry','mm');
invoke(units,'Frequency','GHz');
invoke(units,'Time','ns');
invoke(units,'TemperatureUnit','kelvin');
release(units);

solver = invoke(mws,'Solver');
invoke(solver, 'FrequencyRange',freq_min,freq_max);
invoke(solver, 'HardwareAcceleration', 'True');
invoke(solver, 'MaximumNumberOfGPUs', '1');
release(solver);

disp('Completed!');