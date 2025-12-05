function abc = ActogramTempStats(varargin)
Allclassify = varargin{1};
if nargin>1
    Genotypes = varargin{2};
else
    Genotypes = ones(size(Allclassify,1),1);
end
if nargin > 2 & iscell(varargin{3})
    GenotypeNames = varargin{3};
else
    for i = 1:numel(unique(Genotypes))
        GenotypeNames{i} = ['Group #',num2str(i)];
    end
end
if nargin > 3 & isnumeric(varargin{4})
    Temperature = varargin{4};
else
    Temperature = nan;
end

trajDur = 540;

nFlies = size(Allclassify,1);

isIM = Allclassify==4;
disUnc = [zeros(size(Allclassify,1),1),[diff(Allclassify==3,[],2)]]>0;

fIM = fliplr(filter(ones(1,6),1,fliplr(isIM),[],2)>0.5).*disUnc;



FlyGroups = ones(2,numel(unique(Genotypes)));
FlyGroups(1,2:end) = (find(diff(Genotypes))/trajDur)'+1;
FlyGroups(2,1:end-1) = (find(diff(Genotypes))/trajDur)';
FlyGroups(2,end) = numel(Genotypes)/trajDur;

%Rounded Temperature
if numel(Temperature)>540
    Temperature = Temperature(2:end);
end

rnd_Temperature = round(Temperature);
u_Temperature = unique(rnd_Temperature);

%time range
T_rng{1} = [180 400];

%loops
for i = 1:numel(u_Temperature)
    inTimeRange = logical(zeros(1,540));
    inTimeRange(T_rng{1}(1):T_rng{1}(2)) = 1;
    T = (rnd_Temperature == u_Temperature(i))&inTimeRange;
    for j = 1:size(FlyGroups,2)
        AC = Allclassify(FlyGroups(1,j):FlyGroups(2,j),T);
        sfIM = fIM(FlyGroups(1,j):FlyGroups(2,j),T);   
        PropPause(j,i) = sum(AC==1,"all")./numel(AC);
        PropWalking(j,i) = sum(AC==2,"all")./numel(AC);
        PropIm (j,i)= sum(AC==4,"all")./numel(AC);
        PropUnc (j,i) = sum(AC==3,"all")./numel(AC);
        PropUncIM (j,i) = sum(sfIM,"all")./numel(sfIM);

        TimeTemp(j,i) = size(AC,2);
        NFlies(j,i) = size(AC,1);

        clear AC;
    end
    clear T;
end

abc.PropPause = PropPause;
abc.PropIm = PropIm;
abc.PropWalking = PropWalking;
abc.PropUnc = PropUnc;
abc.PropUncIM = PropUncIM;
abc.TimeTemp = TimeTemp;
abc.NFlies = NFlies;
abc.u_Temp = u_Temperature;





