SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetOperateCompDtl]
(
	/*
	版面:	營運公司管理Dtl->營運公司股東記錄
	Remark:  用於SaveData		@SaveData   function
	*/
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'mOperateCompDtl', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	     
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  mOperateCompDtl
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,wOperateCompRID bigint,wCurDateTime datetime2(7),wAgentCodeIn varchar(14),wCName nvarchar(50),
	                wTelSMS varchar(200),wRemark nvarchar(1000),wShare numeric(18, 4),wStatus char(1),wTerminatedDateTime datetime2(7),
	                wUpdBy bigint,wUpdDt datetime2(7),wCreateDateTime datetime2(7),wIsSMSShowAgent char(1),wIsSMSShowAllRatio char(1),
	                wIsManagement char(1),wUseAppNotify char(1),wSendSMS char(1)
	)
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	        
	    IF @pActionType = 'I' BEGIN

			/*因為[dbo].[mOperateCompDtl]的RowID為自增長列,不需要設置#sDataSet的RowID
				-- Set RowID by Sequence
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
					SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
			*/
			-- MAIN Logic here, example here is inserting dataset to mOperateCompDtl
			INSERT INTO 
				[dbo].[mOperateCompDtl](wOperateCompRID,wCurDateTime,wAgentCodeIn,wCName,
	                wTelSMS,wRemark,wShare,wStatus,wTerminatedDatetime,
	                wUpdBy,wUpdDt,wCreateDateTime,wIsSMSShowAgent,wIsSMSShowAllRatio,
	                wIsManagement,wUseAppNotify,wSendSMS)
			SELECT
	            -- Can use dbo.fnGetAllFieldNameInTable('mOperateCompDtl','','N','N','N','') to get below string
				wOperateCompRID,wCurDateTime,wAgentCodeIn,wCName,
	                wTelSMS,wRemark,wShare,wStatus,wTerminatedDatetime,
	                wUpdBy,wUpdDt,wCreateDateTime,wIsSMSShowAgent,wIsSMSShowAllRatio,
	                wIsManagement,wUseAppNotify,wSendSMS
			FROM
				#sDataSet
	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				ct
	        SET
	            -- Can use dbo.fnGetAllFieldNameInTable('mOperateCompDtl','','N','N','Y','tmp') to get below string
				wOperateCompRID = tmp.wOperateCompRID,wCurDateTime = tmp.wCurDateTime,wAgentCodeIn = tmp.wAgentCodeIn,wCName = tmp.wCName,wTelSMS = tmp.wTelSMS,
				wRemark = tmp.wRemark,wShare = tmp.wShare,wStatus = tmp.wStatus,wTerminatedDatetime = tmp.wTerminatedDatetime,wUpdBy = tmp.wUpdBy,
				wUpdDt = tmp.wUpdDt,wCreateDateTime = tmp.wCreateDateTime,wIsSMSShowAgent = tmp.wIsSMSShowAgent,wIsSMSShowAllRatio = tmp.wIsSMSShowAllRatio,wIsManagement = tmp.wIsManagement,
				wUseAppNotify = tmp.wUseAppNotify,wSendSMS = tmp.wSendSMS
	        FROM
	            [dbo].[mOperateCompDtl] ct 
	        INNER JOIN
	            #sDataSet tmp ON ct.RowID = tmp.RowID
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[mOperateCompDtl] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	
		-- Return RowID affected
		SELECT
	        RowID = RowID
	    FROM
	        #sDataSet
	
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END
			
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle
END

GO
