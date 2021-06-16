SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RunJobMainDB_LSBackup] 

AS
BEGIN
	SET NOCOUNT ON;

	EXEC msdb.dbo.sp_start_job @job_name = 'LSBackup_CRM',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSBackup_CRM_Doc',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSBackup_CRM_Log',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSBackup_Rollex_Acct',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSBackup_RollsMary',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSBackup_RollsMary_Doc',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSBackup_RollsMary_Sync',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSBackup_SUNERP',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSBackup_SUNERP_Doc',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSBackup_SUNERP_Log',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSBackup_SUNERP_Warehouse',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
END

GO
