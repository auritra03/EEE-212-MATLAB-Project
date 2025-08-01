function cooling_app_3D_final()
    % 3D Room Cooling Simulator
    % Features: Real-time temp visualization, cost tracking, AC efficiency.
    
    close all; clear; clc; 
    
    % --- Params ---
    N = 25;            % Grid resolution
    alphaFactor = 5000; % Boosted for faster simulation
    
    % UI Figure
    fig = uifigure('Name','3D Cooling Simulator','Position',[100 50 1800 950]); 
    
    % UI Spacing & Dims
    leftPanelW = 280; 
    histPanelW = 280; 
    hSpace = 20;    
    vSpace = 10;    
    
    padX = 10; 
    
    lblH = 22;       
    editH = 22; 
    btnH = 30;
    
    lblW = 130;       
    fieldW = 80;        
    acCoordW = 55; 
    
    gapLbl = 5; 
    gapSlider = 20; 
    sliderYOff = 10; 
    sliderH = 3; 
    
    figYStart = fig.Position(4) - vSpace; 

    % --- Left Panel: Room & Physics ---
    roomPanelH = (lblH + padX/2) * 3 + (lblH + padX*1.5) + (lblH + padX/2) * 2 + (lblH + padX*1.5) + (lblH + padX/2) * 4 + (padX + lblH + 15);
    roomPhysPanel = uipanel(fig, 'Title', 'Room & Physics', ...
                                 'Position', [hSpace, figYStart - roomPanelH, leftPanelW, roomPanelH]);
    
    panelY = roomPhysPanel.Position(4) - (padX + lblH + 15); 
    
    uilabel(roomPhysPanel,'Text','Room Dims (m):','FontWeight','bold',...
            'Position',[padX, panelY, lblW + fieldW, lblH]);
    panelY = panelY - (lblH + padX/2);
    
    uilabel(roomPhysPanel,'Text','Length (X):','Position',[padX, panelY, lblW, lblH]);
    roomL = uieditfield(roomPhysPanel,'numeric','Position',[leftPanelW - padX - fieldW, panelY, fieldW, editH],'Value',10,'Limits',[1 inf]);
    
    panelY = panelY - (lblH + padX/2);
    uilabel(roomPhysPanel,'Text','Width (Y):','Position',[padX, panelY, lblW, lblH]);
    roomW = uieditfield(roomPhysPanel,'numeric','Position',[leftPanelW - padX - fieldW, panelY, fieldW, editH],'Value',10,'Limits',[1 inf]);
    
    panelY = panelY - (lblH + padX/2);
    uilabel(roomPhysPanel,'Text','Height (Z):','Position',[padX, panelY, lblW, lblH]);
    roomH = uieditfield(roomPhysPanel,'numeric','Position',[leftPanelW - padX - fieldW, panelY, fieldW, editH],'Value',10,'Limits',[1 inf]);
    
    panelY = panelY - (lblH + padX*1.5); 
    uilabel(roomPhysPanel,'Text','AC Outlet Pos (m):','FontWeight','bold',...
            'Position',[padX, panelY, lblW + fieldW, lblH]);
    panelY = panelY - (lblH + padX/2);
    
    uilabel(roomPhysPanel,'Text','Y:','Position',[padX, panelY, 25, lblH]);
    acXEdit = uieditfield(roomPhysPanel,'numeric','Position',[padX + 30, panelY, acCoordW, editH],'Value',1);
    
    uilabel(roomPhysPanel,'Text','X:','Position',[padX + 30 + acCoordW + 10, panelY, 25, lblH]);
    acYEdit = uieditfield(roomPhysPanel,'numeric','Position',[padX + 30 + acCoordW + 10 + 30, panelY, acCoordW, editH],'Value',1);
    
    panelY = panelY - (lblH + padX/2);
    uilabel(roomPhysPanel,'Text','Z:','Position',[padX, panelY, 25, lblH]);
    acZEdit = uieditfield(roomPhysPanel,'numeric','Position',[padX + 30, panelY, acCoordW, editH],'Value',9); 

    panelY = panelY - (lblH + padX*1.5); 
    
    uilabel(roomPhysPanel,'Text','AC Power (Watts):','Position',[padX, panelY, lblW, lblH]);
    acPowerEdit = uieditfield(roomPhysPanel,'numeric','Position',[leftPanelW - padX - fieldW, panelY, fieldW, editH],'Value',3500,'Limits',[100 inf]);
    
    panelY = panelY - (lblH + padX/2);
    uilabel(roomPhysPanel,'Text','Air Density (kg/m^3):','Position',[padX, panelY, lblW, lblH]);
    rhoAirEdit = uieditfield(roomPhysPanel,'numeric','Position',[leftPanelW - padX - fieldW, panelY, fieldW, editH],'Value',1.225,'Limits',[0.1 inf]);
    
    panelY = panelY - (lblH + padX/2);
    uilabel(roomPhysPanel,'Text','Air Spec. Heat (J/kg*K):','Position',[padX, panelY, lblW, lblH]);
    cpAirEdit = uieditfield(roomPhysPanel,'numeric','Position',[leftPanelW - padX - fieldW, panelY, fieldW, editH],'Value',1005,'Limits',[10 inf]);
    
    panelY = panelY - (lblH + padX/2);
    uilabel(roomPhysPanel,'Text','Air Thermal Cond. (W/m*K):','Position',[padX, panelY, lblW, lblH]);
    kAirEdit = uieditfield(roomPhysPanel,'numeric','Position',[leftPanelW - padX - fieldW, panelY, fieldW, editH],'Value',0.026,'Limits',[0.001 inf]);

    % --- Left Panel: Sim Controls & Info ---
    simCtrlH = (lblH + sliderYOff + sliderH + gapSlider) * 2 + (lblH + gapLbl) + (lblH + gapLbl * 2) + (lblH + gapLbl) * 3 + lblH + lblH + (lblH + gapLbl) * 2 + (padX + lblH + 15);

    simCtrlPanelY = roomPhysPanel.Position(2) - vSpace - simCtrlH;
    simCtrlPanel = uipanel(fig, 'Title', 'Sim Controls & Info', ...
                                 'Position', [hSpace, simCtrlPanelY, leftPanelW, simCtrlH]);
    
    panelY = simCtrlPanel.Position(4) - (padX + lblH + 15); 
    
    uilabel(simCtrlPanel,'Text','Initial T (°C):','Position',[padX, panelY, lblW, lblH]);
    t0Slider = uislider(simCtrlPanel,'Position',[padX, panelY - sliderYOff, leftPanelW - 2*padX, sliderH],...
                         'Limits',[15 40],'Value',30);
    panelY = panelY - (lblH + sliderYOff + sliderH + gapSlider + 10); 
    
    uilabel(simCtrlPanel,'Text','Target T (°C):','Position',[padX, panelY, lblW, lblH]);
    tfEdit = uieditfield(simCtrlPanel,'numeric','Position',[leftPanelW - padX - fieldW, panelY, fieldW, editH],'Value',20);
    panelY = panelY - (lblH + gapLbl); 
    
    uilabel(simCtrlPanel,'Text','AC COP:','Position',[padX, panelY, lblW, lblH]);
    copSlider = uislider(simCtrlPanel,'Position',[padX, panelY - sliderYOff, leftPanelW - 2*padX, sliderH],...
                          'Limits',[0.5 5],'Value',3);
    panelY = panelY - (lblH + sliderYOff + sliderH + gapSlider);

    uilabel(simCtrlPanel,'Text','Time (hrs):','Position',[padX, panelY, lblW, lblH]);
    timeLbl = uilabel(simCtrlPanel,'Text','0.00','Position',[leftPanelW - padX - fieldW, panelY, fieldW, lblH]);
    panelY = panelY - (lblH + gapLbl * 2); 
    
    avgTempLbl = uilabel(simCtrlPanel,'Text','Average Temp: –','FontWeight','bold','Position',[padX, panelY, leftPanelW - 2*padX, lblH]);
    panelY = panelY - (lblH + gapLbl);
    
    heatRemovedLbl = uilabel(simCtrlPanel,'Text','Heat Removed: –','FontWeight','bold','Position',[padX, panelY, leftPanelW - 2*padX, lblH]);
    panelY = panelY - (lblH + gapLbl);

    coolTimeLbl = uilabel(simCtrlPanel,'Text','Est. Cool Time (Bulk): –','Position',[padX, panelY, leftPanelW - 2*padX, lblH]);
    panelY = panelY - (lblH + gapLbl);
    
    progLbl = uilabel(simCtrlPanel,'Text','Progress: –','Position',[padX, panelY, leftPanelW - 2*padX, lblH]);
    panelY = panelY - (lblH + gapLbl);
    
    qTotalLbl = uilabel(simCtrlPanel,'Text','Total Heat to Remove: –','Position',[padX, panelY, leftPanelW - 2*padX, lblH]); 
    panelY = panelY - (lblH + gapLbl);

    energyLbl = uilabel(simCtrlPanel,'Text','Energy Consumed: – kWh','FontWeight','bold','Position',[padX, panelY, leftPanelW - 2*padX, lblH]);
    panelY = panelY - (lblH + gapLbl);

    costLbl = uilabel(simCtrlPanel,'Text','Cost: – Taka','FontWeight','bold','Position',[padX, panelY, leftPanelW - 2*padX, lblH]);
    
    % --- Buttons ---
    btnSpace = 10; 
    btnPairW = (leftPanelW - padX - btnSpace) / 2; 
    
    btnRow1Y = simCtrlPanel.Position(2) - vSpace - btnH;

    updateBtn = uibutton(fig,'Text','Update Plot','Position',[hSpace, btnRow1Y, btnPairW, btnH],...
                          'ButtonPushedFcn',@(~,~) updateDisplay());
    animateBtn = uibutton(fig,'Text','Animate Cooling','Position',[hSpace + btnPairW + btnSpace, btnRow1Y, btnPairW, btnH],...
                          'ButtonPushedFcn',@(~,~) runSimulation());
    
    btnRow2Y = btnRow1Y - (btnH + vSpace); 

    stopSimBtn = uibutton(fig,'Text','Stop Simulation','Position',[hSpace, btnRow2Y, leftPanelW, btnH],...
                            'ButtonPushedFcn',@(~,~) stopSimulation(), 'Enable', 'off'); 

    % --- Top-Middle: Temp History Plot Controls ---
    histPanelH = 200; 
    
    histPanelX = roomPhysPanel.Position(1) + roomPhysPanel.Position(3) + hSpace;
    histPanelY = figYStart - histPanelH; 
    
    histPanel = uipanel(fig, 'Title', 'Temp History Plot Controls', ... 
                                  'Position', [histPanelX, histPanelY, histPanelW, histPanelH]);
    
    histPanelYCur = histPanel.Position(4) - (padX + lblH + 15);
    
    uilabel(histPanel,'Text','X (m):','Position',[padX, histPanelYCur, 40, lblH]);
    pointXEdit = uieditfield(histPanel,'numeric','Position',[padX+40, histPanelYCur, 60, editH],'Value',5,'Limits',[0 inf]);
    
    uilabel(histPanel,'Text','Y (m):','Position',[padX+110, histPanelYCur, 40, lblH]);
    pointYEdit = uieditfield(histPanel,'numeric','Position',[padX+150, histPanelYCur, 60, editH],'Value',5,'Limits',[0 inf]);
    
    histPanelYCur = histPanelYCur - (lblH + padX/2);
    
    uilabel(histPanel,'Text','Z (m):','Position',[padX, histPanelYCur, 40, lblH]);
    pointZEdit = uieditfield(histPanel,'numeric','Position',[padX+40, histPanelYCur, 60, editH],'Value',5,'Limits',[0 inf]);
    
    histPanelYCur = histPanelYCur - (lblH + padX*1.5); 
    
    selectPointBtn = uibutton(histPanel,'Text','Select Point & Clear History','Position',[padX, histPanelYCur - btnH, histPanelW - 2*padX, btnH],...
                                'ButtonPushedFcn',@(~,~) selectObsPoint());
    
    histPanelYCur = histPanelYCur - (btnH + padX + btnH/2); 
    
    genPlotBtn = uibutton(histPanel,'Text','Generate Temp History Plot','Position',[padX, histPanelYCur, histPanelW - 2*padX, btnH],...
                                 'ButtonPushedFcn',@(~,~) plotTempHist());

    % --- Top-Right: Temp History Plot (2D) ---
    histAxH = histPanelH; 
    histAxL = histPanel.Position(1) + histPanel.Position(3) + hSpace;
    histAxW = fig.Position(3) - histAxL - hSpace;
    
    histAx = uiaxes(fig,'Position',[histAxL, histPanel.Position(2), histAxW, histAxH]); 
    xlabel(histAx,'Time (hrs)');
    ylabel(histAx,'Temp (°C)'); 
    title(histAx,'Temperature History'); 
    grid(histAx,'on');

    % --- Main 3D Plot Axes ---
    mainAxL = leftPanelW + hSpace; 
    mainAxB = vSpace; 
    mainAxW = fig.Position(3) - mainAxL - hSpace; 
    mainAxH = histPanel.Position(2) - vSpace - mainAxB; 
    
    mainAx = uiaxes(fig,'Position',[mainAxL, mainAxB, mainAxW, mainAxH]); 
    
    view(mainAx,30,20); grid(mainAx,'on'); hold(mainAx,'on');
    xlabel(mainAx,'X (m)'); ylabel(mainAx,'Y (m)'); zlabel(mainAx,'Z (m)');
    colormap(mainAx,'jet');

    % Sim State Vars
    persistent T;          
    persistent simTime; 
    persistent tRoomInit;   
    
    % Temp History Vars
    persistent obsPtIdx; 
    persistent obsTempHist;       
    persistent obsTimeHist;       
    persistent roomVolHeatCapInit; 

    % Previous UI Values (for reset logic)
    persistent prevT0 prevTf prevRoomL prevRoomW prevRoomH ...
               prevAcPower prevRhoAir prevCpAir prevKAir ...
               prevAcX prevAcY prevAcZ; 

    % Stop Flag
    persistent stopFlag;

    % Cost Params
    elecRate = 7.0; % Taka/kWh
    heatGainRate = 2000; % Watts
    
    % Init Persistent Vars
    if isempty(T) 
        tRoomInit = t0Slider.Value; 
        T = tRoomInit * ones(N, N, N); 
        simTime = 0; 
        
        obsPtIdx = []; 
        obsTempHist = [];
        obsTimeHist = [];

        % Init prev UI values
        prevT0 = t0Slider.Value;
        prevTf = tfEdit.Value;
        prevRoomL = roomL.Value;
        prevRoomW = roomW.Value;
        prevRoomH = roomH.Value;
        prevAcX = acXEdit.Value;
        prevAcY = acYEdit.Value;
        prevAcZ = acZEdit.Value;
        prevAcPower = acPowerEdit.Value;
        prevRhoAir = rhoAirEdit.Value;
        prevCpAir = cpAirEdit.Value;
        prevKAir = kAirEdit.Value;

        stopFlag = false; 
        
        roomVolInit = roomL.Value * roomW.Value * roomH.Value;
        airMassInit = rhoAirEdit.Value * roomVolInit;
        roomVolHeatCapInit = airMassInit * cpAirEdit.Value;
    end

    tempTol = 0.1; 
    
    % Init default observation point
    initObsPoint(); 

    % Set initial display
    updateDisplay();

    % --- Helper: Init Obs Point ---
    function initObsPoint()
        if ~ishandle(fig)
            return; 
        end
        curRoomL = roomL.Value;
        curRoomW = roomW.Value;
        curRoomH = roomH.Value;
        
        defaultX = curRoomL / 2;
        defaultY = curRoomW / 2;
        defaultZ = curRoomH / 2;

        pointXEdit.Value = defaultX;
        pointYEdit.Value = defaultY;
        pointZEdit.Value = defaultZ;

        xGrid = linspace(0,curRoomL,N);
        yGrid = linspace(0,curRoomW,N);
        zGrid = linspace(0,curRoomH,N);

        [~,idxX] = min(abs(xGrid - defaultX));
        [~,idxY] = min(abs(yGrid - defaultY));
        [~,idxZ] = min(abs(zGrid - defaultZ));
        
        obsPtIdx = [idxX, idxY, idxZ];
        
        obsTempHist = [];
        obsTimeHist = [];
        
        fprintf('Default observation point: (%.1f, %.1f, %.1f) m (Grid Index: %d, %d, %d)\n', ...
            xGrid(idxX), yGrid(idxY), zGrid(idxZ), idxX, idxY, idxZ);
        
        plotTempHist(); 
    end

    % --- Stop Simulation Callback ---
    function stopSimulation()
        stopFlag = true; 
        fprintf('Simulation stop requested.\n');
    end

    % --- Select Observation Point Callback ---
    function selectObsPoint()
        if ~ishandle(fig)
            return; 
        end

        curRoomL = roomL.Value;
        curRoomW = roomW.Value;
        curRoomH = roomH.Value;

        inputX = pointXEdit.Value;
        inputY = pointYEdit.Value;
        inputZ = pointZEdit.Value;
        
        if inputX < 0 || inputX > curRoomL || ...
           inputY < 0 || inputY > curRoomW || ...
           inputZ < 0 || inputZ > curRoomH
            uialert(fig, sprintf('Point coords must be within room dims (0 to %.1fm for X, 0 to %.1fm for Y, 0 to %.1fm for Z).', curRoomL, curRoomW, curRoomH), 'Invalid Input');
            obsPtIdx = []; 
            obsTempHist = [];
            obsTimeHist = [];
            plotTempHist(); 
            return;
        end

        xGrid = linspace(0,curRoomL,N);
        yGrid = linspace(0,curRoomW,N);
        zGrid = linspace(0,curRoomH,N);

        [~,idxX] = min(abs(xGrid - inputX));
        [~,idxY] = min(abs(yGrid - inputY));
        [~,idxZ] = min(abs(zGrid - inputZ));
        
        obsPtIdx = [idxX, idxY, idxZ];
        
        obsTempHist = [];
        obsTimeHist = [];
        
        fprintf('Selected observation point: (%.1f, %.1f, %.1f) m (Grid Index: %d, %d, %d)\n', ...
            xGrid(idxX), yGrid(idxY), zGrid(idxZ), idxX, idxY, idxZ);
        
        updateDisplay(); 
    end

    % --- Plot Temperature History ---
    function plotTempHist()
        if ~ishandle(fig) || ~ishandle(histAx)
            return; 
        end

        cla(histAx);

        t0 = t0Slider.Value; 
        tf = tfEdit.Value;

        if ~isempty(obsPtIdx) && ~isempty(obsTimeHist)
            plot(histAx, obsTimeHist / 3600, obsTempHist, 'b-','LineWidth',1.5);
            xlabel(histAx, 'Time (hrs)');
            ylabel(histAx, 'Temp (°C)'); 
            
            curRoomL = roomL.Value;
            curRoomW = roomW.Value;
            curRoomH = roomH.Value;
            xGrid = linspace(0,curRoomL,N);
            yGrid = linspace(0,curRoomW,N);
            zGrid = linspace(0,curRoomH,N);

            title(histAx, sprintf('Temp at (%.1f, %.1f, %.1f) m', ...
                xGrid(obsPtIdx(1)), yGrid(obsPtIdx(2)), zGrid(obsPtIdx(3))));
            grid(histAx, 'on');
            histAx.YLim = [min(tf,t0) - 2, max(tf, t0) + 2]; 
            histAx.XLimMode = 'auto'; 
        else
            title(histAx, 'Select a point to plot history');
            xlabel(histAx,'Time (hrs)');
            ylabel(histAx,'Temp (°C)');
            grid(histAx,'on');
        end
        drawnow; 
    end

    function updateDisplay()
        if ~ishandle(fig)
            return; 
        end
        
        curRoomL = roomL.Value;
        curRoomW = roomW.Value;
        curRoomH = roomH.Value;
        acX = acXEdit.Value;
        acY = acYEdit.Value;
        acZ = acZEdit.Value;
        acPower = acPowerEdit.Value; 
        rhoAir = rhoAirEdit.Value;   
        cpAir = cpAirEdit.Value;     
        kAir = kAirEdit.Value;       

        t0 = t0Slider.Value; 
        tf = tfEdit.Value;
        cop = copSlider.Value; 
        
        if acX < 0 || acX > curRoomL || ...
           acY < 0 || acY > curRoomW || ...
           acZ < 0 || acZ > curRoomH
            uialert(fig, sprintf('AC pos must be within room dims (0 to %.1fm for X, 0 to %.1fm for Y, 0 to %.1fm for Z). Please correct.', curRoomL, curRoomW, curRoomH), 'Invalid AC Position');

            acXEdit.Value = 1;
            acYEdit.Value = 1;
            acZEdit.Value = 9;
            acX = acXEdit.Value;
            acY = acYEdit.Value;
            acZ = acZEdit.Value;
        end

        alphaEff = (kAir / (rhoAir * cpAir)) * alphaFactor;
        
        xGrid = linspace(0,curRoomL,N);
        yGrid = linspace(0,curRoomW,N);
        zGrid = linspace(0,curRoomH,N);
        [X,Y,Z] = meshgrid(xGrid,yGrid,zGrid); 
        
        dx = xGrid(2) - xGrid(1); 
        dy = yGrid(2) - yGrid(1); 
        dz = zGrid(2) - zGrid(1); 
        
        dtMaxCFL = 0.5 * min([dx^2, dy^2, dz^2]) / (2 * alphaEff);
        dtSim = dtMaxCFL * 0.5; 
        
        [~,acIdxX] = min(abs(xGrid - acX));
        [~,acIdxY] = min(abs(yGrid - acY));
        [~,acIdxZ] = min(abs(zGrid - acZ));

        % Reset simulation if params change
        if isempty(prevT0) || isempty(prevTf) || ...
           abs(t0 - prevT0) > 0.01 || abs(tf - prevTf) > 0.01 || ...
           roomL.Value ~= prevRoomL || roomW.Value ~= prevRoomW || roomH.Value ~= prevRoomH || ...
           acXEdit.Value ~= prevAcX || acYEdit.Value ~= prevAcY || acZEdit.Value ~= prevAcZ || ...
           acPowerEdit.Value ~= prevAcPower || rhoAirEdit.Value ~= prevRhoAir || ...
           cpAirEdit.Value ~= prevCpAir || kAirEdit.Value ~= prevKAir
            
            tRoomInit = t0; 
            T = t0 * ones(N, N, N); 
            simTime = 0;             
            
            prevT0 = t0;             
            prevTf = tf;
            prevRoomL = roomL.Value;
            prevRoomW = roomW.Value;
            prevRoomH = roomH.Value;
            prevAcX = acXEdit.Value;
            prevAcY = acYEdit.Value;
            prevAcZ = acZEdit.Value;
            prevAcPower = acPowerEdit.Value;
            prevRhoAir = rhoAirEdit.Value;
            prevCpAir = cpAirEdit.Value;
            prevKAir = kAirEdit.Value;

            timeLbl.Text = sprintf('%.2f', 0); 
            
            roomVolCur = curRoomL * curRoomW * curRoomH;
            airMassCur = rhoAir * roomVolCur;
            roomVolHeatCapInit = airMassCur * cpAir;

            obsTempHist = [];
            obsTimeHist = [];
            plotTempHist(); 
        end
        
        roomVol = curRoomL * curRoomW * curRoomH; 
        airMass = rhoAir * roomVol; 
        
        qTotalNeeded = airMass * cpAir * (t0 - tf); 
        qTotalLbl.Text = sprintf('Total Heat to Remove: %.2f MJ', qTotalNeeded / 1e6); 
        
        if qTotalNeeded <= 0 
             coolTimeEstBulk = 0;
        else
            coolTimeEstBulk = qTotalNeeded / (cop * acPower); 
        end
        
        isConvergedInit = max(T(:)) <= tf + tempTol && min(T(:)) >= tf - tempTol;

        if isConvergedInit
            coolTimeLbl.Text = sprintf('Actual Cool Time (FDM): %.2f h (Converged)', simTime / 3600);
        else
            coolTimeLbl.Text = sprintf('Est. Cool Time (Bulk): %.2f h', coolTimeEstBulk / 3600);
        end
        
        avgT = mean(T(:));
        avgTempLbl.Text = sprintf('Average Temp: %.1f °C', avgT);

        heatRemovedCur = roomVolHeatCapInit * (tRoomInit - avgT);
        heatRemovedLbl.Text = sprintf('Heat Removed: %.2f MJ', heatRemovedCur / 1e6);

        isConvergedFinal = max(T(:)) <= tf + tempTol && min(T(:)) >= tf - tempTol;

        % Energy and Cost (Initial Estimate)
        if tRoomInit > tf 
            qInitDropJ = airMass * cpAir * (tRoomInit - tf);
            qGainJ = heatGainRate * coolTimeEstBulk;
            qCoolLoadJEst = qInitDropJ + qGainJ;
            
            elecJEst = qCoolLoadJEst / cop; 
            elecKwhEst = elecJEst / (3.6e6);
            costEst = elecKwhEst * elecRate;

            energyLbl.Text = sprintf('Energy Consumed: %.2f kWh (Est. @COP=%.1f)', elecKwhEst, cop);
            costLbl.Text = sprintf('Cost: %.2f Taka (Est. @COP=%.1f)', costEst, cop);
        else
            energyLbl.Text = 'Energy Consumed: 0.00 kWh';
            costLbl.Text = 'Cost: 0.00 Taka';
        end


        if isConvergedFinal
             progLbl.Text = sprintf('Progress: 100.0%% (Converged)');
             timeLbl.Text = sprintf('%.2f', simTime / 3600); 
             coolTimeLbl.Text = sprintf('Actual Cool Time (FDM): %.2f h (Converged)', simTime / 3600);
        else
            if tRoomInit > tf 
                progressPct = 100 * (tRoomInit - avgT) / (tRoomInit - tf);
                progLbl.Text = sprintf('Progress: %.1f%%', min(100, max(0, progressPct))); 
            else 
                progLbl.Text = 'Progress: 100.0% (Already at/below target)';
                timeLbl.Text = sprintf('%.2f', 0); 
            end
        end

        % Plotting
        cla(mainAx); 
        scatter3(mainAx, X(:), Y(:), Z(:), 36, T(:), 'filled'); 
        mainAx.CLim = [tf, t0]; 

        cb = colorbar(mainAx);
        cb.Label.String = 'Temperature (°C)';
        
        hold(mainAx,'on');
        b = [0 0 0; curRoomL 0 0; curRoomL curRoomW 0; 0 curRoomW 0; 0 0 0]; 
        plot3(mainAx,b(:,1),b(:,2),b(:,3),'k-','LineWidth',1.5);
        tBox = b + [0 0 curRoomH]; 
        plot3(mainAx,tBox(:,1),tBox(:,2),tBox(:,3),'k-','LineWidth',1.5);
        for i=1:4 
            plot3(mainAx,[b(i,1) tBox(i,1)],[b(i,2) tBox(i,2)],[b(i,3) tBox(i,3)],...
                  'k-','LineWidth',1.5);
        end
        plot3(mainAx, xGrid(acIdxX), yGrid(acIdxY), zGrid(acIdxZ), 'ro', 'MarkerSize', 10, 'LineWidth', 2, 'DisplayName', 'AC Outlet');
        
        if ~isempty(obsPtIdx)
            if all(obsPtIdx >= 1) && all(obsPtIdx <= N)
                plot3(mainAx, xGrid(obsPtIdx(1)), ...
                          yGrid(obsPtIdx(2)), ...
                          zGrid(obsPtIdx(3)), ...
                          'go', 'MarkerSize', 12, 'LineWidth', 2, 'DisplayName', 'Obs Point');
            end
        end
        hold(mainAx,'off');
        
        titleText = sprintf('t = %.2f h', simTime / 3600);
        if isConvergedFinal
            titleText = sprintf('%s (Converged to %.1f°C)', titleText, tf);
        end
        title(mainAx,titleText);
        
        axis(mainAx,'equal','tight'); 
        drawnow; 

        plotTempHist(); 
    end

    function runSimulation()
        if ~ishandle(fig)
            return; 
        end
        
        updateBtn.Enable = 'off';
        animateBtn.Enable = 'off';
        stopSimBtn.Enable = 'on'; 
        
        curRoomL = roomL.Value;
        curRoomW = roomW.Value;
        curRoomH = roomH.Value;
        acX = acXEdit.Value;
        acY = acYEdit.Value;
        acZ = acZEdit.Value;
        acPower = acPowerEdit.Value; 
        rhoAir = rhoAirEdit.Value;   
        cpAir = cpAirEdit.Value;     
        kAir = kAirEdit.Value;       

        t0 = t0Slider.Value;
        tf = tfEdit.Value;
        cop = copSlider.Value; 

        if acX < 0 || acX > curRoomL || ...
           acY < 0 || acY > curRoomW || ...
           acZ < 0 || acZ > curRoomH
            uialert(fig, sprintf('AC pos must be within room dims (0 to %.1fm for X, 0 to %.1fm for Y, 0 to %.1fm for Z). Please correct.', curRoomL, curRoomW, curRoomH), 'Invalid AC Position'); 
        
            acXEdit.Value = 1;
            acYEdit.Value = 1;
            acZEdit.Value = 9;
            acX = acXEdit.Value;
            acY = acYEdit.Value;
            acZ = acZEdit.Value;
        end

        alphaEff = (kAir / (rhoAir * cpAir)) * alphaFactor;
        
        xGrid = linspace(0,curRoomL,N);
        yGrid = linspace(0,curRoomW,N);
        zGrid = linspace(0,curRoomH,N);
        [X,Y,Z] = meshgrid(xGrid,yGrid,zGrid); 
        
        dx = xGrid(2) - xGrid(1); 
        dy = yGrid(2) - yGrid(1); 
        dz = zGrid(2) - zGrid(1); 
        
        dtMaxCFL = 0.5 * min([dx^2, dy^2, dz^2]) / (2 * alphaEff);
        dtSim = dtMaxCFL * 0.5; 
        
        [~,acIdxX] = min(abs(xGrid - acX));
        [~,acIdxY] = min(abs(yGrid - acY));
        [~,acIdxZ] = min(abs(zGrid - acZ));

        % Re-init T_field for new animation
        tRoomInit = t0; 
        T = t0 * ones(N, N, N); 
        simTime = 0; 
        timeLbl.Text = sprintf('%.2f', 0); 
        
        roomVolCur = curRoomL * curRoomW * curRoomH;
        airMassCur = rhoAir * roomVolCur;
        roomVolHeatCapInit = airMassCur * cpAir;

        obsTempHist = [];
        obsTimeHist = [];
        plotTempHist(); 

        roomVol = curRoomL * curRoomW * curRoomH; 
        airMass = rhoAir * roomVol; 
        qTotalNeeded = airMass * cpAir * (t0 - tf); 
        qTotalLbl.Text = sprintf('Total Heat to Remove: %.2f MJ', qTotalNeeded / 1e6); 
        
        if qTotalNeeded <= 0 
             coolTimeEstBulk = 0;
             coolTimeLbl.Text = 'Actual Cool Time (FDM): 0.00 h (Already cool)';
        else
            coolTimeEstBulk = qTotalNeeded / (cop * acPower); 
            coolTimeLbl.Text = sprintf('Est. Cool Time (Bulk): %.2f h', coolTimeEstBulk / 3600);
        end
        
        simStepsPerFrame = max(100, round(0.5 / dtSim)); 
        simStepsPerFrame = min(simStepsPerFrame, 20000); 

        fprintf('\n--- Starting Animation ---\n');
        fprintf('dtSim: %.6e s, Steps per Frame: %d\n', dtSim, simStepsPerFrame);
        fprintf('Effective Alpha: %.4e\n', alphaEff); 
        
        stopFlag = false; 

        loopCounter = 0;
        isConverged = false; 

        while ishandle(fig) && ~isConverged && ~stopFlag 
            loopCounter = loopCounter + 1;
            
            for simStep = 1:simStepsPerFrame
                Tnew = T; 
                
                for i = 2:N-1
                    for j = 2:N-1
                        for l = 2:N-1 
                            laplacianT = (T(i+1,j,l) - 2*T(i,j,l) + T(i-1,j,l))/dx^2 + ...
                                          (T(i,j+1,l) - 2*T(i,j,l) + T(i,j-1,l))/dy^2 + ...
                                          (T(i,j,l+1) - 2*T(i,j,l) + T(i,j,l-1))/dz^2;
                            
                            Tnew(i,j,l) = T(i,j,l) + alphaEff * dtSim * laplacianT; 
                        end
                    end
                end
                
                % Boundary conditions
                Tnew(1,:,:)   = Tnew(2,:,:);   
                Tnew(N,:,:)   = Tnew(N-1,:,:); 
                Tnew(:,1,:)   = Tnew(:,2,:);   
                Tnew(:,N,:)   = Tnew(:,N-1,:); 
                Tnew(:,:,1)   = Tnew(:,:,2);   
                Tnew(:,:,N)   = Tnew(:,:,N-1); 
                
                % AC outlet
                Tnew(acIdxX, acIdxY, acIdxZ) = tf;
                
                T = Tnew; 

                simTime = simTime + dtSim; 
                
                if ~isempty(obsPtIdx)
                    if all(obsPtIdx >= 1) && all(obsPtIdx <= N)
                        obsTempHist(end+1) = T(obsPtIdx(1), obsPtIdx(2), obsPtIdx(3));
                        obsTimeHist(end+1) = simTime;
                    else
                        warning('Obs point indices out of bounds. Clearing selection.');
                        obsPtIdx = []; 
                        obsTempHist = [];
                        obsTimeHist = [];
                    end
                end

                if mod(simStep, max(1, round(simStepsPerFrame/10))) == 0 || simStep == simStepsPerFrame
                    fprintf('    Inner Step %d: T min/max: %.2f / %.2f, Obs T: %.2f\n', ...
                        simStep, min(T(:)), max(T(:)), T(obsPtIdx(1), obsPtIdx(2), obsPtIdx(3)));
                end


                if max(T(:)) <= tf + tempTol && min(T(:)) >= tf - tempTol
                    fprintf('  Converged mid-chunk. T min/max: %.2f / %.2f\n', min(T(:)), max(T(:)));
                    isConverged = true; 
                    break; 
                end
                
                if stopFlag
                    fprintf('  Stopping simulation mid-chunk.\n');
                    break; 
                end
            end 
            
            timeLbl.Text = sprintf('%.2f', simTime / 3600); 
            
            avgT = mean(T(:));
            avgTempLbl.Text = sprintf('Average Temp: %.1f °C', avgT);

            heatRemovedCur = roomVolHeatCapInit * (tRoomInit - avgT);
            heatRemovedLbl.Text = sprintf('Heat Removed: %.2f MJ', heatRemovedCur / 1e6);

            if tRoomInit > tf 
                progressPct = 100 * (tRoomInit - avgT) / (tRoomInit - tf);
                progLbl.Text = sprintf('Progress: %.1f%%', min(100, max(0, progressPct))); 
            else
                progLbl.Text = 'Progress: 100.0% (Already cool)'; 
            end

            qTotalLbl.Text = sprintf('Total Heat to Remove: %.2f MJ', qTotalNeeded / 1e6); 
            
            % Real-time Energy and Cost
            roomVolCur = curRoomL * curRoomW * curRoomH;
            airMassCur = rhoAir * roomVolCur;
            qInitDropJ = airMassCur * cpAir * (tRoomInit - avgT); 
            qGainJ = heatGainRate * simTime; 
            qCoolLoadJ = qInitDropJ + qGainJ; 
            
            elecJ = qCoolLoadJ / cop; 
            elecKwh = elecJ / (3.6e6);
            costCur = elecKwh * elecRate;

            energyLbl.Text = sprintf('Energy Consumed: %.2f kWh', elecKwh);
            costLbl.Text = sprintf('Cost: %.2f Taka', costCur);

            fprintf('  Frame %d (Time: %.2f s): T min/max: %.2f / %.2f, Energy: %.2f kWh (COP=%.1f), Cost: %.2f Taka\n', ...
                loopCounter, simTime, min(T(:)), max(T(:)), elecKwh, cop, costCur);

            cla(mainAx);
            scatter3(mainAx, X(:), Y(:), Z(:), 36, T(:), 'filled');
            mainAx.CLim = [tf, t0]; 
            cb = colorbar(mainAx);
            cb.Label.String = 'Temperature (°C)';
            
            hold(mainAx,'on');
            b = [0 0 0; curRoomL 0 0; curRoomL curRoomW 0; 0 curRoomW 0; 0 0 0];
            plot3(mainAx,b(:,1),b(:,2),b(:,3),'k-','LineWidth',1.5);
            tBox = b + [0 0 curRoomH];
            plot3(mainAx,tBox(:,1),tBox(:,2),tBox(:,3),'k-','LineWidth',1.5);
            for i=1:4
                plot3(mainAx,[b(i,1) tBox(i,1)],[b(i,2) tBox(i,2)],[b(i,3) tBox(i,3)],...
                      'k-','LineWidth',1.5);
            end
            plot3(mainAx, xGrid(acIdxY ), yGrid(acIdxX), zGrid(acIdxZ), 'ro', 'MarkerSize', 10, 'LineWidth', 2, 'DisplayName', 'AC Outlet');
            
            if ~isempty(obsPtIdx)
                if all(obsPtIdx >= 1) && all(obsPtIdx <= N)
                    plot3(mainAx, xGrid(obsPtIdx(1)), ...
                              yGrid(obsPtIdx(2)), ...
                              zGrid(obsPtIdx(3)), ...
                              'go', 'MarkerSize', 12, 'LineWidth', 2, 'DisplayName', 'Obs Point');
                end
            end
            hold(mainAx,'off');
            
            titleText = sprintf('t = %.2f h (simulating)', simTime / 3600);
            title(mainAx, titleText);

            axis(mainAx,'equal','tight');
            drawnow limitrate; 

            plotTempHist();
        end 
        
        if ishandle(fig) 
            timeLbl.Text = sprintf('%.2f', simTime / 3600); 
            
            avgT = mean(T(:));
            avgTempLbl.Text = sprintf('Average Temp: %.1f °C', avgT);

            heatRemovedCur = roomVolHeatCapInit * (tRoomInit - avgT);
            heatRemovedLbl.Text = sprintf('Heat Removed: %.2f MJ', heatRemovedCur / 1e6);

            % Final Energy and Cost
            roomVolFinal = curRoomL * curRoomW * curRoomH;
            airMassFinal = rhoAir * roomVolFinal;
            qInitDropJFinal = airMassFinal * cpAir * (tRoomInit - avgT); 
            qGainJFinal = heatGainRate * simTime; 
            qCoolLoadJFinal = qInitDropJFinal + qGainJFinal;
            
            elecJFinal = qCoolLoadJFinal / cop; 
            elecKwhFinal = elecJFinal / (3.6e6);
            costFinal = elecKwhFinal * elecRate;

            energyLbl.Text = sprintf('Energy Consumed: %.2f kWh', elecKwhFinal);
            costLbl.Text = sprintf('Cost: %.2f Taka', costFinal);


            if isConverged 
                progLbl.Text = sprintf('Progress: 100.0%% (Converged)'); 
                qTotalLbl.Text = sprintf('Total Heat Removed: %.2f MJ', qTotalNeeded / 1e6); 
                coolTimeLbl.Text = sprintf('Actual Cool Time (FDM): %.2f h', simTime / 3600);
                title(mainAx,sprintf('Simulation Converged at t = %.2f h', simTime / 3600));
            elseif stopFlag 
                progLbl.Text = sprintf('Progress: %.1f%% (Stopped)', min(100, max(0, 100 * (tRoomInit - avgT) / (tRoomInit - tf))));
                qTotalLbl.Text = sprintf('Total Heat to Remove: %.2f MJ', qTotalNeeded / 1e6); 
                coolTimeLbl.Text = sprintf('Stopped at: %.2f h', simTime / 3600);
                title(mainAx,sprintf('Simulation Stopped at t = %.2f h', simTime / 3600));
            else 
                progLbl.Text = 'Progress: Error/Unknown State';
            end
            
            cla(mainAx);
            scatter3(mainAx, X(:), Y(:), Z(:), 36, T(:), 'filled');
            mainAx.CLim = [tf, t0]; 
            cb = colorbar(mainAx);
            cb.Label.String = 'Temperature (°C)';
            hold(mainAx,'on');
            b = [0 0 0; curRoomL 0 0; curRoomL curRoomW 0; 0 curRoomW 0; 0 0 0];
            plot3(mainAx,b(:,1),b(:,2),b(:,3),'k-','LineWidth',1.5);
            tBox = b + [0 0 curRoomH];
            plot3(mainAx,tBox(:,1),tBox(:,2),tBox(:,3),'k-','LineWidth',1.5);
            for i=1:4
                plot3(mainAx,[b(i,1) tBox(i,1)],[b(i,2) tBox(i,2)],[b(i,3) tBox(i,3)],...
                      'k-','LineWidth',1.5);
            end
            plot3(mainAx, xGrid(acIdxY), yGrid(acIdxX), zGrid(acIdxZ), 'ro', 'MarkerSize', 10, 'LineWidth', 2, 'DisplayName', 'AC Outlet');
            
            if ~isempty(obsPtIdx)
                if all(obsPtIdx >= 1) && all(obsPtIdx <= N)
                    plot3(mainAx, xGrid(obsPtIdx(1)), ...
                              yGrid(obsPtIdx(2)), ...
                              zGrid(obsPtIdx(3)), ...
                              'go', 'MarkerSize', 12, 'LineWidth', 2, 'DisplayName', 'Obs Point');
                end
            end
            hold(mainAx,'off');
            axis(mainAx,'equal','tight');
            drawnow;

            updateBtn.Enable = 'on';
            animateBtn.Enable = 'on';
            stopSimBtn.Enable = 'off'; 
        end
    end
end
