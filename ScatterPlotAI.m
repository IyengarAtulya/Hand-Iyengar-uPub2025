function abc=ScatterPlotAI(varargin)
%Varargin 1 - Data
%Varargin 2 - figure/groups
%varargin 3 - range
%vararing 4 - xpos
%vararing 5 - color

%data varargin 1
X=varargin{1};
if iscell(X)
    nbox=numel(X);
else
    nbox=1;
end
% Specify handle
if nargin>1
    if ishandle(varargin{2})
        h=varargin{2};
        figure(h);
    elseif isnumeric(varargin{2}) & ~isempty(varargin{2})
        id=varargin{2};
        grps=unique(varargin{2},'stable');
        nbox=numel(grps);
        xi=X;
        clear X;
        for i=1:nbox
            if isnumeric(xi)
                X{i}=xi(id==i);
            elseif iscell(xi(id(i)))
                X(i)=xi(id==i);
            end
        end
        h=figure;
    else
        h=figure;
    end
else
    h=figure;
end

if nargin>2 & ~isempty(varargin{3})
    range=varargin{3};
else
    range=[-inf inf];
end

xpos = 1:nbox;

if nargin>3
    if numel(varargin{4}) == nbox
        xpos = varargin{4};
    end
end

if nargin>4
    linecolor=[0 0 0];
    boxcolor=[0.5 0.5 0.5];
else
    linecolor=[0 0 0];
    boxcolor=[0.5 0.5 0.5];
end


for i=1:nbox
    
    x=X{i};
    x = reshape(x,1,numel(x));
    %range check
    x(x<range(1))=nan;
    x(x>range(2))=nan;
    X{i}=x;
    clear x
    qstat(i,1)=quantile(X{i},.05);
    qstat(i,2)=quantile(X{i},.25);
    qstat(i,3)=quantile(X{i},.5);
    qstat(i,4)=quantile(X{i},.75);
    qstat(i,5)=quantile(X{i},.95);
    nstat(i)=sum(~isnan(X{i}));
    msdstat(i,1)=mean(X{i},"omitnan");
    msdstat(i,2)=std(X{i},"omitnan");
    msdstat(i,3)=msdstat(i,2)/sqrt(nstat(i));
    if ~isempty(X{i})
        xstat(i,1)=min(X{i},[],"omitnan");
        xstat(i,2)=max(X{i},[],"omitnan");
    else
        xstat(i,1)=nan;
        xstat(i,2)=nan;
    end
    omax=max(xstat(:,2));
    omin=min(xstat(:,1));
end




%bw box width
bw=0.4;
% lw line width
lw=2;
% sp box spacing
sp=1;

hold on;
plotSpread(X,'xValues',xpos+0.15,'distributionColors',{[0.5 0.5 0.5]},'spreadWidth',0.5,'binWidth',0.1)

for i=1:nbox
    xp = xpos(i)-0.15;
%    patch('Faces',[1 2 3 4],'Vertices', [xp-bw qstat(i,2); xp-bw qstat(i,4); xp+bw qstat(i,4); xp+bw qstat(i,2)],'FaceColor',boxcolor,'EdgeColor',linecolor,'LineWidth',0.5*lw);
%    line([xp-bw xp+bw],[qstat(i,3),qstat(i,3)],'LineWidth',2,'Color',linecolor);
%    line([xp xp],[qstat(i,1), qstat(i,2)],'LineWidth',lw,'Color',linecolor);
%    line([xp xp],[qstat(i,4), qstat(i,5)],'LineWidth',lw,'Color',linecolor);
    line([xp xp],[msdstat(i,1)-msdstat(i,3),msdstat(i,1)+msdstat(i,3)],'LineWidth',lw,'Color',linecolor)
    plot(xp,msdstat(i,1),'kd','MarkerSize',6,'MarkerFaceColor','k')
   text(xp-bw,0.05*omax+qstat(i,5),num2str(nstat(i)));
end
axis([min(xpos)-1  max(xpos)+1 floor(omin) ceil(omax)]);
h.CurrentAxes.XTick = xpos;



abc=h;