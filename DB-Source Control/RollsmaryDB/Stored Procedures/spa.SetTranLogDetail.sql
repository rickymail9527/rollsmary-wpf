SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/**** SetTranLogDetail ****/
CREATE PROCEDURE [spa].[SetTranLogDetail] (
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
	    @sThisTableName			VARCHAR(50) = 'eTranLogDetail', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT

    DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

--	SELECT RowID FROM @sReturnRowID RETURN 
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eTranLogDetail
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	    *
	INTO
	    #sDataSet_TranLogDetail
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,wType NVARCHAR(50), wObjectName NVARCHAR(50),wAction varchar(10),wOldValue nvarchar(max),
	                wNewValue nvarchar(max),wStatus char(1),wTranLogRowID BIGINT,wCurDateTime DATETIME2(7),wUpdDT DATETIME2(7)
	)

	DECLARE @vXML XML;
	    
	BEGIN TRY
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	        
	    IF @pActionType = 'I' BEGIN
			-- Set RowID by Sequence
			UPDATE #sDataSet_TranLogDetail SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM #sDataSet_TranLogDetail
			WHILE 
				@sRuningIndex <= @sRecCount 
			BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				UPDATE #sDataSet_TranLogDetail SET RowID = @sRowID WHERE wRowNum = @sRuningIndex

				SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
				
			INSERT INTO 
				[dbo].[eTranLogDetail](RowID,wType, wObjectName,wAction,wOldValue,
	                wNewValue,wStatus,wTranLogRowID,wCurDateTime,wUpdDT)
			SELECT
				RowID,wType, wObjectName,wAction,wOldValue,
	                wNewValue,wStatus,wTranLogRowID,wCurDateTime,wUpdDT
			FROM
				#sDataSet_TranLogDetail
	    END
	    ELSE IF @pActionType = 'U' BEGIN
			UPDATE 
				ct
	        SET
				wCurDateTime = tmp.wCurDateTime,
				wType = tmp.wType,
				wObjectName = tmp.wObjectName,
				wAction = tmp.wAction,
				wOldValue = tmp.wOldValue,
	            wNewValue = tmp.wNewValue,
				wStatus = tmp.wStatus,
				wTranLogRowID = tmp.wTranLogRowID,
				wUpdDt = tmp.wUpdDt
	        FROM
	            [dbo].eTranLogDetail ct 
	        INNER JOIN
	            #sDataSet_TranLogDetail tmp ON ct.RowID = tmp.RowID
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	
		-- Return RowID affected
		SELECT
	      	RowID = RowID
	      FROM
	      	#sDataSet_TranLogDetail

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
		print(@pErrMsg)
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	--EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle
END
GO
