function [UserVar,AGlen,n]=DefineAGlenDistribution(UserVar,CtrlVar,MUA,F)


persistent FA FAFile FAFileDate


if ~UserVar.AGlen.ReadFromFile


    n=UserVar.n;  % flow-law exponent, set in ParseRunTypeString.m (default 3)
    tauRef=100;   % kPa. AGlenVersusTemp gives A for n=3, convert to n using a reference stress: A_n = A_3 tauRef^(3-n)
    AGlen=AGlenVersusTemp(-10)*tauRef^(3-n);

else

    % (3 Dec 2026) This is called at every run step (GetSlipperyDistribution/GetAGlenDistribution in Ua2D.m). On the Google Drive
    % streaming drive a file can momentarily appear to be missing. If the same file is already loaded, the interpolant in memory is
    % then used; if not, up to 5 further attempts are made (10 s apart) before stopping with an error.
    InMemory=~isempty(FA) && ~isempty(FAFile) && FAFile==UserVar.FAFile ;
    FileInfo=dir(UserVar.FAFile);
    if isempty(FileInfo) && ~InMemory
        for iTry=1:5
            pause(10)
            FileInfo=dir(UserVar.FAFile);
            if ~isempty(FileInfo)
                break
            end
        end
    end

    % Reload if nothing is in memory, if the file name has changed, or if the file has been
    % overwritten since it was loaded (FindAndCreateInterpolants rewrites FA files under the same name)
    if isempty(FileInfo)
        if InMemory
            fprintf('DefineAGlenDistribution: file %s not accessible at the moment, using the interpolant already in memory.\n',UserVar.FAFile)
        else
            fprintf('DefineAGlenDistribution: file not found, was expecting: %-s \n',UserVar.FAFile)
            error("DefineAGlenDistribution:FileNotFound","Required input file not found")
        end
    elseif ~InMemory || FileInfo.datenum~=FAFileDate

        fprintf('DefineAGlenDistribution: loading file: %-s \n',UserVar.FAFile)
        load(UserVar.FAFile,'FA')
        FAFile=UserVar.FAFile;
        FAFileDate=FileInfo.datenum;

    end

    AGlen=FA(MUA.coordinates(:,1),MUA.coordinates(:,2));

    n=UserVar.n;





end


% 
% if contains(UserVar.RunType,"-Alim-")
% 
%     Box=[ -1616.3      -1491.8      -530.00      -395.07]*1000;
%     In=IsInBox(Box,F.x,F.y) ;
% 
%     AminTWIS=AGlenVersusTemp(-20) ;
% 
%     I= AGlen < AminTWIS & In ;
% 
%     AGlen(I)=AminTWIS;
% 
% end


n=n+zeros(MUA.Nnodes,1);

%% LSF modifications?






end
