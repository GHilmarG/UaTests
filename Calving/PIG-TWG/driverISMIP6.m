




function driverISMIP6(RunString)

% Driver for repeated inversions over time. This is done to reduce initial transients
%

if nargin==0 | isempty(RunString)



    RunString=DefineRunString();


end


%% Some additional control variables
UserVar.InverseRestartFile="create the name of inverse restart file from User.RunType";
UserVar.GeometryInterpolant="create the name of inverse restart file from User.RunType";

%% Keep his
%
% Assimilation/relaxation: from t=UserVar.Assimilation.tStart to t=UserVar.Assimilation.tEnd
%
% After assimilation/relaxation is when the actual run starts. So this run goes from
%
%   t=UserVar.Assimilation.tEnd to t=UserVar.RunEndYear
%

% During the actual run, there are no
%
%
UserVar.Assimilation.tStart=2015;
UserVar.Assimilation.tEnd=2020;

UserVar.RunStartYear=UserVar.Assimilation.tEnd ;    % I don't really need this RunStartYear variable,
% and I always must make sure that the RunStartYear
% is that of the end of the assimilation/period

UserVar.RunEndYear=6000;

%% Number of relaxation cycles (forward run of 1 year followed by a re-inversion) in the assimilation phase
%
% Given in the RunString as "-Cyc<N>-", for example "-Cyc0-" (no relaxation cycles: the forward run starts directly after the
% initial inversion at t=tStart) or "-Cyc3-". The end of the assimilation phase, and the start of the forward run, are then
% tEnd=tStart+N. If not given in the RunString, the values set above are used (here tEnd-tStart=5 cycles).
%
% (Do not use a tag starting with -R for this, as -R in the RunString indicates a reversibility experiment.)
%
CycTok=regexp(RunString,"-Cyc(\d+)-","tokens","once");

if ~isempty(CycTok)
    UserVar.Assimilation.nCycles=str2double(CycTok{1});
    UserVar.Assimilation.tEnd=UserVar.Assimilation.tStart+UserVar.Assimilation.nCycles;
    UserVar.RunStartYear=UserVar.Assimilation.tEnd;
else
    UserVar.Assimilation.nCycles=UserVar.Assimilation.tEnd-UserVar.Assimilation.tStart;
end

fprintf("driverISMIP6: %i relaxation cycles, assimilation phase from t=%g to t=%g, forward run from t=%g to t=%g \n",...
    UserVar.Assimilation.nCycles,UserVar.Assimilation.tStart,UserVar.Assimilation.tEnd,UserVar.RunStartYear,UserVar.RunEndYear)


UserVar.Assimilation.is=true;         % This is a flag to do (true) or to bypass (false) the assimilation/relaxation phase done from tStart to tEnd (i.e. here from year 2015 to 2020)
% Bypassing (false) the relaxation phase will only work if the assimilation/relaxation has already been performed previously and all the related files exists.
%
% To bypass the (transient) initialization phase, set this flag to false.
%
% When starting a brand new new experiment, this should be set to true, i.e. UserVar.Assimilation.is=true;   
%
% Bypassing (false) can be used to restart the run from last available restart file. The restart-run option is automatically set
% to true if a restart file is found.
%

UserVar.Inverse.Iterations=200;         % number of inverse iterations in each re-inversion during the assimilation period
UserVar.Inverse.InitialIterations=500; % number of inverse iterations in the initial inversion at t=tStart (see UserVar.InitialInversion).
                                        % If not converged, continue in further batches using UserVar.InitialInversion="restart".


UserVar.InitialInversion="new";   % How to do the very first inversion at the start of the assimilation period (t=tStart):
%   "new"     : new inversion, starting from the FA/FC files. Must be used when starting a brand new experiment.
%   "restart" : continue the initial inversion from its inverse restart file (eg to do further capped batches of iterations).
%               If no inverse restart file is found, a new inversion is started from the FA/FC files.
%   "skip"    : no initial inversion; the assimilation starts directly with the first forward run, using the existing
%               initial inverse restart file and/or FA/FC files.

