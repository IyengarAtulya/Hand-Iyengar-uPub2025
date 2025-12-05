function abc = ActogramRaster(varargin)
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
if nargin > 4 & isnumeric(varargin{5})
       cmap = varargin{5};
else
    cmap =  [1,1,1 ;  0.9 0.9 0.9; 0.4, .45, 0.4; 1,.5,0; 0.5 0 .7];
end
if nargin > 5
    trajDur = varargin{6};
else
    trajDur = 540;
end
nFlies = size(Allclassify,1);

FlyGroups = ones(2,numel(unique(Genotypes)));
FlyGroups(1,2:end) = (find(diff(Genotypes))/trajDur)'+1;
FlyGroups(2,1:end-1) = (find(diff(Genotypes))/trajDur)';
FlyGroups(2,end) = numel(Genotypes)/trajDur;

h = figure;
abc = h;

subplot(8,1,1:7)

imagesc(Allclassify);
hold all;
colormap(cmap);
caxis([0 4]);

if numel(GenotypeNames)>1
    for i = 1:(size(FlyGroups,2)-1)
        line([0 trajDur],[FlyGroups(2,i)+0.5,FlyGroups(2,i)+0.5],'Color','k','LineWidth',2,'LineStyle',':')

    end
end

ylabel('Fly #');
axis([-25 425 -10 nFlies+1+10]);

ax = gca;
ax.YTick = mean(FlyGroups);
ax.YTickLabels = GenotypeNames;

if ~isnan(Temperature)
    try
        subplot(8,1,8)
        area(Temperature,20,'EdgeColor',[0.5 0 0],'LineWidth',2,'FaceColor',[0.75 0 0])
        axis([-25 425 15 42.5])
        ylabel('Temperature (C)')
        xlabel('Time (s)')
    catch
        disp(['temperature subplot not created']);

    end
end

disp('Actogram Created')


    