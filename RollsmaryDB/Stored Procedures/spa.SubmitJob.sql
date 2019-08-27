SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

------------------------------------------------------------------------------------------------------------------------
-- Prepared By:    Sum
-- Procedure Name: [spa].[SubmitJob]
-- Date 27th Dec 2012
------------------------------------------------------------------------------------------------------------------------

CREATE PROCEDURE [spa].[SubmitJob]
    @pData XML
   , @pProcessName VARCHAR(255)
   , @pRtnCode INT = 0 OUTPUT
   , @pErrMessage NVARCHAR(2000) = '' OUTPUT
AS
SET NOCOUNT ON
SET XACT_ABORT ON

BEGIN TRY
    DECLARE @vOwner VARCHAR(200)   --Job Owner
    DECLARE @vDBName VARCHAR(200)  --Database Name
    DECLARE @vJobName VARCHAR(200)  --Job Name
    DECLARE @vJobCode NVARCHAR(MAX) --CREATE Statement for Job
    DECLARE @vStepCode NVARCHAR(MAX) --Script for running the step
    DECLARE @vDocHandle INT
    DECLARE	@sSchema VARCHAR(10) = 'dbo'
    DECLARE @sIntRate NUMERIC(18,4), @sCanModify VARCHAR(1), @sLastCalcDt DATETIME
	DECLARE @sLocationGrp varchar(15)

	DECLARE @vYear VARCHAR(4)
	DECLARE @vMonth VARCHAR(2)
	DECLARE @vConfirmUpdate NVARCHAR(1)
	DECLARE @vGenerateData NVARCHAR(1)
	DECLARE @vRowCompNo INT
	DECLARE @vUserLineGrp NVARCHAR(10)
	DECLARE @vUpdBy BIGINT
	DECLARE @vUpdDt DATETIME
	DECLARE @vBatchNo NVARCHAR(17)
	---------------------For GetMonthEndInfo
	DECLARE @vCompNo INT
	DECLARE	@vYearMth VARCHAR(6)
	DECLARE @vAgentCodeIn varchar(18)
	DECLARE @vLineGrp NVARCHAR(10)
	DECLARE @vTranType NVARCHAR(1)			-- '', H, D
	DECLARE @vIsSummary NVARCHAR(1)		-- Y/N (for pTranType='H')
	DECLARE @vCreateRec NVARCHAR(1)		-- Y/N (Y-Save to Table, N-Preview)
	DECLARE @vTryRunMode NVARCHAR(2)='0'	-- 0 - Normal, 1 - Try Run (For 消費SMS)
	DECLARE @vLocationGrp VARCHAR(15) = ''
	DECLARE @vGlobalPointFxRate NUMERIC(12,6)			-- Global Point = Macau 共用積分 (HKD), use to exchange HKD to Foreign Currency (eg. HKD to AUD 0.125)
	DECLARE @vFxRate_ForeignToHKD NUMERIC(12,6)		-- no use
	DECLARE @vCurrFxRateLst NVARCHAR(Max)
	------------------------For DailyAgentAccountTypeUpDown
    DECLARE
    	@vRollTranNo		NVARCHAR(20)
    
    SET @vOwner = 'sa'
	SELECT @vDBName = DB_NAME();
    SET @vJobName = @pProcessName + 'Job' + CONVERT(VARCHAR(19), GETDATE(), 120);
	
    IF @pProcessName = 'spaCalcChipTranInterest'
	   BEGIN
		  EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pData
		  SET @pProcessName = 'spaCalcChipTranInterest'
		  --SET @sSchema = 'spa';
		  DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
			 FOR
				SELECT
					  *
				FROM OPENXML (@vDocHandle, 'DataSet/Record', 1)
				WITH (
				wYear NVARCHAR(4) '@pYear', wMonth NVARCHAR(2) '@pMonth'
				, wConfirmUpdate NVARCHAR(1) '@pConfirmUpdate'
				, wGenerateData NVARCHAR(1) '@pGenerateData'
				, wRowCompNo INT '@pRowCompNo'
				, wUserLineGrp NVARCHAR(1) '@pUserLineGrp'
				, wUpdBy BIGINT '@pUpdBy'
				, wUpdDt DATETIME '@pUpdDt'
				, wBatchNo NVARCHAR(17) '@pBatchNo'
				)

		  OPEN vRecCursor
		  FETCH NEXT FROM vRecCursor
		  INTO @vYear, @vMonth, @vConfirmUpdate,@vGenerateData, @vRowCompNo, @vUserLineGrp, @vUpdBy, @vUpdDt, @vBatchNo
		  CLOSE vRecCursor
		  DEALLOCATE vRecCursor

		  SELECT
			    @vYear
			   , @vMonth
			   , @vConfirmUpdate
			   , @vGenerateData
			   , @vRowCompNo
			   , @vUserLineGrp
			   , @vUpdBy
			   , @vUpdDt
			   , @vBatchNo

		  SET @sIntRate = NULL

		  SELECT  @sLocationGrp = mc.wLocationGrp FROM mCompany mc WHERE mc.wCompNo = @vRowCompNo

		  SELECT
			    @sIntRate = wInterestRate
			   , @sCanModify = wCanModify
			   , @sLastCalcDt = wLastCalcDt
		  FROM mInterestRate
		  WHERE wYear = @vYear
		    AND wMonth = @vMonth
		    AND wUserLineGrp = @vUserLineGrp
			AND (@vUserLineGrp = '' OR wLocationGrp = @sLocationGrp)

		  IF @sIntRate IS NULL
			 BEGIN
				SET @pRtnCode = 1
				SET @pErrMessage = N'這個月份找不到利率: ' + @vYear + @vMonth
				RETURN -1
			 END

		  IF @vConfirmUpdate = 'Y'
			 BEGIN
				IF @sCanModify = 'N'
				    BEGIN
					   SET @pRtnCode = 2
					   SET @pErrMessage = N'這個月份利息不可修改: ' + @vYear + @vMonth
					   RETURN -1
				    END
				ELSE
				    BEGIN IF @sLastCalcDt IS NOT NULL
						    BEGIN
							   SET @pRtnCode = 3
							   SET @pErrMessage = N'這個月份利息已計數: ' + @vYear + @vMonth
							   RETURN -1
						    END
				    END
			 END

		  SET @vStepCode = '@pYear=''''' + @vYear + '''''' + 
							', @pMonth=''''' + @vMonth + '''''' + 
							', @pConfirmUpdate=''''' + @vConfirmUpdate + '''''' + 
							', @pGenerateData=''''' + @vGenerateData + '''''' + 
							', @pRowCompNo=' + CONVERT(VARCHAR(4),@vRowCompNo) + 
							', @pUserLineGrp=''''' + @vUserLineGrp + '''''' + 
							', @pUpdBy=' + CONVERT(VARCHAR(MAX),@vUpdBy) + 
							', @pUpdDt=''''' + CONVERT(VARCHAR(19), ISNULL(@vUpdDt, GETDATE()), 120) + ''''''+
							', @pBatchNo=''''' + @vBatchNo + '''''' 

	   END

	   ELSE IF @pProcessName = 'spqGetMthEndInfo'
	   BEGIN
			
		  EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pData
		  DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
			 FOR
				SELECT
					  *
				FROM OPENXML (@vDocHandle, 'DataSet/Record', 1)
				WITH (
						wCompNo INT '@pCompNo',
						wYearMth VARCHAR(6) '@pYearMth',
						wAgentCodeIn varchar(18) '@pAgentCodeIn',
						wLineGrp NVARCHAR(10) '@pLineGrp',
						wTranType VARCHAR(1) '@pTranType',
						wIsSummary VARCHAR(1) '@pIsSummary',
						wCreateRec VARCHAR(1) '@pCreateRec',
						wTryRunMode VARCHAR(2) '@pTryRunMode',
						wLocationGrp VARCHAR(15) '@pLocationGrp',
						wGlobalPointFxRate NUMERIC(12,6) '@pGlobalPointFxRate',
						wFxRate_ForeignToHKD NUMERIC(12,6) '@pFxRate_ForeignToHKD',
						wCurrFxRateLst NVARCHAR(MAX) '@pCurrFxRateLst',
						wUpdBy BIGINT '@pUpdBy'					
				)

		  OPEN vRecCursor
		  FETCH NEXT FROM vRecCursor
		  INTO @vCompNo, @vYearMth, @vAgentCodeIn,@vLineGrp, @vTranType, @vIsSummary, @vCreateRec, @vTryRunMode,@vLocationGrp,@vGlobalPointFxRate,@vFxRate_ForeignToHKD,@vCurrFxRateLst,@vUpdBy
		  CLOSE vRecCursor
		  DEALLOCATE vRecCursor

		  SET @vStepCode = '@pCompNo=' + CONVERT(VARCHAR(4),@vCompNo) +  
							', @pYearMth=''''' + @vYearMth + '''''' + 
							', @pAgentCodeIn=''''' + @vAgentCodeIn + '''''' + 
							', @pLineGrp=N''''' + @vLineGrp + '''''' + 
							', @pTranType=''''' + @vTranType + '''''' + 
							', @pIsSummary=''''' + @vIsSummary + '''''' + 
							', @pCreateRec=''''' + @vCreateRec + '''''' + 
							', @pTryRunMode=''''' + @vTryRunMode + '''''' + 
							', @pLocationGrp=''''' + @vLocationGrp + '''''' + 
							', @pGlobalPointFxRate=''''' + CONVERT(VARCHAR(10), @vGlobalPointFxRate) + '''''' + 
							', @pFxRate_ForeignToHKD=''''' + CONVERT(VARCHAR(10), @vFxRate_ForeignToHKD) + '''''' + 
							(CASE WHEN @vCurrFxRateLst is null 
								  THEN ', @pCurrFxRateLst=NULL'
								  ELSE ', @pCurrFxRateLst=''''' + CONVERT(NVARCHAR(MAX),@vCurrFxRateLst) + ''''''
							 END)+
							', @pUpdBy=' + CONVERT(VARCHAR(MAX),@vUpdBy) 

	   END
       
	    ELSE IF @pProcessName = 'SetMthEndInfo'
	   BEGIN
		SET @sSchema = 'spa';	
		  EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pData
		  DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
			 FOR
				SELECT
					  *
				FROM OPENXML (@vDocHandle, 'DataSet/Record', 1)
				WITH (
						wCompNo INT '@pCompNo',
						wYearMth VARCHAR(6) '@pYearMth',
						wAgentCodeIn varchar(18) '@pAgentCodeIn',
						wLineGrp NVARCHAR(10) '@pLineGrp',
						wTranType VARCHAR(1) '@pTranType',
						wIsSummary VARCHAR(1) '@pIsSummary',
						wCreateRec VARCHAR(1) '@pCreateRec',
						wTryRunMode VARCHAR(2) '@pTryRunMode',
						wLocationGrp VARCHAR(15) '@pLocationGrp',
						wGlobalPointFxRate NUMERIC(12,6) '@pGlobalPointFxRate',
						wFxRate_ForeignToHKD NUMERIC(12,6) '@pFxRate_ForeignToHKD',
						wCurrFxRateLst NVARCHAR(MAX) '@pCurrFxRateLst',
						wUpdBy BIGINT '@pUpdBy'					
				)

		  OPEN vRecCursor
		  FETCH NEXT FROM vRecCursor
		  INTO @vCompNo, @vYearMth, @vAgentCodeIn,@vLineGrp, @vTranType, @vIsSummary, @vCreateRec, @vTryRunMode,@vLocationGrp,@vGlobalPointFxRate,@vFxRate_ForeignToHKD,@vCurrFxRateLst,@vUpdBy
		  CLOSE vRecCursor
		  DEALLOCATE vRecCursor

		  SET @vStepCode = '@pCompNo=' + CONVERT(VARCHAR(4),@vCompNo) +  
							', @pYearMth=''''' + @vYearMth + '''''' + 
							', @pAgentCodeIn=''''' + @vAgentCodeIn + '''''' + 
							', @pLineGrp=''''' + @vLineGrp + '''''' + 
							', @pTranType=''''' + @vTranType + '''''' + 
							', @pIsSummary=''''' + @vIsSummary + '''''' + 
							', @pCreateRec=''''' + @vCreateRec + '''''' + 
							', @pTryRunMode=''''' + @vTryRunMode + '''''' + 
							', @pLocationGrp=''''' + @vLocationGrp + '''''' + 
							', @pGlobalPointFxRate=''''' + CONVERT(VARCHAR(10), @vGlobalPointFxRate) + '''''' + 
							', @pFxRate_ForeignToHKD=''''' + CONVERT(VARCHAR(10), @vFxRate_ForeignToHKD) + '''''' + 
							(CASE WHEN @vCurrFxRateLst is null 
								  THEN ', @pCurrFxRateLst=NULL'
								  ELSE ', @pCurrFxRateLst=''''' + CONVERT(NVARCHAR(MAX),@vCurrFxRateLst) + ''''''
							 END)+
							', @pUpdBy=' + CONVERT(VARCHAR(MAX),@vUpdBy) 

	   END

		ELSE IF @pProcessName = 'DailyAgentAccountTypeUpDown' BEGIN
        	SET @sSchema = 'spa';
			EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pData
			DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD FOR
				SELECT
					*
				FROM OPENXML (@vDocHandle, 'DataSet/Record', 1)
				WITH (
					wCompNo INT, wRollTranNo VARCHAR(14), wAgentCodeIn VARCHAR(14), wUpdBy BIGINT
				)

			OPEN vRecCursor
			FETCH NEXT FROM vRecCursor
			INTO @vCompNo, @vRollTranNo, @vAgentCodeIn, @vUpdBy
			CLOSE vRecCursor
			DEALLOCATE vRecCursor

			SET @vStepCode = CONCAT('@pAgentCodeIn=''''', REPLACE(@vAgentCodeIn, '''', ''''''), '''''',
            					', @pCompNo = ', @vCompNo);
		END

    SET @vJobCode = N'USE msdb	
	BEGIN TRANSACTION
	DECLARE @ReturnCode INT
	SELECT @ReturnCode = 0
	IF NOT EXISTS (SELECT name FROM msdb.dbo.syscategories WHERE name=N''[Uncategorized (Local)]'' AND category_class=1)
	BEGIN
	EXEC @ReturnCode = msdb.dbo.sp_add_category @class=N''JOB'', @type=N''LOCAL'', @name=N''[Uncategorized (Local)]''
	IF (@@ERROR <> 0 OR @ReturnCode <> 0) GOTO QuitWithRollback
	END
	DECLARE @jobId BINARY(16)
	EXEC @ReturnCode =  msdb.dbo.sp_add_job @job_name=N''' + @vJobName + ''', 
    		@enabled=1, 
    		@notify_level_eventlog=0, 
    		@notify_level_email=0, 
    		@notify_level_netsend=0, 
    		@notify_level_page=0, 
    		@delete_level=0, 
    		@description=N''No description available.'', 
    		@category_name=N''[Uncategorized (Local)]'', 
    		@owner_login_name=N''' + @vOwner + ''', @job_id = @jobId OUTPUT
	IF (@@ERROR <> 0 OR @ReturnCode <> 0) GOTO QuitWithRollback
	EXEC @ReturnCode = msdb.dbo.sp_add_jobstep @job_id=@jobId, @step_name=N''Step1'', 
    		@step_id=1, 
    		@cmdexec_success_code=0, 
    		@on_success_action=1, 
    		@on_success_step_id=0, 
    		@on_fail_action=2, 
    		@on_fail_step_id=0, 
    		@retry_attempts=0, 
    		@retry_interval=0, 
    		@os_run_priority=0, @subsystem=N''TSQL'', 
    		@command=N''exec ' + @vDBName + '.' + @sSchema + '.' + @pProcessName + ' ' + @vStepCode + ', @pErrMessage='''''''', @pRtnCode=0'', 
    		@database_name=N''' + @vDBName + ''', 
    		@flags=0
	IF (@@ERROR <> 0 OR @ReturnCode <> 0) GOTO QuitWithRollback
	EXEC @ReturnCode = msdb.dbo.sp_update_job @job_id = @jobId, @start_step_id = 1
	IF (@@ERROR <> 0 OR @ReturnCode <> 0) GOTO QuitWithRollback
	EXEC @ReturnCode = msdb.dbo.sp_add_jobserver @job_id = @jobId, @server_name = N''(local)''
	IF (@@ERROR <> 0 OR @ReturnCode <> 0) GOTO QuitWithRollback
	EXEC msdb.dbo.sp_start_job ''' + @vJobName + '''
	COMMIT TRANSACTION
	GOTO EndSave
	QuitWithRollback:
		IF (@@TRANCOUNT > 0) ROLLBACK TRANSACTION
	EndSave:
	'

    SET @pRtnCode = 1
    SET @pErrMessage = ''
    --@pProcessName + ',' + convert(varchar(10),@pRtnCode) 
    --+ ', 
    --N''exec ' + @pProcessName + ' ' + @vStepCode + ', @pRtnCode=0, @pErrMessage=N''''' +
    --'
    --,' + convert(varchar(max),@pData)
    PRINT @vJobCode;
    EXEC (@vJobCode)

    RETURN 0
END TRY

BEGIN CATCH
    SET @pErrMessage = ERROR_MESSAGE()
    SET @pRtnCode = -1
    --exec spa.WriteErrorLog @pProcessName, @pRtnCode output, @pErrMessage output	
    RETURN -1
END CATCH
--ENDREGION




GO
