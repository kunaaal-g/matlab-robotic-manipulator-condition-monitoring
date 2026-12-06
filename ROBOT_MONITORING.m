clc;
clear;
close all;

disp('========================================');
disp('   4-DOF ROBOT MONITORING PROJECT');
disp('========================================');

%% ========================================================
%  ROBOT INITIALIZATION
% =========================================================

L1 = 0.30;
L2 = 0.42;
L3 = 0.32;
L4 = 0.18;

disp(' ');
disp('Robot Parameters:');
disp(['L1 = ',num2str(L1),' m']);
disp(['L2 = ',num2str(L2),' m']);
disp(['L3 = ',num2str(L3),' m']);
disp(['L4 = ',num2str(L4),' m']);

disp(' ');
disp('PROJECT INITIALIZATION SUCCESSFUL!');

%% ========================================================
%  HOME POSITION
% =========================================================

q1_start = 25;
q2_start = 45;
q3_start = -65;
q4_start = 25;

%% ========================================================
%  PICK POSITION
% =========================================================

q1_pick = 25;
q2_pick = 58;
q3_pick = -82;
q4_pick = 20;

%% ========================================================
%  SAFE LIFT POSITION
% =========================================================

q1_lift = 25;
q2_lift = 60;
q3_lift = -75;
q4_lift = 20;

%% ========================================================
%  PLACE APPROACH POSITION
% =========================================================

q1_placeLift = -35;
q2_placeLift = 60;
q3_placeLift = -70;
q4_placeLift = 10;

%% ========================================================
%  PLACE POSITION
% =========================================================

q1_place = -35;
q2_place = 50;
q3_place = -72;
q4_place = 15;

%% ========================================================
%  ANIMATION SETTINGS
% =========================================================

T = 12;
dt = 0.04;

time = 0:dt:T;
N = length(time);

%% ========================================================
%  SENSOR DATA ARRAYS
% ========================================================

qData = zeros(N,4);
velocityData = zeros(N,4);
accelerationData = zeros(N,4);
currentData = zeros(N,4);
temperatureData = zeros(N,4);
vibrationData = zeros(N,4);
statusData = zeros(N,1);

%% ========================================================
%  INITIAL SENSOR VALUES
% ========================================================

temperature = [35 35 35 35];

%% ========================================================
%  OBJECT STATE VARIABLES
% ========================================================

holdingObject = false;
objectReleased = false;
objectPos = [0;0;0];

%% ========================================================
%  CREATE MAIN ANIMATION FIGURE
% ========================================================

robotFig = figure('Name',...
                  '4-DOF Industrial Robot - Complete Monitoring',...
                  'NumberTitle','off');

hold on;
grid on;
axis equal;

xlabel('X (m)');
ylabel('Y (m)');
zlabel('Z (m)');

title('4-DOF Industrial Pick-and-Place Robot');

xlim([-0.9 0.9]);
ylim([-0.9 0.9]);
zlim([0 1.1]);

view(135,25);

%% ========================================================
%  FLOOR
% ========================================================

[X,Y] = meshgrid(-1:0.1:1,-1:0.1:1);
Z = zeros(size(X));

surf(X,Y,Z,...
     'FaceAlpha',0.15,...
     'EdgeColor','none');

%% ========================================================
%  BASE
% ========================================================

[bx,by,bz] = cylinder(0.22,40);
bz = bz*0.10;

surf(bx,by,bz,'EdgeColor','none');

[bx,by,bz] = cylinder(0.16,40);
bz = bz*0.12 + 0.10;

surf(bx,by,bz,'EdgeColor','none');

%% ========================================================
%  J1 HOUSING
% ========================================================

[bx,by,bz] = cylinder(0.105,30);
bz = bz*0.14 + 0.22;

surf(bx,by,bz,'EdgeColor','none');

%% ========================================================
%  FIND PICK OBJECT POSITION
% ========================================================

a1p = q1_pick*pi/180;
a2p = q2_pick*pi/180;
a3p = q3_pick*pi/180;
a4p = q4_pick*pi/180;

P1p = [0;0;L1];

P2p = P1p + [L2*cos(a2p)*cos(a1p);
             L2*cos(a2p)*sin(a1p);
             L2*sin(a2p)];

