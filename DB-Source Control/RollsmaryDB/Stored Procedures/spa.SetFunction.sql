SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/**** mFunction ****/
CREATE PROCEDURE [spa].[SetFunction]
(
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT,
	@pReturnRID		BIGINT			OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'mFunction', 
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
	    
	--  mFunction
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wFunctionCd), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
			wFunctionCd varchar(40),wParentCd varchar(40),wNamespace varchar(100),wActionType varchar(15),
	                wStatus char(1),wDllName varchar(30),wSort int,wChkStaffCard char(1),wChkActionCode char(1),
	                wChkAuthStaffCard char(1),wChkAuthActionCode char(1),wChkIVR char(1),wIsKeepLog char(1),wReqAgentLock char(1),
	                wDesc nvarchar(50)
	)
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	   
	   --目前僅允許修改     
	  IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				t
	        SET
	         wSort = tmp.wSort,wChkStaffCard = tmp.wChkStaffCard,wChkActionCode = tmp.wChkActionCode,wChkAuthStaffCard = tmp.wChkAuthStaffCard,
	                wChkAuthActionCode = tmp.wChkAuthActionCode,wChkIVR = tmp.wChkIVR,wIsKeepLog = tmp.wIsKeepLog,wReqAgentLock = tmp.wReqAgentLock,wDesc = tmp.wDesc
	        FROM
	            [dbo].[mFunction] t 
	        INNER JOIN
	            #sDataSet tmp ON t.wFunctionCd = tmp.wFunctionCd AND t.wActionType = tmp.wActionType;
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[mFunction] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	
		-- Return RowID affected
		SET @pReturnRID = 1;
	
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
