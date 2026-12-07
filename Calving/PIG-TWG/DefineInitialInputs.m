

function [UserVar,CtrlVar,MeshBoundaryCoordinates]=DefineInitialInputs(UserVar,CtrlVar)

%                       -side of a perfect square of equal area-
% 30km = 14km                        9.806 km
% 20km = 9.3km                       6.559 km
% 10km = 4.6km                       3.28  km
%  5km = 2.3km                       1.64  km
% 2.5km = 1.16km                     0.821 km

%% Beside DefineInitialInputs.m, when submitting and plotting runs, these are the key files I use:
%
%   DefineRunString.m                 % the RunString variable defines key aspects of the numerical runs/experiments
%
%   driverISMIP6.m                    % To run the experiment (yes this is an unfortunate name as it has nothing to do with ISMIP)
%
%   PlotForwardAssimilation.m         % Produces several plots of outputs over time
%
%   driverReadPlotSequenceOfResultFiles2.m   % Creates a plot of elevation changes, sea-level rise, and a longitudinal  profile up Thwaites
%
%   PlotForwardComparision.m           % Compares output of two runs, produces velocity plots and velocity differences and sea-level rise over time
%
%   driverCollectDataOverRuns.m
%
% Note: Do the runs on the office machine! The output files are kept locally on driver D:\Runs\Calving\PIG-TWG
%
%%
%
% 2026 November: Starting yet again! First thing is to update to reflect changes in Ua
%
%
%%



if ~isfield(UserVar,"RunType") || isempty(UserVar.RunType)

    error(" input needed ")

end


%%

UserVar=FileDirectories(UserVar) ;

UserVar.Region="PIG-TWG" ; "PIG" ; % "PIG-TWG" ;
UserVar.DefineOutputs="-ubvb-LSF-h-dhdt-speed-save-AC-";
%% Parse UserVar

[CtrlVar,UserVar]=ParseRunTypeString(CtrlVar,UserVar) ;

%%

[CtrlVar,UserVar]=FindAndCreateInterpolants(CtrlVar,UserVar) ;