P3p = P2p + [L3*cos(a2p+a3p)*cos(a1p);
             L3*cos(a2p+a3p)*sin(a1p);
             L3*sin(a2p+a3p)];

P4p = P3p + [L4*cos(a2p+a3p+a4p)*cos(a1p);
             L4*cos(a2p+a3p+a4p)*sin(a1p);
             L4*sin(a2p+a3p+a4p)];

toolDirP = [cos(a1p)*cos(a2p+a3p+a4p);
            sin(a1p)*cos(a2p+a3p+a4p);
            sin(a2p+a3p+a4p)];

WP = P4p + toolDirP*0.13;

fingerDirP = [-sin(a1p);
              cos(a1p);
              0];

GLP = WP + fingerDirP*0.055;
GRP = WP - fingerDirP*0.055;

fingerLength = 0.13;

GLtipP = GLP + toolDirP*fingerLength;
GRtipP = GRP + toolDirP*fingerLength;

pickObject = (GLtipP + GRtipP)/2;

%% ========================================================
%  FIND PLACE OBJECT POSITION
% ========================================================

a1r = q1_place*pi/180;
a2r = q2_place*pi/180;
a3r = q3_place*pi/180;
a4r = q4_place*pi/180;

P1r = [0;0;L1];

P2r = P1r + [L2*cos(a2r)*cos(a1r);
             L2*cos(a2r)*sin(a1r);
             L2*sin(a2r)];

P3r = P2r + [L3*cos(a2r+a3r)*cos(a1r);
             L3*cos(a2r+a3r)*sin(a1r);
             L3*sin(a2r+a3r)];

P4r = P3r + [L4*cos(a2r+a3r+a4r)*cos(a1r);
             L4*cos(a2r+a3r+a4r)*sin(a1r);
             L4*sin(a2r+a3r+a4r)];

toolDirR = [cos(a1r)*cos(a2r+a3r+a4r);
            sin(a1r)*cos(a2r+a3r+a4r);
            sin(a2r+a3r+a4r)];

WR = P4r + toolDirR*0.13;

fingerDirR = [-sin(a1r);
              cos(a1r);
              0];

GLR = WR + fingerDirR*0.055;
GRR = WR - fingerDirR*0.055;

GLtipR = GLR + toolDirR*fingerLength;
GRtipR = GRR + toolDirR*fingerLength;

placeObject = (GLtipR + GRtipR)/2;

%% ========================================================
%  PICK TABLE
% ========================================================

tableSize = 0.22;

tableZ = pickObject(3)-0.045;

tx = [pickObject(1)-tableSize pickObject(1)+tableSize;
      pickObject(1)-tableSize pickObject(1)+tableSize];

ty = [pickObject(2)-tableSize pickObject(2)-tableSize;
      pickObject(2)+tableSize pickObject(2)+tableSize];

tz = tableZ*ones(2,2);

surf(tx,ty,tz,...
     'FaceAlpha',0.45,...
     'EdgeColor','none');

%% ========================================================
%  PLACE TABLE
% ========================================================

tableZ2 = placeObject(3)-0.045;

tx2 = [placeObject(1)-tableSize placeObject(1)+tableSize;
       placeObject(1)-tableSize placeObject(1)+tableSize];

ty2 = [placeObject(2)-tableSize placeObject(2)-tableSize;
       placeObject(2)+tableSize placeObject(2)+tableSize];

tz2 = tableZ2*ones(2,2);

surf(tx2,ty2,tz2,...
     'FaceAlpha',0.45,...
     'EdgeColor','none');

%% ========================================================
%  OBJECT
% ========================================================

objectPlot = plot3(pickObject(1),...
                   pickObject(2),...
                   pickObject(3),...
                   'rs',...
                   'MarkerSize',13,...
                   'MarkerFaceColor','r');

%% ========================================================
%  ROBOT GRAPHICS
%  EXACT SAME ROBOT GEOMETRY
% ========================================================

link1 = plot3([0 0],[0 0],[0 0],...
              'k-','LineWidth',12);

link2 = plot3([0 0],[0 0],[0 0],...
              'b-','LineWidth',11);

link3 = plot3([0 0],[0 0],[0 0],...
              'k-','LineWidth',10);

