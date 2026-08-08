function createDashboard_v2(out)

close(findall(groot,'Type','figure'));


% ==========================================================
% HYBRID UAV GROUND CONTROL STATION
% HAL × IIT INDORE
% Dashboard Version 2
% ==========================================================

%% ==========================================================
% CLOSE PREVIOUS WINDOW
%% ==========================================================

close all force

%% ==========================================================
% READ SIMULATION DATA
%% ==========================================================

%-----------------------------
% Simulation Time
%-----------------------------
t = out.tout(:);

%-----------------------------
% Battery
%-----------------------------
BatterySOC = out.BatterySOC.Data(:);
BatterySOC_Time = out.BatterySOC.Time(:);

BatteryPower = out.BatteryPower.Data(:);

BatteryVoltage = out.BATT_BatteryVoltage.signals.values(:);
BatteryCurrent = out.BATT_BatteryCurrent.signals.values(:);
BatteryTemperature = out.BATT_BatteryTemperature_.signals.values(:);
BatteryHealth = out.BATT_BatteryHealth_.signals.values(:);
RemainingEnergy = out.BATT_RemainingEnergy.signals.values(:);

%-----------------------------
% Engine
%-----------------------------
EnginePower = out.ENG_Engine_Power.signals.values(:);
EngineRPM = out.ENG_RPM.signals.values(:);
GeneratorPower = out.ENG_Generator_Power.signals.values(:);
Throttle = out.ENG_Throttle.signals.values(:);
EngineTorque = out.ENG_Torque.signals.values(:);
FuelRemaining = out.ENG_Fuel_remaining.signals.values(:);
EngineEfficiency = out.ENG_Engine_Efficiency.signals.values(:);

%-----------------------------
% Motor
%-----------------------------
MotorPower = out.MOT_Motor_Power.signals.values(:);
MotorRPM = out.MOT_MotorRPM.signals.values(:);
MotorVoltage = out.MOT_MotorVoltage.signals.values(:);
MotorCurrent = out.MOT_MotorCurrent.signals.values(:);
MotorTemperature = out.MOT_MotorTemperature.signals.values(:);
MotorTorque = out.MOT_MotorTorque.signals.values(:);
MotorEfficiency = out.MOT_MotorEfficiency.signals.values(:);

%-----------------------------
% Flight
%-----------------------------
Velocity = out.Velocity(:);
Altitude = out.AltitudeField(:);

Mach = out.ENV_Mach_Number.signals.values(:);
ClimbRate = out.DYN_ClimbRate.signals.values(:);

MissionProgress = out.MP_Mission_Progress.signals.values(:);
MissionDistance = out.MP_Distance.signals.values(:);
RemainingTime = out.MP_Remaining_Time.signals.values(:);

%-----------------------------
% AI
%-----------------------------
OptimizationScore = out.AEM_Optimization_Score.signals.values(:);
SystemEfficiency = out.AEM_System_Efficiency.signals.values(:);

%% ==========================================================
% CURRENT VALUES
%% ==========================================================

SOC = BatterySOC(end);

BatteryVolt = BatteryVoltage(end);
BatteryCurr = BatteryCurrent(end);
BatteryTemp = BatteryTemperature(end);
BatteryHealthNow = BatteryHealth(end);
BatteryPowerNow = BatteryPower(end);
BatteryEnergyNow = RemainingEnergy(end);

RPM = EngineRPM(end);
EnginePowerNow = EnginePower(end);
GeneratorPowerNow = GeneratorPower(end);
ThrottleNow = Throttle(end);
TorqueNow = EngineTorque(end);
FuelNow = FuelRemaining(end);
EngineEffNow = EngineEfficiency(end);

MotorRPMNow = MotorRPM(end);
MotorPowerNow = MotorPower(end);
MotorVoltNow = MotorVoltage(end);
MotorCurrNow = MotorCurrent(end);
MotorTempNow = MotorTemperature(end);
MotorTorqueNow = MotorTorque(end);
MotorEffNow = MotorEfficiency(end);

VelocityNow = Velocity(end);
AltitudeNow = Altitude(end);
MachNow = Mach(end);
ClimbNow = ClimbRate(end);

