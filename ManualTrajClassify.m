function abc = manualtraj(Traj,TempIdx,varargin)
%Traj a n x 127 matrix of trajectories. Each row is a trajectory, column
%1-5 are index variables, 6 - 66 are X coordinates, 67 - 127 are Y coordinates


h = figure;

if nargin >2
    n = varargin{1};
else
    n = 100;
end

if nargin>3
    TrajFlag = varargin{2};
else
    TrajFlag = zeros(size(Traj,1),2);
end



%%% index frames to manually score
%target = n frames, weighted for periods of increasing temperature

%filtered temperature difference 3-sec running average
fd_TempIdx  = filtfilt(1/3*(ones(1,3)),1,diff(TempIdx));
%scaled such that floor ~ 0, idx ~ n;
sfd_TempIdx = (fd_TempIdx+.119)/((numel(fd_TempIdx)/n)*mean(fd_TempIdx+.119));

%random number sequence same size as number of trajectories
rX = rand(size(sfd_TempIdx));

%index = scaled temp values > corresponding random number value

idx = find(sfd_TempIdx>rX);

%skip previously scored trajectories
idx = idx(~ismember(idx,TrajFlag(:,1)));


disp(size(idx));
rp = randperm(numel(idx));
idx = idx(rp);
figure(h)
annotation('textbox',[0.15 0.78 0.7 0.1],'String',{['<4-Shudderering> , <5-Spinning>, <6-Carrom>'];['<1-No Mvt>, <2-null>, <3-Walking>']},'FontWeight','bold','HorizontalAlignment','center')
i = 1;
while i < numel(idx)
    okflag = 0;
    while okflag~=1
         h = plotTraj(Traj(idx(i),:),h);
        
        figure(h)
        % %idx = randi(size(Traj,1));
        % hold off
        % plot(Traj(idx(i),6:66),Traj(idx(i),67:127),'k.-')
        % hold on
        % plot(Traj(idx(i),6),Traj(idx(i),67),'ro',"MarkerFaceColor",'r')
        % plot(Traj(idx(i),66),Traj(idx(i),127),'go',"MarkerFaceColor",'g')
        % axis([-10 30 -15 20])
        title({[num2str(i),' / ',num2str(numel(idx))];['idx = ',num2str(idx(i))]})
        %annotation('textbox',[0.15 0.78 0.7 0.1],'String',{['     <4-Shudderering> , <5-Spinning>, <6-Carrom>'];['<1-No Mvt>, <2-null>, <3-Walking>']},'FontWeight','bold','HorizontalAlignment','center')
        % roi = drawcircle('Center',[0,0],'Radius',3);
        % roi.FaceAlpha = 0;
        % roi.Color = [.5 .5 .5];
        % drawnow
        disp(idx(i))
        txt = input('ClassifyTrajectory:     ',"s");
        disp(txt)
        if ~isempty(str2num(txt))
        switch str2num(txt)
            case 1
                TXTCASE = 'No Movement';

            case 2
                TXTCASE = 'Null';

            case 3
                TXTCASE = 'Walking';
            
            case 4
                TXTCASE = 'Shudderering';

            case 5
                TXTCASE = 'Spinning';

            case 6
                TXTCASE = 'Carroming';
            
            otherwise
                TXTCASE = 'INVALID INPUT';

        end
        else
            TXTCASE = 'INVALID INPUT';
        end

        OKTXT = questdlg(['Confirm:',TXTCASE],'Confirm Selection','Yes','No','Escape','Yes');
        %oktext = input('Confirm:            ',"s");

        if strcmp(OKTXT,'Yes') & ~strcmp(TXTCASE,'INVALID INPUT')
            okflag = 1;
            TrajFlag(idx(i),2) = str2num(txt);
            TrajFlag(idx(i),1) = idx(i);
        else
            okflag = 0;
        end
        if strcmp(OKTXT,'Escape')
            okflag = 1;
        end
    
        
        
    end
    i = i+1;
    if strcmp(OKTXT,'Escape')
        i = numel(idx)+1;
    end
end
abc = TrajFlag;