%% Data input files
% This run requires some additional input files. They are too big to be kept on Github so you
% will have to get those separately.
%
% You can get these files on OneDrive using the link:
%
%   https://livenorthumbriaac-my.sharepoint.co
% m/:f:/g/personal/hilmar_gudmundsson_northumbria_ac_uk/EgrEImnkQuJNmf1GEB80VbwB1hgKNnRMscUitVpBrghjRg?e=yMZEOs
%
% Put the OneDrive folder `Interpolants' into you directory so that it can be reached as ../Interpolants with respect to you rundirectory.
%


UserVar.MeshBoundaryCoordinatesFile='../../../Interpolants/MeshBoundaryCoordinatesForAntarcticaBasedOnBedmachine';
load(UserVar.MeshBoundaryCoordinatesFile,"Boundary") ; UserVar.BedMachineBoundary=Boundary;
UserVar.DistanceBetweenPointsAlongBoundary=5e3 ;

if ~isfile(UserVar.GeometryInterpolant) || ~isfile(UserVar.SurfaceVelocityInterpolant)

    fprintf('\n This run requires the additional input files: \n %s \n %s  \n \n',UserVar.GeometryInterpolant,UserVar.SurfaceVelocityInterpolant)
    fprintf('You can download these file from : https://livenorthumbriaac-my.sharepoint.com/:f:/g/personal/hilmar_gudmundsson_northumbria_ac_uk/EgrEImnkQuJNmf1GEB80VbwBF0SQnJdXtucDHKtPnv7G9Q?e=5aLX7T \n')
end

%% Files with or for inversion products

% UserVar.AFile and UserVAr.CFile defined in ParseRunTypeString






%% Times, time steps, output interval

% time and TotalTime already extracted from UserVar.RunType
CtrlVar.DefineOutputsDt=10;
CtrlVar.dt=1e-3;



%%





%% UserVar.RunType

if CtrlVar.InverseRun


    UserVar.DefineOutputs="-"; %



    CtrlVar.Inverse.InfoLevel=1;
    CtrlVar.InfoLevelNonLinIt=0;  CtrlVar.InfoLevel=0;


    UserVar.Slipperiness.ReadFromFile=1;
    UserVar.AGlen.ReadFromFile=1;

    CtrlVar.ReadInitialMesh=1;

    CtrlVar.AdaptMesh=0;


    CtrlVar.Inverse.Iterations=UserVar.Inverse.Iterations;



    CtrlVar.Inverse.InvertFor="-logA-logC-" ; % {'C','logC','AGlen','logAGlen'}
    CtrlVar.Inverse.Regularize.Field=CtrlVar.Inverse.InvertFor;


    CtrlVar.NameOfFileForSavingSlipperinessEstimate= UserVar.CFile;
    CtrlVar.NameOfFileForSavingAGlenEstimate= UserVar.AFile;



elseif  CtrlVar.TimeDependentRun

    CtrlVar.InverseRun=0;
    CtrlVar.TimeDependentRun=1;

    CtrlVar.InfoLevelNonLinIt=1;
    UserVar.Slipperiness.ReadFromFile=1;
    UserVar.AGlen.ReadFromFile=1;

    CtrlVar.AdaptMesh=0;
    CtrlVar.TotalNumberOfForwardRunSteps=inf;
    %CtrlVar.LevelSetMethod=0;

elseif contains(UserVar.RunType,"Forward-Diagnostic")

    CtrlVar.InverseRun=0;
    CtrlVar.TimeDependentRun=0;

    CtrlVar.InfoLevelNonLinIt=1;
    UserVar.Slipperiness.ReadFromFile=1;
    UserVar.AGlen.ReadFromFile=1;
    CtrlVar.ReadInitialMesh=1;
    CtrlVar.AdaptMesh=0;

elseif contains(UserVar.RunType,"GenerateMesh")

    CtrlVar.TimeDependentRun=0;  % {0|1} if true (i.e. set to 1) then the run is a forward transient one, if not
    CtrlVar.InverseRun=0;

    CtrlVar.ReadInitialMesh=0;
    CtrlVar.MeshGenerator="mesh2d" ; % "mesh2d" ; % 'mesh2d';

    CtrlVar.OnlyMeshDomainAndThenStop=0;
    CtrlVar.AdaptMeshAndThenStop=1;

    UserVar.Slipperiness.ReadFromFile=1;
    UserVar.AGlen.ReadFromFile=1;
    CtrlVar.TotalNumberOfForwardRunSteps=1;

    if contains(UserVar.RunType,"-AM-")
        CtrlVar.AdaptMesh=1;
        CtrlVar.AdaptMeshMaxIterations=5;
        CtrlVar.MeshRefinementMethod='explicit:global';
    else
        CtrlVar.AdaptMesh=0;
    end


    CtrlVar.MeshAdapt.CFrange=[5*CtrlVar.MeshSize   CtrlVar.MeshSize/2 ; ...
        2*CtrlVar.MeshSize   CtrlVar.MeshSize/5 ; ...
        CtrlVar.MeshSize   CtrlVar.MeshSize/10 ];



    CtrlVar.AdaptMeshInitial=1  ;       % remesh in first iteration (Itime=1)  even if mod(Itime,CtrlVar.AdaptMeshRunStepInterval)~=0.


    CtrlVar.InfoLevelAdaptiveMeshing=1;



    CtrlVar.SaveInitialMeshFileName=...
        "NewMeshFile"...
        +num2str(CtrlVar.MeshSizeMax/1000) ...
        +"km-"...  ; %%            +CtrlVar.MeshGenerator ...
        +UserVar.Region ;

else

    error("case not found")


end


%% Plotting
CtrlVar.doplots=1;
CtrlVar.PlotMesh=0;
CtrlVar.PlotBCs=0 ;
CtrlVar.PlotXYscale=1000;
CtrlVar.doAdaptMeshPlots=5;
CtrlVar.PlotsXaxisLabel="xps (km)";
CtrlVar.PlotsYaxisLabel="yps (km)";
%% Meshing

CtrlVar.SaveInitialMeshFileName="MeshFile";
CtrlVar.ReadInitialMeshFileName=...
    UserVar.MeshFileDirectory...
    +"MeshFile"...
    +num2str(UserVar.MeshResolution/1000) ...
    +"km-"...  ; %%            +CtrlVar.MeshGenerator ...
    +UserVar.Region ;


CtrlVar.ReadInitialMeshFileName=replace(CtrlVar.ReadInitialMeshFileName,".","k");
MeshBoundaryCoordinates=CreateMeshBoundaryCoordinatesForPIGandTWG(UserVar,CtrlVar);







%%
if batchStartupOptionUsed
    CtrlVar.doplots=0;   % disable plotting if running as batch
    fprintf("disabling plotting as this is a batch job\n")
    if contains(UserVar.DefineOutputs,"save")
        UserVar.DefineOutputs="-save-";  % disable plotting in DefineOutputs as well
    end
end

%%  Run files, names of run files etc.

CtrlVar.SaveInitialMeshFileName=[] ; % Do not create a new initial mesh file each time




CtrlVar.ReadInitialMeshFileName=replace(CtrlVar.ReadInitialMeshFileName,".","k");
if ~isempty(CtrlVar.SaveInitialMeshFileName)
    CtrlVar.SaveInitialMeshFileName=replace(CtrlVar.SaveInitialMeshFileName,".","k");
end





%% If an inverse run, make it a restart run if corresponding restart files already exists



if CtrlVar.InverseRun

    if isfile(CtrlVar.Inverse.NameOfRestartInputFile)
        fprintf("Inverse restart file found. \n")
        fprintf("Inverse restart file to read: %s \n",CtrlVar.Inverse.NameOfRestartInputFile)
        CtrlVar.Restart=1;
    else
        CtrlVar.Restart=0;
        fprintf("No INVERSE restart file found. Starting a new INVERSE run. \n")
    end
else

    if isfield(UserVar.Assimilation,"tEnd") && CtrlVar.time < UserVar.Assimilation.tEnd

        fprintf("The start model time (t=%f)  of this forward run is within the assimilation period (from t=%f to t=%f) \n",CtrlVar.time,UserVar.Assimilation.tStart,UserVar.Assimilation.tEnd)
        fprintf(" Therefore this can not be a forward restart run.\n")
        CtrlVar.Restart=0;

    else

        fprintf("The start model time (t=%f)  of this forward run is after the assimilation period (from t=%f to t=%f) \n",CtrlVar.time,UserVar.Assimilation.tStart,UserVar.Assimilation.tEnd)

        if UserVar.RestartRunAfterAssimilation
            fprintf("This will now be a restart run, provided a restart file is found.\n")

            if isfile(CtrlVar.NameOfRestartFiletoRead)


                CtrlVar.Restart=1;
                fprintf("Forward restart file found. Starting a restart run. \n")
                fprintf("Forward restart file to read %s :\n",CtrlVar.NameOfRestartFiletoRead)

            else
                CtrlVar.Restart=0;
                fprintf("No FORWARD restart file found. Starting a new FORWARD run. \n")
            end
        else
            CtrlVar.Restart=0;
            fprintf("FORWARD restart run option was disabled. Starting a new FORWARD run just after the data asimilation period. \n")
        end
    end
end



% The option UserVar.InitialInversion ("new", "restart" or "skip") only applies to the very first inversion at the start of the
% assimilation period. This inversion is identified by being an inverse run without from/to times in the RunType.
% All other runs are unaffected, so the option does not need to be reset after the initial inversion.

IsInitialInversion=CtrlVar.InverseRun && isnan(UserVar.from);

if IsInitialInversion

    if ~isfield(UserVar,"InitialInversion")
        UserVar.InitialInversion="restart";   % restart if an inverse restart file exists, otherwise new
    end

    switch UserVar.InitialInversion

        case "new"

            CtrlVar.Restart=0;
            fprintf("Initial inversion: starting a NEW inversion from the FA/FC files (UserVar.InitialInversion=""new""). \n")

        case "restart"

            if CtrlVar.Restart
                fprintf("Initial inversion: continuing from the inverse restart file (UserVar.InitialInversion=""restart""). \n")
            else
                fprintf("Initial inversion: UserVar.InitialInversion=""restart"", but no inverse restart file found. Starting a NEW inversion from the FA/FC files. \n")
            end

        case "skip"

            error("DefineInitialInputs:InitialInversion","Initial inverse run requested, but UserVar.InitialInversion=""skip"". ")

        otherwise

            error("DefineInitialInputs:InitialInversion","UserVar.InitialInversion must be ""new"", ""restart"" or ""skip"". ")

    end

elseif CtrlVar.InverseRun && CtrlVar.Restart

    fprintf("Starting an inverse restart run. \n")

end


if contains(UserVar.RunType,"GenerateMesh")
    CtrlVar.Restart=0;
    CtrlVar.ReadInitialMesh=0;
elseif CtrlVar.Restart
    CtrlVar.ReadInitialMesh=0;
else
    CtrlVar.ReadInitialMesh=1;
end


CtrlVar.WriteRestartFileInterval=1000;


CtrlVar.UpdateBoundaryConditionsAtEachTimeStep=true;

%% Thickness Constraints
CtrlVar.ThickMin=0.2 ;
CtrlVar.ThicknessConstraints=1;
CtrlVar.InfoLevelThickMin=1;



%%
CtrlVar.LevelSetMethodAutomaticallyDeactivateElements=0;

CtrlVar.Inverse.MinimisationMethod="-UaOptimisation-HessianVectorBased-"  ;
CtrlVar.Inverse.HVP.Type="-full-";  % Full Hessian in the Hessian-vector products, rather than the Gauss-Newton approximation (Ua default).
                                    % For these runs the Gauss-Newton inversions stall (trust region stuck, rho~0.4-0.6) before
                                    % converging, whereas with the full Hessian they converge fully (tested Dec 2026, 10 km, m=3 and m=7).

CtrlVar.MassBalanceGeometryFeedback=3;   % mass balance updated in the Newton iterations (with the current thickness), and da/dh included in the Jacobian.
% (7 Dec 2026) Basal melt due to frictional heating, calculated by Ua (previously in DefineMassBalance.m): included in the uvh solver
% with its exact derivatives (also in the compiled uvh kernel), and in the inverse problem with dh/dt data. Ice-equivalent melt; nodal
% values in F.aw. Defaults: LatentHeat=3.34e5 J/kg, StressToPa=1000 (stresses in kPa), Fraction=1.
CtrlVar.BasalFrictionalMelt.isOn=true;
                                         % Without it (0, the Ua default) the mass balance is evaluated once per time step, on the geometry at
                                         % the start of the step (explicit in a). Tested Dec 2026: no cost, and with the steep lASE3 melt it avoids
                                         % failed uvh solves and time-step reductions at dt=2.

CtrlVar.GroundingLineTransition.Rescue.MaxIncreases=1;   % (4 Dec 2026) if a uvh solve does not converge, widen the grounding-line transition only once (Ua default 5)
                                                         % and then reduce the time step. In the 5 km lASE3 runs further widenings did not help, whereas
                                                         % reducing dt did; the successful widenings needed only one attempt.

CtrlVar.PlotWaitBar=false;

%% use pardiso solver and compiled
CtrlVar.LinearSolver.Type="PARDISO";   % "MATLAB": decomposition/mldivide (UMFPACK), or "PARDISO": Intel oneMKL PARDISO through

CtrlVar.uvMatrixAssembly.CompiledKernel=true;
CtrlVar.uvhMatrixAssembly.CompiledKernel=true;
CtrlVar.hMatrixAssembly.CompiledKernel=true; 
CtrlVar.InverseMatrixAssembly.CompiledKernel=true;

CtrlVar.Parallel.uvAssembly.spmd.isOn=false; % the compiled assembly is parallel already
CtrlVar.Parallel.uvhAssembly.spmd.isOn=false;

end