MissionProgressNow = MissionProgress(end);
MissionDistanceNow = MissionDistance(end);
RemainingTimeNow = RemainingTime(end);

OptimizationNow = OptimizationScore(end);
EfficiencyNow = SystemEfficiency(end);

%% ==========================================================
% CREATE MAIN WINDOW
%% ==========================================================

oldFig = findall(groot,...
    'Type','Figure',...
    'Name','HYBRID UAV GROUND CONTROL STATION');

if ~isempty(oldFig)
    delete(oldFig);
end

fig = uifigure(...
    'Name','HYBRID UAV GROUND CONTROL STATION',...
    'Color',[0.10 0.12 0.15]);

fig.Position = [1 1 1280 720];

%% ==========================================================
% HEADER
%% ==========================================================

header = uipanel(fig,...
    'Position',[5 670 1270 40],...
    'BorderType','none',...
    'BackgroundColor',[0.05 0.08 0.12]);

uilabel(header,...
    'Text','HYBRID UAV GROUND CONTROL STATION',...
    'FontSize',28,...
    'FontWeight','bold',...
    'HorizontalAlignment','center',...
    'FontColor','white',...
    'Position',[150 2 950 35]);

uilabel(fig,...
    'Text','HAL × IIT Indore | Hybrid Electric Propulsion Optimization',...
    'Position',[250 635 800 22],...
    'FontSize',15,...
    'HorizontalAlignment','center',...
    'FontColor',[0.85 0.85 0.85]);

%% ==========================================================
% PANELS
%% ==========================================================

batteryPanel = uipanel(fig,...
    'Title','BATTERY',...
    'FontSize',14,...
    'ForegroundColor','white',...
    'BackgroundColor',[0.16 0.18 0.22],...
    'Position',[10 420 305 200]);

enginePanel = uipanel(fig,...
    'Title','ENGINE',...
    'FontSize',14,...
    'ForegroundColor','white',...
    'BackgroundColor',[0.16 0.18 0.22],...
    'Position',[325 420 305 200]);

motorPanel = uipanel(fig,...
    'Title','MOTOR',...
    'FontSize',14,...
    'ForegroundColor','white',...
    'BackgroundColor',[0.16 0.18 0.22],...
    'Position',[640 420 305 200]);

flightPanel = uipanel(fig,...
    'Title','FLIGHT STATUS',...
    'FontSize',14,...
    'ForegroundColor','white',...
    'BackgroundColor',[0.16 0.18 0.22],...
    'Position',[955 420 315 200]);

socGraph = uipanel(fig,...
    'Title','Battery State of Charge',...
    'FontSize',14,...
    'ForegroundColor','white',...
    'BackgroundColor',[0.16 0.18 0.22],...
    'Position',[10 200 620 200]);

powerGraph = uipanel(fig,...
    'Title','Hybrid Power Distribution',...
    'FontSize',14,...
    'ForegroundColor','white',...
    'BackgroundColor',[0.16 0.18 0.22],...
    'Position',[640 200 630 200]);

missionPanel = uipanel(fig,...
    'Title','Mission Profile',...
    'FontSize',14,...
    'ForegroundColor','white',...
    'BackgroundColor',[0.16 0.18 0.22],...
    'Position',[10 10 430 170]);

optimizationPanel = uipanel(fig,...
    'Title','Optimization Results',...
    'FontSize',14,...
    'ForegroundColor','white',...
    'BackgroundColor',[0.16 0.18 0.22],...
    'Position',[450 10 500 170]);

statusPanel = uipanel(fig,...
    'Title','System Status',...
    'FontSize',14,...
    'ForegroundColor','white',...
    'BackgroundColor',[0.16 0.18 0.22],...
    'Position',[960 10 310 170]);

%% ==========================================================
% BATTERY PANEL
%% ==========================================================

batteryGauge = uigauge(batteryPanel,'circular');

batteryGauge.Position = [10 20 110 110];
batteryGauge.Limits = [0 100];
batteryGauge.Value = SOC;
batteryGauge.MajorTicks = 0:20:100;
batteryGauge.FontColor = 'white';

uilabel(batteryPanel,...
    'Text','STATE OF CHARGE',...
    'Position',[30 175 120 20],...
    'FontWeight','bold',...
    'FontColor','white');

