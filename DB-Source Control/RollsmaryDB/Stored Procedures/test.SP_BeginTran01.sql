SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[SP_BeginTran01]
	-- exec test.SP_BeginTran01
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	
	declare @sBeginTranCount INT
	declare @sRtnStatus nvarchar(MAX)
	declare @sRoll_log nvarchar(max)
	declare @sRoll_LogCount INT
	declare @sRollRtnCode int
	declare @sRollErrMsg nvarchar(2000)

    set @sBeginTranCount=@@TRANCOUNT 
    
	-- Start Begin Tran
	BEGIN TRY
		BEGIN TRAN InstantTran		
	
		SELECT 'SP_BeginTran01'
		EXEC [test].[SP_BeginTran02] @sRollRtnCode output, @sRollErrMsg OUTPUT
        SELECT 'done', @sRollRtnCode, @sRollErrMsg
		--------------------------------------
		--IF XACT_STATE() = 1 
		IF @sBeginTranCount = 0 AND @@trancount > 0  
		begin
			COMMIT TRANSACTION InstantTran		
			/*	
			ROLLBACK TRANSACTION InstantTran
			set @sRtnStatus='Testing Rollback'
			goto ErrorHandle
			*/
		end
		else
			raiserror ('Unexpected Error', 11,1)
		-----------------------------------------------------------

	END TRY
		BEGIN CATCH
			--SELECT 'error', @sRollRtnCode, @sRollErrMsg
			if @@TRANCOUNT - @sBeginTranCount >0 ROLLBACK TRAN InstantTran
			set @sRtnStatus=@sRtnStatus+ 'Unexpected Error:' + cast(ERROR_NUMBER() as nvarchar) +'=>'+ ERROR_MESSAGE() 
		
			declare     	
			@vLogInfo 			nvarchar(max),
    		@vApiRtnCode		INT,
			@vApiLogRtnErrMsg	NVARCHAR(MAX)        
			set @vLogInfo = 'Roll Log:'+ @sRoll_log+ ','+ @sRtnStatus+ ','+ cast(ERROR_NUMBER() as nvarchar) +':'+ ERROR_MESSAGE() 
			
			--exec spa.WriteErrorLog @sCompNoMain, @pCompNo, N'spqGetSettleInstantInfo', @vLogInfo, @vApiRtnCode output, @vApiLogRtnErrMsg output		
			
			SELECT 'error after', @sRollRtnCode, @sRollErrMsg
			GOTO ErrorHandle 
		END CATCH
		--------------------------------------------------------------------
		-- Add Log when update
		--DECLARE @sOldAgentRid	BIGINT,
		--		@sContentNew	NVARCHAR(1000),
		--		@sUpdDt			DATETIME2(7)
		--SET @sContentNew = 'pCompNo:' + fns.ToString(@pCompNo) + ','  + 	
		--					    'pDate:' + fns.ToString(@pDate)  + ',' +							
		--						'pShift:' + fns.ToString(@pShift)  + ',' +
		--						'pYearMth:' + fns.ToString(@pYearMth)  + ',' +
		--						'pAgentCodeIn:' + fns.ToString(@pAgentCodeIn)  + ',' +
		--						'pLineGrp:' + fns.ToString(@pLineGrp) + ','  + 
		--						'pCompLst:' + fns.ToString(@pCompLst) + ','  + 
		--						'pCommRateLst:' + fns.ToString(@pCommRateLst) + ','  + 								
		--						'pShowType: ' + fns.ToString(@pShowType) + ',' + 
		--						'pCreateRec:' + fns.ToString(@pCreateRec)+ ',' +
		--						'pMode:' +fns.ToString (@pMode)+ ','+
		--						'pSettleTranNo:' +fns.ToString (@pSettleTranNo) +','+
		--						'pUpdBy:' + fns.ToString(@pUpdBy)+','+
		--						'pSettleTranNo:' +fns.ToString (@pSettleTranNo) +','+
		--						'pDeductExpOpt:' +fns.ToString (@pDeductExpOpt) +','+
		--						'pInstantCardCodeIn:' +fns.ToString(@pInstantCardCodeIn) +',' +
		--						'pInstantCardCodeInBPlay:' +fns.ToString(@pInstantCardCodeInBPlay)
		--SET @sUpdDt = GETDATE()
		--IF (@pAgentCodeIn != '') 
		--BEGIN
		--	SELECT @sOldAgentRid = RowId FROM dbo.mAgent with (nolock) WHERE wAgentCodeIn=@pAgentCodeIn
		--END
		----
		--EXEC spa.WriteTableLog 10, N'1000000001', @pAgentCodeIn, @sOldAgentRid, N'spqGetSettleInstantInfo', null, @sContentNew, 'u', 1000000000, @sUpdDt, 
		--							   @sLogRtnCode OUTPUT, @sLogErrMsg OUTPUT
		-----------------------------------------------------------------------------------										
ErrorHandle:	
        if @@error<>0		 
			set @sRtnStatus=@sRtnStatus +', error no:'+cast(@@error as varchar)
		else if isnull(@sRtnStatus,'')='' 
			set @sRtnStatus='OK'

END
SET ANSI_NULLS ON
GO