link4 = plot3([0 0],[0 0],[0 0],...
              'b-','LineWidth',8);

joints = plot3([0 0 0 0],...
               [0 0 0 0],...
               [0 0 0 0],...
               'ko',...
               'MarkerSize',15,...
               'MarkerFaceColor','k');

wrist = plot3(0,0,0,...
              'ks',...
              'MarkerSize',12,...
              'MarkerFaceColor','k');

gripLeft = plot3([0 0],[0 0],[0 0],...
                 'k-','LineWidth',7);

gripRight = plot3([0 0],[0 0],[0 0],...
                  'k-','LineWidth',7);

fingerTipLeft = plot3(0,0,0,...
                      'ko',...
                      'MarkerSize',8,...
                      'MarkerFaceColor','k');

fingerTipRight = plot3(0,0,0,...
                       'ko',...
                       'MarkerSize',8,...
                       'MarkerFaceColor','k');

%% ========================================================
%  LABELS
% ========================================================

text(pickObject(1),...
     pickObject(2),...
     pickObject(3)+0.07,...
     'PICK OBJECT');

text(placeObject(1),...
     placeObject(2),...
     placeObject(3)+0.07,...
     'PLACE');

%% ========================================================
%  OPERATION STATUS DISPLAY
% ========================================================

operationText = text(-0.82,...
                     0.78,...
                     1.02,...
                     'SYSTEM: INITIALIZING',...
                     'FontSize',12,...
                     'FontWeight','bold');

%% ========================================================
%  MONITORING FIGURE
% ========================================================

monitorFig = figure('Name',...
                    'Virtual Condition Monitoring Dashboard',...
                    'NumberTitle','off');

%% ========================================================
%  POSITION GRAPH
% ========================================================

subplot(2,2,1);

positionPlot = plot(time,...
                    zeros(size(time)),...
                    'LineWidth',1.5);

hold on;

positionPlot2 = plot(time,...
                     zeros(size(time)),...
                     'LineWidth',1.5);

positionPlot3 = plot(time,...
                     zeros(size(time)),...
                     'LineWidth',1.5);

positionPlot4 = plot(time,...
                     zeros(size(time)),...
                     'LineWidth',1.5);

grid on;

xlabel('Time (s)');
ylabel('Joint Position (deg)');

title('Joint Positions');

legend('J1','J2','J3','J4');

%% ========================================================
%  CURRENT GRAPH
% ========================================================

subplot(2,2,2);

currentPlot = plot(time,...
                   zeros(size(time)),...
                   'LineWidth',1.5);

grid on;

xlabel('Time (s)');
ylabel('Current (A)');

title('J3 Motor Current - NORMAL');

%% ========================================================
%  TEMPERATURE GRAPH
% ========================================================

subplot(2,2,3);

temperaturePlot = plot(time,...
                       zeros(size(time)),...
                       'LineWidth',1.5);

grid on;

xlabel('Time (s)');
ylabel('Temperature (deg C)');

title('J3 Motor Temperature - NORMAL');

%% ========================================================
%  VIBRATION GRAPH
% ========================================================

subplot(2,2,4);

vibrationPlot = plot(time,...
                     zeros(size(time)),...
                     'LineWidth',1.5);

grid on;

xlabel('Time (s)');
ylabel('Vibration (g)');

title('J3 Motor Vibration - NORMAL');

%% ========================================================
%  ANIMATION LOOP
% ========================================================

disp(' ');
disp('==========================================');
disp('STARTING COMPLETE ROBOT SIMULATION');
disp('==========================================');

