SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetIOUTranBal]
(
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	--@pRtnTable		CHAR(1),-- Y | N
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eIOUTranBal', -- For RowID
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
	    
	--  eIOUTranBal
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	    *
	INTO
	    #sDataSet_SetIOUTranBal
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT,wCurDateTime DATETIME2(7),wDate DATE,wShift CHAR(1),wYearMth VARCHAR(6),
	                wAgentCodeIn VARCHAR(14),wIOUType VARCHAR(5),wReferRid BIGINT,wTranType VARCHAR(5),wCurrCode VARCHAR(3),
	                wAmount NUMERIC(18, 4),wFxRate NUMERIC(12, 6),wTotIOUAmtHKD NUMERIC(18, 4)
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
			--UPDATE #sDataSet_SetIOUTranBal SET RowID = 0;
			--SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetIOUTranBal
			--WHILE @sRuningIndex <= @sRecCount BEGIN
			--	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
			--	UPDATE #sDataSet_SetIOUTranBal SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	  --          SET @sRuningIndex = @sRuningIndex + 1;
			--END    		        
				
			-- MAIN Logic here, example here is inserting dataset to eIOUTranBal
			INSERT INTO 
				[dbo].[eIOUTranBal](wCurDateTime,wDate,wShift,wYearMth,
	                wAgentCodeIn,wIOUType,wReferRid,wTranType,wCurrCode,
	                wAmount,wFxRate,wTotIOUAmtHKD)
			SELECT
				wCurDateTime,wDate,wShift,wYearMth,
	                wAgentCodeIn,wIOUType,wReferRid,wTranType,wCurrCode,
	                wAmount,wFxRate,wTotIOUAmtHKD
			FROM
				#sDataSet_SetIOUTranBal
	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				t
	        SET
	            -- Can use dbo.fnGetAllFieldNameInTable('eIOUTranBal','','N','N','Y','tmp') to get below string
				wCurDateTime = tmp.wCurDateTime,wDate = tmp.wDate,wShift = tmp.wShift,wYearMth = tmp.wYearMth,wAgentCodeIn = tmp.wAgentCodeIn,
	                wIOUType = tmp.wIOUType,wReferRid = tmp.wReferRid,wTranType = tmp.wTranType,wCurrCode = tmp.wCurrCode,wAmount = tmp.wAmount,
	                wFxRate = tmp.wFxRate,wTotIOUAmtHKD = tmp.wTotIOUAmtHKD
	        FROM
	            [dbo].[eIOUTranBal] t 
	        INNER JOIN
	            #sDataSet_SetIOUTranBal tmp ON t.RowID = tmp.RowID
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[eIOUTranBal] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetIOUTranBal);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
		
		-- Return RowID affected
        --IF @pRtnTable = 'Y'
        --BEGIN
        --    SELECT  RowID = RowID
        --    FROM    #sDataSet_SetIOUTranBal;
        --END;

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
	
	EXEC sp_xml_removedocument @sDocHandle
END
GO