x1 = 120;
x2 = 210;
y = 150;
dy = 20;

batteryNames = {...
'Voltage'
'Current'
'Temperature'
'Health'
'Power'
'Energy'};

batteryValues = {...
sprintf('%.1f V',BatteryVolt)
sprintf('%.2f A',BatteryCurr)
sprintf('%.1f °C',BatteryTemp)
sprintf('%.1f %%',BatteryHealthNow)
sprintf('%.2f kW',BatteryPowerNow/1000)
sprintf('%.0f Wh',BatteryEnergyNow)};

for k = 1:length(batteryNames)

    uilabel(batteryPanel,...
        'Text',batteryNames{k},...
        'Position',[x1 y 100 20],...
        'FontWeight','bold',...
        'FontColor','white');

    uilabel(batteryPanel,...
        'Text',batteryValues{k},...
        'Position',[x2 y 70 20],...
        'HorizontalAlignment','right',...
        'FontColor',[0 1 0]);

    y = y - dy;

end

%% ==========================================================
% ENGINE PANEL
%% ==========================================================

engineGauge = uigauge(enginePanel,'circular');

engineGauge.Position=[10 25 110 110];
engineGauge.Limits = [0 6000];
engineGauge.Value = RPM;
engineGauge.MajorTicks = 0:1000:6000;
engineGauge.FontColor = 'white';

uilabel(enginePanel,...
    'Text','ENGINE RPM',...
    'Position',[20 160 120 20],...
    'FontWeight','bold',...
    'FontColor','white');

x1=120;
x2=220;
y=145;
dy=23;

engineNames = {...
'RPM'
'Power'
'Generator'
'Throttle'
'Torque'
'Fuel'
'Efficiency'};

engineValues = {...
sprintf('%.0f rpm',RPM)
sprintf('%.2f kW',EnginePowerNow/1000)
sprintf('%.2f kW',GeneratorPowerNow/1000)
sprintf('%.1f %%',ThrottleNow*100)
sprintf('%.1f Nm',TorqueNow)
sprintf('%.2f kg',FuelNow)
sprintf('%.1f %%',EngineEffNow*100)};

for k = 1:length(engineNames)

    uilabel(enginePanel,...
        'Text',engineNames{k},...
        'Position',[x1 y 100 20],...
        'FontWeight','bold',...
        'FontColor','white');

    uilabel(enginePanel,...
        'Text',engineValues{k},...
        'Position',[x2 y 70 20],...
        'HorizontalAlignment','right',...
        'FontColor',[0 1 0]);

    y = y - dy;

end

disp("MotorTemperature before panel")
disp(MotorTemperature(end))


%% ==========================================================
% MOTOR PANEL
%% ==========================================================

motorGauge = uigauge(motorPanel,'circular');

motorGauge.Position=[10 25 110 110];
motorGauge.Limits = [0 6000];
motorGauge.Value = MotorRPMNow;
motorGauge.MajorTicks = 0:1000:6000;
motorGauge.FontColor = 'white';

uilabel(motorPanel,...
    'Text','MOTOR RPM',...
    'Position',[35 175 100 20],...
    'FontWeight','bold',...
    'FontColor','white');

x1=120;
x2=220;
y=145;
dy=23;

motorNames = {...
'RPM'
'Power'
'Torque'
'Voltage'
'Current'
'Temperature'
'Efficiency'};

motorValues = {...
sprintf('%.0f rpm',MotorRPMNow)
sprintf('%.2f kW',MotorPowerNow/1000)
sprintf('%.1f Nm',MotorTorqueNow)
sprintf('%.1f V',MotorVoltNow)
sprintf('%.2f A',MotorCurrNow)
sprintf('%.1f °C',MotorTemperature(end))
sprintf('%.1f %%',MotorEffNow*100)};

for k = 1:length(motorNames)

    uilabel(motorPanel,...
        'Text',motorNames{k},...
        'Position',[x1 y 100 20],...
        'FontWeight','bold',...
        'FontColor','white');

    uilabel(motorPanel,...
        'Text',motorValues{k},...
        'Position',[x2 y 90 20],...
        'HorizontalAlignment','right',...
        'FontColor',[0 1 0]);

    y = y - dy;

