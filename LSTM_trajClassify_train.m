%% Load Training Dataset
%
% Load Training Trajectory Files. Must have a variable 'TrajFlag' n x 2     (n
% n = # trajectories, col1: 0 or index, col2: scored value (0 - not scored,
% 1 - no movement, 2 - null, 3 - walking, 4 - shuddering, 5 - spinning, 6 -
% carroming)

TrajTrain_FILENAME = "ShuTrainTrajFlag.mat";
load(TrajTrain_FILENAME);


%find scored and not null trajectories
AllTrainSet = find(TrajFlag(:,2)>0 & TrajFlag(:,2)~=2);

%Create a cell array AllTrain, col 1 = idx in AllTrainSet, col 2 score (set categories to remove null,
%col 3 a 2 x 61 array of the trajectory (ch 1 - x , ch 2 - y)
for i =1:numel(AllTrainSet)
    AllTrain{i,1} = AllTrainSet(i);
    if TrajFlag(AllTrainSet(i),2)==1
        AllTrain{i,2} = TrajFlag(AllTrainSet(i),2);
    else
        AllTrain{i,2} = TrajFlag(AllTrainSet(i),2)-1;
    end
    AllTrain{i,3} = [AllTraj(AllTrainSet(i),6:66);AllTraj(AllTrainSet(i),67:127)]';
end

%define class names
classNames = [{'No Movement'},{'Walking'},{'Shudderering'}];

%weight classes according to 1/frequency 
classWeights(1) = sum(TrajFlag(:,2)>0)./(3*sum(TrajFlag(:,2)==1));
classWeights(2) = sum(TrajFlag(:,2)>0)./(3*sum(TrajFlag(:,2)==3));
classWeights(3) = sum(TrajFlag(:,2)>0)./(3*sum(TrajFlag(:,2)==4));

%divide data into 80% training, 20% validation
numObservations = size(AllTrain,1);
[idxTrain,idxTest] = trainingPartition(numObservations,[0.8 0.2]);

%Define training set, validation set, training labels and validation labels
TrainSet = AllTrain(idxTrain,3);
ValidSet = AllTrain(idxTest,3);

TrainLabel = categorical([AllTrain{idxTrain,2}]');
ValidLabel = categorical([AllTrain{idxTest,2}]');

%% Define LSTM 
numHiddenUnits = 180;
numClasses = 3;
numChannels = 2;

layers = [
    sequenceInputLayer(numChannels)
    bilstmLayer(numHiddenUnits,OutputMode="last")
    fullyConnectedLayer(numClasses)
    softmaxLayer];

options = trainingOptions("adam", ...
    MaxEpochs=200, ...
    InitialLearnRate=0.002,...
    GradientThreshold=1, ...
    Shuffle="never", ...
    Plots="training-progress", ...
    Metrics="accuracy", ...
    Verbose=true);

%loss function to weight correct shuddering calls higher"
lossFcn = @(Y,T) crossentropy(Y,T,classWeights, ...
    NormalizationFactor="all-elements", ...
    WeightsFormat="C")*numClasses;


%% Execute LSTM training

%no weight loss fcn option
%net = trainnet(TrainSet,TrainLabel,layers,"crossentropy",options);

%weighted loss fcn option
net = trainnet(TrainSet,TrainLabel,layers,lossFcn,options);

cValidLabel = categorical(classNames(ValidLabel)');
acc = testnet(net,ValidSet,cValidLabel,"accuracy");
scores = minibatchpredict(net,ValidSet);
YTest = scores2label(scores,classNames);
categorical(classNames(ValidLabel)');
cValidLabel = categorical(classNames(ValidLabel)');
figure; conData = confusionchart(cValidLabel,YTest);

SAVENAME = ['LSTMnet_',date,'.mat'];
save(SAVENAME,"AllTrainSet","TrainSet","ValidSet","idxTrain","idxTest","TrainLabel","ValidLabel","YTest", "cValidLabel")
save(SAVENAME,"net","layers","options","lossFcn","numHiddenUnits","numClasses","numChannels","scores","numObservations","conData","-append")
