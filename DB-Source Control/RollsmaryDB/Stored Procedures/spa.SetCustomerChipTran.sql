SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustomerChipTran]
(
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pRtnTable		CHAR(1),		-- Y | N
	@pRtnRowID		BIGINT = 0 OUTPUT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eCustomerChipTran', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	--SELECT * FROM @sReturnRowID RETURN;
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eCustomerChipTran
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,wCompNo int,wCageCodeIn varchar(10),wDate datetime,wCurDateTime datetime2(7),
	    wShift varchar(1),wOrgDate datetime,wCounter varchar(2),wTranType varchar(2),wAgentCodeIn varchar(18),
	    wRefNo nvarchar(15),wChipCode varchar(10),wCashChip numeric(18, 4),wNNChip numeric(18, 4),wCashChip_ToNew numeric(18, 4),
	    wNNChip_ToNew numeric(18, 4),wStoreType varchar(10),wType varchar(10),wRemark nvarchar(500),wStatus varchar(2),
	    wLastSettleDate datetime,wTotSetAmt_Cash numeric(18, 4),wTotSetAmt_NN numeric(18, 4),wPeriodCodeIn varchar(14),wPrtPage int,
	    wPrtRow int,wLinkRefNo nvarchar(15),wGuid varchar(30),wUpdBy bigint,wUpdDt datetime2(7),
	    wGrpTotAmt_Cash numeric(18, 4),wIsInternal varchar(1),wIsInterest varchar(1),wInterestYearMth varchar(6),wAuthBy bigint,
	    wIOURefNo nvarchar(15),wGuidType varchar(15),wCustomerRid bigint,wSettleInstantTranNo varchar(20),wCurrCode varchar(5),
	    wFxRate numeric(12,6),wMonthlyRowID bigint,wToken varchar(40),wIsTransfer varchar(1)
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
			SELECT @sRecCount = COUNT(1) FROM #sDataSet;
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
					
				UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;
	            SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
				
			-- MAIN Logic here, example here is inserting dataset to eCustomerChipTran
			INSERT INTO 
				[dbo].[eCustomerChipTran](RowID,wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wCounter,wTranType,wAgentCodeIn,
	                wRefNo,wChipCode,wCashChip,wNNChip,wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,
	                wLastSettleDate,wTotSetAmt_Cash,wTotSetAmt_NN,wPeriodCodeIn,wPrtPage,
	                wPrtRow,wLinkRefNo,wGuid,wUpdBy,wUpdDt,wGrpTotAmt_Cash,wIsInternal,wIsInterest,wInterestYearMth,wAuthBy,
	                wIOURefNo,wGuidType,wCustomerRid,wSettleInstantTranNo,wCurrCode,wFxRate,wMonthlyRowID,wToken,wIsTransfer)
			SELECT
	            -- Can use dbo.fnGetAllFieldNameInTable('eCustomerChipTran','','N','N','N','') to get below string
				RowID,wCompNo,wCageCodeIn,wDate,dbo.fnUTC8Now(),wShift,wOrgDate,wCounter,wTranType,wAgentCodeIn,
	            wRefNo,wChipCode,wCashChip,wNNChip,wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,
	            wLastSettleDate,wTotSetAmt_Cash,wTotSetAmt_NN,wPeriodCodeIn,wPrtPage,
	            wPrtRow,wLinkRefNo,wGuid,wUpdBy,wUpdDt,wGrpTotAmt_Cash,wIsInternal,wIsInterest,wInterestYearMth,wAuthBy,
	            wIOURefNo,wGuidType,wCustomerRid,wSettleInstantTranNo,wCurrCode,wFxRate,wMonthlyRowID,wToken,wIsTransfer
			FROM
				#sDataSet;
	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE t
	        SET	wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wDate = tmp.wDate,wCurDateTime = tmp.wCurDateTime,wShift = tmp.wShift,
	            wOrgDate = tmp.wOrgDate,wCounter = tmp.wCounter,wTranType = tmp.wTranType,wAgentCodeIn = tmp.wAgentCodeIn,wRefNo = tmp.wRefNo,
	            wChipCode = tmp.wChipCode,wCashChip = tmp.wCashChip,wNNChip = tmp.wNNChip,wCashChip_ToNew = tmp.wCashChip_ToNew,wNNChip_ToNew = tmp.wNNChip_ToNew,
	            wStoreType = tmp.wStoreType,wType = tmp.wType,wRemark = tmp.wRemark,wStatus = tmp.wStatus,wLastSettleDate = tmp.wLastSettleDate,
	            wTotSetAmt_Cash = tmp.wTotSetAmt_Cash,wTotSetAmt_NN = tmp.wTotSetAmt_NN,wPeriodCodeIn = tmp.wPeriodCodeIn,wPrtPage = tmp.wPrtPage,wPrtRow = tmp.wPrtRow,
	            wLinkRefNo = tmp.wLinkRefNo,wGuid = tmp.wGuid,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wGrpTotAmt_Cash = tmp.wGrpTotAmt_Cash,
	            wIsInternal = tmp.wIsInternal,wIsInterest = tmp.wIsInterest,wInterestYearMth = tmp.wInterestYearMth,wAuthBy = tmp.wAuthBy,wIOURefNo = tmp.wIOURefNo,
	            wGuidType = tmp.wGuidType,wCustomerRid = tmp.wCustomerRid,wSettleInstantTranNo = tmp.wSettleInstantTranNo,wCurrCode = tmp.wCurrCode,wFxRate = tmp.wFxRate,
	            wMonthlyRowID = tmp.wMonthlyRowID,wToken = tmp.wToken,wIsTransfer = tmp.wIsTransfer
	        FROM
	            [dbo].[eCustomerChipTran] t 
	        INNER JOIN
	            #sDataSet tmp ON t.RowID = tmp.RowID
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	
		-- Return RowID affected
		IF @pRtnTable = 'Y' BEGIN
			SELECT TOP 1 @pRtnRowID = RowID	FROM #sDataSet;
				
			SELECT RowID FROM #sDataSet;
		END
		ELSE
		BEGIN
			SELECT TOP 1 @pRtnRowID = RowID	FROM #sDataSet;
		END
		
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT;
	    END			
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000);	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID);
						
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
