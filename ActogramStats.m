function abc = ActogramStats(varargin)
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

FlyGroups = ones(2,numel(unique(Genotypes)));
FlyGroups(1,2:end) = (find(diff(Genotypes))/trajDur)'+1;
FlyGroups(2,1:end-1) = (find(diff(Genotypes))/trajDur)';
FlyGroups(2,end) = numel(Genotypes)/trajDur;

% stat time ranges - Baseline, Ramp, HT
T_rng{1} = [30:150];
T_rng{2} = [210:270];
T_rng{3} = [270:400];

for i = 1:numel(GenotypeNames)
    for j = 1:numel(T_rng)
        ClassifyData = Allclassify(FlyGroups(1,i):FlyGroups(2,i),T_rng{j});
        isWalking = (ClassifyData == 2);
        isUnc = (ClassifyData==3);
        isIm = (ClassifyData==4);

        propWalking = sum(isWalking,2)./numel(T_rng{j});
        propUnc = sum(isUnc,2)./numel(T_rng{j});
        propIm = sum(isIm,2)./numel(T_rng{j});

        dWalking = diff(isWalking,[],2);
        dUnc = diff(isUnc,[],2);
        dIm = diff(isIm,[],2);

        nWalking = ceil(sum(abs(dWalking),2)/2);
        nUnc = ceil(sum(abs(dUnc),2)/2);
        nIm = ceil(sum(abs(dIm),2)/2);

        rWalking = nWalking./numel(T_rng{j});
        rUnc = nUnc./numel(T_rng{j});
        rIm = nIm./numel(T_rng{j});

        Stats(i,j).propWalking = propWalking;
        Stats(i,j).propUnc = propUnc;
        Stats(i,j).propIm = propIm;

        Stats(i,j).rWalking = rWalking;
        Stats(i,j).rUnc = rUnc;
        Stats(i,j).rIm = rIm;

        if j>1
            Stats(i,j).allImTimes = zeros(3,0);
            for k = 1:size(ClassifyData,1)
                ImStart = find(diff(isIm(k,:))==1);
                ImEnd = find(diff(isIm(k,:))==-1);

                if numel(ImEnd)<numel(ImStart)
                    ImEnd = [ImEnd,size(isIm,2)];
                end

                if numel(ImStart)<numel(ImEnd)
                    ImStart = [1,ImStart];
                end
                if ~isempty(ImStart) || ~isempty(ImEnd)
                    if ImEnd(end)<ImStart(end)
                        ImEnd = [ImEnd,size(isIm,2)];
                    end
                    if ImEnd(1)<ImStart(1)
                        ImStart = [1,ImStart];
                    end
                end

                ImStart = ImStart+T_rng{j}(1);
                ImEnd = ImEnd+T_rng{j}(1);

                Stats(i,j).ImEvents(k) = {[ImStart;ImEnd;ImEnd-ImStart]};
                Stats(i,j).allImTimes = [Stats(i,j).allImTimes , [ImStart;ImEnd;ImEnd-ImStart]]; 
                if ~isempty(Stats(i,j).ImEvents{k})
                    [mv,tempidx] = max(Stats(i,j).ImEvents{k}(3,:));
                    Stats(i,j).T_immob(k) = Stats(i,j).ImEvents{k}(1,tempidx);
                else
                    Stats(i,j).T_immob(k) = nan;
                end

            end

            disp('HT')

        end





    end

end

abc = Stats;