for k = 1:N

    t = time(k);

    %% ====================================================
    %  MOTION PHASES
    % ====================================================

    if t < 3.0

        p = t/3.0;

        q1 = q1_start + (q1_pick-q1_start)*p;
        q2 = q2_start + (q2_pick-q2_start)*p;
        q3 = q3_start + (q3_pick-q3_start)*p;
        q4 = q4_start + (q4_pick-q4_start)*p;

        holdingObject = false;
        currentGap = 0.055;

        operationState = 'SYSTEM: MOVING TO PICK';
        operationColor = [0 0.45 0];

    elseif t < 3.8

        q1 = q1_pick;
        q2 = q2_pick;
        q3 = q3_pick;
        q4 = q4_pick;

        holdingObject = true;
        currentGap = 0.025;

        operationState = 'SYSTEM: OBJECT GRIPPED';
        operationColor = [0 0.45 0];

    elseif t < 5.0

        p = (t-3.8)/1.2;

        q1 = q1_pick + (q1_lift-q1_pick)*p;
        q2 = q2_pick + (q2_lift-q2_pick)*p;
        q3 = q3_pick + (q3_lift-q3_pick)*p;
        q4 = q4_pick + (q4_lift-q4_pick)*p;

        holdingObject = true;
        currentGap = 0.025;

        operationState = 'SYSTEM: OBJECT LIFTING';
        operationColor = [0 0.45 0];

    elseif t < 7.0

        p = (t-5.0)/2.0;

        q1 = q1_lift + (q1_placeLift-q1_lift)*p;
        q2 = q2_lift + (q2_placeLift-q2_lift)*p;
        q3 = q3_lift + (q3_placeLift-q3_lift)*p;
        q4 = q4_lift + (q4_placeLift-q4_lift)*p;

        holdingObject = true;
        currentGap = 0.025;

        operationState = 'SYSTEM: MOVING TO PLACE';
        operationColor = [0 0.45 0];

    elseif t < 8.0

        p = t-7.0;

        q1 = q1_placeLift + (q1_place-q1_placeLift)*p;
        q2 = q2_placeLift + (q2_place-q2_placeLift)*p;
        q3 = q3_placeLift + (q3_place-q3_placeLift)*p;
        q4 = q4_placeLift + (q4_place-q4_placeLift)*p;

        holdingObject = true;
        currentGap = 0.025;

        operationState = 'SYSTEM: PLACING OBJECT';
        operationColor = [0 0.45 0];

    elseif t < 8.8

        q1 = q1_place;
        q2 = q2_place;
        q3 = q3_place;
        q4 = q4_place;

        holdingObject = false;
        currentGap = 0.055;

        operationState = 'SYSTEM: OBJECT RELEASED';
        operationColor = [0 0.45 0];

    else

        p = (t-8.8)/(T-8.8);

        q1 = q1_place + (q1_start-q1_place)*p;
        q2 = q2_place + (q2_start-q2_place)*p;
        q3 = q3_place + (q3_start-q3_place)*p;
        q4 = q4_place + (q4_start-q4_place)*p;

        holdingObject = false;
        currentGap = 0.055;

        operationState = 'SYSTEM: RETURNING HOME';
        operationColor = [0 0.45 0];

    end

    %% ====================================================
    %  FORWARD KINEMATICS
    % ====================================================

    a1 = q1*pi/180;
    a2 = q2*pi/180;
    a3 = q3*pi/180;
    a4 = q4*pi/180;

    P0 = [0;0;0];

    P1 = [0;0;L1];

    P2 = P1 + [L2*cos(a2)*cos(a1);
               L2*cos(a2)*sin(a1);
               L2*sin(a2)];

    P3 = P2 + [L3*cos(a2+a3)*cos(a1);
               L3*cos(a2+a3)*sin(a1);
               L3*sin(a2+a3)];

    P4 = P3 + [L4*cos(a2+a3+a4)*cos(a1);
               L4*cos(a2+a3+a4)*sin(a1);
               L4*sin(a2+a3+a4)];

    %% ====================================================
    %  WRIST
    % ====================================================

    toolDir = [cos(a1)*cos(a2+a3+a4);
               sin(a1)*cos(a2+a3+a4);
               sin(a2+a3+a4)];

    W = P4 + toolDir*0.13;

    %% ====================================================
    %  GRIPPER
    % ====================================================

    fingerDir = [-sin(a1);
                  cos(a1);
                  0];

    GL = W + fingerDir*currentGap;
    GR = W - fingerDir*currentGap;

    GLtip = GL + toolDir*fingerLength;
    GRtip = GR + toolDir*fingerLength;

    %% ====================================================
    %  UPDATE ROBOT
    %  SAME ROBOT GEOMETRY
    % ====================================================

    set(link1,...
        'XData',[P1(1) P2(1)],...
        'YData',[P1(2) P2(2)],...
        'ZData',[P1(3) P2(3)]);

    set(link2,...
        'XData',[P2(1) P3(1)],...
        'YData',[P2(2) P3(2)],...
        'ZData',[P2(3) P3(3)]);

    set(link3,...
        'XData',[P3(1) P4(1)],...
        'YData',[P3(2) P4(2)],...
        'ZData',[P3(3) P4(3)]);

    set(link4,...
        'XData',[P4(1) W(1)],...
        'YData',[P4(2) W(2)],...
        'ZData',[P4(3) W(3)]);

    set(joints,...
        'XData',[P1(1) P2(1) P3(1) P4(1)],...
        'YData',[P1(2) P2(2) P3(2) P4(2)],...
        'ZData',[P1(3) P2(3) P3(3) P4(3)]);

    set(wrist,...
        'XData',W(1),...
        'YData',W(2),...
        'ZData',W(3));

    set(gripLeft,...
        'XData',[GL(1) GLtip(1)],...
        'YData',[GL(2) GLtip(2)],...
        'ZData',[GL(3) GLtip(3)]);

    set(gripRight,...
        'XData',[GR(1) GRtip(1)],...
        'YData',[GR(2) GRtip(2)],...
        'ZData',[GR(3) GRtip(3)]);

    set(fingerTipLeft,...
        'XData',GLtip(1),...
        'YData',GLtip(2),...
        'ZData',GLtip(3));

    set(fingerTipRight,...
        'XData',GRtip(1),...
        'YData',GRtip(2),...
        'ZData',GRtip(3));

    %% ====================================================
    %  OBJECT LOGIC
    % ====================================================

    if holdingObject

        objectPos = (GLtip + GRtip)/2;

    elseif objectReleased

        objectPos = placeObject;

    elseif t >= 8.8

        objectReleased = true;
        objectPos = placeObject;

    else

        objectPos = pickObject;

    end

    set(objectPlot,...
        'XData',objectPos(1),...
        'YData',objectPos(2),...
        'ZData',objectPos(3));

    %% ====================================================
    %  VIRTUAL SENSOR - POSITION
    % ====================================================

    qData(k,:) = [q1 q2 q3 q4];

    %% ====================================================
    %  VELOCITY
    % ====================================================

    if k == 1

        velocityData(k,:) = [0 0 0 0];

    else

        velocityData(k,:) = ...
            (qData(k,:)-qData(k-1,:))/dt;

    end

    %% ====================================================
    %  ACCELERATION
    % ====================================================

    if k <= 2

        accelerationData(k,:) = [0 0 0 0];

    else

        accelerationData(k,:) = ...
            (velocityData(k,:)-velocityData(k-1,:))/dt;

    end

    %% ====================================================
    %  VIRTUAL MOTOR CURRENT
    % ====================================================

    for j = 1:4

        currentData(k,j) = ...
            1.8 + ...
            0.025*abs(velocityData(k,j)) + ...
            0.008*abs(accelerationData(k,j));

    end

    %% ====================================================
    %  VIRTUAL TEMPERATURE
    % ====================================================

    for j = 1:4

        temperature(j) = temperature(j) + ...
                         dt*(0.015*currentData(k,j) - ...
                         0.003*(temperature(j)-30));

    end

    temperatureData(k,:) = temperature;

    %% ====================================================
    %  VIRTUAL VIBRATION
    % ====================================================

    for j = 1:4

        vibrationData(k,j) = ...
            0.08 + ...
            0.002*abs(accelerationData(k,j)) + ...
            0.015*abs(sin(2*pi*1.5*t));

    end

    %% ====================================================
    %  VIRTUAL FAULT INJECTION
    %  JOINT 3 MOTOR FAULT
    % ====================================================

    if t >= 9.0

        currentData(k,3) = currentData(k,3) + 3.5;

        temperatureData(k,3) = ...
            temperatureData(k,3) + 45;

        vibrationData(k,3) = ...
            vibrationData(k,3) + 0.75;

        faultActive = true;

    else

        faultActive = false;

    end

    %% ====================================================
    %  CONDITION MONITORING
    % ====================================================

    status = 0;

    if currentData(k,3) > 5.0 || ...
       temperatureData(k,3) > 75 || ...
       vibrationData(k,3) > 0.60

        status = 2;

    elseif currentData(k,3) > 4.0 || ...
           temperatureData(k,3) > 60 || ...
           vibrationData(k,3) > 0.30

        status = 1;

    else

        status = 0;

    end

    statusData(k) = status;

    %% ====================================================
    %  MAIN ROBOT STATUS DISPLAY
    % ====================================================

    if faultActive

        set(operationText,...
            'String','SYSTEM: FAULT DETECTED - J3',...
            'Color',[1 0 0]);

    else

        set(operationText,...
            'String',operationState,...
            'Color',operationColor);

    end

    %% ====================================================
    %  UPDATE MONITORING GRAPHS
    % ====================================================

    set(positionPlot,...
        'XData',time(1:k),...
        'YData',qData(1:k,1));

    set(positionPlot2,...
        'XData',time(1:k),...
        'YData',qData(1:k,2));

    set(positionPlot3,...
        'XData',time(1:k),...
        'YData',qData(1:k,3));

    set(positionPlot4,...
        'XData',time(1:k),...
        'YData',qData(1:k,4));

    set(currentPlot,...
        'XData',time(1:k),...
        'YData',currentData(1:k,3));

    set(temperaturePlot,...
        'XData',time(1:k),...
        'YData',temperatureData(1:k,3));

    set(vibrationPlot,...
        'XData',time(1:k),...
        'YData',vibrationData(1:k,3));

    %% ====================================================
    %  MONITORING FIGURE STATUS
    % ====================================================

    figure(monitorFig);

    if status == 2

        subplot(2,2,2);
        title('J3 MOTOR CURRENT - FAULT');

        subplot(2,2,3);
        title('J3 MOTOR TEMPERATURE - FAULT');

        subplot(2,2,4);
        title('J3 MOTOR VIBRATION - FAULT');

    elseif status == 1

        subplot(2,2,2);
        title('J3 MOTOR CURRENT - WARNING');

        subplot(2,2,3);
        title('J3 MOTOR TEMPERATURE - WARNING');

        subplot(2,2,4);
        title('J3 MOTOR VIBRATION - WARNING');

    else

        subplot(2,2,2);
        title('J3 MOTOR CURRENT - NORMAL');

        subplot(2,2,3);
        title('J3 MOTOR TEMPERATURE - NORMAL');

        subplot(2,2,4);
        title('J3 MOTOR VIBRATION - NORMAL');

    end

    %% ====================================================
    %  RETURN TO ROBOT FIGURE
    % ====================================================

    figure(robotFig);

    drawnow;

    pause(0.015);

