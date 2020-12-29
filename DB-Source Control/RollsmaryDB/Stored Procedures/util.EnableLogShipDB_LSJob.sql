SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[EnableLogShipDB_LSJob] 
--    EXEC [util].[RecalSequences] @pTableName = 'eChipTran,eIOUTran'
(
	@pIsEnable		TINYINT = 0 -- 0 = Disable , 1 =Enable
)
AS
BEGIN
	SET NOCOUNT ON;

	--
	EXEC msdb.dbo.sp_update_job @job_name = 'LSCopy_10.110.0.11_CRM', @enabled = @pIsEnable 
	
	EXEC msdb.dbo.sp_update_job @job_name = 'LSCopy_10.110.0.11_CRM_Doc', @enabled = @pIsEnable 
	
	EXEC msdb.dbo.sp_update_job @job_name = 'LSCopy_10.110.0.11_CRM_Log', @enabled = @pIsEnable

	EXEC msdb.dbo.sp_update_job @job_name = 'LSCopy_10.110.0.11_Rollex_Acct', @enabled = @pIsEnable 

	EXEC msdb.dbo.sp_update_job @job_name = 'LSCopy_10.110.0.11_Rollsmary', @enabled = @pIsEnable

	EXEC msdb.dbo.sp_update_job @job_name = 'LSCopy_10.110.0.11_Rollsmary_Doc', @enabled = @pIsEnable

	EXEC msdb.dbo.sp_update_job @job_name = 'LSCopy_10.110.0.11_RollsMary_Sync', @enabled = @pIsEnable

	EXEC msdb.dbo.sp_update_job @job_name = 'LSCopy_10.110.0.11_SUNERP', @enabled = @pIsEnable

	EXEC msdb.dbo.sp_update_job @job_name = 'LSCopy_10.110.0.11_SUNERP_Doc', @enabled = @pIsEnable

	EXEC msdb.dbo.sp_update_job @job_name = 'LSCopy_10.110.0.11_SUNERP_Log', @enabled = @pIsEnable

	EXEC msdb.dbo.sp_update_job @job_name = 'LSCopy_10.110.0.11_SUNERP_Warehouse', @enabled = @pIsEnable

	-----------------------------------------------------------------------------------------------------------------
	EXEC msdb.dbo.sp_update_job @job_name = 'LSRestore_10.110.0.11_CRM', @enabled = @pIsEnable 

	EXEC msdb.dbo.sp_update_job @job_name = 'LSRestore_10.110.0.11_CRM_Doc', @enabled = @pIsEnable 

	EXEC msdb.dbo.sp_update_job @job_name = 'LSRestore_10.110.0.11_CRM_Log', @enabled = @pIsEnable

	EXEC msdb.dbo.sp_update_job @job_name = 'LSRestore_10.110.0.11_Rollex_Acct', @enabled = @pIsEnable 

	EXEC msdb.dbo.sp_update_job @job_name = 'LSRestore_10.110.0.11_Rollsmary', @enabled = @pIsEnable

	EXEC msdb.dbo.sp_update_job @job_name = 'LSRestore_10.110.0.11_Rollsmary_Doc', @enabled = @pIsEnable

	EXEC msdb.dbo.sp_update_job @job_name = 'LSRestore_10.110.0.11_RollsMary_Sync', @enabled = @pIsEnable

	EXEC msdb.dbo.sp_update_job @job_name = 'LSRestore_10.110.0.11_SUNERP', @enabled = @pIsEnable

	EXEC msdb.dbo.sp_update_job @job_name = 'LSRestore_10.110.0.11_SUNERP_Doc', @enabled = @pIsEnable

	EXEC msdb.dbo.sp_update_job @job_name = 'LSRestore_10.110.0.11_SUNERP_Log', @enabled = @pIsEnable

	EXEC msdb.dbo.sp_update_job @job_name = 'LSRestore_10.110.0.11_SUNERP_Warehouse', @enabled = @pIsEnable

END

GO
