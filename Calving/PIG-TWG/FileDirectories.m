function UserVar=FileDirectories(UserVar)


% Set output files directory depending on which machine the code is running


[~,hostname]=system('hostname') ;

if contains(hostname,"DESKTOP-G5TCRTD")  % office Dell

 

    UserVar.ResultsFileDirectory="F:\GoogleDriveStreamingOfficeDell\My Drive\Runs\Calving\PIG-TWG\ResultsFiles\";
    UserVar.InverseRestartFileDirectory="F:\GoogleDriveStreamingOfficeDell\My Drive\Runs\Calving\PIG-TWG\InverseRestartFiles\";
    UserVar.InversionFileDirectory="F:\GoogleDriveStreamingOfficeDell\My Drive\Runs\Calving\PIG-TWG\InversionFiles\";
    UserVar.MeshFileDirectory="F:\GoogleDriveStreamingOfficeDell\My Drive\Runs\Calving\PIG-TWG\MeshFiles\";
    UserVar.ForwardRestartFileDirectory="F:\GoogleDriveStreamingOfficeDell\My Drive\Runs\Calving\PIG-TWG\RestartFiles\";
    UserVar.VideoFileDirectory="F:\GoogleDriveStreamingOfficeDell\My Drive\Runs\Calving\PIG-TWG\Videos\";
    UserVar.Interpolants="F:\GoogleDriveStreamingOfficeDell\My Drive\Interpolants\";

    UserVar.ISMIP6Directory="F:\GoogleDriveStreamingOfficeDell\My Drive\ISMIP6-Forcings\";

elseif contains(hostname,"DESKTOP-BU2IHIR")   % home

  
    
    UserVar.ResultsFileDirectory="D:\GoogleDriveStreamingHomeHP\My Drive\Runs\Calving\PIG-TWG\ResultsFiles\";
    UserVar.InverseRestartFileDirectory="D:\GoogleDriveStreamingHomeHP\My Drive\Runs\Calving\PIG-TWG\InverseRestartFiles\";
    UserVar.InversionFileDirectory="D:\GoogleDriveStreamingHomeHP\My Drive\Runs\Calving\PIG-TWG\InversionFiles\";
    UserVar.MeshFileDirectory="D:\GoogleDriveStreamingHomeHP\My Drive\Runs\Calving\PIG-TWG\MeshFiles\";
    UserVar.ForwardRestartFileDirectory="D:\GoogleDriveStreamingHomeHP\My Drive\Runs\Calving\PIG-TWG\RestartFiles\";
    UserVar.VideoFileDirectory="D:\GoogleDriveStreamingHomeHP\My Drive\Runs\Calving\PIG-TWG\Videos\";
    UserVar.Interpolants="D:\GoogleDriveStreamingHomeHP\My Drive\Interpolants\";
    
    UserVar.ISMIP6Directory="D:\GoogleDriveStreamingHomeHP\My Drive\ISMIP6-Forcings\";




elseif contains(hostname,"C23000099")   % work office (HP workstation)

    % (3 Dec 2026) Runs on the local disk D: ("UaRuns"), not in the Google Drive folder on E:. On E: the Google Drive client reads and
    % uploads files while they are being written or read, and with several large runs this caused failures (a crash in the HDF5 library
    % while saving a results file, a hanging run, and a momentarily "missing" file). Earlier runs are in
    % E:\GoogleDriveStreamingOfficeHP\My Drive\Runs\Calving\PIG-TWG\ (same subfolders).

    RunDirectory="D:\Runs\Calving\PIG-TWG\";
    UserVar.ResultsFileDirectory=RunDirectory+"ResultsFiles\";
    UserVar.InverseRestartFileDirectory=RunDirectory+"InverseRestartFiles\";
    UserVar.InversionFileDirectory=RunDirectory+"InversionFiles\";
    UserVar.MeshFileDirectory=RunDirectory+"MeshFiles\";
    UserVar.ForwardRestartFileDirectory=RunDirectory+"RestartFiles\";
    UserVar.VideoFileDirectory=RunDirectory+"Videos\";
    UserVar.Interpolants="C:\cygwin64\home\pcnj6\Ua\Interpolants\";

   UserVar.ISMIP6Directory="E:\GoogleDriveStreamingOfficeHP\My Drive\ISMIP6-Forcings\";

elseif contains(hostname,"DESKTOP-014ILS5")   % HP laptop

  % G:\My Drive\Runs\Calving\PIG-TWG
    
    UserVar.ResultsFileDirectory="G:\My Drive\Runs\Calving\PIG-TWG\ResultsFiles\";
    UserVar.InverseRestartFileDirectory="G:\My Drive\Runs\Calving\PIG-TWG\InverseRestartFiles\";
    UserVar.InversionFileDirectory="G:\My Drive\Runs\Calving\PIG-TWG\InversionFiles\";
    UserVar.MeshFileDirectory="G:\My Drive\Runs\Calving\PIG-TWG\MeshFiles\";
    UserVar.ForwardRestartFileDirectory="G:\My Drive\Runs\Calving\PIG-TWG\RestartFiles\";
    UserVar.VideoFileDirectory="G:\My Drive\Runs\Calving\PIG-TWG\Videos\";
    UserVar.Interpolants="G:\My Drive\Interpolants\";
    
    UserVar.ISMIP6Directory="G:\My Drive\ISMIP6-Forcings\";

else
    UserVar.ResultsFileDirectory=pwd+"\ResultsFiles\";
end


end
