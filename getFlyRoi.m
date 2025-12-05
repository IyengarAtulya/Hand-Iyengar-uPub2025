%returns fly ROI for each fly in .wtf file
function abc = getFlyRoi(FILENAME)
load(FILENAME,'-mat');
ric=round(InitialCoordinates);
flyroi{1}='ROI';
for j=1:NumberOfFlies
    flyroi{j+1}=num2str(find(squeeze(RegionOfInterest(ric(j,2),ric(j,1),:))));
    froi(j)=find(squeeze(RegionOfInterest(ric(j,2),ric(j,1),:)));
end
abc = froi;