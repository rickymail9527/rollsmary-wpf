SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spaSetTableTemplate]
(
	@pXML			XML,
    @pActionType	CHAR(1), -- I/U/D
    @pMainCompNo	INT,
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	--DECLARE @dbml AS TABLE(
	--	RowID bigint
	--)
	--SELECT * FROM  @dbml
	--RETUR

	DECLARE
        @sThisTableName			VARCHAR(50) = 'eChipTran', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
        @sDocHandle				INT
        
    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
    
    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
    
    -- Example: eChipTran
    SELECT
    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
        *
    INTO
    	#sDataSet
    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, wCompNo INT, wCageCodeIn varchar(14), wDate DATETIME, 
        wCurDateTime DATETIME2(7), wShift VARCHAR(1), wOrgDate DATETIME, 
        wCounter VARCHAR(2), wTranType varchar(2), wAgentCodeIn varchar(14), 
		wCurrCode varchar(3),wFxRate NUMERIC(12,6),
        wDepositor NVARCHAR(50), wRefNo varchar(15), wChipCode varchar(10), 
        wCashChip NUMERIC(18, 4), wNNChip NUMERIC(18, 4), wCashChip_ToNew NUMERIC(18, 4), 
        wNNChip_ToNew NUMERIC(18, 4), wStoreType VARCHAR(10), wType VARCHAR(10), 
        wRemark NVARCHAR(500), wStatus VARCHAR(2), wLastSettleDate DATETIME, 
        wTotSetAmt_Cash NUMERIC(18, 4), wTotSetAmt_NN NUMERIC(18, 4), wPeriodCodeIn varchar(14), 
        wPrtPage INT, wPrtRow INT, wLinkRefNo varchar(15),wMonthlyRowID BIGINT, wGuid VARCHAR(30), 
        wUpdBy BIGINT, wUpdDt DATETIME, wGrpTotAmt_Cash NUMERIC(18, 4), 
        wIsInternal VARCHAR(1),wIsTransfer VARCHAR(1), wIsInterest VARCHAR(1), 
        wInterestYearMth varchar(6), wAuthBy BIGINT, wIOURefNo varchar(15), 
        wGuidType VARCHAR(15), wCustomerRid BIGINT, 
        wSettleInstantTranNo varchar(14), wToken VARCHAR(40)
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
			
			-- MAIN Logic here, example here is inserting dataset to eChipTran
			INSERT INTO 
				eChipTran(RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, 
				wCounter, wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCashChip, 
				wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wRemark, wStatus, 
				wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow, 
				wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
				wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, 
				wCurrCode, wFxRate, wMonthlyRowID, wToken, wIsTransfer)
			SELECT
            	-- Can use dbo.fnGetAllFieldNameInTable('eChipTran','','N','N','N','') to get below string
				RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, 
				wCounter, wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCashChip, 
				wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wRemark, wStatus, 
				wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow, 
				wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
				wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, 
				wCurrCode, wFxRate, wMonthlyRowID, wToken, wIsTransfer
			FROM
				#sDataSet
        END
        ELSE IF @pActionType = 'U' BEGIN
        	-- Comment field(s) not allow to update
        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				ct
            SET
            	-- Can use dbo.fnGetAllFieldNameInTable('eChipTran','','N','N','Y','tmp') to get below string
				wCompNo = tmp.wCompNo, wCageCodeIn = tmp.wCageCodeIn, wDate = tmp.wDate, 
                wCurDateTime = tmp.wCurDateTime, wShift = tmp.wShift, wOrgDate = tmp.wOrgDate, wCounter = tmp.wCounter, 
                wTranType = tmp.wTranType, wAgentCodeIn = tmp.wAgentCodeIn, wDepositor = tmp.wDepositor, wRefNo = tmp.wRefNo, 
                wChipCode = tmp.wChipCode/*, wCashChip = tmp.wCashChip, wNNChip = tmp.wNNChip */, wCashChip_ToNew = tmp.wCashChip_ToNew, 
                wNNChip_ToNew = tmp.wNNChip_ToNew, wStoreType = tmp.wStoreType, wType = tmp.wType, wRemark = tmp.wRemark, 
                wStatus = tmp.wStatus, wLastSettleDate = tmp.wLastSettleDate, wTotSetAmt_Cash = tmp.wTotSetAmt_Cash, wTotSetAmt_NN = tmp.wTotSetAmt_NN, 
                wPeriodCodeIn = tmp.wPeriodCodeIn, wPrtPage = tmp.wPrtPage, wPrtRow = tmp.wPrtRow, wLinkRefNo = tmp.wLinkRefNo, 
                wGuid = tmp.wGuid, wUpdBy = tmp.wUpdBy, wUpdDt = tmp.wUpdDt, wGrpTotAmt_Cash = tmp.wGrpTotAmt_Cash, 
                wIsInternal = tmp.wIsInternal, wIsInterest = tmp.wIsInterest, wInterestYearMth = tmp.wInterestYearMth, wAuthBy = tmp.wAuthBy, 
                wIOURefNo = tmp.wIOURefNo, wGuidType = tmp.wGuidType, wCustomerRid = tmp.wCustomerRid, wSettleInstantTranNo = tmp.wSettleInstantTranNo, 
                wCurrCode = tmp.wCurrCode, wFxRate = tmp.wFxRate, wMonthlyRowID = tmp.wMonthlyRowID, wToken = tmp.wToken, 
                wIsTransfer = tmp.wIsTransfer
            FROM
            	eChipTran ct 
            INNER JOIN
            	#sDataSet tmp ON ct.RowID = tmp.RowID
        END
        ELSE IF @pActionType = 'D' BEGIN
        	--DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
	IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL
		DROP TABLE #sDataSet
END
GO