end

%% ==========================================================
% FLIGHT STATUS PANEL
%% ==========================================================

if MissionProgressNow < 20
    MissionPhase = "TAKEOFF";
    phaseColor = [0.2 1 0.2];
elseif MissionProgressNow < 40
    MissionPhase = "CLIMB";
    phaseColor = [1 0.8 0];
elseif MissionProgressNow < 70
    MissionPhase = "CRUISE";
    phaseColor = [0 0.85 1];
elseif MissionProgressNow < 90
    MissionPhase = "LOITER";
    phaseColor = [0.9 0 1];
else
    MissionPhase = "LANDING";
    phaseColor = [1 0.2 0.2];
end

uilabel(flightPanel,...
    'Text','MISSION PHASE',...
    'FontWeight','bold',...
    'FontColor','white',...
    'Position',[20 180 150 22]);

uilabel(flightPanel,...
    'Text',MissionPhase,...
    'FontSize',20,...
    'FontWeight','bold',...
    'FontColor',phaseColor,...
    'Position',[20 145 180 30]);

x1 = 185;
x2 = 315;
y = 175;
dy = 25;

flightNames = {...
'Altitude'
'Velocity'
'Mach'
'Climb Rate'
'Distance'
'Time Left'};

flightValues = {...
sprintf('%.1f m',AltitudeNow)
sprintf('%.2f m/s',VelocityNow)
sprintf('%.2f',MachNow)
sprintf('%.2f m/s',ClimbNow)
sprintf('%.2f km',MissionDistanceNow/1000)
sprintf('%.0f s',RemainingTimeNow)};

for k = 1:length(flightNames)

    uilabel(flightPanel,...
        'Text',flightNames{k},...
        'Position',[x1 y 100 20],...
        'FontWeight','bold',...
        'FontColor','white');

    uilabel(flightPanel,...
        'Text',flightValues{k},...
        'Position',[x2 y 90 20],...
        'HorizontalAlignment','right',...
        'FontColor',[0 1 0]);

    y = y - dy;

end

progress = uigauge(flightPanel,'linear');

progress.Position = [20 15 380 35];

progress.Limits = [0 100];

progress.Value = MissionProgressNow;

progress.FontColor = 'white';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% BATTERY SOC GRAPH
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

axSOC = uiaxes(socGraph);

axSOC.Position = [20 20 800 270];

axSOC.Color = [0.08 0.09 0.10];

axSOC.XColor = 'w';
axSOC.YColor = 'w';

grid(axSOC,'on');
hold(axSOC,'on');

plot(axSOC,...
    BatterySOC_Time,...
    BatterySOC,...
    'LineWidth',3,...
    'Color',[0 0.85 1]);

plot(axSOC,...
    BatterySOC_Time(end),...
    BatterySOC(end),...
    'ro',...
    'MarkerFaceColor','r');

xlabel(axSOC,'Mission Time (s)');

ylabel(axSOC,'SOC (%)');

title(axSOC,'Battery State of Charge');

xlim(axSOC,[BatterySOC_Time(1) BatterySOC_Time(end)]);

ylim(axSOC,[0 100]);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% HYBRID POWER DISTRIBUTION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

axPower = uiaxes(powerGraph);

axPower.Position = [20 20 770 270];

axPower.Color = [0.08 0.09 0.10];

axPower.XColor = 'w';
axPower.YColor = 'w';

grid(axPower,'on');
hold(axPower,'on');

plot(axPower,...
    t,...
    EnginePower/1000,...
    'LineWidth',3,...
    'Color',[1 0.5 0]);

plot(axPower,...
    t,...
    BatteryPower/1000,...
    'LineWidth',3,...
    'Color',[0 1 0.8]);

xlabel(axPower,'Mission Time (s)');

ylabel(axPower,'Power (kW)');

title(axPower,'Hybrid Power Distribution');

xlim(axPower,[t(1) t(end)]);

ymax = max([EnginePower;BatteryPower]);

if ymax <= 0
    ymax = 1000;
end

ylim(axPower,[0 ymax/1000*1.10]);

legend(axPower,...
    {'Engine','Battery'},...
    'Location','northwest',...
    'TextColor','white');

