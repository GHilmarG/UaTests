function [UserVar,C,m,q,muk,V0]=DefineSlipperyDistribution(UserVar,CtrlVar,MUA,F)

persistent FC FCFile FCFileDate


q=3 ; 
muk=0.5 ; 
m=UserVar.m;  % sliding-law exponent, set in ParseRunTypeString.m (default 3)
V0=300;


if ~UserVar.Slipperiness.ReadFromFile
    
    switch CtrlVar.SlidingLaw
      % Rough estimates for reasonable order of magnitude for C
    
    case {"W","Weertman","Tsai","Cornford","Umbi"}
        
        % u=C tau^m
        
        tau=100 ; % units meters, year , kPa
        Speed=100;
        C0=Speed./(tau.^m);
        C=C0;
        
   case {"Joughin"}
  
       % C tau^m = (V/(V+V0))

        tau=100 ; % units meters, year , kPa
        Speed=100;
        
        C0=(Speed/(Speed+V0))    ./(tau.^m);
        C=C0;


    case {"Budd","W-N0"}
        
        % u=C tau^m/N^q
        % N=rho g (h-hf)
        % hf=rhow (S-B)/rho
        % rhow=1030 ; rho=900 ; 
        hf=F.rhow.*(F.S-F.B)./F.rho;
        hf(hf<eps)=0;
        Dh=F.h-hf; Dh(Dh<eps)=0;
        g=9.81/1000;
        N=F.rho.*F.g.*Dh;

        
        Speed=100;
        tau=100+zeros(MUA.Nnodes,1) ; 
        C0=N.^q.*Speed./(tau.^m);
        C=C0 ; 
    
        otherwise

            error(' case not found')

    end


else



    % (3 Dec 2026) This is called at every run step (GetSlipperyDistribution/GetAGlenDistribution in Ua2D.m). On the Google Drive
    % streaming drive a file can momentarily appear to be missing. If the same file is already loaded, the interpolant in memory is
    % then used; if not, up to 5 further attempts are made (10 s apart) before stopping with an error.
    InMemory=~isempty(FC) && ~isempty(FCFile) && FCFile==UserVar.FCFile ;
    FileInfo=dir(UserVar.FCFile);
    if isempty(FileInfo) && ~InMemory
        for iTry=1:5
            pause(10)
            FileInfo=dir(UserVar.FCFile);
            if ~isempty(FileInfo)
                break
            end
        end
    end

    % Reload if nothing is in memory, if the file name has changed, or if the file has been
    % overwritten since it was loaded (FindAndCreateInterpolants rewrites FC files under the same name)
    if isempty(FileInfo)
        if InMemory
            fprintf('DefineSlipperyDistribution: file %s not accessible at the moment, using the interpolant already in memory.\n',UserVar.FCFile)
        else
            fprintf('DefineSlipperyDistribution: file not found, was expecting: %-s \n',UserVar.FCFile)
            error("DefineSlipperyDistribution:FileNotFound","Required input file not found")
        end
    elseif ~InMemory || FileInfo.datenum~=FCFileDate

        fprintf('DefineSlipperyDistribution: loading file: %-s \n',UserVar.FCFile)
        load(UserVar.FCFile,'FC')
        FCFile=UserVar.FCFile;
        FCFileDate=FileInfo.datenum;

    end


    C=FC(MUA.coordinates(:,1),MUA.coordinates(:,2));
    m=UserVar.m;

    % Testing
    % if contains(UserVar.RunType,"-Clim-")
    %
    %     CminFloating=1e-2;
    %     I=F.GF.node<0.5 & C < CminFloating ;
    %
    %     C(I)=CminFloating;
    %
    % end



end
