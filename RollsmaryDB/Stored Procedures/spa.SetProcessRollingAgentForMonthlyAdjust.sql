SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessRollingAgentForMonthlyAdjust]
(/*
	From: Wcf.QuerySP.cs->UpdateSpqGetRollingAgentForMonthlyAdjust 
	For 月結->轉碼月轉換  -->儲存
*/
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
	--INSERT INTO tempXml(xml)
	--	SELECT @pXML;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'vmMonthlyAdjust', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
		--@sCageCodeIn			VARCHAR(14),--from Cage
		@sFxRate				NUMERIC(12,6),	
		--mSettlePeriod
		@sEndDate				AS DATE,
		@sEndDateTime			AS DATETIME2(7),
		@sPeriodCodeIn			AS CHAR(14),
		@sYear					AS CHAR(4),
		@sMonth					AS CHAR(2),
		--end mSettlePeriod
		@sChipCode				AS VARCHAR(10),--mChip
		@sChipFixRate			AS NUMERIC(12,6),--mChipCurrencyPeriod
		@sTranNo				AS VARCHAR(14), --eRollTran ->_adjustRollTran
		@sCnt					AS INT,
		@sCntShiftFTran			AS INT,
		@sDefaultCurrCode		AS VARCHAR(3),
		@sXMLStr				AS NVARCHAR(MAX),
		@sRtdCancelRowID		AS BIGINT, --@tRtdCancel-->RowID
		@sRtdRowID				AS BIGINT,--@tRtdRowID-->RowID

	    @sDocRollingHandle		INT;
	--xml table
	DECLARE @tMonthlyAdjust  AS TABLE(
			wRowNum   int,
			wAgentCode nvarchar(20),wAgentCName nvarchar(30),wAgentCode_Display nvarchar(30),wYearMonth varchar(6),
	        wAgentCodeIn varchar(14),wCurrCode varchar(3),wCompNo INT, wCageCodeIn VARCHAR(14),wChipCode varchar(10),wPlayType varchar(10),
	        wCapitalCash numeric(18, 4),wCapitalShare numeric(18, 4),wCapitalIOU numeric(18, 4),wCapitalCIOU numeric(18, 4),wCapitalMIOU numeric(18, 4),wRolling decimal(18, 4),
	        wACapitalCash numeric(18, 4),wACapitalShare numeric(18, 4),wACapitalIOU numeric(18, 4),wACapitalCIOU numeric(18, 4),wACapitalMIOU numeric(18, 4),
			wZCapitalCash numeric(18, 4),wZCapitalShare numeric(18, 4),wZCapitalIOU numeric(18, 4),wZCapitalCIOU numeric(18, 4),wZCapitalMIOU numeric(18, 4),
			wUpdBy bigint,wUpdDt datetime
	);

	--xml row param 
	DECLARE @pAgentCode nvarchar(20),
			@pAgentCName nvarchar(30),
			@pAgentCode_Display nvarchar(30),
			@pYearMonth varchar(6),
	        @pAgentCodeIn varchar(14),
			@pCurrCode varchar(3),
			@pCompNo int,
			@pCageCodeIn VARCHAR(14),
			@pChipCode varchar(10),
			@pPlayType varchar(10),
	        @pCapitalCash numeric(18, 4),
			@pCapitalShare numeric(18, 4),
			@pCapitalIOU numeric(18, 4),
			@pCapitalCIOU numeric(18, 4),
			@pCapitalMIOU numeric(18, 4),
			@pRolling decimal(18, 4),
	        @pACapitalCash numeric(18, 4),
			@pACapitalShare numeric(18, 4),
			@pACapitalIOU numeric(18, 4),
			@pACapitalCIOU numeric(18, 4),
			@pACapitalMIOU numeric(18, 4),
			@pZCapitalCash numeric(18, 4),
	        @pZCapitalShare numeric(18, 4),
			@pZCapitalIOU numeric(18, 4),
			@pZCapitalCIOU numeric(18, 4),
			@pZCapitalMIOU numeric(18, 4),
			@pUpdBy bigint,@pUpdDt datetime;

	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	--eRollTran
	DECLARE @tRollTran TABLE(
				RowID bigint,wCompNo int,wCageCodeIn varchar(14),wTranNo varchar(14),wDate date,
	            wShift char(1),wInDateTime datetime2(7),wOutDateTime datetime2(7),wCounter varchar(2),wRollCount varchar(2),
	            wChipCode varchar(10),wAgentCodeIn varchar(14),wCurrCode varchar(3),wCardCode nvarchar(5),wRolling numeric(22, 4),
	            wRollingKey numeric(22, 4),wCustWinLoss numeric(22, 4),wStatus char(1),wStatus_Place char(1),wStatus_SMS char(1),
	            wPeriodCodeIn varchar(14),wUpdBy bigint,wUpdDt datetime2(7),wAgentStaffName nvarchar(50),wSettleInstantTranNo varchar(14),
	            wIsOperateTran char(1),wIsGrpFirst char(1),wIsCageFirst char(1),wFxRate numeric(12, 6),wIsPotentialAgent char(1),
	            wPotentialFollowUpBy bigint,wPotentialFollowUpDt datetime2(7),wTableType varchar(10),wRefNoOperate varchar(200),wRefNoForeign varchar(200),
	            wRefNoBPlay varchar(200),wShowType varchar(3),wTelbSessionID BIGINT,wCustType char(1),wPlayType varchar(5)

	);

	--eRollTranDtl  _rtdCancel
	DECLARE @tRtdCancel TABLE(
		RowID bigint,wCompNo int,wCageCodeIn varchar(14),wTranNo varchar(14),wSeqNo int,
	    wDate date,wShift char(1),wPeriodCodeIn varchar(14),wRollDateTime datetime2(7),wCashType varchar(5),
	    wRolling numeric(22, 4),wDailyBal numeric(22, 4),wMthBal numeric(22, 4),wRemark nvarchar(100),wSetType varchar(5),
	    wUpdBy bigint,wUpdDt datetime2(7),wPrtPage int,wPrtRow int,wRollTranBal numeric(22, 4),
	    wIOURefNo varchar(50),wSettleInstantTranNo varchar(20),wYear char(4),wMonth char(2),wAgentCodeIn varchar(14),
	    wCageDailyBal numeric(22, 4),wCageMthBal numeric(22, 4),wCurrCode char(3),wFxRate numeric(12, 6),wIsMthInterestRoll char(1),
	    wIsLocalCapital char(1),wAuthBy bigint,wFxRateChip numeric(12,6),wRollingHKD numeric(22,4),wTelbSessionID varchar(35)

	);
	-- eRollTranDtl _rtd
	DECLARE @tRtd  TABLE(
		RowID bigint,wCompNo int,wCageCodeIn varchar(14),wTranNo varchar(14),wSeqNo int,
		wDate date,wShift char(1),wPeriodCodeIn varchar(14),wRollDateTime datetime2(7),wCashType varchar(5),
		wRolling numeric(22, 4),wDailyBal numeric(22, 4),wMthBal numeric(22, 4),wRemark nvarchar(100),wSetType varchar(5),
		wUpdBy bigint,wUpdDt datetime2(7),wPrtPage int,wPrtRow int,wRollTranBal numeric(22, 4),
		wIOURefNo varchar(50),wSettleInstantTranNo varchar(20),wYear char(4),wMonth char(2),wAgentCodeIn varchar(14),
		wCageDailyBal numeric(22, 4),wCageMthBal numeric(22, 4),wCurrCode char(3),wFxRate numeric(12, 6),wIsMthInterestRoll char(1),
		wIsLocalCapital char(1),wAuthBy bigint,wFxRateChip numeric(12,6),wRollingHKD numeric(22,4),wTelbSessionID varchar(35)
	);
	-- eRollTranDtlRatio _rtdrCash 
	DECLARE @tTrdrCash TABLE(
		RowID bigint,wReferRID bigint,wRollTypeCode varchar(5),wRollInput numeric(18, 4),wRollRatio numeric(18, 4),
	     wRatio numeric(18, 4),wUpdBy bigint,wUpdDt datetime2(7)

	);

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocRollingHandle OUTPUT, @pXML

	--  vmMonthlyAdjust
	INSERT INTO @tMonthlyAdjust
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wAgentCode), 
	    *	    
	FROM OPENXML (@sDocRollingHandle, 'DataSet/Record', 1)
	WITH (
			wAgentCode nvarchar(20),wAgentCName nvarchar(30),wAgentCode_Display nvarchar(30), wYearMonth varchar(6),
	        wAgentCodeIn varchar(14),wCurrCode varchar(3),wCompNo INT, wCageCodeIn VARCHAR(14), wChipCode varchar(10), wPlayType varchar(10),
	        wCapitalCash numeric(18, 4),wCapitalShare numeric(18, 4),wCapitalIOU numeric(18, 4),wCapitalCIOU numeric(18, 4),wCapitalMIOU numeric(18, 4),wRolling decimal(18, 4),
	        wACapitalCash numeric(18, 4),wACapitalShare numeric(18, 4),wACapitalIOU numeric(18, 4),wACapitalCIOU numeric(18, 4),wACapitalMIOU numeric(18, 4),
			wZCapitalCash numeric(18, 4),wZCapitalShare numeric(18, 4),wZCapitalIOU numeric(18, 4),wZCapitalCIOU numeric(18, 4),wZCapitalMIOU numeric(18, 4),
			wUpdBy bigint,wUpdDt datetime
	);

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking

	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		UPDATE @tMonthlyAdjust SET wUpdDt = dbo.fnUTC8Now();

		SELECT @sRecCount = COUNT(*) FROM @tMonthlyAdjust;
	    SET @sRuningIndex = 1;

		WHILE (@sRuningIndex <= @sRecCount)
		BEGIN
			DELETE @tRollTran;
			DELETE @tRtdCancel;
			DELETE @tRtd;
			DELETE @tTrdrCash;

			SELECT  @pAgentCode = tmp.wAgentCode,@pAgentCName = tmp.wAgentCName,@pAgentCode_Display = tmp.wAgentCode_Display,@pYearMonth = tmp.wYearMonth,
					@pAgentCodeIn = tmp.wAgentCodeIn,@pCurrCode = tmp.wCurrCode,@pCompNo = tmp.wCompNo, @pCageCodeIn = tmp.wCageCodeIn,@pChipCode = tmp.wChipCode,@pPlayType = tmp.wPlayType,
					@pCapitalCash = tmp.wCapitalCash,@pCapitalShare = tmp.wCapitalShare,@pCapitalIOU = tmp.wCapitalIOU,@pCapitalCIOU = tmp.wCapitalCIOU,@pCapitalMIOU = tmp.wCapitalMIOU,@pRolling = tmp.wRolling,
					@pACapitalCash = tmp.wACapitalCash,@pACapitalShare = tmp.wACapitalShare,@pACapitalIOU = tmp.wACapitalIOU,@pACapitalCIOU = tmp.wACapitalCIOU,@pACapitalMIOU = tmp.wACapitalMIOU,
					@pZCapitalCash = tmp.wZCapitalCash,@pZCapitalShare = tmp.wZCapitalShare,@pZCapitalIOU = tmp.wZCapitalIOU,@pZCapitalCIOU = tmp.wZCapitalCIOU,@pZCapitalMIOU = tmp.wZCapitalMIOU,
					@pUpdBy = tmp.wUpdBy,@pUpdDt = tmp.wUpdDt
				FROM @tMonthlyAdjust AS tmp WHERE wRowNum = @sRuningIndex;

			SET @sRuningIndex =  @sRuningIndex + 1;

			SET @sDefaultCurrCode = @pCurrCode;
			SET @sFxRate = dbo.fnGetCurrRate(@pCurrCode, 'HKD', 0);

			--SELECT @sCageCodeIn = wCageCodeIn FROM [dbo].[mCage] WHERE wCompNo = @pCompNo;

			SELECT TOP 1 @sEndDate = wEndDate, @sEndDateTime = wEndDateTime, @sPeriodCodeIn = wPeriodCodeIn,@sYear = wYear, @sMonth = wMonth
				FROM [dbo].[mSettlePeriod] WHERE wCompNo = @pCompNo AND wYear = SUBSTRING(@pYearMonth,1,4) AND wMonth = SUBSTRING(@pYearMonth,5,2);

			SET @sChipCode = @pChipCode;

			SELECT @sCnt = COUNT(*) FROM [dbo].[mChip] WHERE wCompNo = @pCompNo AND wStatus = 'A' AND wCurrCodeRelate LIKE ISNULL(@pCurrCode, 'HKD');
			IF @sCnt > 0
			BEGIN
				SELECT TOP 1 @sChipCode = ISNULL(wChipCode,'')  FROM [dbo].[mChip] WHERE wCompNo = @pCompNo AND wStatus = 'A' AND wCurrCodeRelate LIKE ISNULL(@pCurrCode, 'HKD');

			END

			SET @sChipFixRate = @sFxRate;
			SELECT @sCnt = COUNT(*) FROM [dbo].[mChipCurrencyPeriod] WHERE wChipCode = @sChipCode AND wToCurrCode = @pCurrCode;
			IF @sCnt > 0 
			BEGIN
				SELECT TOP 1 @sChipFixRate = ISNULL(wFxRate,1) FROM [dbo].[mChipCurrencyPeriod] WHERE wChipCode = @sChipCode AND wToCurrCode = @pCurrCode; 
			END

			SELECT @sCntShiftFTran = COUNT(*) FROM dbo.eRollTran rt WHERE wAgentCodeIn = @pAgentCodeIn AND wShift = '4' 
																AND wCageCodeIn = @pCageCodeIn AND wPeriodCodeIn LIKE '%' + @pYearMonth + '%' AND
																wChipCode = @pChipCode AND wCurrCode = @pCurrCode AND wPlayType = @pPlayType;

			PRINT('---------0005------@sCntShiftFTran----')
			PRINT(@sCntShiftFTran);
			PRINT('---------END 0005----------')
			--If The new adjust value = original non adjustale value, clean up the shift 4 rollTran
			if (@pACapitalCash = @pCapitalCash AND @pACapitalShare = @pCapitalShare AND @pACapitalIOU = @pCapitalIOU AND @pACapitalCIOU = @pCapitalCIOU) 
			BEGIN
				IF @sCntShiftFTran > 0 
				BEGIN
					SELECT TOP 1 @sTranNo = wTranNo FROM dbo.eRollTran rt WHERE wAgentCodeIn = @pAgentCodeIn AND wShift = '4' 
																AND wCageCodeIn = @pCageCodeIn AND wPeriodCodeIn LIKE '%' + @pYearMonth + '%';
					EXEC [dbo].[spaDeleteAdjustRollingByTranNo] @sTranNo;
				END
				PRINT('---------CONTINUE----------')
				CONTINUE;
			END

			IF 	@sCntShiftFTran > 0
			BEGIN
				INSERT INTO @tRollTran(RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, 
						wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, 
							wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, 
							wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType)
				SELECT TOP 1 RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, 
						wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, 
							wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, 
							wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType
					FROM dbo.eRollTran rt WHERE wAgentCodeIn = @pAgentCodeIn AND wShift = '4' 
																AND wCageCodeIn = @pCageCodeIn AND wPeriodCodeIn LIKE '%' + @pYearMonth + '%';
				SELECT TOP 1 @sTranNo = wTranNo FROM @tRollTran;

			END	
			ELSE
			BEGIN
					INSERT INTO @tRollTran(RowID, wCompNo, wCageCodeIn, wTranNo, wDate, 
							wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, 
							wChipCode, wAgentCodeIn, wCurrCode, wCardCode, wRolling,
							 wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, 
							 wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wSettleInstantTranNo, 
							 wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, 
							 wPotentialFollowUpBy, wPotentialFollowUpDt, wTableType, wRefNoOperate, wRefNoForeign, 
							 wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType)
						VALUES(0, @pCompNo, @pCageCodeIn, NULL, @sEndDate,
							'4',@sEndDateTime, @sEndDateTime, '1', '2', 
							@pChipCode, @pAgentCodeIn, ISNULL(@pCurrCode,'HKD'), CASE WHEN @pCurrCode = 'CNY' THEN 'R' ELSE '' END , 0, 
							NULL, 0, 'C', 'C', 'C', 
							@sPeriodCodeIn, 0, dbo.fnUTC8Now(), NULL, NULL, 
							NULL, NULL, NULL, @sFxRate, NULL, 
							NULL, NULL, '', NULL, NULL, 
							NULL, '', NULL, NULL, @pPlayType);

				 SELECT @sXMLStr = (
						SELECT *, wIsSkipNation = 'N', rt.wCurrCode AS wSettleCurrCode
							FROM @tRollTran	 AS rt
							FOR XML RAW('Record'), ROOT('DataSet') );		
				  EXEC spa.SetRollTran @sXMLStr, 'I',@pMainCompNo, @pNonceToken,'Y',@sRowID output,@pErrCode output,@pErrMsg output;

				  IF @pErrCode > 0 BEGIN
						PRINT(@pErrMsg);
						RAISERROR ('UPDATE IOU ERROR' , 16, 1);
				  END
					PRINT('---------0009------@@sRowID----')
					PRINT(@sRowID);
					PRINT('---------END 0009----------')
				  SET @sTranNo = @sRowID;

			END --	END @sCntShiftFTran > 0
			PRINT('---------0003------@sTranNo----')
			PRINT(@sTranNo);
			PRINT('---------END 0003----------')
			SELECT @sCnt = COUNT(*) FROM dbo.eRollTranDtl rtd WHERE wTranNo = @sTranNo AND wShift = '4' AND wSeqNo = 1;
			IF @sCnt > 0 
			BEGIN
				 INSERT INTO @tRtdCancel(RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, 
						wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, 
						wRolling, wDailyBal, wMthBal, wRemark, wSetType, 
						wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, 
						wIOURefNo, wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, 
						wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, 
						wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD, wTelbSessionID)
					SELECT TOP 1 rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, 
							rtd.wDate, rtd.wShift, rtd.wPeriodCodeIn, rtd.wRollDateTime, rtd.wCashType, 
							ISNULL(@pRolling,0) * (-1), rtd.wDailyBal, rtd.wMthBal, rtd.wRemark, rtd.wSetType, 
							0, dbo.fnUTC8Now(), rtd.wPrtPage, rtd.wPrtRow, rtd.wRollTranBal, 
							ertd.wIOURefNo, rtd.wSettleInstantTranNo, rtd.wYear, rtd.wMonth, rtd.wAgentCodeIn, 
							rtd.wCageDailyBal, rtd.wCageMthBal, rtd.wCurrCode, rtd.wFxRate, rtd.wIsMthInterestRoll, 
							rtd.wIsLocalCapital, rtd.wAuthBy, rtd.wFxRateChip, rtd.wRollingHKD, rtd.wTelbSessionID
						FROM dbo.eRollTranDtl rtd 
						LEFT JOIN dbo.eRollTranDtlIOU ertd ON rtd.RowID = ertd.wReferRID
						WHERE rtd.wTranNo = @sTranNo AND rtd.wShift = '4' AND rtd.wRolling < 0;

				 INSERT INTO @tRtd(RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, 
						wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, 
						wRolling, wDailyBal, wMthBal, wRemark, wSetType, 
						wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, 
						wIOURefNo, wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, 
						wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, 
						wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD, wTelbSessionID)
					SELECT TOP 1 rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, 
							@sEndDate, rtd.wShift, rtd.wPeriodCodeIn, rtd.wRollDateTime, rtd.wCashType, 
							ISNULL(@pRolling,0), rtd.wDailyBal, rtd.wMthBal, rtd.wRemark, rtd.wSetType, 
							@pUpdBy, dbo.fnUTC8Now(), rtd.wPrtPage, rtd.wPrtRow, rtd.wRollTranBal, 
							ertd.wIOURefNo, rtd.wSettleInstantTranNo, rtd.wYear, rtd.wMonth, rtd.wAgentCodeIn, 
							rtd.wCageDailyBal, rtd.wCageMthBal, rtd.wCurrCode, rtd.wFxRate, rtd.wIsMthInterestRoll, 
							rtd.wIsLocalCapital, rtd.wAuthBy, rtd.wFxRateChip, rtd.wRollingHKD, rtd.wTelbSessionID
						FROM dbo.eRollTranDtl rtd 
						LEFT JOIN dbo.eRollTranDtlIOU ertd ON rtd.RowID = ertd.wReferRID
						WHERE rtd.wTranNo = @sTranNo AND rtd.wShift = '4' AND   rtd.wRolling > 0;

				--Need update @tRtdCancel & @tRtd
				SELECT TOP 1 @sRtdCancelRowID = RowID FROM @tRtdCancel;
				SELECT TOP 1 @sRtdRowID = RowID FROM @tRtd;

				IF ISNULL(@sRtdCancelRowID,0) < = 0 BEGIN
					SET @pErrCode = 16;
					set @pErrMsg = 'DATA error @sTranNo=' +@sTranNo + ' not wRolling < 0 @ eRollTranDtl';
					RAISERROR (@pErrMsg, 16, 1);
				END
				print('-------0002-----------');
					declare @tempCnt int;
					select @tempCnt = count(*) from @tRtdCancel;
					print(@tempCnt);
					select @tempCnt = count(*) from @tRtd;
					print(@tempCnt);
					print(@sTranNo);
					print('@sRtdCancelRowID=');
					print(@sRtdCancelRowID);
					print(@sRtdRowID);
					print('-------end 0002-----------');
				--Update tRtdCancel
				 SELECT @sXMLStr = (
						SELECT * , rt.wCurrCode AS wSettleCurrCode
							FROM @tRtdCancel	 AS rt
							FOR XML RAW('Record'), ROOT('DataSet') );		
				  EXEC spa.SetRollTranDtl @sXMLStr, 'U',@pMainCompNo,@pNonceToken, 'N',@sRowID output,@pErrCode output,@pErrMsg output;

				  IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE RollTranDtl ERROR', 16, 1);
				  END

				  --Update tRtd
				  SELECT @sXMLStr = (
						SELECT * , rt.wCurrCode AS wSettleCurrCode
							FROM @tRtd	 AS rt
							FOR XML RAW('Record'), ROOT('DataSet') );		
				  EXEC spa.SetRollTranDtl @sXMLStr, 'U',@pMainCompNo,@pNonceToken, 'N',@sRowID output,@pErrCode output,@pErrMsg output;

				  IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE RollTranDtl ERROR', 16, 1);
				  END

			END
			ELSE
			BEGIN
				INSERT INTO @tRtdCancel(RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, 
						wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, 
						wRolling, wDailyBal, wMthBal, wRemark, wSetType, 
						wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, 
						wIOURefNo, wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, 
						wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, 
						wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD, wTelbSessionID)
					VALUES(0, @pCompNo, @pCageCodeIn, @sTranNo, 1, 
							@sEndDate, '4', @sPeriodCodeIn, ISNULL(@sEndDateTime,dbo.fnUTC8Now()), 'N', 
							ISNULL(@pRolling,0)* (-1), 0, 0, 'ADJUST', 'KEY', 
							0, dbo.fnUTC8Now(), 0, 0, NULL, 
							NULL, NULL, @sYear, @sMonth, @pAgentCodeIn, 
							NULL, NULL, @sDefaultCurrCode, @sFxRate, NULL, 
							NULL, NULL, @sChipFixRate, ISNULL(@pRolling,0) * (-1) * @sFxRate * @sChipFixRate, NULL);

				INSERT INTO @tRtd(RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, 
						wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, 
						wRolling, wDailyBal, wMthBal, wRemark, wSetType, 
						wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, 
						wIOURefNo, wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, 
						wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, 
						wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD, wTelbSessionID)
					VALUES(0, @pCompNo, @pCageCodeIn, @sTranNo, 1, 
						@sEndDate, '4', @sPeriodCodeIn, ISNULL(@sEndDateTime,dbo.fnUTC8Now()), 'N', 
						ISNULL(@pRolling,0), 0, 0, 'ADJUST', 'KEY', 
						@pUpdBy, dbo.fnUTC8Now(), 0, 0, NULL, 
						NULL, NULL, @sYear, @sMonth, @pAgentCodeIn, 
						NULL, NULL, @sDefaultCurrCode, @sFxRate, NULL, 
						NULL, NULL, @sChipFixRate, ISNULL(@pRolling,0) * @sFxRate * @sChipFixRate, NULL);

				--InsertERollTranDtl
				 SELECT @sXMLStr = (
						SELECT * , rt.wCurrCode AS wSettleCurrCode
							FROM @tRtdCancel	 AS rt
							FOR XML RAW('Record'), ROOT('DataSet') );		
				  EXEC spa.SetRollTranDtl @sXMLStr, 'I',@pMainCompNo,@pNonceToken, 'N',@sRowID output,@pErrCode output,@pErrMsg output;

				  SET @sRtdCancelRowID = @sRowID;

				  IF @pErrCode > 0 BEGIN
						RAISERROR ('INSERT RollTranDtl ERROR', 16, 1);
				  END

				  --InsertERollTranDtl
				  SELECT @sXMLStr = (
						SELECT * , rt.wCurrCode AS wSettleCurrCode
							FROM @tRtd	 AS rt
							FOR XML RAW('Record'), ROOT('DataSet') );		
				  EXEC spa.SetRollTranDtl @sXMLStr, 'I',@pMainCompNo,@pNonceToken, 'N',@sRowID output,@pErrCode output,@pErrMsg output;

				  SET @sRtdRowID = @sRowID;

				  IF @pErrCode > 0 BEGIN
						RAISERROR ('INSERT RollTranDtl ERROR', 16, 1);
				  END
			END --END Update / Insert 

			--Original Row
			--C  eRollTranDtlRatio
			SELECT @sCnt = COUNT(*) FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @sRtdCancelRowID AND wRollTypeCode = 'C';
			IF @sCnt > 0
			BEGIN
				--C Update 
				 SELECT @sXMLStr = (
					SELECT TOP 1 RowID, wReferRID, wRollTypeCode, wRollInput, (ISNULL(@pCapitalCash,0) * (-1)) AS wRollRatio, wRatio, wUpdBy, wUpdDt
						FROM [dbo].[eRollTranDtlRatio] 
						WHERE wReferRID = @sRtdCancelRowID AND wRollTypeCode = 'C'
						FOR XML RAW('Record'), ROOT('DataSet') );

				 EXEC spa.SetRollTranDtlRatio @sXMLStr, 'U',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				  IF @pErrCode > 0 BEGIN
						RAISERROR ('INSERT RollTranDtl ERROR', 16, 1);
				  END
			END
			ELSE
			BEGIN
				--C Insert
				SELECT @sXMLStr = (
					SELECT 
					   	RowID = 0,				  
						wRatio = 0,
						wReferRID = @sRtdCancelRowID,
						wRollInput = 0,
						wRollRatio = -1 * (ISNULL(@pCapitalCash, 0)),
						wRollTypeCode = 'C',
						wUpdBy = 0,
						wUpdDt = @pUpdDt
						FOR XML RAW('Record'), ROOT('DataSet') 
				);

				EXEC spa.SetRollTranDtlRatio @sXMLStr, 'I',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('INSERT RollTranDtlRatio ERROR', 16, 1);
				END			
			END

			--S   eRollTranDtlRatio 
			SELECT @sCnt = COUNT(*) FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @sRtdCancelRowID AND wRollTypeCode = 'S';
			IF @sCnt > 0
			BEGIN
				--S  Update eRollTranDtlRatio  
				SELECT @sXMLStr = (
					SELECT RowID, wReferRID, wRollTypeCode, wRollInput, 
							wRollRatio = (-1) * ISNULL(@pCapitalShare,0), 
							wRatio,0 AS  wUpdBy, @pUpdDt AS wUpdDt
						FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @sRtdCancelRowID AND wRollTypeCode = 'S' 
						FOR XML RAW('Record'), ROOT('DataSet') 
					);

				EXEC spa.SetRollTranDtlRatio @sXMLStr, 'U',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('Update RollTranDtlRatio ERROR', 16, 1);
				END	
			END
			ELSE
			BEGIN
				--S  Insert eRollTranDtlRatio

				SELECT @sXMLStr = (
						SELECT wRatio = 0,
							wReferRID = @sRtdCancelRowID,
							wRollInput = 0,
							wRollRatio = (-1) * (ISNULL(@pCapitalShare,0)),
							wRollTypeCode = 'S',
							wUpdBy = 0,
							wUpdDt = @pUpdDt
						 FOR XML RAW('Record'), ROOT('DataSet')
					);

					print('------------001---------')
					print(@sRtdCancelRowID)
					print('---------------end 001--------------')
				EXEC spa.SetRollTranDtlRatio @sXMLStr, 'I',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('INSERT RollTranDtlRatio ERROR', 16, 1);
				END	
			END

			--I eRollTranDtlRatio
			SELECT @sCnt = COUNT(*) FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @sRtdCancelRowID AND wRollTypeCode = 'I';
			IF @sCnt > 0
			BEGIN
				--I  Update eRollTranDtlRatio  
				SELECT @sXMLStr = (
					SELECT RowID, wReferRID, wRollTypeCode, wRollInput, 
							wRollRatio = (-1) * ISNULL(@pCapitalIOU,0), 
							wRatio, 0 AS  wUpdBy, @pUpdDt AS wUpdDt
						FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @sRtdCancelRowID AND wRollTypeCode = 'I' 
						FOR XML RAW('Record'), ROOT('DataSet') 
					);

				EXEC spa.SetRollTranDtlRatio @sXMLStr, 'U',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('Update RollTranDtlRatio ERROR', 16, 1);
				END	
			END
			ELSE
			BEGIN
				--I  Insert eRollTranDtlRatio

				SELECT @sXMLStr = (
						SELECT wRatio = 0,
							wReferRID = @sRtdCancelRowID,
							wRollInput = 0,
							wRollRatio = (-1) * (ISNULL(@pCapitalIOU,0)),
							wRollTypeCode = 'I',
							wUpdBy = 0,
							wUpdDt = @pUpdDt
						 FOR XML RAW('Record'), ROOT('DataSet')
					);

				EXEC spa.SetRollTranDtlRatio @sXMLStr, 'I',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('INSERT RollTranDtlRatio ERROR', 16, 1);
				END	
			END

			--CI 
			SELECT @sCnt = COUNT(*) FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @sRtdCancelRowID AND wRollTypeCode = 'CI';
			IF @sCnt > 0
			BEGIN
				--CI  Update eRollTranDtlRatio  
				SELECT @sXMLStr = (
					SELECT RowID, wReferRID, wRollTypeCode, wRollInput, 
							wRollRatio = (-1) * ISNULL(@pCapitalCIOU,0), 
							wRatio,0 AS  wUpdBy, @pUpdDt AS wUpdDt
						FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @sRtdCancelRowID AND wRollTypeCode = 'CI' 
						FOR XML RAW('Record'), ROOT('DataSet') 
					);

				EXEC spa.SetRollTranDtlRatio @sXMLStr, 'U',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('Update RollTranDtlRatio ERROR', 16, 1);
				END	
			END
			ELSE
			BEGIN
				--CI  Insert eRollTranDtlRatio

				SELECT @sXMLStr = (
						SELECT wRatio = 0,
							wReferRID = @sRtdCancelRowID,
							wRollInput = 0,
							wRollRatio = (-1) * (ISNULL(@pCapitalCIOU,0)),
							wRollTypeCode = 'CI',
							wUpdBy = 0,
							wUpdDt = @pUpdDt
						 FOR XML RAW('Record'), ROOT('DataSet')
					);

				EXEC spa.SetRollTranDtlRatio @sXMLStr, 'I',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('INSERT RollTranDtlRatio ERROR', 16, 1);
				END	
			END

			--MI 
			SELECT @sCnt = COUNT(*) FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @sRtdCancelRowID AND wRollTypeCode = 'MI';
			IF @sCnt > 0
			BEGIN
				--MI  Update eRollTranDtlRatio  
				SELECT @sXMLStr = (
					SELECT RowID, wReferRID, wRollTypeCode, wRollInput, 
							wRollRatio = (-1) * ISNULL(@pCapitalMIOU,0), 
							wRatio,0 AS  wUpdBy, @pUpdDt AS wUpdDt
						FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @sRtdCancelRowID AND wRollTypeCode = 'MI' 
						FOR XML RAW('Record'), ROOT('DataSet') 
					);

				EXEC spa.SetRollTranDtlRatio @sXMLStr, 'U',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('Update RollTranDtlRatio ERROR', 16, 1);
				END	
			END
			ELSE
			BEGIN
				--MI  Insert eRollTranDtlRatio
				SELECT @sXMLStr = (
						SELECT wRatio = 0,
							wReferRID = @sRtdCancelRowID,
							wRollInput = 0,
							wRollRatio = (-1) * (ISNULL(@pCapitalMIOU,0)),
							wRollTypeCode = 'MI',
							wUpdBy = 0,
							wUpdDt = @pUpdDt
						 FOR XML RAW('Record'), ROOT('DataSet')
					);

				EXEC spa.SetRollTranDtlRatio @sXMLStr, 'I',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('INSERT RollTranDtlRatio ERROR', 16, 1);
				END	
			END

			----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

			--New Adjustment
			--C  Rtd eRollTranDtlRatio
			SELECT @sCnt = COUNT(*) FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @sRtdRowID AND wRollTypeCode = 'C';
			IF @sCnt > 0
			BEGIN
				--C Update 
				 SELECT @sXMLStr = (
					SELECT TOP 1 RowID, wReferRID, wRollTypeCode, wRollInput, (ISNULL(@pACapitalCash,0)) AS wRollRatio, wRatio, @pUpdBy AS  wUpdBy, @pUpdDt AS wUpdDt
						FROM [dbo].[eRollTranDtlRatio] 
						WHERE wReferRID = @sRtdRowID AND wRollTypeCode = 'C'
						FOR XML RAW('Record'), ROOT('DataSet') );

				 EXEC spa.SetRollTranDtlRatio @sXMLStr, 'U',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				  IF @pErrCode > 0 BEGIN
						RAISERROR ('INSERT RollTranDtl ERROR', 16, 1);
				  END
				  PRINT('--------0021----------c New Adjustment update-----');
				  print(@sRtdRowID)
				  PRINT('--------end 0021---------------');
			END
			ELSE
			BEGIN
				--C Insert
				SELECT @sXMLStr = (
					SELECT 
					   	RowID = 0,				  
						wRatio = 0,
						wReferRID = @sRtdRowID,
						wRollInput = 0,
						wRollRatio =  (ISNULL(@pACapitalCash, 0)),
						wRollTypeCode = 'C',
						wUpdBy = @pUpdBy,
						wUpdDt = @pUpdDt
						FOR XML RAW('Record'), ROOT('DataSet') 
				);

				EXEC spa.SetRollTranDtlRatio @sXMLStr, 'I',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				  PRINT('--------0022----------c New Adjustment insert-----');
				  print(@sRtdRowID)
				  PRINT('--------end 0022---------------');
				IF @pErrCode > 0 BEGIN
					RAISERROR ('INSERT RollTranDtlRatio ERROR', 16, 1);
				END			
			END

			--S   eRollTranDtlRatio 
			SELECT @sCnt = COUNT(*) FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @sRtdRowID AND wRollTypeCode = 'S';
			IF @sCnt > 0
			BEGIN
				--S  Update eRollTranDtlRatio  
				SELECT @sXMLStr = (
					SELECT RowID, wReferRID, wRollTypeCode, wRollInput, 
							wRollRatio = ISNULL(@pACapitalShare,0), 
							wRatio,@pUpdBy AS  wUpdBy, @pUpdDt AS wUpdDt
						FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @sRtdRowID AND wRollTypeCode = 'S' 
						FOR XML RAW('Record'), ROOT('DataSet') 
					);

				EXEC spa.SetRollTranDtlRatio @sXMLStr, 'U',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('Update RollTranDtlRatio ERROR', 16, 1);
				END	
			END
			ELSE
			BEGIN
				--S  Insert eRollTranDtlRatio

				SELECT @sXMLStr = (
						SELECT wRatio = 0,
							wReferRID = @sRtdRowID,
							wRollInput = 0,
							wRollRatio =  (ISNULL(@pACapitalShare,0)),
							wRollTypeCode = 'S',
							wUpdBy = @pUpdBy,
							wUpdDt = @pUpdDt
						 FOR XML RAW('Record'), ROOT('DataSet')
					);
			    print('------------------');
				print(@sRtdRowID);
				print('----------------');
				EXEC spa.SetRollTranDtlRatio @sXMLStr, 'I',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('INSERT RollTranDtlRatio ERROR', 16, 1);
				END	
			END

			--I eRollTranDtlRatio
			SELECT @sCnt = COUNT(*) FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @sRtdRowID AND wRollTypeCode = 'I';
			IF @sCnt > 0
			BEGIN
				--I  Update eRollTranDtlRatio  
				SELECT @sXMLStr = (
					SELECT RowID, wReferRID, wRollTypeCode, wRollInput, 
							wRollRatio = ISNULL(@pACapitalIOU,0), 
							wRatio, @pUpdBy AS  wUpdBy, @pUpdDt AS wUpdDt
						FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @sRtdRowID AND wRollTypeCode = 'I' 
						FOR XML RAW('Record'), ROOT('DataSet') 
					);

				EXEC spa.SetRollTranDtlRatio @sXMLStr, 'U',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('Update RollTranDtlRatio ERROR', 16, 1);
				END	
			END
			ELSE
			BEGIN
				--I  Insert eRollTranDtlRatio

				SELECT @sXMLStr = (
						SELECT wRatio = 0,
							wReferRID = @sRtdRowID,
							wRollInput = 0,
							wRollRatio = (ISNULL(@pACapitalIOU,0)),
							wRollTypeCode = 'I',
							wUpdBy = @pUpdBy,
							wUpdDt = @pUpdDt
						 FOR XML RAW('Record'), ROOT('DataSet')
					);

				EXEC spa.SetRollTranDtlRatio @sXMLStr, 'I',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('INSERT RollTranDtlRatio ERROR', 16, 1);
				END	
			END

			--CI 
			SELECT @sCnt = COUNT(*) FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @sRtdRowID AND wRollTypeCode = 'CI';
			IF @sCnt > 0
			BEGIN
				--CI  Update eRollTranDtlRatio  
				SELECT @sXMLStr = (
					SELECT RowID, wReferRID, wRollTypeCode, wRollInput, 
							wRollRatio = ISNULL(@pACapitalCIOU,0), 
							wRatio, @pUpdBy AS  wUpdBy, @pUpdDt AS wUpdDt
						FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @sRtdRowID AND wRollTypeCode = 'CI' 
						FOR XML RAW('Record'), ROOT('DataSet') 
					);

				EXEC spa.SetRollTranDtlRatio @sXMLStr, 'U',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('Update RollTranDtlRatio ERROR', 16, 1);
				END	
			END
			ELSE
			BEGIN
				--CI  Insert eRollTranDtlRatio

				SELECT @sXMLStr = (
						SELECT wRatio = 0,
							wReferRID = @sRtdRowID,
							wRollInput = 0,
							wRollRatio = (ISNULL(@pACapitalCIOU,0)),
							wRollTypeCode = 'CI',
							wUpdBy = @pUpdBy,
							wUpdDt = @pUpdDt
						 FOR XML RAW('Record'), ROOT('DataSet')
					);

				EXEC spa.SetRollTranDtlRatio @sXMLStr, 'I',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('INSERT RollTranDtlRatio ERROR', 16, 1);
				END	
			END
			
			
			--MI 
			SELECT @sCnt = COUNT(*) FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @sRtdRowID AND wRollTypeCode = 'MI';
			IF @sCnt > 0
			BEGIN
				--MI  Update eRollTranDtlRatio  
				SELECT @sXMLStr = (
					SELECT RowID, wReferRID, wRollTypeCode, wRollInput, 
							wRollRatio = ISNULL(@pACapitalMIOU,0), 
							wRatio, @pUpdBy AS  wUpdBy, @pUpdDt AS wUpdDt
						FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @sRtdRowID AND wRollTypeCode = 'MI' 
						FOR XML RAW('Record'), ROOT('DataSet') 
					);

				EXEC spa.SetRollTranDtlRatio @sXMLStr, 'U',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('Update RollTranDtlRatio ERROR', 16, 1);
				END	
			END
			ELSE
			BEGIN
				--MI  Insert eRollTranDtlRatio

				SELECT @sXMLStr = (
						SELECT wRatio = 0,
							wReferRID = @sRtdRowID,
							wRollInput = 0,
							wRollRatio = (ISNULL(@pACapitalMIOU,0)),
							wRollTypeCode = 'MI',
							wUpdBy = @pUpdBy,
							wUpdDt = @pUpdDt
						 FOR XML RAW('Record'), ROOT('DataSet')
					);

				EXEC spa.SetRollTranDtlRatio @sXMLStr, 'I',@pMainCompNo,@pNonceToken,@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('INSERT RollTranDtlRatio ERROR', 16, 1);
				END	
			END
			
			--end New Adjustment

		END	--END while


	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT


		-- Return RowID affected
		SELECT
	        RowID = RowID
	    FROM
	        @sReturnRowID;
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

	EXEC sp_xml_removedocument @sDocRollingHandle
END
GO
