SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	/****155- eRollTranDtlRatio ****/
CREATE PROCEDURE [spa].[SetCustWinLossStaff]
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
	    @sThisTableName			VARCHAR(50) = 'eCustWinLossStaff', -- For RowID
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
	    #sDataSet_CustWinLossStaff
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,wCustWinLossTranRID bigint,wOperateTranDtlRID bigint, wFollowBy bigint, wStartDt datetime2(7),wEndDt datetime2(7),wStatus char(1), wUpdDt datetime2(7), wAuthBy bigint,
		wRemark nvarchar(500)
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
			UPDATE #sDataSet_CustWinLossStaff SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM #sDataSet_CustWinLossStaff
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC RollsMary.spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				UPDATE #sDataSet_CustWinLossStaff SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	            SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
				
			INSERT INTO 
				RollsMary.[dbo].[eCustWinLossStaff](
				RowID, wCustWinLossTranRID, wOperateTranDtlRID, wFollowBy, wStartDt, wEndDt,wStatus, wUpdDt,wAuthBy, wRemark)
			SELECT
				RowID, wCustWinLossTranRID, wOperateTranDtlRID, wFollowBy, wStartDt, wEndDt,wStatus, wUpdDt,wAuthBy, wRemark
			FROM
				#sDataSet_CustWinLossStaff
	    END
	    ELSE IF @pActionType = 'U' BEGIN
			UPDATE 
				cs
	        SET wCustWinLossTranRID = tmp.wCustWinLossTranRID, wOperateTranDtlRID = tmp.wOperateTranDtlRID , wFollowBy = tmp.wFollowBy, wStartDt = tmp.wStartDt, 
				wEndDt = tmp.wEndDt, wStatus = tmp.wStatus, wUpdDt = tmp.wUpdDt,
	            wAuthBy = tmp.wAuthBy, wRemark = tmp.wRemark
	        FROM
	            RollsMary.[dbo].[eCustWinLossStaff] cs 
	        INNER JOIN
	            #sDataSet_CustWinLossStaff tmp ON cs.RowID = tmp.RowID

			DECLARE @sUpdateStatus char(1), @sEndDate datetime2(7)
			SELECT @sUpdateStatus = tmp.wStatus, @sEndDate = tmp.wStartDt FROM #sDataSet_CustWinLossStaff tmp

			IF @sUpdateStatus = 'O' OR @sUpdateStatus = 'S' BEGIN
				UPDATE cs SET
					cs.wStatus = 'C', cs.wEndDt = @sEndDate
				FROM
					RollsMary.[dbo].[eCustWinLossStaff] cs 
				INNER JOIN
				    #sDataSet_CustWinLossStaff tmp ON cs.wCustWinLossTranRID = tmp.wCustWinLossTranRID
				WHERE cs.wEndDt IS NULL AND cs.wStatus = 'O' AND cs.RowID <> tmp.RowID
			END
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[eRollTranDtlRatio] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	
		--output RowID
		SELECT TOP 1 @pRtnRowID = RowID FROM #sDataSet_CustWinLossStaff;

	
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
	  	EXEC RollsMary.spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle
END
GO
