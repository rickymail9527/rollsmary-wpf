SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SetCustomerChipTran]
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
	    @sDocHandle				INT;

	DECLARE @pCurrCode varchar(5), @pCompNo int, @pType varchar(10), @pTranType varchar(2), @pNewRefNo nvarchar(15), @pRefo nvarchar(15), @pCashChip decimal(18,4),
			@pNNChip decimal(18,4), @pDate datetime, @pPrtRow int, @pCustomerRowID bigint, @pCageCodeIn varchar(10), @pPeriodCodeIn varchar(14), @pShift varchar(1), 
			@pIOURefNo nvarchar(15), @pGuid varchar(17);
	DECLARE @dFxRate decimal(18,4),  @dIsAutoGenRefNo bit = 0, @dNewRefNo nvarchar(15), @dPrtPage int = 1, @dPrtRow int = 1, @dCurDateTimeLastSecond DATETIME2(7),
			@dCurDateTime DATETIME2(7);
	DECLARE @sLocationGrp AS NVARCHAR(15) = '', @sTmpRowId bigint, @sCashChip decimal(18,4), @sNNChip decimal(18,4), @sTotSetAmt_Cash decimal(18,4), @sTotSetAmt_NN decimal(18,4),
			@sMaxNumPerCard int = 10, @sCsRowId bigint, @sCustomerBalAmount decimal(18,4) = 0, @sCustomerCageBalAmount decimal(18,4) = 0;

	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	--select * from @sReturnRowID
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	DECLARE  @tbl TABLE(
		wRowNum				  int				  NULL,
		RowID                 bigint              NULL,
		wCompNo               int                 NULL,
		wCageCodeIn           varchar(10)         NULL,
		wDate                 datetime            NULL,
		wCurDateTime          datetime2           NULL,
		wShift                varchar(1)          NULL,
		wOrgDate              datetime            NULL,
		wCounter              varchar(2)          NULL,
		wTranType             varchar(2)          NULL,
		wAgentCodeIn          varchar(18)         NULL,
		wRefNo                nvarchar(15)        NULL,
		wChipCode             varchar(10)         NULL,
		wCashChip             decimal(18,4)       NULL,
		wNNChip               decimal(18,4)       NULL,
		wCashChip_ToNew       decimal(18,4)       NULL,
		wNNChip_ToNew         decimal(18,4)       NULL,
		wStoreType            varchar(10)         NULL,
		wType                 varchar(10)         NULL,
		wRemark               nvarchar(500)       NULL,
		wStatus               varchar(2)          NULL,
		wLastSettleDate       datetime            NULL,
		wTotSetAmt_Cash       decimal(18,4)       NULL,
		wTotSetAmt_NN         decimal(18,4)       NULL,
		wPeriodCodeIn         varchar(14)         NULL,
		wPrtPage              int                 NULL,
		wPrtRow               int                 NULL,
		wLinkRefNo            nvarchar(15)        NULL,
		wGuid                 varchar(17)         NULL,
		wUpdBy                bigint              NULL,
		wUpdDt                datetime2           NULL,
		wGrpTotAmt_Cash       decimal(18,4)       NULL,
		wIsInternal           varchar(1)          NULL,
		wIsInterest           varchar(1)          NULL,
		wInterestYearMth      varchar(6)          NULL,
		wAuthBy               bigint              NULL,
		wIOURefNo             nvarchar(15)        NULL,
		wGuidType             varchar(15)         NULL,
		wCustomerRowID        bigint              NULL,
		wSettleInstantTranNo  varchar(20)         NULL,
		wCurrCode             varchar(5)          NULL,
		wFxRate               decimal(18,4)       NULL,
		wMonthlyRowID         bigint              NULL,
		wToken                varchar(40)         NULL,
		wIsTransfer           varchar(1)          NULL,
		wNewRefNo			  nvarchar(15)        NULL
	);

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	INSERT INTO @tbl(wRowNum, RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew
		,wNNChip_ToNew, wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt
		,wGrpTotAmt_Cash, wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRowID, wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken
		,wIsTransfer, wNewRefNo)
	(SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY wAgentCodeIn), RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wRefNo, wChipCode
		,wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew,wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow
		,wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash,wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRowID, wSettleInstantTranNo, wCurrCode
		,wFxRate, wMonthlyRowID, wToken, wIsTransfer, wNewRefNo
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (RowID bigint,wCompNo int,wCageCodeIn varchar(10),wDate datetime,wCurDateTime datetime2,wShift varchar(1),
			wOrgDate datetime,wCounter varchar(2),wTranType varchar(2),wAgentCodeIn varchar(18),wRefNo nvarchar(15),wChipCode varchar(10),
			wCashChip decimal(18,4),wNNChip decimal(18,4),wCashChip_ToNew decimal(18,4),wNNChip_ToNew decimal(18,4),wStoreType varchar(10),wType varchar(10),
			wRemark nvarchar(500),wStatus varchar(2),wLastSettleDate datetime,wTotSetAmt_Cash decimal(18,4),wTotSetAmt_NN decimal(18,4),wPeriodCodeIn varchar(14),
			wPrtPage int,wPrtRow int,wLinkRefNo nvarchar(15),wGuid varchar(17),wUpdBy bigint,wUpdDt datetime2,
			wGrpTotAmt_Cash decimal(18,4),wIsInternal varchar(1),wIsInterest varchar(1),wInterestYearMth varchar(6),wAuthBy bigint,wIOURefNo nvarchar(15),
			wGuidType varchar(15),wCustomerRowID bigint,wSettleInstantTranNo varchar(20),wCurrCode varchar(5),wFxRate decimal(18,4),wMonthlyRowID bigint,
			wToken varchar(40),wIsTransfer varchar(1), wNewRefNo nvarchar(15))
	);

	BEGIN TRY
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		--Update wTelbCustomerID(電投客戶);
		SELECT @sRecCount = COUNT(*) FROM @tbl;
		SET @sRuningIndex = 1 ;
		WHILE @sRuningIndex <= @sRecCount BEGIN			
			SELECT @dFxRate = dbo.fnGetCurrRate(wCurrCode, 'HKD', 1), @pCompNo = wCompNo, @pType = wType, @pTranType = wTranType, @pRefo = wRefNo, @pNewRefNo = wNewRefNo
				,@pCashChip = wCashChip, @pNNChip = wNNChip, @pDate = wDate, @pPrtRow = wPrtRow, @pCageCodeIn = wCageCodeIn, @pCustomerRowID = wCustomerRowID, @pShift = wShift
				,@pPeriodCodeIn = wPeriodCodeIn, @pIOURefNo = wIOURefNo, @pGuid = wGuid
				FROM @tbl WHERE wRowNum = @sRuningIndex;

			SET @pRefo = dbo.fnTrim(ISNULL(@pRefo, ''));
			SET @pNewRefNo = dbo.fnTrim(ISNULL(@pNewRefNo, ''));
			IF @dFxRate = -1
				RAISERROR (N'沒有此貨幣', 16, 1);

			SELECT TOP 1 @pDate = cs.wDate, @pShift = cs.wShift, @pPeriodCodeIn = sp.wPeriodCodeIn 
				FROM dbo.eCompShift AS cs
					 INNER JOIN	dbo.mSettlePeriod AS sp ON cs.wCompNo = sp.wCompNo AND cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate
				WHERE cs.wCompNo = @pCompNo	AND	cs.wComplete = 0
				ORDER BY cs.wDate DESC, cs.wShift DESC;

			IF @pType = 'I'
			BEGIN
				SELECT TOP 1 @sLocationGrp = wLocationGrp FROM dbo.mCompany WHERE wCompNo = @pCompNo;
				IF EXISTS (SELECT RowID FROM dbo.mSysTable WHERE wItemCode = 'IS_AUTOGEN_CUSTOMERCHIPI_D_REFNO' AND wValue = 'Y')
				BEGIN
					SET @dIsAutoGenRefNo = 1;
					IF @pTranType = 'CS'
					BEGIN											
						EXEC [spa].[AutoGenReferNo]
						--(
							@pCompNo		= @pCompNo,
							@pLocationGrp	= @sLocationGrp,
							@pType			= 'CHIPI_D',
							@pUserLineGrp	= '',
							@pRefNo			= @pRefo OUTPUT;
						--)
					END
				END

				--Final Check: RefNo
				IF @pTranType = 'CS' AND EXISTS (SELECT RowID FROM dbo.eCustomerChipTran WHERE wRefNo = @pRefo)
					RAISERROR (N'RefNo Exists', 16, 1);

				IF dbo.fnTrim(ISNULL(@pRefo, '')) = ''
					RAISERROR (N'RefNo is Empty', 16, 1);

				--Update CS Data
				IF @pTranType = 'CR'
				BEGIN
					SELECT TOP 1 @sCsRowId = RowID, @sCashChip = wCashChip, @sTotSetAmt_Cash = wTotSetAmt_Cash, @sNNChip = wNNChip, @sTotSetAmt_NN = wTotSetAmt_NN
						FROM dbo.eCustomerChipTran WHERE wRefNo = @pRefo AND wType = 'I' AND wTranType = 'CS';
					IF @sCsRowId IS NULL
						--CR chip tran has no CS
						RAISERROR (N'No CS Record', 16, 1);
					ELSE
					BEGIN
						IF @pCashChip > @sCashChip - ISNULL(@sTotSetAmt_Cash, 0) OR @pNNChip > @sNNChip - ISNULL(@sTotSetAmt_NN, 0)
							RAISERROR (N'Return Amount Excess', 16, 1);
						
						-- 舊代碼看起來沒有用了... liGY -- 2015-06-26
						--UPDATE dbo.eCustomerChipTran SET wTotSetAmt_Cash = wTotSetAmt_Cash + @pCashChip, wTotSetAmt_NN = wTotSetAmt_NN + @pNNChip, wLastSettleDate = @pDate 
						--	WHERE RowID = @sCsRowId;

						IF @sCashChip <> @pCashChip OR @sNNChip <> @pNNChip
						BEGIN
							IF @dIsAutoGenRefNo = 1
								EXEC [spa].[AutoGenReferNo]
								--(
									@pCompNo		= -1,
									@pLocationGrp	= @sLocationGrp,
									@pType			= 'CHIPI_D',
									@pUserLineGrp	= '',
									@pRefNo			= @pNewRefNo OUTPUT;
								--)
							--Final Check: RefNo
							IF EXISTS (SELECT RowID FROM dbo.eCustomerChipTran WHERE wRefNo = @pNewRefNo)
								RAISERROR (N'RefNo Exists', 16, 1);
						END
					END
				END

				--- InsertECustomerChipTran Start
				SELECT TOP 1 @sMaxNumPerCard = CAST(wValue AS int) FROM dbo.mSysTable WHERE wItemCode = 'MAX_REC_PER_CARD';
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

				IF ISNULL(@pPrtRow, 0) = 0
				BEGIN
					SELECT TOP 1 @sTmpRowId = RowID, @dPrtPage = ISNULL(wPrtPage, 1), @dPrtRow = ISNULL(wPrtRow, 0) + 1
						FROM eCustomerChipTran WHERE wCageCodeIn = @pCageCodeIn AND wCustomerRid = @pCustomerRowID AND wType = @pType ORDER BY RowID DESC;

					IF @sTmpRowId IS NOT NULL AND @dPrtRow > @sMaxNumPerCard
						SELECT @dPrtPage = @dPrtPage + 1, @dPrtRow = @dPrtRow - @sMaxNumPerCard;						
				END

				INSERT INTO [dbo].[eCustomerChipTran] (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wRefNo, wChipCode, wCashChip
					,wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow
					,wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo
					,wCurrCode, wFxRate, wMonthlyRowID, wToken, wIsTransfer)
				SELECT @sRowID, @pCompNo, @pCageCodeIn, @pDate, DATEADD(ms, RowID * 0.01, dbo.fnUTC8Now()), @pShift, wOrgDate, wCounter, @pTranType, wAgentCodeIn, @pRefo, wChipCode
					,@pCashChip, @pNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, @pType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, @pPeriodCodeIn, @dPrtPage
					,@dPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, @pCustomerRowID
					,wSettleInstantTranNo, @pCurrCode, @dFxRate, wMonthlyRowID, wToken, wIsTransfer
					FROM @tbl WHERE wRowNum = @sRuningIndex;

				--- InsertECustomerChipTran end

				IF ISNULL(@pRefo, '') <>'' AND ISNULL(@pNewRefNo, '') <> '' AND @pTranType = 'CR' AND @pType = 'I'
				BEGIN
					IF (@sCashChip <> @pCashChip OR @sNNChip <> @pNNChip)
					BEGIN
						UPDATE [dbo].[eCustomerChipTran] SET wCashChip_ToNew = @sCashChip - @pCashChip, wCashChip = @sCashChip, wStatus = 'C' WHERE RowID = @sRowID;

						--- InsertECustomerChipTran start						
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

						SET @dFxRate = 0;
						SELECT @dPrtPage = wPrtPage, @dPrtRow = wPrtRow, @pCageCodeIn = wCageCodeIn, @pType = wType, @dFxRate = dbo.fnGetCurrRate(wCurrCode, 'HKD', 1) 
							FROM dbo.eCustomerChipTran WHERE RowID = @sCsRowId;

						IF @dFxRate = -1
							RAISERROR (N'沒有此貨幣', 16, 1);

						IF ISNULL(@dPrtRow, 0) = 0
						BEGIN
							SELECT TOP 1 @sTmpRowId = RowID, @dPrtPage = ISNULL(wPrtPage, 1), @dPrtRow = ISNULL(wPrtRow, 0) + 1
								FROM dbo.eCustomerChipTran WHERE wCageCodeIn = @pCageCodeIn AND wCustomerRid = @pCustomerRowID AND wType = @pType ORDER BY RowID DESC;

							IF @sTmpRowId IS NOT NULL AND @dPrtRow > @sMaxNumPerCard
								SELECT @dPrtPage = @dPrtPage + 1, @dPrtRow = @dPrtRow - @sMaxNumPerCard;						
						END

						INSERT INTO [dbo].[eCustomerChipTran] (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wRefNo, wChipCode
							,wCashChip, wNNChip, wStoreType, wType, wRemark, wStatus, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow
							,wLinkRefNo, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIOURefNo, wCustomerRid, wCurrCode, wFxRate)
						SELECT @sRowID, wCompNo, wCageCodeIn, @pDate, dbo.fnUTC8Now(), @pShift, wCurDateTime, wCounter, wTranType, wAgentCodeIn, @pNewRefNo, wChipCode
							,wCashChip - @pCashChip, wNNChip - @pNNChip, wStoreType, wType, wRemark, 'O', 0, 0, wPeriodCodeIn, @dPrtPage
							,@dPrtRow, wRefNo, wUpdBy, dbo.fnUTC8Now(), 0, @pIOURefNo,  @pCustomerRowID, wCurrCode, @dFxRate
							FROM dbo.eCustomerChipTran WHERE RowID = @sCsRowId;
						--- InsertECustomerChipTran end
					END
				END

				-- update csData strat
				UPDATE dbo.eCustomerChipTran 
					SET wLastSettleDate = @pDate, wCashChip_ToNew = wCashChip - @pCashChip, wNNChip_ToNew = wNNChip - @pNNChip, wTotSetAmt_Cash = wCashChip, wTotSetAmt_NN = wNNChip
						,wStatus = 'C'
					WHERE RowID = @sCsRowId;
				-- update csData end
			END
			ELSE IF @pType = 'TB'
			BEGIN
				SET @pGuid = REPLACE(REPLACE(REPLACE(REPLACE(CONVERT(VARCHAR(23), dbo.fnUTC8Now(), 121), '-',''),' ',''),':',''),'.','');
				SET @dCurDateTime = dbo.fnUTC8Now();
				SET @dCurDateTimeLastSecond = DATEADD(ss, -1, @dCurDateTime);
				IF @pTranType = 'CR'
				BEGIN
					SELECT @sCustomerBalAmount = SUM(wTelBChip) FROM dbo.mCustomerBal WHERE wCustomerRID = @pCustomerRowID AND wCurrCode = @pCurrCode;
					SELECT @sCustomerCageBalAmount = SUM(wTelBChip) FROM dbo.mCustomerBal WHERE wCustomerRID = @pCustomerRowID AND wCurrCode = @pCurrCode AND wCompNo = @pCompNo;

					IF @sCustomerBalAmount < @pCashChip
					BEGIN
						SET @pErrMsg = N'超額提款, (' + dbo.FormatNumber((@sCustomerBalAmount / 10000),4,0) + ')';
						RAISERROR(@pErrMsg, 16, 1);
					END

					--IF @sCustomerCageBalAmount < @pCashChip
					--BEGIN
						
					--END
				END
			END
			SET @sRuningIndex = @sRuningIndex + 1;
		END
			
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
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage, CONVERT(varchar,ERROR_LINE()));
			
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
