SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[EnableMainDB_LSBackup] 
--    EXEC [util].[RecalSequences] @pTableName = 'eChipTran,eIOUTran'
(
	@pIsEnable		TINYINT = 0 -- 0 = Disable , 1 =Enable
)
AS
BEGIN
	SET NOCOUNT ON;

	EXEC msdb.dbo.sp_update_job @job_name = 'LSBackup_CRM', @enabled = @pIsEnable 
	
	EXEC msdb.dbo.sp_update_job @job_name = 'LSBackup_CRM_Doc', @enabled = @pIsEnable 
	
	EXEC msdb.dbo.sp_update_job @job_name = 'LSBackup_CRM_Log', @enabled = @pIsEnable 
	
	EXEC msdb.dbo.sp_update_job @job_name = 'LSBackup_Rollex_Acct', @enabled = @pIsEnable 
	
	EXEC msdb.dbo.sp_update_job @job_name = 'LSBackup_RollsMary', @enabled = @pIsEnable
	
	EXEC msdb.dbo.sp_update_job @job_name = 'LSBackup_RollsMary_Doc', @enabled = @pIsEnable
	
	EXEC msdb.dbo.sp_update_job @job_name = 'LSBackup_RollsMary_Sync', @enabled = @pIsEnable
	
	EXEC msdb.dbo.sp_update_job @job_name = 'LSBackup_SUNERP', @enabled = @pIsEnable
	
	EXEC msdb.dbo.sp_update_job @job_name = 'LSBackup_SUNERP_Doc', @enabled = @pIsEnable
	
	EXEC msdb.dbo.sp_update_job @job_name = 'LSBackup_SUNERP_Log', @enabled = @pIsEnable
	
	EXEC msdb.dbo.sp_update_job @job_name = 'LSBackup_SUNERP_Warehouse', @enabled = @pIsEnable

END

GO
