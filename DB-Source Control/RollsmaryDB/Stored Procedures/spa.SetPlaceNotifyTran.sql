SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****155- eRollTranDtlRatio ****/
CREATE PROCEDURE [spa].[SetPlaceNotifyTran]
(
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pRtnRowID		BIGINT = 0		OUTPUT,
	@pErrCode		INT = 0			OUTPUT,
	@pErrMsg		NVARCHAR(200)	OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'ePlaceNotifyTran', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	        
	--SELECT * FROM @sReturnRowID
	--RETURN

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eRollTranDtlRatio
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet_PlaceNotifyTran
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,wRollTranRID bigint,wCompNo int, wType char(1), wAgentCodeIn varchar(14), wDescrption nvarchar(100),
		wAmount numeric(22,4), wCurDateTime datetime2(7), wCreateBy bigint, wUpdDt datetime2(7), wConfirmBy bigint,
		wConfirmDt datetime2(7)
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
			-- Set RowID by Sequence
			UPDATE #sDataSet_PlaceNotifyTran SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM #sDataSet_PlaceNotifyTran
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				UPDATE #sDataSet_PlaceNotifyTran SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	            SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
				
			-- MAIN Logic here, example here is inserting dataset to eRollTranDtlRatio
			INSERT INTO 
				[dbo].[ePlaceNotifyTran](RowID, wRollTranRID, wCompNo, wType, wAgentCodeIn, wDescrption,
	                wAmount, wCurDateTime, wCreateBy, wUpdDt, wConfirmBy, wConfirmDt)
			SELECT
	            -- Can use dbo.fnGetAllFieldNameInTable('eRollTranDtlRatio','','N','N','N','') to get below string
				RowID, wRollTranRID, wCompNo, wType, wAgentCodeIn, wDescrption,
	            wAmount, wCurDateTime, wCreateBy, wUpdDt, wConfirmBy, wConfirmDt
			FROM
				#sDataSet_PlaceNotifyTran
	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				ct
	        SET wRollTranRID = tmp.wRollTranRID, wCompNo = tmp.wCompNo, wType = tmp.wType, 
				wAgentCodeIn = tmp.wAgentCodeIn, wDescrption = tmp.wDescrption,
	            wAmount = tmp.wAmount, wCurDateTime = tmp.wCurDateTime, 
				wCreateBy = tmp.wCreateBy, wUpdDt = tmp.wUpdDt, 
				wConfirmBy = tmp.wConfirmBy, wConfirmDt = tmp.wConfirmDt
	        FROM
	            [dbo].[ePlaceNotifyTran] ct WITH (ROWLOCK)
	        INNER JOIN
	            #sDataSet_PlaceNotifyTran tmp ON ct.RowID = tmp.RowID
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[eRollTranDtlRatio] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	
		--output RowID
		SELECT TOP 1 @pRtnRowID = RowID FROM #sDataSet_PlaceNotifyTran;

	
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

		-- Return RowID affected
		--SELECT
	 --       RowID = RowID
	 --   FROM
	 --       #sDataSet_PlaceNotifyTran
			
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