if ~ismember(UserVar.InitialInversion,["new","restart","skip"])
    error("driverISMIP6:InitialInversion","UserVar.InitialInversion must be ""new"", ""restart"" or ""skip"", not ""%s"". ",UserVar.InitialInversion)
end


UserVar.RestartRunAfterAssimilation=false;  % this controls if the transient forward run, after assimilation period, is a restart run.
                                            % For example if we want to restart the forward run which previously had ended within
                                            % the assimilation period, and also not to redo the assimilation period, we set: 
                                            % UserVar.Assimilation.is=false;  UserVar.RestartRunAfterAssimilation=true;

if UserVar.Assimilation.is &&  UserVar.RestartRunAfterAssimilation
    fprintf("\n\n\n Here the assimilation phase is enabled and the forward run restart option after the assimilation phase is on. \n  ")
    fprintf(" This is a bit odd combination because the forward run might start well after the assimilation period and not use its results. \n \n")
end

if contains(RunString,"-R")  % this is a reversibility experiment

    UserVar.Assimilation.is=false;
    UserVar.InitialInversion="skip";
end

%% -]
%%

% if contains(RunString,"-MRIM6")  % this implies the use of ISMIP6 forcing
%     UserVar.Assimilation.tStart=UserVar.Assimilation.tStart;
%     UserVar.Assimilation.tEnd=UserVar.Assimilation.tEnd;
% end
%



if UserVar.Assimilation.is

    %% 1) Initial inverse run

    if UserVar.InitialInversion~="skip"
        %% First INVERSE run, using UserVar.Inverse.InitialIterations iterations.
        % A modified copy of UserVar is used, so that UserVar.Inverse.Iterations for the re-inversions is not changed.

        UserVarInitial=UserVar;
        UserVarInitial.Inverse.Iterations=UserVar.Inverse.InitialIterations;
        UserVarInitial.RunType="-IR-"+RunString ;

        Ua(UserVarInitial) ;

    end

    %% 2) Relaxation phase
    % Loop over repeated forward and then inverse runs, each forward run is for 1 year, and uses the previous inversion data for A and C
    for itime=UserVar.Assimilation.tStart:UserVar.Assimilation.tEnd-1

        from=itime;
        to=itime+1;

        %% 2a) This is the first transient run, uses geometry from previous inverse run (this will be Bedmachine if from=0)
        % A and C interpolants are created from a inverse restart file, unless existing FA and FC files are found that are newer than the
        % inverse restart file
        UserVar.RunType=sprintf("-FR%ito%i-",from,to)+RunString ;

        Ua(UserVar) ;       % This FORWARD run will go t=from to t=to,


        %CtrlVar.Restart=1; CtrlVar.ForwardTimeIntegration="-uv-h-" ; Ua(UserVar,CtrlVar) ; % if want to force restart


        %% 2b) This is an INVERSE run using geometry based on the previous forward run that ended at time=to, ie the previous forward run

        UserVar.RunType=sprintf("-IR%ito%i-",from,to)+RunString ;
        Ua(UserVar)
       

    end

end
%% 3) Forward run
% Generally, the forward run should continue from after the end of the assimilation/relaxation period.
%
% However, if RunStartYear is set to a value greater or equal to the end of the relaxation period, the run starts at
% the time of the RunStartYear. This assumes that the relaxation phase has already been done, and does not need to tbe done
% again.

from=UserVar.RunStartYear  ;
to=UserVar.RunEndYear;

if UserVar.RunStartYear~=UserVar.Assimilation.tEnd
    error("this is just here to remind me that RunStartYear must be the same as the Assimilation.tEnd ")
end


UserVar.RunType=sprintf("-FR%ito%i-",from,to)+RunString ;

Ua(UserVar) ;       % This FORWARD run will go t=from to t=to,






end
