SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dba].[KillAllProcessOfDB]
	@pDbName nvarchar(60) = 'YourDBName',
	@pStatus VARCHAR(100) = 'SUSPENDED' -- ALL / SUSPENDED / sleeping / RUNNABLE
AS
BEGIN
	Declare @SPID int;

	--get all processes  
	DECLARE @Table TABLE(  
		SPID INT,  
		Status VARCHAR(MAX),  
		LOGIN VARCHAR(MAX),  
		HostName VARCHAR(MAX),  
		BlkBy VARCHAR(MAX),  
		DBName VARCHAR(MAX),  
		Command VARCHAR(MAX),  
		CPUTime INT,  
		DiskIO INT,  
		LastBatch VARCHAR(MAX),  
		ProgramName VARCHAR(MAX),  
		SPID_1 INT,  
		REQUESTID INT  
	);

	INSERT INTO @Table EXEC sp_who2;
	--using cursor to kill all processes  
	DECLARE cur_KillAllProcesses CURSOR FAST_FORWARD FOR  
		Select SPID From @Table WHERE DBName=@pDbName AND (@pStatus = 'ALL' OR Status = @pStatus);
	OPEN cur_KillAllProcesses  

	FETCH NEXT FROM cur_KillAllProcesses INTO @SPID  

	WHILE @@FETCH_STATUS=0 BEGIN  
		--add kill process command  
		Exec('KILL '+ @SPID);
		FETCH NEXT FROM cur_KillAllProcesses INTO @SPID;  

	END  

	CLOSE cur_KillAllProcesses; 
	DEALLOCATE cur_KillAllProcesses;
END
GO
