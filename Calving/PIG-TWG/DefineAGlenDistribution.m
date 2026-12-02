function [UserVar,AGlen,n]=DefineAGlenDistribution(UserVar,CtrlVar,MUA,F)


persistent FA FAFile FAFileDate


if ~UserVar.AGlen.ReadFromFile


    n=UserVar.n;  % flow-law exponent, set in ParseRunTypeString.m (default 3)
    tauRef=100;   % kPa. AGlenVersusTemp gives A for n=3, convert to n using a reference stress: A_n = A_3 tauRef^(3-n)
    AGlen=AGlenVersusTemp(-10)*tauRef^(3-n);

else

    if ~isfile(UserVar.FAFile)
        fprintf('DefineAGlenDistribution: file not found, was expecting: %-s \n',UserVar.FAFile)
        error("DefineAGlenDistribution:FileNotFound","Required input file not found")
    end

    FileInfo=dir(UserVar.FAFile);

    % Reload if nothing is in memory, if the file name has changed, or if the file has been
    % overwritten since it was loaded (FindAndCreateInterpolants rewrites FA files under the same name)
    if isempty(FA) || isempty(FAFile) || FAFile~=UserVar.FAFile || FileInfo.datenum~=FAFileDate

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