end


%% ========================================================
%  SAVE DATA SAFELY
% ========================================================

monitoringData = [time' ...
                  qData ...
                  velocityData ...
                  accelerationData ...
                  currentData ...
                  temperatureData ...
                  vibrationData ...
                  statusData];

dataFileSaved = false;
dataFileName = 'robot_monitoring_data.csv';

try

    csvwrite(dataFileName,monitoringData);

    dataFileSaved = true;

catch

    try

        tempFile = fullfile(tempdir,dataFileName);

        csvwrite(tempFile,monitoringData);

        dataFileName = tempFile;

        dataFileSaved = true;

    catch

        dataFileSaved = false;

    end

end


%% ========================================================
%  CALCULATE AUTOMATIC SUMMARY VALUES
%  IMPORTANT - BEFORE REPORT
% ========================================================

maxPosition = max(abs(qData),[],1);
finalPosition = qData(N,:);

maxVelocity = max(abs(velocityData),[],1);
finalVelocity = velocityData(N,:);

maxAcceleration = max(abs(accelerationData),[],1);
finalAcceleration = accelerationData(N,:);

maxCurrent = max(currentData,[],1);
finalCurrent = currentData(N,:);

maxTemperature = max(temperatureData,[],1);
finalTemperature = temperatureData(N,:);

