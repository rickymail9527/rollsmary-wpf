SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetOperateTranDtlSection]
(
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
	    @sThisTableName			VARCHAR(50) = 'eOperateTranDtlSection', -- For RowID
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
	    
	--  eOperateTranDtlSection
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT,wOperateTranRID BIGINT,wOperateTranDtlRID BIGINT,wSectionNo INT,wCurDateTime DATETIME2(7),
	                wCapital NUMERIC(18, 4),wRolling NUMERIC(18, 4),wWinLoss NUMERIC(18, 4),wAmount NUMERIC(18, 4),wOpenBalance NUMERIC(18, 4),
	                wOnTableCapitalAmt NUMERIC(18, 4),wMutiplyPercentage NUMERIC(18, 4),wCapitalTempSMSStr VARCHAR(100),wUpdBy BIGINT,wUpdDt DATETIME2(7),
	                wRemark NVARCHAR(1000),wGunterPassword VARCHAR(30),wIntroduceRemark NVARCHAR(1000)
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
			UPDATE #sDataSet SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM #sDataSet
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	            SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
				
			-- MAIN Logic here, example here is inserting dataset to eOperateTranDtlSection
			INSERT INTO 
				[dbo].[eOperateTranDtlSection](RowID,wOperateTranRID,wOperateTranDtlRID,wSectionNo,wCurDateTime,
	                wCapital,wRolling,wWinLoss,wAmount,wOpenBalance,
	                wOnTableCapitalAmt,wMutiplyPercentage,wCapitalTempSMSStr,wUpdBy,wUpdDt,
	                wRemark,wGunterPassword,wIntroduceRemark)
			SELECT
	            -- Can use dbo.fnGetAllFieldNameInTable('eOperateTranDtlSection','','N','N','N','') to get below string
				RowID,wOperateTranRID,wOperateTranDtlRID,wSectionNo,wCurDateTime,
	                wCapital,wRolling,wWinLoss,wAmount,wOpenBalance,
	                wOnTableCapitalAmt,wMutiplyPercentage,wCapitalTempSMSStr,wUpdBy,wUpdDt,
	                wRemark,wGunterPassword,wIntroduceRemark
			FROM
				#sDataSet
	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				t
	        SET
	            -- Can use dbo.fnGetAllFieldNameInTable('eOperateTranDtlSection','','N','N','Y','tmp') to get below string
				wOperateTranRID = tmp.wOperateTranRID,wOperateTranDtlRID = tmp.wOperateTranDtlRID,wSectionNo = tmp.wSectionNo,wCurDateTime = tmp.wCurDateTime,wCapital = tmp.wCapital,
	                wRolling = tmp.wRolling,wWinLoss = tmp.wWinLoss,wAmount = tmp.wAmount,wOpenBalance = tmp.wOpenBalance,wOnTableCapitalAmt = tmp.wOnTableCapitalAmt,
	                wMutiplyPercentage = tmp.wMutiplyPercentage,wCapitalTempSMSStr = tmp.wCapitalTempSMSStr,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wRemark = tmp.wRemark,
					wGunterPassword = tmp.wGunterPassword, wIntroduceRemark = tmp.wIntroduceRemark
	        FROM
	            [dbo].[eOperateTranDtlSection] t 
	        INNER JOIN
	            #sDataSet tmp ON t.RowID = tmp.RowID
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[eOperateTranDtlSection] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
