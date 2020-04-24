SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****1- eTrainOperationLocation ****/
CREATE PROCEDURE [apiSet].[LIMO_SetTrainOperationLocation]
(
	/*
		版面：Sync LIMO的車務信息到RollsMary，用於市場部的客戶追蹤
	*/
	@pXML		    XML,
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eTrainOperationLocation', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandleOther				INT
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandleOther OUTPUT, @pXML
	    
	--  eTrainOperationLocation
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSetLocation
	FROM OPENXML (@sDocHandleOther, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT,wTrainOperationRID BIGINT,wRefRID BIGINT,wLocation NVARCHAR(30),wSeqNo INT,wCreateDateTime DATETIME2(7),
	                wUpdDt DATETIME2(7),wUpdBy BIGINT
	)

	UPDATE tmp
	SET tmp.wTrainOperationRID = eto.RowID
	FROM #sDataSetLocation tmp
	INNER JOIN [dbo].[eTrainOperation] eto ON eto.wRefRID = tmp.wRefRID
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	        
	    --LIMO那邊是全部刪除后重新插入
		DELETE t
		FROM [dbo].[eTrainOperationLocation] t
		INNER JOIN #sDataSetLocation tmp ON t.wRefRID = tmp.wRefRID

		-- Set RowID by Sequence
		UPDATE #sDataSetLocation 
		SET RowID = 0

		SELECT @sRecCount = COUNT(*) FROM #sDataSetLocation
		WHILE @sRuningIndex <= @sRecCount BEGIN
			EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
			UPDATE #sDataSetLocation SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	        SET @sRuningIndex = @sRuningIndex + 1;
		END    		        
				
		-- MAIN Logic here, example here is inserting dataset to eTrainOperationLocation
		INSERT INTO 
			[dbo].[eTrainOperationLocation](RowID,wTrainOperationRID,wRefRID,wLocation,wSeqNo,wCreateDateTime,
	            wUpdDt,wUpdBy)
		SELECT
	        -- Can use dbo.fnGetAllFieldNameInTable('eTrainOperationLocation','','N','N','N','') to get below string
			RowID,wTrainOperationRID,wRefRID,wLocation,wSeqNo,wCreateDateTime,
	            wUpdDt,wUpdBy
		FROM
			#sDataSetLocation   
	
		-- Return RowID affected
		SELECT
	        RowID = RowID
	    FROM
	        #sDataSetLocation
	
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END
			
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage VARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog VARCHAR(4000)
	        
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
	
	EXEC sp_xml_removedocument @sDocHandleOther
END
	
GO