maxVibration = max(vibrationData,[],1);
finalVibration = vibrationData(N,:);


%% ========================================================
%  FINAL REPORT
% ========================================================

disp(' ');
disp('==========================================');
disp('       SIMULATION COMPLETED');
disp('==========================================');

disp(' ');
disp('ROBOT OPERATION: COMPLETED');

disp(' ');
disp('PICK AND PLACE: SUCCESSFUL');

disp(' ');
disp('OBJECT STATUS: PLACED AT FINAL POSITION');

disp(' ');
disp('ROBOT STATUS: RETURNED TOWARDS HOME');

disp(' ');
disp('VIRTUAL SENSORS: ACTIVE');


%% ========================================================
%  AUTOMATIC SENSOR VALUE REPORT
% ========================================================

disp(' ');
disp('==========================================');
disp('      AUTOMATIC SENSOR VALUE REPORT');
disp('==========================================');


%% ========================================================
%  JOINT POSITION
% ========================================================

disp(' ');
disp('JOINT POSITION - FINAL VALUES (deg):');

disp(['J1 = ',num2str(finalPosition(1),'%.2f'),' deg']);
disp(['J2 = ',num2str(finalPosition(2),'%.2f'),' deg']);
disp(['J3 = ',num2str(finalPosition(3),'%.2f'),' deg']);
disp(['J4 = ',num2str(finalPosition(4),'%.2f'),' deg']);

