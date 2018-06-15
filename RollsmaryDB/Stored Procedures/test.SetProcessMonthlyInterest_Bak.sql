SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create PROCEDURE [test].[SetProcessMonthlyInterest_Bak]
	@pXML		    XML, --vwMonthlyInterest
	--LoginInfo--------------------------
	@pCageCodeIn    VARCHAR(14),
	@pCompNo        INT,
	@pInputDate		DATETIME,
	@pInputShift	VARCHAR(1) = '',
	@pPeriodCodeIn  NVARCHAR(14) = '',
	@pCounter		NVARCHAR(2) = '1',
	@pLineGrp	    NVARCHAR(10),
	--LoginInfo--------------------------

	@pIsMonthlySendInterest BIT,
	--@pNewLine	NVARCHAR(10),

	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'vwMonthlyInterest', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT


	DECLARE
	--Lang------------------------------
	@lYear NVARCHAR(4) = N'年',
	@lMonth NVARCHAR(2) = N'月',
	@lCapitalM NVARCHAR(100) = N'月息單',
	@lPayment NVARCHAR(100) = N'派發',
	@lCreditTypeMonRate NVARCHAR(100) = N'月息',
	@lTenk NVARCHAR(100) = N'萬',
	@lInterestRate NVARCHAR(100) = N'利率',
	@lDeduct NVARCHAR(100) = N'扣取',
	@lPenalty NVARCHAR(100) = N'罰息',
	@lReal NVARCHAR(100) = N'實出',
	@lPoint NVARCHAR(100) = N'積分',
	@lCancel NVARCHAR(100) = N'取消'
	--@pNewLine	NVARCHAR(10) = CHAR(13) + CHAR(10)
	--Lang------------------------------

	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	DECLARE  @rtn TABLE (
		RowID BIGINT,
		wTable VARCHAR(50),
		wInputRowID BIGINT,
		wCageTotal NUMERIC(18, 4),
		wGrpTotal NUMERIC(18, 4),
		wGrpAllTotal NUMERIC(18, 4)
		)
		--SELECT * FROM @rtn RETURN
	DECLARE @tempEM TABLE
	(
		RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wShift CHAR(1), 
		wAgentCodeIn VARCHAR(14), wAgentCode_Display NVARCHAR(30), wAgentCName NVARCHAR(30), 
		wCapitalTranRid BIGINT, wCustomerRid BIGINT, wCurrCode VARCHAR(3),wRefNo VARCHAR(15), wDepositDateTime DATETIME2, 
		wYearMth VARCHAR(6),wTtlRolling NUMERIC,wTtlCapitalAmount NUMERIC,wOrgPoint NUMERIC(18, 4),wPoint NUMERIC,wOrgInterestAmount NUMERIC,wConfrimPoint NUMERIC,wIsPartialPoint CHAR(1),
		wInterestDate DATETIME2, wCapitalAmount NUMERIC, wRate NUMERIC(7,4), wInterestAmount NUMERIC, 
		wTtlPenalty NUMERIC, wOrgChargePenalty numeric(18, 4),wChargePenalty NUMERIC, wRealPenalty NUMERIC, wRealInterestAmount NUMERIC, 
		wConfrimInterestAmount NUMERIC, wConfrimPenalty NUMERIC, wPeriodCodeIn VARCHAR(14), 
		wCurDateTime DATETIME2,wPenaltyID BIGINT, wRemark NVARCHAR(1000), wStatus CHAR(1), wCrtBy BIGINT, 
		wUpdBy BIGINT, wUpdDt DATETIME2,wGuid VARCHAR(30)
	)

	DECLARE @tMonthlyInterest TABLE
	(
		RowID bigint,wCompNo int,wCageCodeIn varchar(14),wShift char(1),wAgentCodeIn varchar(14),
	    wAgentCode_Display nvarchar(30),wAgentCName nvarchar(30),wCapitalTranRid bigint,wCurrCode varchar(3),
	    wCustomerRid bigint,wRefNo varchar(15),wDepositDateTime datetime2(7),wTtlRolling numeric(22, 4),wTtlCapitalAmount numeric(18, 4),
	    wYearMth varchar(6),wOrgPoint NUMERIC(18, 4),wPoint numeric(18, 4),wIsPartialPoint char(1),wOrgInterestAmount NUMERIC,wConfrimPoint NUMERIC,wInterestDate date,wCapitalAmount numeric(18, 4),
	    wRate numeric(7, 4),wInterestAmount numeric(18, 4),wTtlPenalty numeric(18, 4),wOrgChargePenalty numeric(18, 4),wChargePenalty numeric(18, 4),wRealPenalty numeric(18, 4),
	    wRealInterestAmount numeric(18, 4),wConfrimInterestAmount numeric(18, 4),wConfrimPenalty numeric(18, 4),wPeriodCodeIn varchar(14),wCurDateTime datetime2(7),
	    wPenaltyID bigint,wRemark nvarchar(1000),wGuid VARCHAR(30),wStatus char(1),wCrtBy bigint,wUpdBy bigint,
	    wUpdDt datetime2(7)
	)

	DECLARE @tChipTran TABLE
	(
		RowID bigint,wCompLocation varchar(50),wCompLocationGrp varchar(15),wCompNo int,wCageCodeIn varchar(14),
	    wDate date,wCurDateTime datetime2(7),wShift char(1),wOrgDate datetime2(7),wCounter varchar(2),
	    wTranType varchar(2),wAgentCodeIn varchar(14),wDepositor nvarchar(50),wRefNo varchar(15),wChipCode varchar(10),
	    wCashChip numeric(18, 4),wNNChip numeric(18, 4),wCashChip_ToNew numeric(18, 4),wNNChip_ToNew numeric(18, 4),wStoreType varchar(10),
	    wType char(1),wRemark nvarchar(500),wStatus char(1),wLastSettleDate date,wTotSetAmt_Cash numeric(18, 4),
	    wTotSetAmt_NN numeric(18, 4),wGrpTotAmt_Cash numeric(18, 4),wPeriodCodeIn varchar(14),wPrtPage int,wPrtRow int,
	    wLinkRefNo varchar(15),wMonthlyRowID bigint,wGuid varchar(30),wUpdBy bigint,wUpdDt datetime2(7),
	    wIsInternal char(1),wIsTransfer char(1),wInterestYearMth varchar(6),wIsInterest char(1),wAuthBy bigint,
	    wIOURefNo varchar(15),wCompCName nvarchar(30),wCurrCode varchar(3),wCurrCName nvarchar(20),wFxRate numeric(12, 6),
	    wToken varchar(40),wTotalAmount numeric(19, 4),wAgentCode nvarchar(20),wAgentCode_Old nvarchar(20),wAgentCode_Src nvarchar(20),
	    wAgentCName nvarchar(30),wAgentEName nvarchar(40),wUpLvlAgentCodeIn varchar(14),wAllLevelAgentCodeIn varchar(200),wLineGrp varchar(10),
	    wViewGrp varchar(50),wTel nvarchar(150),wUserName nvarchar(30),wCashPendingAmount numeric(19, 4),wNNPendingAmount numeric(19, 4),
	    wAgentCode_Display nvarchar(30),wTotalPendingAmount numeric(21, 4),wTotalSetAmt numeric(19, 4),wTotalCashChip numeric(18, 4),wNewRefNo varchar(10),
	    wAuthCName nvarchar(30),wCustomerRid bigint--(eChipTran wCustomerRid)
	)

	DECLARE @tIOUPenalty TABLE
	(
		RowID bigint,wCompLocation varchar(50),wCompLocationGrp varchar(15),wCompNo int,wCageCodeIn varchar(14),
	    wDate date,wShift char(1),wCurDateTime datetime2(7),wPeriodCodeIn varchar(14),wTranNo varchar(14),
	    wAgentCodeIn varchar(14),wIOURid bigint,wRefNo varchar(15),wCreateDate date,wAmount numeric(18, 4),
	    wAmountHKD numeric(18, 4),wCreditDays int,wPenaltyStartDate date,wBFRemain numeric(18, 4),wBFRemainHKD numeric(18, 4),
	    wCompCurrCode varchar(3),wCurrCode varchar(3),wFxRate numeric(12, 6),wRtnAmt numeric(18, 4),wRtnAmtHKD numeric(18, 4),
	    wRtnDate date,wPenaltyDays int,wPenaltyRate numeric(18, 4),wCurPenalty numeric(18, 4),wCurPenaltyHKD numeric(18, 4),
	    wRemainAmt numeric(18, 4),wRemainAmtHKD numeric(18, 4),wDisable_Permanent smallint,wDisable_Current smallint,wInAmt numeric(18, 4),
	    wInAmtHKD numeric(18, 4),wOutAmt numeric(18, 4),wOutAmtHKD numeric(18, 4),wSettleTranNo varchar(14),wTotSettleAmt numeric(18, 4),
	    wTotSettleAmtHKD numeric(18, 4),wItemType varchar(15),wRemark nvarchar(150),wUpdBy bigint,wUpdDt datetime2(7),
	    wStatus char(1),wActionType varchar(10),wLastSettleDate date,wPenaltyRID bigint,wSystem varchar(1),
	    wOutstandAmt numeric(19, 4),wOutstandAmtHKD numeric(19, 4),wCompCName nvarchar(30),wCompEName nvarchar(40),wCompSeq int,
	    wUpdCName nvarchar(30),wUpdEName nvarchar(40),wAgentCode nvarchar(20),wAgentCName nvarchar(30),wAgentEName nvarchar(40),
	    wLineGrp nvarchar(10),wViewGrp varchar(50),wAgentCode_Display nvarchar(30),wYearMth varchar(6),wUpdExpItem int,
	    wDisable_CurrentSign varchar(1),wDisable_PermanentSign varchar(1),wPen_YearMth varchar(6),wPen_RefNo varchar(15),wPen_PenaltyDay int,
	    wPen_PenaltyRate numeric(18, 4),wPen_CurPenalty numeric(18, 4),wPen_OutstandAmt numeric(19, 4),wPen_CurPenaltHKDy numeric(18, 4),wPen_OutstandAmtHKD numeric(19, 4),
	    wMType varchar(5),wSettleType varchar(10),wGuid VARCHAR(30),wSettleCurrCode varchar(3)
	)

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  vwMonthlyInterest
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	    *
	INTO
	    #sDataSetProcess
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,wCompNo int,wCageCodeIn varchar(14),wShift char(1),wAgentCodeIn varchar(14),
	                wAgentCode_Display nvarchar(30),wAgentCName nvarchar(30),wCapitalTranRid bigint,wCurrCode varchar(3),
	                wCustomerRid bigint,wRefNo varchar(15),wDepositDateTime datetime2(7),wTtlRolling numeric(22, 4),wTtlCapitalAmount numeric(18, 4),
	                wYearMth varchar(6),wOrgPoint numeric(18, 4),wPoint numeric(18, 4),wIsPartialPoint char(1),wOrgInterestAmount NUMERIC,wConfrimPoint NUMERIC,wInterestDate date,wCapitalAmount numeric(18, 4),
	                wRate numeric(7, 4),wInterestAmount numeric(18, 4),wTtlPenalty numeric(18, 4),wOrgChargePenalty numeric(18, 4),wChargePenalty numeric(18, 4),wRealPenalty numeric(18, 4),
	                wRealInterestAmount numeric(18, 4),wConfrimInterestAmount numeric(18, 4),wConfrimPenalty numeric(18, 4),wPeriodCodeIn varchar(14),wCurDateTime datetime2(7),
	                wPenaltyID bigint,wRemark nvarchar(1000),wStatus char(1),wCrtBy bigint,wUpdBy bigint,
	                wUpdDt datetime2(7),wGuid VARCHAR(30)
	)

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...

	DECLARE @cRowNum bigint,@pRtnCode int,@pProcessXML XML,@pChipTranXML XML,@pIOUPenaltyXML XML,@cStatus nvarchar(1);
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking

	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
  
		--Checking
  		IF ((SELECT COUNT(*) FROM #sDataSetProcess dsp
		INNER JOIN eMonthlyInterest mi 
		ON dsp.wRefNo = mi.wRefNo
		AND dsp.wYearMth = mi.wYearMth      
		WHERE mi.wStatus = 'S' AND dsp.wStatus = 'S') > 0)
		BEGIN
			SET @pErrCode = '444'
			SET @pErrMsg = N'月息不能重覆派發'
			RAISERROR (@pErrMsg, 16, 1);        
		END       

		DECLARE cur1 CURSOR LOCAL FOR
		SELECT wRowNum
		FROM #sDataSetProcess
		OPEN cur1
		FETCH NEXT FROM cur1 INTO @cRowNum
		WHILE @@FETCH_STATUS = 0
		BEGIN	
			DELETE FROM @tempEM;SET @cStatus = NULL;

			IF (SELECT COUNT(*) FROM #sDataSetProcess WHERE wRowNum = @cRowNum AND wStatus = 'S') >  0 BEGIN 
				UPDATE #sDataSetProcess SET wGuid = dbo.fnGetGuid(@pCompNo, 'MTI')--REPLACE(REPLACE(REPLACE(REPLACE(CONVERT(VARCHAR(30),DATEADD(HOUR,8,GETUTCDATE()),121),'-',''),' ',''),':',''),'.','') + '_' +  CAST (@pCompNo AS VARCHAR(4)) + '_' + 'MTI'
				WHERE wRowNum = @cRowNum 
			END 

		--SELECT @pProcessXML

			SELECT @pProcessXML = 
				(SELECT 
					*
					FROM #sDataSetProcess WHERE wRowNum = @cRowNum
					FOR XML RAW('Record'), ROOT('DataSet'))

			INSERT INTO @tempEM
			EXEC [spa].[eMonthlyInterestProcess] @pProcessXML,@pRtnCode

			INSERT INTO @sReturnRowID
			SELECT RowID FROM @tempEM

			SELECT TOP 1 @cStatus = wStatus FROM @tempEM


			--InvokeInsertRecords(vwMonthlyInterest _rtnRecord)
			IF @cStatus IN ('S','T')
			BEGIN
				DECLARE @submitChipLstCount int = 0,
						@sDebutAgentCodeIn varchar(14),
						@sDebutAgentCName nvarchar(50),
						@curDateTime datetime= DATEADD(HOUR,8,GETUTCDATE()),
						--@curDateTime datetime= DATEADD(SECOND,-1, DATEADD(HOUR,8,GETUTCDATE())),
						@guid VARCHAR(30) = dbo.fnGetGuid(@pCompNo, 'MTI'), -- Save chiptran --REPLACE(REPLACE(REPLACE(REPLACE(CONVERT(VARCHAR(30),DATEADD(HOUR,8,GETUTCDATE()),121),'-',''),' ',''),':',''),'.',''),
						@remark nvarchar(2000)='';
				SELECT TOP 1 @sDebutAgentCodeIn = wValue FROM mSysTable WHERE wItemCode = 'MI_SYSDEBUCTACC';
				SELECT TOP 1 @sDebutAgentCName = wCName FROM mAgent WHERE wAgentCodeIn = @sDebutAgentCodeIn;

				--EMonthlyInterestModel To vwMonthlyInterest
				INSERT INTO @tMonthlyInterest(RowID,wAgentCodeIn,wCageCodeIn,wCapitalAmount,wCapitalTranRid,wChargePenalty,wCompNo,wConfrimInterestAmount,wConfrimPenalty,wCrtBy,wCurDateTime,wPenaltyID,
					wCustomerRid,wDepositDateTime,wInterestAmount,wInterestDate,wPeriodCodeIn,wRealInterestAmount,wRealPenalty,wRefNo,wRemark,wShift,wStatus,wTtlPenalty,wUpdBy,wUpdDt,wAgentCName,wAgentCode_Display,
					wRate,wCurrCode,wYearMth,wTtlCapitalAmount,wTtlRolling,wPoint,wIsPartialPoint,wOrgInterestAmount,wConfrimPoint,wOrgPoint,wOrgChargePenalty,wGuid)
				SELECT TOP 1
					ISNULL(RowID, 0),
					wAgentCodeIn,
					wCageCodeIn,
					ISNULL(wCapitalAmount, 0),
					ISNULL(wCapitalTranRid, 0),
					ISNULL(wChargePenalty, 0),
					wCompNo,
					ISNULL(wConfrimInterestAmount, 0),
					ISNULL(wConfrimPenalty, 0 ),
					ISNULL(wCrtBy, 0 ),
					ISNULL(wCurDateTime, CONVERT(DATETIME, '1900-1-1')),
					wPenaltyID,
					wCustomerRid,
					wDepositDateTime,
					ISNULL(wInterestAmount, 0),
					ISNULL(wInterestDate, CONVERT(DATETIME, '1900-1-1')),
					wPeriodCodeIn,
					ISNULL(wRealInterestAmount, 0),
					ISNULL(wRealPenalty, 0),
					wRefNo,
					wRemark,
					wShift,
					wStatus,
					ISNULL(wTtlPenalty, 0),
					ISNULL(wUpdBy, 0),
					ISNULL(wUpdDt, CONVERT(DATETIME, '1900-1-1')),
					wAgentCName,
					wAgentCode_Display,
					wRate,
					wCurrCode,
					wYearMth,
					wTtlCapitalAmount,
					wTtlRolling,
					wPoint,
					wIsPartialPoint,
					ISNULL(wOrgInterestAmount, 0),
					ISNULL(wConfrimPoint, 0),
					ISNULL(wOrgPoint,0),ISNULL(wOrgChargePenalty,0),wGuid
				FROM @tempEM t

				IF @cStatus = 'S'
				BEGIN
					INSERT INTO @tChipTran(RowID,wCompNo,wCageCodeIn,wAgentCodeIn,wDepositor,wTranType,wType,wCurrCode,wCashChip,wNNChip,wChipCode,wMonthlyRowID,wStatus,wGuid,wIsInterest,wIsInternal,wIsTransfer,wRemark,
						wPeriodCodeIn,wDate,wShift,wCounter,wCurDateTime,wOrgDate,wAuthBy,wUpdBy,wUpdDt,wLineGrp,wFxRate,wStoreType)
					SELECT TOP 1
						 (SELECT COUNT(*) FROM @tChipTran),
						 wCompNo,
						 wCageCodeIn,
						 @sDebutAgentCodeIn,--// Now HardCode星1 SavedRecord.wAgentCodeIn, //AGENT
						 @sDebutAgentCName,
						 'CR',
						 'B',
						 wCurrCode,
						 wConfrimInterestAmount + (wConfrimPenalty/ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = t.wCurrCode AND wToCurrCode = 'HKD'),1)),
						 0,
						 'HKD',
						 RowID,
						 'O',
						 @guid,
						 'N',
						 'N',
						 'N',
						 wRemark + CHAR(13) + CHAR(10)+'['+ SUBSTRING(CONVERT(VARCHAR(30),wInterestDate,112),1,4) + @lYear + SUBSTRING(CONVERT(VARCHAR(30),wInterestDate,112),5,2) + @lMonth + ', ' + wAgentCode_Display + ' ' + wAgentCName + ' ' + @lCapitalM + wRefNo + @lPayment + @lCreditTypeMonRate + CONVERT(VARCHAR, CAST((wInterestAmount / 10000.0) AS money), 1) + @lTenk + '(' + @lInterestRate + CONVERT(VARCHAR, CAST(wRate AS money), 1) + '%), ' + '<wPenalty>' + ' ,' + @lReal + CONVERT(VARCHAR, CAST((wConfrimInterestAmount / 10000.0) AS money), 1) + @lTenk + (CASE WHEN @pIsMonthlySendInterest = 0 THEN  ', ' + @lPoint + CONVERT(VARCHAR, CAST((wConfrimPoint/ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = t.wCurrCode AND wToCurrCode = 'HKD'),0) ) AS money), 1) ELSE '' END) + ']',
						 @pPeriodCodeIn,
						 ISNULL(@pInputDate,@curDateTime),
						 @pInputShift,
						 @pCounter,
						 @curDateTime,
						 @curDateTime,
						 wUpdBy,
						 wUpdBy,
						 @curDateTime,
						 @pLineGrp,
						 ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = t.wCurrCode AND wToCurrCode = 'HKD'),0),
						 'WIN'
					FROM @tMonthlyInterest t

					--SET @submitChipLstCount = @submitChipLstCount + 1;

					--//存卡 IN數
					INSERT INTO @tChipTran(RowID,wCompNo,wCageCodeIn,wAgentCodeIn,wDepositor,wTranType,wType,wCurrCode,wCashChip,wNNChip,wChipCode,wMonthlyRowID,wStatus,wGuid,wIsInterest,wIsInternal,wIsTransfer,
							wLinkRefNo,wRemark,wPeriodCodeIn,wDate,wShift,wCounter,wCurDateTime,wOrgDate,wAuthBy,wUpdBy,wUpdDt,wLineGrp,wFxRate,wStoreType)
					SELECT TOP 1
						(SELECT COUNT(*) FROM @tChipTran),
						@pCompNo,
						@pCageCodeIn,
						wAgentCodeIn,
						wAgentCName,
						'CS',
						'B',
						wCurrCode,
						wConfrimInterestAmount,
						0,
						'HKD',
						RowID,
						'O',
						@guid,
						'N',
						'N',
						'N',
						wRefNo,
						wRemark + CHAR(13) + CHAR(10) +'['+ SUBSTRING(CONVERT(VARCHAR(30),wInterestDate,112),1,4) + @lYear + SUBSTRING(CONVERT(VARCHAR(30),wInterestDate,112),5,2) + @lMonth + ', ' + @lCapitalM + wRefNo + @lPayment + @lCreditTypeMonRate +  CONVERT(VARCHAR, CAST((wInterestAmount / 10000.0) AS money), 1) + @lTenk + '(' + @lInterestRate + CONVERT(VARCHAR, CAST(wRate AS money), 1) + '%), ' + '<wPenalty>'  + ' ,' + @lReal + CONVERT(VARCHAR, CAST((wConfrimInterestAmount / 10000.0) AS money), 1) + @lTenk + (CASE WHEN @pIsMonthlySendInterest = 0 THEN  ', ' + @lPoint + CONVERT(VARCHAR, CAST((wConfrimPoint/ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = t.wCurrCode AND wToCurrCode = 'HKD'),0) ) AS money), 1) ELSE '' END) + ']',
						@pPeriodCodeIn,
						ISNULL(@pInputDate,@curDateTime),
						@pInputShift,
						@pCounter,
						@curDateTime,
						@curDateTime,
						wUpdBy,
						wUpdBy,
						@curDateTime,
						@pLineGrp,
						ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = t.wCurrCode AND wToCurrCode = 'HKD'),0),
						'WIN'
					FROM @tMonthlyInterest t

					SELECT TOP 1 @remark = wRemark FROM @tChipTran WHERE wTranType = 'CS';

					IF (SELECT TOP 1 wConfrimPenalty FROM @tempEM) <> 0
					BEGIN
						INSERT INTO @tIOUPenalty(RowID,wTranNo,wCompNo,wCageCodeIn,wDate,wShift,wCurDateTime,wAgentCodeIn,wCurrCode,wOutAmt,wPeriodCodeIn,wUpdBy,wUpdDt,wStatus,wActionType,wSystem,wInAmt,wSettleTranNo,
							wTotSettleAmt,wBFRemain,wDisable_Permanent,wDisable_Current,wItemType,wMType,wSettleType,wRefNo,wRemark,wFxRate,wGuid,wSettleCurrCode)
						SELECT TOP 1
							0,
							'0',
							@pCompNo,
							@pCageCodeIn,
							ISNULL(@pInputDate,@curDateTime),
							@pInputShift,
							@curDateTime,
							wAgentCodeIn,
							'HKD',
							wConfrimPenalty,
							@pPeriodCodeIn,
							wUpdBy,
							@curDateTime,
							'O',
							'ADJ',
							'',
							0,
							'',
							0,
							0,
							0,
							0,
							'',
							'IOU',
							'INT',
							'',
							wRemark + CHAR(13) + CHAR(10)+'[' + SUBSTRING(CONVERT(VARCHAR(30),wInterestDate,112),1,4) + @lYear + SUBSTRING(CONVERT(VARCHAR(30),wInterestDate,112),5,2) + @lMonth + ', ' + wAgentCode_Display + ' ' + wAgentCName + ' ' + @lCapitalM + wRefNo + @lPayment + @lCreditTypeMonRate + CONVERT(VARCHAR, CAST((wInterestAmount / 10000.0) AS money), 1) + @lTenk + '(' + @lInterestRate + CONVERT(VARCHAR, CAST(wRate AS money), 1) + '%), ' +'<wPenalty>'  + ' ,' + @lReal + CONVERT(VARCHAR, CAST((wConfrimInterestAmount / 10000.0) AS money), 1) + @lTenk + (CASE WHEN @pIsMonthlySendInterest = 0 THEN  ', ' + @lPoint + CONVERT(VARCHAR, CAST((wConfrimPoint/ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = t.wCurrCode AND wToCurrCode = 'HKD'),0) ) AS money), 1) ELSE '' END) + ']',
							1,
							wGuid,wCurrCode
						FROM @tMonthlyInterest t
					END
				END
				ELSE
				BEGIN
					INSERT INTO @tChipTran(RowID,wCompNo,wCageCodeIn,wAgentCodeIn,wDepositor,wTranType,wType,wCashChip,wNNChip,wChipCode,wMonthlyRowID,wStatus,wGuid,wIsInterest,wIsInternal,wIsTransfer,wRemark,
						wPeriodCodeIn,wDate,wShift,wCounter,wCurDateTime,wOrgDate,wAuthBy,wUpdBy,wUpdDt,wLineGrp,wCurrCode,wFxRate,wStoreType)
					SELECT TOP 1
						 (SELECT COUNT(*) FROM @tChipTran),
						 wCompNo,
						 wCageCodeIn,
						 @sDebutAgentCodeIn,  --// Now HardCode星1 SavedRecord.wAgentCodeIn, //AGENT
						 @sDebutAgentCName,
						 'CS',
						 'B',
						 wConfrimInterestAmount + (wConfrimPenalty/ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = t.wCurrCode AND wToCurrCode = 'HKD'),1)),
						 0,
						 'HKD',
						 RowID,
						 'O',
						 @guid,
						 'N',
						 'N',
						 'N',
						 @lCancel + @lCreditTypeMonRate + ' ' +  wRemark + CHAR(13) + CHAR(10)+'[' + SUBSTRING(CONVERT(VARCHAR(30),wInterestDate,112),1,4) + @lYear + SUBSTRING(CONVERT(VARCHAR(30),wInterestDate,112),5,2) + @lMonth + ', ' + wAgentCode_Display + ' ' + wAgentCName + ' ' + @lCapitalM + wRefNo + @lPayment + @lCreditTypeMonRate + CONVERT(VARCHAR, CAST((wInterestAmount / 10000.0) AS money), 1) + @lTenk + '(' + @lInterestRate + CONVERT(VARCHAR, CAST(wRate AS money), 1) + '%), ' + '<wPenalty>'  + ' ,' + @lReal + CONVERT(VARCHAR, CAST((wConfrimInterestAmount / 10000.0) AS money), 1) + @lTenk + (CASE WHEN @pIsMonthlySendInterest = 0 THEN  ', ' + @lPoint + CONVERT(VARCHAR, CAST((wConfrimPoint/ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = t.wCurrCode AND wToCurrCode = 'HKD'),0) ) AS money), 1) ELSE '' END) + ']',
						 @pPeriodCodeIn,
						 ISNULL(@pInputDate,@curDateTime),
						 @pInputShift,
						 @pCounter,
						 @curDateTime,
						 @curDateTime,
						 wUpdBy,
						 wUpdBy,
						 @curDateTime,
						 @pLineGrp,
						 wCurrCode,
						 ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = t.wCurrCode AND wToCurrCode = 'HKD'),1),
						 'WIN'
					FROM @tMonthlyInterest t
					PRINT 'A'
					INSERT INTO @tChipTran(RowID,wCompNo,wCageCodeIn,wAgentCodeIn,wDepositor,wTranType,wType,wCurrCode,wCashChip,wNNChip,wChipCode,wMonthlyRowID,wStatus,wGuid,wIsInterest,wIsInternal,wIsTransfer,
						wLinkRefNo,wRemark,wPeriodCodeIn,wDate,wShift,wCounter,wCurDateTime,wOrgDate,wAuthBy,wUpdBy,wUpdDt,wLineGrp,wFxRate,wStoreType)
					SELECT TOP 1
						(SELECT COUNT(*) FROM @tChipTran),
						@pCompNo,
						@pCageCodeIn,
						wAgentCodeIn,
						wAgentCName,
						'CR',
						'B',
						wCurrCode,
						(wConfrimInterestAmount/ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = t.wCurrCode AND wToCurrCode = 'HKD'),1)),
						0,
						'HKD',
						RowID,
						'O',
						@guid,
						'N',
						'N',
						'N',
						wRefNo,
						@lCancel + @lCreditTypeMonRate + ' ' + wRemark + CHAR(13) + CHAR(10)+'['+ SUBSTRING(CONVERT(VARCHAR(30),wInterestDate,112),1,4) + @lYear + SUBSTRING(CONVERT(VARCHAR(30),wInterestDate,112),5,2) + @lMonth + ', ' + @lCapitalM + wRefNo + @lPayment + @lCreditTypeMonRate + CONVERT(VARCHAR, CAST((wInterestAmount / 10000.0) AS money), 1) + @lTenk + '(' + @lInterestRate + CONVERT(VARCHAR, CAST(wRate AS money), 1) + '%), ' + '<wPenalty>'  + ' ,' + @lReal + CONVERT(VARCHAR, CAST((wConfrimInterestAmount / 10000.0) AS money), 1) + @lTenk + (CASE WHEN @pIsMonthlySendInterest = 0 THEN  ', ' + @lPoint + CONVERT(VARCHAR, CAST((wConfrimPoint/ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = t.wCurrCode AND wToCurrCode = 'HKD'),0) ) AS money), 1) ELSE '' END) + ']',
						@pPeriodCodeIn,
						ISNULL(@pInputDate,@curDateTime),
						@pInputShift,
						@pCounter,
						@curDateTime,
						@curDateTime, 
						wUpdBy,
						wUpdBy,
						@curDateTime,
						@pLineGrp,
						ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = t.wCurrCode AND wToCurrCode = 'HKD'),1),
						'WIN'
					FROM @tMonthlyInterest t

					SELECT TOP 1 @remark = wRemark FROM @tChipTran WHERE wTranType = 'CR';
					PRINT 'B'
					IF (SELECT TOP 1 wConfrimPenalty FROM @tempEM) <> 0
					BEGIN
						INSERT INTO @tIOUPenalty(RowID,wTranNo,wCompNo,wPenaltyRID,wCageCodeIn,wDate,wShift,wCurDateTime,wAgentCodeIn,wCurrCode,wOutAmt,wPeriodCodeIn,wUpdBy,wUpdDt,wStatus,wActionType,wSystem,
							wInAmt,wSettleTranNo,wTotSettleAmt,wBFRemain,wDisable_Permanent,wDisable_Current,wItemType,wMType,wSettleType,wRefNo,wRemark,wFxRate,wGuid,wSettleCurrCode)
						SELECT TOP 1
							 0,
							'0',
							@pCompNo,
							wPenaltyID,
							@pCageCodeIn,
							ISNULL(@pInputDate,@curDateTime),
							@pInputShift,
							@curDateTime,
							wAgentCodeIn,
							'HKD',
							(wConfrimPenalty) * -1,
							@pPeriodCodeIn,
							wUpdBy,
							@curDateTime,
							'O',
							'ADJ',
							'',
							0,
							'',
							0,
							0,
							0,
							0,
							'',
							'IOU',
							'INT',
							'',
							@lCancel + @lCreditTypeMonRate + ' ' +  wRemark + CHAR(13) + CHAR(10)+'[' + SUBSTRING(CONVERT(VARCHAR(30),wInterestDate,112),1,4) + @lYear + SUBSTRING(CONVERT(VARCHAR(30),wInterestDate,112),5,2) + @lMonth + ', ' + wAgentCode_Display + ' ' + wAgentCName + ' ' + @lCapitalM + wRefNo + @lPayment + @lCreditTypeMonRate + CONVERT(VARCHAR, CAST((wInterestAmount / 10000.0) AS money), 1) + @lTenk + '(' + @lInterestRate + CONVERT(VARCHAR, CAST(wRate AS money), 1) + '%), ' + '<wPenalty>'  + ' ,' + @lReal + CONVERT(VARCHAR, CAST((wConfrimInterestAmount / 10000.0) AS money), 1) + @lTenk + (CASE WHEN @pIsMonthlySendInterest = 0 THEN  ', ' + @lPoint + CONVERT(VARCHAR, CAST((wConfrimPoint/ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = t.wCurrCode AND wToCurrCode = 'HKD'),0) ) AS money), 1) ELSE '' END) + ']',
							1,
							wGuid,wCurrCode
						FROM @tMonthlyInterest t
					END
				END

				IF (SELECT COUNT(*) FROM @tChipTran) > 0
				BEGIN
					DECLARE @CustomerRid BIGINT,@cRowId BIGINT;
					DECLARE cur2 CURSOR LOCAL FOR
					SELECT RowID FROM @tChipTran
					OPEN cur2
					FETCH NEXT FROM cur2 INTO @cRowId
					WHILE @@FETCH_STATUS = 0
					BEGIN	
						SELECT @pProcessXML = 
						(SELECT 
							*
							FROM @tChipTran WHERE RowID = @cRowId
							FOR XML RAW('Record'), ROOT('DataSet'))

						EXEC [spa].[SetCustomer_Entity] @pProcessXML,@pMainCompNo,@pNonceToken,'vwChipTran',@pErrCode OUTPUT,@pErrMsg OUTPUT,@CustomerRid OUTPUT

						UPDATE @tChipTran SET wCustomerRid = @CustomerRid WHERE CURRENT OF cur2;

						FETCH NEXT FROM cur2 INTO @cRowId
					END
					CLOSE cur2
					DEALLOCATE cur2


					SELECT @pProcessXML = 
					(SELECT 
						*
						FROM @tMonthlyInterest 
						FOR XML RAW('Record'), ROOT('DataSet'))

					SELECT @pChipTranXML = 
					(SELECT 
						*
						FROM @tChipTran
						FOR XML RAW('Record'), ROOT('DataSet'))

					SELECT @pIOUPenaltyXML = 
					(SELECT 
						*
						FROM @tIOUPenalty
						FOR XML RAW('Record'), ROOT('DataSet'))

					--INSERT INTO @rtn
					--EXEC [spa].[eMonthlyInterestChipProcess] @pRtnCode OUTPUT,@pErrMsg OUTPUT,'','Y',@pMainCompNo,@pCompNo,@pCageCodeIn,@pLineGrp,@remark,@pChipTranXML,@pIOUPenaltyXML,@pProcessXML
					--[spa].[eMonthlyInterestChipProcess] BEGIN-----------------------------------
					DECLARE @sDocHandleMonthlyInterest INT
					DECLARE @sRtnStatus NVARCHAR(MAX)
					DECLARE @sTmpP2XML XML 
					set @sTmpP2XML=convert(xml,N'<DataSet></DataSet>')

					--CREATE TABLE #rtn (
					--	RowID BIGINT,
					--	wTable VARCHAR(50),
					--	wInputRowID BIGINT,
					--	wCageTotal NUMERIC(18, 4),
					--	wGrpTotal NUMERIC(18, 4),
					--	wGrpAllTotal NUMERIC(18, 4)
					--	)
					--SELECT * FROM  @tMonthlyInterest
					--SELECT @pIOUPenaltyXML

					INSERT INTO @rtn
					EXEC dbo.spaChipMovementCentre 
						@pRtnCode = @pRtnCode OUTPUT,
						@pErrMessage = @pErrMsg OUTPUT,
						@pSessionInfo = '',
						@pIsReturnUpdatedData = 'Y',
						@pMainCompNo = @pMainCompNo,
						@pCompNo = @pCompNo,
						@pCageCodeIn = @pCageCodeIn,
						@pUserLineGrp = @pLineGrp,
						@pXMLChipTran = @pChipTranXML,
						@pXMLCapitalTran = @sTmpP2XML,
						@pXMLIOUTran = @sTmpP2XML,
						@pXMLSpecialIOUTran = @sTmpP2XML,
						@pXMLPenaltyTran = @pIOUPenaltyXML,
						@pXMLMonthlyInterest = @pProcessXML

					IF (
							@pRtnCode <> 0
							OR @pErrMsg <> ''
							)
					BEGIN
						SET @sRtnStatus = N'月息內部轉帳發生問題:' + @pErrMsg

						RAISERROR (
								@sRtnStatus,
								11,
								1
								)
							-- goto ErrorHandle
					END

					--DECLARE @sRowID  BIGINT
					SELECT TOP 1  @sRowID = RowID FROM @tMonthlyInterest smi

					IF (
							SELECT COUNT(*)
							FROM @tMonthlyInterest smi
							WHERE ISNULL(wConfrimPoint, 0) != 0
								AND (
									wStatus = 'S'
									OR wStatus = 'T'
									)
							) > 0
					BEGIN
						DECLARE @sRID BIGINT
						DECLARE @sCageCodeIn BIGINT = (
								SELECT TOP 1 wCageCodeIn
								FROM mCage
								WHERE wCompNo = 10
								)
						DECLARE @sUpdtBy BIGINT
						DECLARE @sPeriodProcessCodeIn VARCHAR(14) = '10_' + dbo.fnGetNowPeriodYearMonth(10) + '_00'
						DECLARE @sPeriodCodeIn NVARCHAR(14) 
						DECLARE @sDate DATETIME2
						DECLARE @sShift CHAR(1)
						DECLARE @sAgentCodeIn VARCHAR(14)
						DECLARE @sCurrCode VARCHAR(3)
						DECLARE @sFxRate NUMERIC(12,6)
						DECLARE @sAmount NUMERIC
						DECLARE @sExpireYearMth VARCHAR(6) = dbo.fnAddYearMth(dbo.fnGetNowPeriodYearMonth(10), 5)

						SET @remark = REPLACE(@remark,'<wPenalty>','')
						SET @sFxRate = ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = (SELECT TOP 1 wCurrCode FROM @tMonthlyInterest smi) AND wToCurrCode = 'HKD'),0)
						SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn,
							@sCurrCode = wCurrCode,

							@sAmount = wConfrimPoint,
							@sUpdtBy = wUpdBy,
							@sPeriodCodeIn = '10_' + wYearMth + '_00'
						FROM @tMonthlyInterest smi

						SELECT TOP 1 @sDate = msp.wDate,
							@sShift = wShift
						FROM dbo.eCompShift msp
						WHERE wCompNo = 10
							AND DATEADD(HOUR, 8, GETUTCDATE()) BETWEEN msp.wStartDateTime AND CASE WHEN msp.wEndDateTime IS NULL THEN DATEADD(HOUR, 8, GETUTCDATE()) ELSE msp.wEndDateTime END

						IF (
								SELECT COUNT(*)
								FROM @tMonthlyInterest smi
								WHERE wStatus = 'S'
								) > 0
						BEGIN
							EXEC spaGetRowID 10,
								'eBFTran',
								1,
								@sRID OUTPUT;

							INSERT INTO dbo.eBFTran (
								RowID,
								wCompNo,
								wCageCodeIn,
								wPeriodCodeIn,
								wDate,
								wShift,
								wCurDateTime,
								wTranNo,
								wAgentCodeIn,
								wFrAgentCodeIn,
								wCurrCode,
								wInAmt,
								wOutAmt,
								wExpirePeriod,
								wActionType,
								wItemGrp,
								wRemark,
								wTotSetAmt,
								wLastSettleDate,
								wStatus,
								wUpdBy,
								wUpdDt,
								wSettleTranNo,
								wPeriodCodeIn_Process,
								wBFRID,
								wSettleInstantTranNo,
								wFxRate,
								wInAmtHKD,
								wOutAmtHKD,
								wTotSetAmtHKD,
								wExpGroup
								)
							VALUES (
								@sRID, -- RowID - bigint
								10, -- wCompNo - int
								@sCageCodeIn, -- wCageCodeIn - nvarchar
								@sPeriodProcessCodeIn, -- wPeriodCodeIn - nvarchar
								@sDate, -- wDate - datetime
								@sShift, -- wShift - nvarchar
								DATEADD(HOUR, 8, GETUTCDATE()), -- wCurDateTime - datetime
								@sRID, -- wTranNo - nvarchar
								@sAgentCodeIn, -- wAgentCodeIn - nvarchar
								'', -- wFrAgentCodeIn - nvarchar
								@sCurrCode, -- wCurrCode - nvarchar
								@sAmount/@sFxRate, -- wInAmt - numeric
								0, -- wOutAmt - numeric
								@sExpireYearMth, -- wExpirePeriod - nvarchar
								'', -- wActionType - nvarchar
								'DRINK', -- wItemGrp - nvarchar
								@remark, -- wRemark - nvarchar
								0, -- wTotSetAmt - numeric
								NULL, -- wLastSettleDate - datetime
								'O', -- wStatus - nvarchar
								@sUpdtBy, -- wUpdBy - bigint
								DATEADD(HOUR, 8, GETUTCDATE()), -- wUpdDt - datetime
								'', -- wSettleTranNo - nvarchar
								@sPeriodCodeIn, -- wPeriodCodeIn_Process - nvarchar
								NULL, -- wBFRID - bigint
								'', -- wSettleInstantTranNo - nvarchar
								@sFxRate, -- wFxRate - numeric
								ISNULL(@sAmount, 0), -- wInAmtHKD - numeric
								0, -- wOutAmtHKD - numeric
								0, -- wTotSetAmtHKD - numeric
								NULL -- wExpGroup - nvarchar
								)

								UPDATE eMonthlyInterest
								SET
									eMonthlyInterest.wPointID = @sRID -- bigint
								WHERE RowID = @sRowID
						END

						IF (
								SELECT COUNT(*)
								FROM @tMonthlyInterest smi
								WHERE wStatus = 'T'
								) > 0
						BEGIN
						DECLARE @sBointID BIGINT
						SELECT TOP 1 @sBointID = emi.wPointID FROM eMonthlyInterest emi WHERE emi.RowID = @sRowID
						DELETE FROM eBFTran
						WHERE RowID = @sBointID

						END
					END

					--SET @pRtnCode = 0

					--SELECT *
					--FROM #rtn
					--[spa].[eMonthlyInterestChipProcess] END-----------------------------------

					DECLARE @slineGrp NVARCHAR(50)
					DECLARE @clineGrp NVARCHAR(50)
					DECLARE @vXML XML
					SET @slineGrp = STUFF((SELECT DISTINCT ','+wLineGrp FROM mCompanyLineGrp WHERE wExpireYearMth = '' AND wLineGrp != '' FOR XML PATH('')), 1, 1, '')
					IF(SELECT COUNT(*) FROM @tChipTran WHERE CHARINDEX(wLineGrp, @slineGrp) > 0) > 0
					BEGIN
						DECLARE cur3 CURSOR LOCAL FOR
						SELECT RowID FROM @rtn WHERE wTable = 'eChipTran'
						OPEN cur3
						FETCH NEXT FROM cur3 INTO @cRowId;
						DECLARE @dSyncUrl	AS nvarchar(3000);
						WHILE @@FETCH_STATUS = 0
						BEGIN
							SET @dSyncUrl = NULL;
							SELECT TOP 1 @clineGrp = wLineGrp FROM vwChipTran WHERE RowID = @cRowId AND CHARINDEX(wLineGrp, @slineGrp) > 0
							/*
							EXEC spa.SynRecToOthLineGrp
							--(
								@pCompMainNo	 = @pMainCompNo,
								@pTableName		 = 'eChipTran',
								@pRowId			 = @cRowId,
								@pActionType	 = 'I', -- I/U/D
								@pAgentLineGrp	 = @clineGrp,
								@pSyncType		 = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
								@pIsPostNow		 = 0,
								@pErrCode		 = @pErrCode OUTPUT,
								@pErrMsg		 = @pErrMsg OUTPUT
							--)
							*/
							SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @clineGrp;
                            IF @dSyncUrl IS NOT NULL
							BEGIN
								SELECT @vXML=
										(SELECT @pMainCompNo		AS pCompMainNo,
												'mCustomer'		AS pTableName,
												@cRowId		AS pRowId,
												'I'	AS pActionType,
												@clineGrp  AS pAgentLineGrp,
												'DEFAULT'		AS pSyncType,
												0				AS pIsPostNow
									FOR XML RAW('Record'), ROOT('DataSet'))
								EXEC [spa].[SetQueProcs] 'SYOTHGRP', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT

							END

							FETCH NEXT FROM cur3 INTO @cRowId
						END
						CLOSE cur3
						DEALLOCATE cur3
					END
				END
			END

			-- //continue to loop if the status is not 已派息
			FETCH NEXT FROM cur1 INTO @cRowNum
		END--end loop
		CLOSE cur1
		DEALLOCATE cur1





	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

		SELECT
	        *
	    FROM
	        @rtn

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
