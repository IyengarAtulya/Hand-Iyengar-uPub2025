%Build 2-s trajectories from  a list of videos.  
% Input: (null) Select cell arrays of filepaths in the workspace, 
% (cell array) Array of file paths.
% Output:   abc- AllTraj - a n x 127 array. 
%               row (n) - nth Trajectory  
%               col (1) - video file index
%               col (2) - input ROI (in video)
%               col (3) - fly number (in video)
%               col (4) - time in video (in seconds)
%               col (5) - theta, angle of fly locomotion
%               col (6-66) - X values of the trajectory
%               col (67 - 127) - Y values of the trajectory
%               ** assumes frame rate: 30 frames / sec
%
%           def - Genotype - a n x 1 numeric array of genotype indexes
%           ghi - GenotypeNames - a cell array index of genotype strings

function [abc, def, ghi] = buildAllTraj(varargin)
if nargin<1
    PotGroup = evalin('base','who');
    SGD = listdlg('ListString',PotGroup,'SelectionMode','multiple');
    GroupData = struct;
    for i = 1:numel(SGD)
        if i==1
            GroupData = evalin('base',PotGroup{SGD(i)});
        else
            GroupData = [GroupData,evalin('base',PotGroup{SGD(i)})];

        end
    end
else 
    GroupData = varargin{1};
    
end
% select path
defaultPath = ['R:\Victoria Hand\Video Tracking Raw'];
SelNewPathQ=questdlg([{'Current Path is '};{defaultPath};{'Keep or Select New Path'}],'.wtf file path','Keep','Select New','Keep');
if SelNewPathQ == 'Keep'
    PATH = defaultPath;
else
    PATH = uigetdir;
end


%GroupList
for i = 1:numel(GroupData)
    GroupInfo{i} = strjoin(GroupData(i).info,', ');
end
SelGroup = listdlg('ListString',GroupInfo);

%
AllTraj = zeros(0,127);
Genotype = zeros(0,1);
%BuildTrajectories
for i = 1:numel(SelGroup)
    disp(['#', num2str(i),' - ',GroupInfo{SelGroup(i)}]);
    SG_traj = trajAnalysis(GroupData(SelGroup(i)),PATH);
    SG_num = i*ones(size(SG_traj,1),1);
    GenotypeNames(i) = GroupInfo(SelGroup(i));
    Genotype = [Genotype;SG_num];
    AllTraj = [AllTraj;SG_traj];
end

abc = AllTraj;
def = Genotype;
ghi = GenotypeNames;
