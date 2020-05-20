SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RunJob_LogShipDB_LSRestore] 

AS
BEGIN
	SET NOCOUNT ON;

	EXEC msdb.dbo.sp_start_job @job_name = 'LSRestore_10.110.0.11_CRM',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSRestore_10.110.0.11_CRM_Doc',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSRestore_10.110.0.11_CRM_Log',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSRestore_10.110.0.11_Rollex_Acct',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSRestore_10.110.0.11_RollsMary',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSRestore_10.110.0.11_RollsMary_Doc',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSRestore_10.110.0.11_RollsMary_Sync',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSRestore_10.110.0.11_SUNERP',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSRestore_10.110.0.11_SUNERP_Doc',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSRestore_10.110.0.11_SUNERP_Log',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
	EXEC msdb.dbo.sp_start_job @job_name = 'LSRestore_10.110.0.11_SUNERP_Warehouse',    -- sysname
	                           @job_id = NULL,      -- uniqueidentifier
	                           @error_flag = 0,     -- int
	                           @server_name = NULL, -- sysname
	                           @step_name = NULL,   -- sysname
	                           @output_flag = 0     -- int
	
END

GO