%% ==========================================================
% MISSION PROFILE
%% ==========================================================

axMission = uiaxes(missionPanel);

axMission.Position = [20 20 530 180];
axMission.Color = [0.08 0.09 0.10];
axMission.XColor = 'w';
axMission.YColor = 'w';

grid(axMission,'on');
hold(axMission,'on');

plot(axMission,...
    t,...
    Altitude,...
    'LineWidth',3,...
    'Color',[0 0.9 1]);

area(axMission,...
    t,...
    Altitude,...
    'FaceColor',[0 0.75 1],...
    'FaceAlpha',0.15,...
    'EdgeColor','none');

xlabel(axMission,'Mission Time (s)');
ylabel(axMission,'Altitude (m)');
title(axMission,'Mission Profile');

xlim(axMission,[t(1) t(end)]);

ymax = max(Altitude);

if ymax<=0
    ymax = 100;
end

ylim(axMission,[0 ymax*1.10]);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% OPTIMIZATION RESULTS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

MissionTime = t(end)/60;

MissionRange = trapz(t,Velocity)/1000;

FuelUsed = FuelRemaining(1)-FuelRemaining(end);

BatteryUsed = BatterySOC(1)-BatterySOC(end);

AverageSOC = mean(BatterySOC);

AverageEngine = mean(EnginePower)/1000;

AverageMotor = mean(MotorPower)/1000;

AverageEff = mean(EngineEfficiency)*100;

gridOpt = uigridlayout(optimizationPanel,[10 2]);

gridOpt.RowHeight = repmat({22},1,10);
gridOpt.ColumnWidth = {'1x','1x'};

gridOpt.BackgroundColor = [0.16 0.18 0.22];

labels = {...
'Mission Time'
'Mission Range'
'Fuel Used'
'Battery Used'
'Average SOC'
'Engine Avg'
'Motor Avg'
'Efficiency'
'Mission'
'AI Status'};

values = {...
sprintf('%.1f min',MissionTime)
sprintf('%.2f km',MissionRange)
sprintf('%.2f kg',FuelUsed)
sprintf('%.2f %%',BatteryUsed)
sprintf('%.2f %%',AverageSOC)
sprintf('%.2f kW',AverageEngine)
sprintf('%.2f kW',AverageMotor)
sprintf('%.1f %%',AverageEff)
'COMPLETED'
'ACTIVE'};

for k=1:10

    L=uilabel(gridOpt);

    L.Text=labels{k};
    L.FontColor='white';
    L.FontWeight='bold';

    L.Layout.Row=k;
    L.Layout.Column=1;

    R=uilabel(gridOpt);

    R.Text=values{k};

    R.FontColor=[0 1 0];

    R.HorizontalAlignment='right';

    R.FontWeight='bold';

    R.Layout.Row=k;
    R.Layout.Column=2;

end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% SYSTEM STATUS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

statusGrid = uigridlayout(statusPanel,[9 2]);

statusGrid.RowHeight = repmat({22},1,9);

statusGrid.ColumnWidth = {25,'1x'};

statusGrid.BackgroundColor = [0.16 0.18 0.22];

statusNames = {...
'Battery'
'Engine'
'Motor'
'Generator'
'AI'
'GPS'
'Flight'
'Health'
'Mission'};

statusState = {...
'ONLINE'
'RUNNING'
'ACTIVE'
'ONLINE'
'ACTIVE'
'LOCKED'
'NORMAL'
'GOOD'
'COMPLETED'};

statusColor = {...
[0 1 0]
[0 1 0]
[0 1 0]
[0 1 0]
[0 1 0]
[0 1 0]
[0 1 0]
[0 1 0]
[0 1 0]};

for k=1:9

    lamp = uilamp(statusGrid);

    lamp.Color = statusColor{k};

    lamp.Layout.Row = k;
    lamp.Layout.Column = 1;

    lbl = uilabel(statusGrid);

    lbl.Text = sprintf('%s : %s',statusNames{k},statusState{k});

    lbl.FontWeight='bold';

    lbl.FontColor=statusColor{k};

    lbl.Layout.Row=k;
    lbl.Layout.Column=2;

end

end