disp(' ');
disp('JOINT POSITION - MAXIMUM ABSOLUTE VALUES (deg):');

disp(['J1 Max = ',num2str(maxPosition(1),'%.2f'),' deg']);
disp(['J2 Max = ',num2str(maxPosition(2),'%.2f'),' deg']);
disp(['J3 Max = ',num2str(maxPosition(3),'%.2f'),' deg']);
disp(['J4 Max = ',num2str(maxPosition(4),'%.2f'),' deg']);


%% ========================================================
%  JOINT VELOCITY
% ========================================================

disp(' ');
disp('JOINT VELOCITY - MAXIMUM VALUES (deg/s):');

disp(['J1 Max = ',num2str(maxVelocity(1),'%.2f'),' deg/s']);
disp(['J2 Max = ',num2str(maxVelocity(2),'%.2f'),' deg/s']);
disp(['J3 Max = ',num2str(maxVelocity(3),'%.2f'),' deg/s']);
disp(['J4 Max = ',num2str(maxVelocity(4),'%.2f'),' deg/s']);

disp(' ');
disp('JOINT VELOCITY - FINAL VALUES (deg/s):');

disp(['J1 = ',num2str(finalVelocity(1),'%.2f'),' deg/s']);
disp(['J2 = ',num2str(finalVelocity(2),'%.2f'),' deg/s']);
disp(['J3 = ',num2str(finalVelocity(3),'%.2f'),' deg/s']);
disp(['J4 = ',num2str(finalVelocity(4),'%.2f'),' deg/s']);


%% ========================================================
%  JOINT ACCELERATION
% ========================================================

disp(' ');
disp('JOINT ACCELERATION - MAXIMUM VALUES (deg/s^2):');

disp(['J1 Max = ',num2str(maxAcceleration(1),'%.2f'),' deg/s^2']);
disp(['J2 Max = ',num2str(maxAcceleration(2),'%.2f'),' deg/s^2']);
disp(['J3 Max = ',num2str(maxAcceleration(3),'%.2f'),' deg/s^2']);
disp(['J4 Max = ',num2str(maxAcceleration(4),'%.2f'),' deg/s^2']);


%% ========================================================
%  MOTOR CURRENT
% ========================================================

disp(' ');
disp('MOTOR CURRENT - MAXIMUM VALUES (A):');

disp(['J1 Max = ',num2str(maxCurrent(1),'%.2f'),' A']);
disp(['J2 Max = ',num2str(maxCurrent(2),'%.2f'),' A']);
disp(['J3 Max = ',num2str(maxCurrent(3),'%.2f'),' A']);
disp(['J4 Max = ',num2str(maxCurrent(4),'%.2f'),' A']);

disp(' ');
disp('MOTOR CURRENT - FINAL VALUES (A):');

disp(['J1 = ',num2str(finalCurrent(1),'%.2f'),' A']);
disp(['J2 = ',num2str(finalCurrent(2),'%.2f'),' A']);
disp(['J3 = ',num2str(finalCurrent(3),'%.2f'),' A']);
disp(['J4 = ',num2str(finalCurrent(4),'%.2f'),' A']);


%% ========================================================
%  TEMPERATURE
% ========================================================

disp(' ');
disp('TEMPERATURE - MAXIMUM VALUES (deg C):');

disp(['J1 Max = ',num2str(maxTemperature(1),'%.2f'),' deg C']);
disp(['J2 Max = ',num2str(maxTemperature(2),'%.2f'),' deg C']);
disp(['J3 Max = ',num2str(maxTemperature(3),'%.2f'),' deg C']);
disp(['J4 Max = ',num2str(maxTemperature(4),'%.2f'),' deg C']);

disp(' ');
disp('TEMPERATURE - FINAL VALUES (deg C):');

disp(['J1 = ',num2str(finalTemperature(1),'%.2f'),' deg C']);
disp(['J2 = ',num2str(finalTemperature(2),'%.2f'),' deg C']);
disp(['J3 = ',num2str(finalTemperature(3),'%.2f'),' deg C']);
disp(['J4 = ',num2str(finalTemperature(4),'%.2f'),' deg C']);


%% ========================================================
%  VIBRATION
% ========================================================

disp(' ');
disp('VIBRATION - MAXIMUM VALUES (g):');

disp(['J1 Max = ',num2str(maxVibration(1),'%.3f'),' g']);
disp(['J2 Max = ',num2str(maxVibration(2),'%.3f'),' g']);
disp(['J3 Max = ',num2str(maxVibration(3),'%.3f'),' g']);
disp(['J4 Max = ',num2str(maxVibration(4),'%.3f'),' g']);

disp(' ');
disp('VIBRATION - FINAL VALUES (g):');

disp(['J1 = ',num2str(finalVibration(1),'%.3f'),' g']);
disp(['J2 = ',num2str(finalVibration(2),'%.3f'),' g']);
disp(['J3 = ',num2str(finalVibration(3),'%.3f'),' g']);
disp(['J4 = ',num2str(finalVibration(4),'%.3f'),' g']);


%% ========================================================
%  CONDITION MONITORING RESULT
% ========================================================

disp(' ');
disp('==========================================');
disp('       CONDITION MONITORING RESULT');
disp('==========================================');

if max(statusData) == 2

    disp(' ');
    disp('*************** FAULT DETECTED ***************');

    disp(' ');
    disp('Fault Location : JOINT 3');
    disp('Fault Type     : VIRTUAL MOTOR FAULT');

    disp(' ');
    disp('FAULT INDICATORS:');

    disp('High Motor Current');
    disp('High Motor Temperature');
    disp('High Motor Vibration');

    disp(' ');
    disp(['J3 Peak Current     = ',...
          num2str(maxCurrent(3),'%.2f'),' A']);

    disp(['J3 Peak Temperature = ',...
          num2str(maxTemperature(3),'%.2f'),' deg C']);

    disp(['J3 Peak Vibration   = ',...
          num2str(maxVibration(3),'%.3f'),' g']);

    disp(' ');
    disp('FAULT DETECTION: SUCCESSFUL');

elseif max(statusData) == 1

    disp(' ');
    disp('SYSTEM STATUS: WARNING');

else

    disp(' ');
    disp('SYSTEM STATUS: NORMAL');

end


%% ========================================================
%  MONITORED PARAMETERS
% ========================================================

disp(' ');
disp('==========================================');
disp('       MONITORED PARAMETERS');
disp('==========================================');

disp('Joint Position');
disp('Joint Velocity');
disp('Joint Acceleration');
disp('Motor Current');
disp('Temperature');
disp('Vibration');


%% ========================================================
%  DATA FILE STATUS
% ========================================================

disp(' ');

if dataFileSaved

    disp(['DATA LOG FILE SAVED: ',dataFileName]);

else

    disp('DATA LOG FILE: NOT SAVED');
    disp('Sensor data remains available in MATLAB workspace.');

end


%% ========================================================
%  PROJECT COMPLETION
% ========================================================

disp(' ');
disp('==========================================');
disp('       PROJECT COMPLETED SUCCESSFULLY');
disp('==========================================');

disp(' ');
disp('4-DOF Robot Monitoring Project Ready!');