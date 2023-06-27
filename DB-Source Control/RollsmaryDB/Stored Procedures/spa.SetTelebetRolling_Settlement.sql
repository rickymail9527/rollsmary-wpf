SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTelebetRolling_Settlement] (
	@pMainCompNo INT,
	@pMainCageCodeIn VARCHAR(14),
	@pMainCounter VARCHAR(2),
	@pNonceToken VARCHAR(64),
	@pSessionID BIGINT,
	@pYearMth VARCHAR(6),
	@pUpdBy BIGINT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	/*
	2020-01-03, OP#35022, mBPlaySet 加wYearMth 過濾

	EXEC [spa].[SetTelebetRolling_Settlement]
		@pMainCompNo = 10, -- int
		@pMainCageCodeIn = '1000000001', -- varchar(14)
		@pMainCounter = '1', -- varchar(2)
		@pNonceToken = '', -- varchar(64)
		@pSessionID = 5001309, -- bigint
		@pYearMth = '201708',
		@pUpdBy = 1000000001, -- bigint
		@pErrCode = 0, -- int
		@pErrMsg = N'' -- nvarchar(200)
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @sChipCodeExchangeList TABLE (
		wCompNo int,
		wChipCode varchar(10),
		wFinalChipCode VARCHAR(10)
	)
	INSERT INTO @sChipCodeExchangeList ( wCompNo , wChipCode , wFinalChipCode )
	VALUES  ( 34, 'HKDCNYA', 'HKDCNYA' ),
			( 34, 'HKDCNYB', 'HKDCNYB' ),
			( 34, 'CNYA', 'HKDCNYA' ),
			( 34, 'CNYB', 'HKDCNYB' ),
			( 30, 'HKDCNYA', 'CNYA' ),
			( 30, 'HKDCNYB', 'CNYB' ),
			( 30, 'CNYA', 'CNYA' ),
			( 30, 'CNYB', 'CNYB' ),
			( 30, 'EB', 'EB' ),
			( 33, 'EB', 'EB' ),
			( 34, 'EB', 'EB' ),
			( 43, 'EB', 'EB' )

	DECLARE @rtn TABLE (
		wRollTranDtlRid BIGINT
	)
	
	DECLARE @pCnt INT
	/*dbml*/
	--SELECT * FROM @rtn	RETURN		
	-------------------------------------------------------
	-- Checking
	SELECT @pCnt = COUNT(1)
	FROM dbo.eTelebetTran ett
	INNER JOIN dbo.eTelebetTranDtl ettd
		ON ettd.wTelebetTranRid = ett.RowID
	INNER JOIN dbo.eRollTranDtl ertd WITH (NOLOCK)
		ON ertd.wGuid = ettd.wGuid
	WHERE ett.wSessionID = @pSessionID
		AND ettd.wType = 'MTH_END_SETTLE'
		AND ertd.wYear + ertd.wMonth = @pYearMth

	IF (@pCnt > 0)
	BEGIN
		SET @pErrCode = 0
		SET @pErrMsg = ''

		RETURN;
	END
 
	-------------------------------------------------------
	CREATE TABLE #sDataSet_RolltranDtl (
		wRowNum BIGINT,
		wRollTranRID BIGINT, RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wTranNo VARCHAR(14), wSeqNo INT, wDate DATETIME, 
		wShift CHAR(1), wRollDateTime DATETIME2, wCashType VARCHAR(5), wRolling NUMERIC(22,4), wDailyBal NUMERIC(22,4), 
		wMthBal NUMERIC(22,4), wRemark NVARCHAR(100), wSetType VARCHAR(5), wUpdBy BIGINT, wUpdDt DATETIME2, 
		wPrtPage INT, wPrtRow INT, wYear CHAR(4), wMonth CHAR(2), wIOURefNo VARCHAR(50), 
		wCardCode NVARCHAR(5), wPeriodCodeIn VARCHAR(14), wCurrCode VARCHAR(3),wFxRate NUMERIC(12,6), wChipCode VARCHAR(10), wCounter VARCHAR(2), 
		wAgentStaffName NVARCHAR(50), wRollTranRolling NUMERIC(22,4), wAgentCodeIn VARCHAR(14), wAgentCode NVARCHAR(20), 
		wAgentCode_Old NVARCHAR(20), wAgentCode_Src NVARCHAR(20), wCName NVARCHAR(30), 
		wAgentCode_Display NVARCHAR(30), wLineGrp NVARCHAR(10), wSort1 NVARCHAR(20), wSort2 NVARCHAR(20), 
		wSort3 NVARCHAR(20), wCageCName NVARCHAR(30), 

		wCashAmt NUMERIC(18,4), wCapitalAmt NUMERIC(18,4), wIOUAmt NUMERIC(18,4), wCIOUAmt NUMERIC(18,4), wMIOUAmt NUMERIC(18,4),
		wCashRatioAmt NUMERIC(18,4), wCapitalRatioAmt NUMERIC(18,4), wIOURatioAmt NUMERIC(18,4), wCIOURatioAmt NUMERIC(18,4), wMIORatioAmt NUMERIC(18,4),
		wCashRatio NUMERIC(18,4), wCapitalRatio NUMERIC(18,4), wIOURatio NUMERIC(18,4), wCIOURatio NUMERIC(18,4), wMIORatio NUMERIC(18,4),

		wUpdCName NVARCHAR(30), wRefNoOperate VARCHAR(200), wRefNoForeign VARCHAR(200), wRefNoBPlay VARCHAR(200),
		wSettleInstantTranNo VARCHAR(20), wIsMthInterestRoll char(1), wIsLocalCapital char(1), wFxRateChip NUMERIC(12, 6), wRollingHKD NUMERIC(22, 4),
		wTelbSessionID BIGINT, wCustType char(1), wPlayType VARCHAR(50), wRollSource VARCHAR(15), wGuid VARCHAR(30),
		wTableCheckOutAmt NUMERIC(22,4), wTips NUMERIC(22,4), wWinLoss NUMERIC(22,4), wShowType VARCHAR(3),

		wPropsChipRollTranRid BIGINT, wSendSMS CHAR(1), wSettleCurrCode VARCHAR(3)
	)

	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate (
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18, 6),
		wFxRateDivide DECIMAL(18, 6),
		wFxRate_Mth DECIMAL(18, 6),
		wFxRateDivide_Mth DECIMAL(18, 6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
		)

	INSERT INTO #tmpCurrRate
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', @pYearMth, '')
	
	-------------------------------------------------------
	DECLARE @sCardCodeLst TABLE (
		wCardCode NVARCHAR(10),
		wIsNewCode char(1)		
	)

	CREATE TABLE #tmpCardCodeLst (
		RowID INT IDENTITY,
		wCardCode NVARCHAR(10),
		wIsNewCode char(1)		
	)

	DECLARE @sCompCardCodeLst TABLE (
		wSeqNo INT,
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wChipCode VARCHAR(10),
		wCardCode NVARCHAR(10)
	)
	-------------------------------------------------------
	DECLARE @sThisTableName VARCHAR(50) = 'eTelebetTran', -- For RowID
		@sBeginTranCount INT = 0,
		@sRunIndex INT = 1,
		@sRunCnt INT = 0,
		@sGUID VARCHAR(30) = dbo.fnGetGuid(@pMainCompNo,'TRM'),
		@sPROPSAgentCodeIn VARCHAR(14) = '',
		@sCustomerRID BIGINT,
		@sCustomerCName NVARCHAR(50),
		@sXMLStr NVARCHAR(MAX) = '',
		@sRollTranRID BIGINT,
        @sRollTranDtlRID BIGINT

	DECLARE 
		@sDate DATE,
		@sShift CHAR(1),
		@sYear VARCHAR(4),
		@sMonth VARCHAR(2),
		@sRollDateTime DATETIME2(7),
		@sPeriodCodeIn VARCHAR(14)

	DECLARE
		@curCompNo int,
		@curCageCodeIn VARCHAR(14),
		@curCurrCode VARCHAR(3),
		@curChipCode VARCHAR(10),
		@curShowType VARCHAR(3),
		
		@curPropsChipAcctAgentCodeIn VARCHAR(14),
		@curCardCode VARCHAR(5),
		@curRollTranRid BIGINT,
		@curAgentCodeIn VARCHAR(14),
		@sCount INT,

		@sRecCount INT = 0,
		@sRuningIndex INT = 1,
		
		@sBPlayRefNo VARCHAR(30),
		@sBPlayCompNo INT,
		@sShowType VARCHAR(5),
		@sTelebetTranRatio NUMERIC(18,4),
		@sSessionIDRemark NVARCHAR(60) = N' [入場編號:' + CAST(@pSessionID AS NVARCHAR(10)) + ']',
		@sTelebetCustID VARCHAR(30)

	DECLARE @sIsNewFlow VARCHAR(1) = 'N'

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	--SELECT TOP 1 @sIsNewFlow = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_EASYBET_V2'
	IF (
		SELECT COUNT(1) 
		FROM dbo.eTelebetTran ett
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ettd.wTelebetTranRid = ett.RowID
		WHERE ett.wSessionID = @pSessionID
			AND ettd.wBPlayRefNo <> ''
	) > 0
	BEGIN 
		SET @sIsNewFlow = 'N'
	END
	ELSE
	BEGIN
		SET @sIsNewFlow = 'Y'
	END

	BEGIN TRY

		SELECT @sTelebetTranRatio = ett.wRatio,
			@sCustomerRID = ett.wCustomerRid
		FROM dbo.eTelebetTran ett
		WHERE ett.wSessionID = @pSessionID

		SELECT @sTelebetCustID = mc.wTelbCustomerID 
		FROM dbo.mCustomer mc
		WHERE mc.RowID = @sCustomerRID

		SET @sSessionIDRemark = @sSessionIDRemark + N' ' + ISNULL(@sTelebetCustID, N'')

		SELECT TOP 1 @sBPlayRefNo = ettd.wBPlayRefNo
		FROM dbo.eTelebetTran ett
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ettd.wTelebetTranRid = ett.RowID
		WHERE ett.wSessionID = @pSessionID
			AND ettd.wBPlayRefNo <> ''

		IF (@sIsNewFlow = 'Y')
		BEGIN
			IF (@sTelebetTranRatio = 0)
			BEGIN
				SET @sShowType = 'E'
			END
			ELSE
			BEGIN
			    SET @sShowType = 'BE'
			END
		END
		ELSE
		BEGIN
			IF (ISNULL(@sBPlayRefNo, '') <> '')
			BEGIN
				SELECT @sBPlayCompNo = ebpt.wCompNo 
				FROM dbo.eBPlayTran ebpt
				WHERE ebpt.wRefNo = @sBPlayRefNo

				IF (
					SELECT COUNT(1)
					FROM dbo.eBPlayTran ebpt
					INNER JOIN dbo.eBPlayTranAgent ebpta
						ON ebpta.wBPlayTranRID = ebpt.RowID
					WHERE ebpt.wRefNo = @sBPlayRefNo
						AND (
							(
								ebpta.wAgentCodeIn <> ebpt.wAgentCodeIn
								AND ebpta.wRatio > 0
								)
							OR (
								ebpta.wAgentCodeIn = ebpt.wAgentCodeIn
								AND ebpta.wRatio = 0
								)
							)
				) = 2
				BEGIN 
					-- 偷食
					SET @sShowType = 'BX'
				END
				ELSE 
				BEGIN
					-- B 數
					SET @sShowType = 'B'
				END 
			END
			ELSE
			BEGIN
				SET @sShowType = ''
			END 
		END

		-------------------------------------------------------
		INSERT INTO #sDataSet_RolltranDtl
		        ( wRowNum,
				  wRollTranRID , RowID , wCompNo , wCageCodeIn , wTranNo ,
		          wSeqNo , 
				  wDate , wShift , wRollDateTime , wCashType ,
		          wRolling , wDailyBal , wMthBal , wRemark , wSetType ,
		          wUpdBy , wUpdDt , wPrtPage , wPrtRow , wYear ,
		          wMonth , wIOURefNo , wCardCode , wPeriodCodeIn , wCurrCode ,
		          wFxRate , wChipCode , wCounter , wAgentStaffName , wRollTranRolling ,
		          wAgentCodeIn , wAgentCode , wAgentCode_Old , wAgentCode_Src , wCName ,
		          wAgentCode_Display , wLineGrp , wSort1 , wSort2 , wSort3 ,
		          wCageCName , 
				  wCashAmt , wCapitalAmt , wIOUAmt , wCIOUAmt , wMIOUAmt ,
		          wCashRatioAmt , wCapitalRatioAmt , wIOURatioAmt , wCIOURatioAmt , wMIORatioAmt ,
		          wCashRatio , wCapitalRatio , wIOURatio , wCIOURatio , wMIORatio ,
		          wUpdCName , wRefNoOperate , wRefNoForeign , wRefNoBPlay , wSettleInstantTranNo ,
		          wIsMthInterestRoll , wIsLocalCapital , wFxRateChip , wRollingHKD , wTelbSessionID ,
		          wCustType , wPlayType , wRollSource , wGuid , wTableCheckOutAmt ,
		          wTips , wWinLoss , wShowType, 
				  wPropsChipRollTranRid, wSendSMS, wSettleCurrCode
		        )
		SELECT ROW_NUMBER() OVER (
			ORDER BY ettco.RowID
			),
		    0, 0, ettco.wCompNo, ettco.wCageCodeIn, '',
			ROW_NUMBER() OVER (PARTITION BY ettco.wCompNo ORDER BY ettco.RowID ), 
			msp.wEndDate, '3', dbo.fnUTC8Now(), '',
			ettco.wRolling, 0, 0, N'[好E投] ' + ISNULL(@sBPlayRefNo, '') + @sSessionIDRemark, 'NORM',
			1000000000, dbo.fnUTC8Now(), 0, 0, msp.wYear,
			msp.wMonth, '', '', msp.wPeriodCodeIn, ett.wCurrCode,
			curr.wFxRate_Mth, CASE WHEN (ert.wChipCode = 'EB') THEN 'EB' ELSE sccel.wFinalChipCode END, '1', '', NULL,
			ett.wAgentCodeIn, '', '' ,'', '',
			'', '', '', '', '',
			'', 
			0, 0, 0, 0, 0,
			0, 0, 0, 0, 0,
			CAST((ettco.wCapital_C/ettco.wCapital) AS NUMERIC(18,4)),
			CAST((ettco.wCapital_S/ettco.wCapital) AS NUMERIC(18,4)),
			CAST((ettco.wCapital_I/ettco.wCapital) AS NUMERIC(18,4)),
			CAST((ettco.wCapital_CI/ettco.wCapital) AS NUMERIC(18,4)),
			CAST((ettco.wCapital_MI/ettco.wCapital) AS NUMERIC(18,4)),
			'','','', CASE WHEN (ISNULL(@sBPlayCompNo, 0) = ettco.wCompNo) THEN ISNULL(@sBPlayRefNo, '') ELSE '' END,'',
			'','',1,(ettco.wRolling * curr.wFxRate_Mth), @pSessionID,
			'','TEL','','',0,
			0, 0, @sShowType,
			ettco.wPropsChipRollTranRid, 'N', ett.wCurrCode
		FROM dbo.eTelebetTranInfo_EasyBet ettco
		LEFT JOIN dbo.eTelebetTran ett
			ON ett.wSessionID = ettco.wSessionID
		LEFT JOIN dbo.eCompShift ecs
			ON ecs.wCompNo = ettco.wCompNo
			AND ecs.wCageCodeIn = ettco.wCageCodeIn
		LEFT JOIN dbo.mSettlePeriod msp
			ON msp.wCompNo = ecs.wCompNo
			AND msp.wCageCodeIn = ecs.wCageCodeIn
			AND msp.wYear + msp.wMonth = @pYearMth
		LEFT JOIN #tmpCurrRate curr
			ON ett.wCurrCode = curr.wCurrCode
		LEFT JOIN dbo.mCompany mc
			ON mc.wCompNo = ettco.wCompNo
		LEFT JOIN @sChipCodeExchangeList sccel
			ON sccel.wChipCode = ett.wChipCode
				AND sccel.wCompNo = ettco.wCompNo
		LEFT JOIN dbo.eRollTran ert
			ON ettco.wPropsChipRollTranRid = ert.RowID
		WHERE ettco.wSessionID = @pSessionID
			AND ecs.wComplete = 0
			AND ettco.wCapital <> 0
			AND ettco.wType = 'MTH_END_SETTLE'
			AND ettco.wYearMth = @pYearMth

		------------------------------------------------------------------------------------------------
		-- Update CardCode 
		IF (@sIsNewFlow = 'Y') 
		BEGIN
			INSERT INTO @sCompCardCodeLst (
				wSeqNo,
				wAgentCodeIn,
				wCompNo,
				wChipCode,
				wCardCode
				)
			SELECT ROW_NUMBER() OVER (
					PARTITION BY ds.wCompNo ORDER BY ds.wChipCode
					),
				ds.wAgentCodeIn,
				ds.wCompNo,
				ds.wChipCode,
				''
			FROM #sDataSet_RolltranDtl ds
			GROUP BY ds.wAgentCodeIn,
				ds.wCompNo,
				ds.wChipCode

			DECLARE @merge_cursor CURSOR
			SET @merge_cursor = CURSOR FAST_FORWARD FOR SELECT wAgentCodeIn, wCompNo, COUNT(1) AS wCount FROM @sCompCardCodeLst GROUP BY wAgentCodeIn, wCompNo
				
			OPEN @merge_cursor
				
			FETCH NEXT FROM @merge_cursor INTO @curCageCodeIn, @curCompNo, @sCount
				
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sTelebetTranRatio = 0)
				BEGIN
					INSERT INTO #tmpCardCodeLst ( wCardCode, wIsNewCode )
					EXEC spq.GetCardCode_EasyBet 
						@pCompNo = @curCompNo, -- int
						@pAgentCodeIn = @curCageCodeIn, -- varchar(14)
						@pType = '', -- varchar(10)
						@pRefNo = '', -- varchar(20)
						@pCount = @sCount
				END
				ELSE
				BEGIN
					INSERT INTO #tmpCardCodeLst ( wCardCode, wIsNewCode )
					EXEC spq.GetCardCode_EasyBet 
						@pCompNo = @curCompNo, -- int
						@pAgentCodeIn = @curCageCodeIn, -- varchar(14)
						@pType = 'BPLAY', -- varchar(10)
						@pRefNo = '', -- varchar(20)
						@pCount = @sCount
				END

				UPDATE scccl
				SET scccl.wCardCode = c.wCardCode
				FROM @sCompCardCodeLst scccl
				INNER JOIN #tmpCardCodeLst c
					ON c.RowID = scccl.wSeqNo
				WHERE wCompNo = @curCompNo

				TRUNCATE TABLE #tmpCardCodeLst

				FETCH NEXT FROM @merge_cursor INTO @curCageCodeIn, @curCompNo, @sCount
			END
				
			CLOSE @merge_cursor 
			DEALLOCATE @merge_cursor 

			UPDATE sdsrd
			SET sdsrd.wCardCode = scccl.wCardCode
			--SELECT * 
			FROM #sDataSet_RolltranDtl sdsrd
			LEFT JOIN @sCompCardCodeLst scccl
				ON scccl.wCompNo = sdsrd.wCompNo
					AND scccl.wChipCode = sdsrd.wChipCode
		END
		------------------------------------------------------------------------------------------------
		SELECT @sRecCount = COUNT(*)
		FROM #sDataSet_RolltranDtl

		WHILE @sRuningIndex <= @sRecCount
		BEGIN
			SELECT 
				@curCompNo = sdsrd.wCompNo,
				@curCageCodeIn = sdsrd.wCageCodeIn,
				@curCurrCode = sdsrd.wCurrCode,
				@curChipCode = sdsrd.wChipCode,
				@curShowType = sdsrd.wShowType,
				@curRollTranRid = sdsrd.wPropsChipRollTranRid,
				@curAgentCodeIn = sdsrd.wAgentCodeIn
			FROM #sDataSet_RolltranDtl sdsrd
			WHERE wRowNum = @sRuningIndex

			IF (@sIsNewFlow <> 'Y')
			BEGIN
				IF (ISNULL(@sBPlayRefNo, '') = '')
				BEGIN
					INSERT INTO @sCardCodeLst
							( wCardCode, wIsNewCode )
					EXEC spq.GetCardCode 
						@pCompNo = @curCompNo, -- int
						@pAgentCodeIn = @curAgentCodeIn, -- varchar(14)
						@pType = '', -- varchar(10)
						@pRefNo = '' -- varchar(20)
				END
				ELSE
				BEGIN
					INSERT INTO @sCardCodeLst
							( wCardCode, wIsNewCode )
					EXEC spq.GetCardCode 
						@pCompNo = @curCompNo, -- int
						@pAgentCodeIn = @curAgentCodeIn, -- varchar(14)
						@pType = 'BPLAY', -- varchar(10)
						@pRefNo = @sBPlayRefNo -- varchar(20)
				END

				UPDATE sdsrd
				SET sdsrd.wCardCode = ccl.wCardCode
				FROM #sDataSet_RolltranDtl sdsrd, @sCardCodeLst ccl
				WHERE wRowNum = @sRuningIndex

			END

			/*
			IF (@sIsNewFlow = 'Y') 
			BEGIN
				IF (@sTelebetTranRatio = 0)
				BEGIN
					INSERT INTO @sCardCodeLst
						( wCardCode, wIsNewCode )
					EXEC spq.GetCardCode 
						@pCompNo = @curCompNo, -- int
						@pAgentCodeIn = @curAgentCodeIn, -- varchar(14)
						@pType = '', -- varchar(10)
						@pRefNo = '' -- varchar(20)
				END
				ELSE
				BEGIN
					INSERT INTO @sCardCodeLst
							( wCardCode, wIsNewCode )
					EXEC spq.GetCardCode 
						@pCompNo = @curCompNo, -- int
						@pAgentCodeIn = @curAgentCodeIn, -- varchar(14)
						@pType = 'BPLAY', -- varchar(10)
						@pRefNo = '' -- varchar(20)
				END
			END
			ELSE
			BEGIN
				IF (ISNULL(@sBPlayRefNo, '') = '')
				BEGIN
					INSERT INTO @sCardCodeLst
							( wCardCode, wIsNewCode )
					EXEC spq.GetCardCode 
						@pCompNo = @curCompNo, -- int
						@pAgentCodeIn = @curAgentCodeIn, -- varchar(14)
						@pType = '', -- varchar(10)
						@pRefNo = '' -- varchar(20)
				END
				ELSE
				BEGIN
					INSERT INTO @sCardCodeLst
							( wCardCode, wIsNewCode )
					EXEC spq.GetCardCode 
						@pCompNo = @curCompNo, -- int
						@pAgentCodeIn = @curAgentCodeIn, -- varchar(14)
						@pType = 'BPLAY', -- varchar(10)
						@pRefNo = @sBPlayRefNo -- varchar(20)
				END
			END

			UPDATE sdsrd
			SET sdsrd.wCardCode = ccl.wCardCode
			FROM #sDataSet_RolltranDtl sdsrd, @sCardCodeLst ccl
			WHERE wRowNum = @sRuningIndex
			--*/

			--Get PropChip account for rolling transfer
			SELECT 
				@curPropsChipAcctAgentCodeIn = ert.wAgentCodeIn,
				@curCardCode = ert.wCardCode,
				@curCurrCode = ert.wCurrCode
			FROM dbo.eRollTran ert WITH (NOLOCK)
			WHERE ert.RowID = @curRollTranRid

			-- Checking 
			IF (@curPropsChipAcctAgentCodeIn IS NULL)
			BEGIN
				SET @pErrCode = 999
				SET @pErrMsg = 'Missing Rolling card.' + ' CompNo = ' + @curCompNo + ' CageCodeIn = ' + @curCageCodeIn + ' CurrCode = ' + @curCurrCode+ ' ChipCode = ' + @curChipCode
			END
			ELSE
            BEGIN
				-- Get PropsChipRollingCard last rolling datetime to backday insert
				--SELECT TOP 1
				--	@sDate = ertd.wDate,
				--	@sShift = ertd.wShift,
				--	@sRollDateTime = ertd.wRollDateTime,
				--	@sPeriodCodeIn = ertd.wPeriodCodeIn
				--FROM dbo.eRollTran ert WITH (NOLOCK)
				--INNER JOIN dbo.eRollTranDtl ertd WITH (NOLOCK)
				--	ON ertd.wTranNo = ert.wTranNo
				--WHERE ert.RowID = @curRollTranRid
				--	AND ertd.wYear + ertd.wMonth = @pYearMth
				--ORDER BY ertd.wSeqNo DESC 

				INSERT INTO #sDataSet_RolltranDtl
					( wRowNum,
					  wRollTranRID , RowID , wCompNo , wCageCodeIn , wTranNo ,
					  wSeqNo , wDate , wShift , wRollDateTime , wCashType ,
					  wRolling , wDailyBal , wMthBal , wRemark , wSetType ,
					  wUpdBy , wUpdDt , wPrtPage , wPrtRow , wYear ,
					  wMonth , wIOURefNo , wCardCode , wPeriodCodeIn , wCurrCode ,
					  wFxRate , wChipCode , wCounter , wAgentStaffName , wRollTranRolling ,
					  wAgentCodeIn , wAgentCode , wAgentCode_Old , wAgentCode_Src , wCName ,
					  wAgentCode_Display , wLineGrp , wSort1 , wSort2 , wSort3 ,
					  wCageCName , 
					  wCashAmt , wCapitalAmt , wIOUAmt , wCIOUAmt , wMIOUAmt ,
					  wCashRatioAmt , wCapitalRatioAmt , wIOURatioAmt , wCIOURatioAmt , wMIORatioAmt ,
					  wCashRatio , wCapitalRatio , wIOURatio , wCIOURatio , wMIORatio ,
					  wUpdCName , wRefNoOperate , wRefNoForeign , wRefNoBPlay , wSettleInstantTranNo ,
					  wIsMthInterestRoll , wIsLocalCapital , wFxRateChip , wRollingHKD , wTelbSessionID ,
					  wCustType , wPlayType , wRollSource , wGuid , wTableCheckOutAmt ,
					  wTips , wWinLoss , wShowType, wSendSMS, wSettleCurrCode
					)
				SELECT @sRecCount + @sRuningIndex,
					  @curRollTranRid , RowID , wCompNo , wCageCodeIn , CAST(@curRollTranRid AS VARCHAR(14)) ,
					  wSeqNo , wDate , wShift , wRollDateTime, wCashType ,
					  wRolling * -1 , wDailyBal , wMthBal , wRemark , wSetType ,
					  wUpdBy , wUpdDt , wPrtPage , wPrtRow , wYear ,
					  wMonth , wIOURefNo , @curCardCode , wPeriodCodeIn , @curCurrCode ,
					  wFxRate , wChipCode , wCounter , wAgentStaffName , wRollTranRolling ,
					  @curPropsChipAcctAgentCodeIn , wAgentCode , wAgentCode_Old , wAgentCode_Src , wCName ,
					  wAgentCode_Display , wLineGrp , wSort1 , wSort2 , wSort3 ,
					  wCageCName , 
					  wCashAmt , wCapitalAmt , wIOUAmt , wCIOUAmt , wMIOUAmt ,
					  wCashRatioAmt , wCapitalRatioAmt , wIOURatioAmt , wCIOURatioAmt , wMIORatioAmt ,
					  1 , 0 , 0 , 0 , 0 ,
					  wUpdCName , wRefNoOperate , wRefNoForeign , '' , wSettleInstantTranNo ,
					  wIsMthInterestRoll , wIsLocalCapital , wFxRateChip , wRollingHKD * -1 , NULL,
					  wCustType , wPlayType , wRollSource , wGuid , wTableCheckOutAmt ,
					  wTips , wWinLoss , wShowType , 'Y', @curCurrCode
				FROM #sDataSet_RolltranDtl sdsrd
				WHERE wRowNum = @sRuningIndex
			END

			-- Clear running card code value
			DELETE @sCardCodeLst 
				
			SET @sRuningIndex = @sRuningIndex + 1;
		END 

		--SELECT * FROM #sDataSet_RolltranDtl sdsrd  RETURN
		-------------------------------------------------------
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END

		SELECT @sRecCount = COUNT(*)
		FROM #sDataSet_RolltranDtl

		SET @sRuningIndex = 1;
		WHILE @sRuningIndex <= @sRecCount
		BEGIN
			SELECT @curCompNo = sdsrd.wCompNo
			FROM #sDataSet_RolltranDtl sdsrd
			WHERE wRowNum = @sRuningIndex

			SELECT @sXMLStr = (
				SELECT sdsrd.wRollTranRID,
					sdsrd.RowID,
					sdsrd.wCompNo,
					sdsrd.wCageCodeIn,
					sdsrd.wTranNo,
					sdsrd.wSeqNo,
					sdsrd.wDate,
					sdsrd.wShift,
					sdsrd.wRollDateTime,
					sdsrd.wCashType,
					sdsrd.wRolling,
					sdsrd.wDailyBal,
					sdsrd.wMthBal,
					sdsrd.wRemark,
					sdsrd.wSetType,
					sdsrd.wUpdBy,
					sdsrd.wUpdDt,
					sdsrd.wPrtPage,
					sdsrd.wPrtRow,
					sdsrd.wYear,
					sdsrd.wMonth,
					sdsrd.wIOURefNo,
					sdsrd.wCardCode,
					sdsrd.wPeriodCodeIn,
					sdsrd.wCurrCode,
					sdsrd.wFxRate,
					sdsrd.wChipCode,
					sdsrd.wCounter,
					sdsrd.wAgentStaffName,
					sdsrd.wRollTranRolling,
					sdsrd.wAgentCodeIn,
					sdsrd.wAgentCode,
					sdsrd.wAgentCode_Old,
					sdsrd.wAgentCode_Src,
					sdsrd.wCName,
					sdsrd.wAgentCode_Display,
					sdsrd.wLineGrp,
					sdsrd.wSort1,
					sdsrd.wSort2,
					sdsrd.wSort3,
					sdsrd.wCageCName,
					sdsrd.wCashAmt,
					sdsrd.wCapitalAmt,
					sdsrd.wIOUAmt,
					sdsrd.wCIOUAmt,
					sdsrd.wMIOUAmt,
					sdsrd.wCashRatioAmt,
					sdsrd.wCapitalRatioAmt,
					sdsrd.wIOURatioAmt,
					sdsrd.wCIOURatioAmt,
					sdsrd.wMIORatioAmt,
					sdsrd.wCashRatio,
					sdsrd.wCapitalRatio,
					sdsrd.wIOURatio,
					sdsrd.wCIOURatio,
					sdsrd.wMIORatio,
					sdsrd.wUpdCName,
					sdsrd.wRefNoOperate,
					sdsrd.wRefNoForeign,
					sdsrd.wRefNoBPlay,
					sdsrd.wSettleInstantTranNo,
					sdsrd.wIsMthInterestRoll,
					sdsrd.wIsLocalCapital,
					sdsrd.wFxRateChip,
					sdsrd.wRollingHKD,
					sdsrd.wTelbSessionID,
					sdsrd.wCustType,
					sdsrd.wPlayType,
					sdsrd.wRollSource,
					@sGUID AS wGuid,
					sdsrd.wTableCheckOutAmt,
					sdsrd.wTips,
					sdsrd.wWinLoss,
					sdsrd.wShowType,
					'Y' AS wIsTelebetV2RollingProcess,
					sdsrd.wSendSMS,
					sdsrd.wSettleCurrCode
				FROM #sDataSet_RolltranDtl sdsrd
				WHERE wRowNum = @sRuningIndex
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)

			--SELECT @sXMLStr 
			-- Call SetRolling
			INSERT INTO @rtn ( wRollTranDtlRid )
			EXEC spa.SetRolling 
				@pMainCompNo = @curCompNo, -- int
				@pXML = @sXMLStr, -- xml
				@pOperateTranDtlXML = NULL, -- xml
				@pErrCode = @pErrCode, -- int
				@pErrMsg = @pErrMsg,-- nvarchar(200)
				@pRollTranRID = @sRollTranRID OUT, -- bigint
				@pRollTranDtlRID = @sRollTranDtlRID OUT -- bigint

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END 
				
			SET @sRuningIndex = @sRuningIndex + 1;
		END 

		-- Add record to TelebetTran
		SELECT @sXMLStr = (
				SELECT 
					@pSessionID AS wSessionID,
					@sGUID AS wGuid
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)
		PRINT @sXMLStr
		DECLARE @pTelebetTranRid  bigint,
			@pTelebetTranDtlRid  BIGINT
            
		DECLARE  @sTeleBetReturnRowID TABLE (
			wCustomerRid BIGINT,
			wTelebetTranRid BIGINT
			)
			
		-- Create 好E投 月結交收記錄
		INSERT INTO @sTeleBetReturnRowID ( wCustomerRid, wTelebetTranRid )	
		EXEC [spa].[SetProcessTelebetTran] @pXML = @sXMLStr, -- xml
			@pXMLCheckOutData = NULL, -- xml
			@pActionType = 'M', -- char(1)
			@pUpdBy = @pUpdBy, -- bigint
			@pMainCompNo = @pMainCompNo, -- int
			@pNonceToken = '', -- varchar(64)
			@pErrCode = @pErrCode out, -- int
			@pErrMsg = @pErrMsg out, -- nvarchar(200)
			@pTelebetTranRid = @pTelebetTranRid out, -- bigint
			@pTelebetTranDtlRid = @pTelebetTranDtlRid out -- bigint

		IF (@sIsNewFlow = 'Y')
		BEGIN
			IF (@sTelebetTranRatio <> 0)
			BEGIN
				DECLARE @sTotCnt INT = 0, @sCurCnt INT = 0
				DECLARE @sCurrCode VARCHAR(3), @sRatio NUMERIC(18, 4)
				DECLARE @sCompNo int, @sCageCodeIn VARCHAR(14)
				DECLARE @sCurDateTime DATETIME2 = dbo.fnUTC8Now()
				DECLARE @sAgentCodeIn VARCHAR(14)

				DECLARE 
				@sCommRate_C  NUMERIC(18, 4),
				@sCommRate_S  NUMERIC(18, 4),
				@sCommRate_I  NUMERIC(18, 4),
				@sCommRate_CI NUMERIC(18, 4),
				@sCommRate_MI NUMERIC(18, 4)

				DECLARE 
				@sRatio_C  NUMERIC(18, 4),
				@sRatio_S  NUMERIC(18, 4),
				@sRatio_I  NUMERIC(18, 4),
				@sRatio_CI NUMERIC(18, 4),
				@sRatio_MI NUMERIC(18, 4)

				DECLARE 
				@sRolling  NUMERIC(18, 4),
				@sRolling_C  NUMERIC(18, 4),
				@sRolling_S  NUMERIC(18, 4),
				@sRolling_I  NUMERIC(18, 4),
				@sRolling_CI NUMERIC(18, 4),
				@sRolling_MI NUMERIC(18, 4)

				DECLARE @sTempTable TABLE (
					RowNum BIGINT,
					RowID BIGINT,
					wCompNo INT,
					wCageCodeIn VARCHAR(14),
					wSessionID BIGINT,
					wRolling NUMERIC(18, 4),
					wRatio_C NUMERIC(18, 4),
					wRatio_S NUMERIC(18, 4),
					wRatio_I NUMERIC(18, 4),
					wRatio_CI NUMERIC(18, 4),
					wRatio_MI NUMERIC(18, 4),
					wRolling_C NUMERIC(18, 4),
					wRolling_S NUMERIC(18, 4),
					wRolling_I NUMERIC(18, 4),
					wRolling_CI NUMERIC(18, 4),
					wRolling_MI NUMERIC(18, 4),
					wCommission NUMERIC(18, 4)
				)

				DECLARE @sRtnTable TABLE (
					wCompNo INT ,
					wCageCodeIn VARCHAR(14) ,
					wCurDateTime DATETIME2(7) ,
					wType VARCHAR(20) ,
					wSessionID BIGINT ,
					wYearMth VARCHAR(6) ,
					wAgentCodeIn VARCHAR(14) ,
					wSettleCurrCode VARCHAR(3) ,
					wRollTypeCode VARCHAR(10) ,
					wRollingAmt NUMERIC(18, 4) ,
					wCommRate NUMERIC(18, 4) ,
					wDrinkRate NUMERIC(18, 4) ,
					wSettleCommission NUMERIC(18, 4) ,
					wSettleDrink NUMERIC(18, 4) ,
					wSettleInstantTranNo VARCHAR(20)
				)

				SELECT @sTotCnt = COUNT(1),
					@sCurrCode = MAX(ett.wCurrCode),
					@sRatio = MAX(ett.wRatio),
					@sAgentCodeIn = MAX(ett.wAgentCodeIn)
				FROM dbo.eTelebetTranInfo_EasyBet ettieb
				INNER JOIN dbo.eTelebetTran ett
					ON ett.wSessionID = ettieb.wSessionID
				WHERE ettieb.wSessionID = @pSessionID
					AND ettieb.wYearMth = @pYearMth
					AND ettieb.wType = 'MTH_END_SETTLE'

				INSERT INTO @sTempTable
						( RowNum ,
						  RowID ,
						  wCompNo ,
						  wCageCodeIn ,
						  wRolling ,
						  wRatio_C ,
						  wRatio_S ,
						  wRatio_I ,
						  wRatio_CI ,
						  wRatio_MI ,
						  wRolling_C ,
						  wRolling_S ,
						  wRolling_I ,
						  wRolling_CI ,
						  wRolling_MI ,
						  wCommission,
						  wSessionID
						)
				SELECT ROW_NUMBER() OVER (ORDER BY RowID),
					ettieb.RowID,
					ettieb.wCompNo,
					ettieb.wCageCodeIn,
					ettieb.wRolling,
					(ettieb.wCapital_C / ettieb.wCapital),
					(ettieb.wCapital_S / ettieb.wCapital),
					(ettieb.wCapital_I / ettieb.wCapital),
					(ettieb.wCapital_CI / ettieb.wCapital),
					(ettieb.wCapital_MI / ettieb.wCapital),
					ROUND(ettieb.wRolling * (ettieb.wCapital_C / ettieb.wCapital), -4),
					ROUND(ettieb.wRolling * (ettieb.wCapital_S / ettieb.wCapital), -4),
					ROUND(ettieb.wRolling * (ettieb.wCapital_I / ettieb.wCapital), -4),
					ROUND(ettieb.wRolling * (ettieb.wCapital_CI / ettieb.wCapital), -4),
					ROUND(ettieb.wRolling * (ettieb.wCapital_MI / ettieb.wCapital), -4),
					0,
					@pSessionID
				FROM dbo.eTelebetTranInfo_EasyBet ettieb
				WHERE ettieb.wSessionID = @pSessionID
					AND ettieb.wYearMth = @pYearMth
					AND ettieb.wType = 'MTH_END_SETTLE'
	
				WHILE (@sCurCnt < @sTotCnt)
				BEGIN
					SET @sCurCnt += 1

					SELECT @sCompNo = wCompNo,
						@sCageCodeIn = wCageCodeIn,
						@sRatio_C = wRatio_C,
						@sRatio_S = wRatio_S,
						@sRatio_I = wRatio_I,
						@sRatio_CI = wRatio_CI,
						@sRatio_MI = wRatio_MI,
						@sRolling = wRolling,
						@sRolling_C = wRolling_C,
						@sRolling_S = wRolling_S,
						@sRolling_I = wRolling_I,
						@sRolling_CI = wRolling_CI,
						@sRolling_MI = wRolling_MI
					FROM @sTempTable
					WHERE RowNum = @sCurCnt

					if round(@sRolling_C + @sRolling_S + @sRolling_I + @sRolling_CI + @sRolling_MI - @sRolling, 0) > 0 begin
						if @sRatio_C > 0.1 begin
							set @sRolling_C = @sRolling - (@sRolling_S + @sRolling_I + @sRolling_CI + @sRolling_MI)
						end
						else if @sRatio_S > 0.1 begin
							set @sRolling_S = @sRolling - (@sRolling_C + @sRolling_I + @sRolling_CI + @sRolling_MI)
						end
						else if @sRatio_I > 0.1 begin
							set @sRolling_I = @sRolling - (@sRolling_C + @sRolling_S + @sRolling_CI + @sRolling_MI)
						end
						else if @sRatio_CI > 0.1 begin
							set @sRolling_CI = @sRolling - (@sRolling_C + @sRolling_S + @sRolling_I + @sRolling_MI)
						END
						else if @sRatio_MI > 0.1 begin
							set @sRolling_MI = @sRolling - (@sRolling_C + @sRolling_S + @sRolling_I + @sRolling_CI)
						end
					end
					else if round(@sRolling_C + @sRolling_S + @sRolling_I + @sRolling_CI + @sRolling_MI - @sRolling, 0) < 0 begin
						if @sRatio_I > 0.1 begin
							set @sRolling_I = @sRolling - (@sRolling_C + @sRolling_S + @sRolling_CI + @sRolling_MI)
						end
						else if @sRatio_CI > 0.1 begin
							set @sRolling_CI = @sRolling - (@sRolling_C + @sRolling_S + @sRolling_I + @sRolling_MI)
						end
						else if @sRatio_C > 0.1 begin
							set @sRolling_C = @sRolling - (@sRolling_S + @sRolling_I + @sRolling_CI + @sRolling_MI)
						end
						else if @sRatio_S > 0.1 begin
							set @sRolling_S = @sRolling - (@sRolling_C + @sRolling_I + @sRolling_CI + @sRolling_MI)
						END
						else if @sRatio_MI > 0.1 begin
							set @sRolling_MI = @sRolling - (@sRolling_C + @sRolling_S + @sRolling_I + @sRolling_CI)
						end
					END

					;WITH cteMaxRatio AS (
						SELECT mbps.wCapitalType,
							MAX(mbps.wAgentRatio) AS wRatio
						FROM dbo.mBPlaySet mbps
						WHERE mbps.wCompNo = @sCompNo
							AND mbps.wPlayType = 'TEL'
							AND mbps.wCurrCode = @sCurrCode
							AND mbps.wExpireDate IS NULL
							AND (
								(
									mbps.wAgentRatio > 50
									AND (
										@sRatio = 80
										OR @sRatio = 86
										OR @sRatio = 85
										OR @sRatio = 88
										)
									)
								OR (
									mbps.wAgentRatio = @sRatio
									AND @sRatio <= 50
									)
								)
                            AND mbps.wYearMth = @pYearMth   --2020-01-03, OP#35022, mBPlaySet 加wYearMth 過濾
						GROUP BY mbps.wCompNo,
							mbps.wCapitalType
					)
					SELECT 
						@sCommRate_C = SUM(CASE WHEN (mbps.wCapitalType = 'C') THEN mbps.wCommRate / 100 ELSE 0 END),
						@sCommRate_S = SUM(CASE WHEN (mbps.wCapitalType = 'S') THEN mbps.wCommRate / 100 ELSE 0 END),
						@sCommRate_I = SUM(CASE WHEN (mbps.wCapitalType = 'I') THEN mbps.wCommRate / 100 ELSE 0 END),
						@sCommRate_CI =SUM(CASE WHEN (mbps.wCapitalType = 'I') THEN mbps.wCommRate / 100 ELSE 0 END),
						@sCommRate_MI =SUM(CASE WHEN (mbps.wCapitalType = 'M') THEN mbps.wCommRate / 100 ELSE 0 END)
					FROM dbo.mBPlaySet mbps
					INNER JOIN cteMaxRatio cmr
						ON cmr.wCapitalType = mbps.wCapitalType
							AND cmr.wRatio = mbps.wAgentRatio
					WHERE mbps.wCompNo = @sCompNo
						AND mbps.wPlayType = 'TEL'
						AND mbps.wCurrCode = @sCurrCode
						AND mbps.wExpireDate IS NULL
						AND mbps.wYearMth = @pYearMth   --2020-01-03, OP#35022, mBPlaySet 加wYearMth 過濾

					SET @sCommRate_C = ISNULL(@sCommRate_C, 0)
					SET @sCommRate_S  = ISNULL(@sCommRate_S , 0)
					SET @sCommRate_I  = ISNULL(@sCommRate_I , 0)
					SET @sCommRate_CI = ISNULL(@sCommRate_CI, 0)
					SET @sCommRate_MI = ISNULL(@sCommRate_MI, 0)
					--SELECT @sCompNo, @sCurrCode, @sRatio, @sRolling_C, @sCommRate_C,@sRolling_S * @sCommRate_S,@sRolling_I,@sCommRate_I,@sRolling_CI, @sCommRate_CI,@sRolling_MI, @sCommRate_MI

					INSERT INTO @sRtnTable
					        ( wCompNo ,
					          wCageCodeIn ,
					          wCurDateTime ,
					          wType ,
					          wSessionID ,
					          wYearMth ,
					          wAgentCodeIn ,
					          wSettleCurrCode ,
					          wRollTypeCode ,
					          wRollingAmt ,
					          wCommRate ,
					          wDrinkRate ,
					          wSettleCommission ,
					          wSettleDrink ,
					          wSettleInstantTranNo
					        )
					VALUES  ( @sCompNo , -- wCompNo - int
					          @sCageCodeIn , -- wCageCodeIn - varchar(14)
					          @sCurDateTime , -- wCurDateTime - datetime2
					          'MTHCOMM_SETTLE' , -- wType - varchar(20)
					          @pSessionID , -- wSessionID - bigint
					          @pYearMth , -- wYearMth - varchar(6)
					          @sAgentCodeIn , -- wAgentCodeIn - varchar(14)
					          @sCurrCode , -- wSettleCurrCode - varchar(3)
					          'C' , -- wRollTypeCode - varchar(10)
					          @sRolling_C , -- wRollingAmt - numeric
					          @sCommRate_C , -- wCommRate - numeric
					          0 , -- wDrinkRate - numeric
					          (@sRolling_C * @sCommRate_C) , -- wSettleCommission - numeric
					          0 , -- wSettleDrink - numeric
					          ''  -- wSettleInstantTranNo - varchar(20)
					        ),
							( @sCompNo , -- wCompNo - int
					          @sCageCodeIn , -- wCageCodeIn - varchar(14)
					          @sCurDateTime , -- wCurDateTime - datetime2
					          'MTHCOMM_SETTLE' , -- wType - varchar(20)
					          @pSessionID , -- wSessionID - bigint
					          @pYearMth , -- wYearMth - varchar(6)
					          @sAgentCodeIn , -- wAgentCodeIn - varchar(14)
					          @sCurrCode , -- wSettleCurrCode - varchar(3)
					          'S' , -- wRollTypeCode - varchar(10)
					          @sRolling_S , -- wRollingAmt - numeric
					          @sCommRate_S , -- wCommRate - numeric
					          0 , -- wDrinkRate - numeric
					          (@sRolling_S * @sCommRate_S) , -- wSettleCommission - numeric
					          0 , -- wSettleDrink - numeric
					          ''  -- wSettleInstantTranNo - varchar(20)
					        ),
							( @sCompNo , -- wCompNo - int
					          @sCageCodeIn , -- wCageCodeIn - varchar(14)
					          @sCurDateTime , -- wCurDateTime - datetime2
					          'MTHCOMM_SETTLE' , -- wType - varchar(20)
					          @pSessionID , -- wSessionID - bigint
					          @pYearMth , -- wYearMth - varchar(6)
					          @sAgentCodeIn , -- wAgentCodeIn - varchar(14)
					          @sCurrCode , -- wSettleCurrCode - varchar(3)
					          'I' , -- wRollTypeCode - varchar(10)
					          @sRolling_I , -- wRollingAmt - numeric
					          @sCommRate_I , -- wCommRate - numeric
					          0 , -- wDrinkRate - numeric
					          (@sRolling_I * @sCommRate_I) , -- wSettleCommission - numeric
					          0 , -- wSettleDrink - numeric
					          ''  -- wSettleInstantTranNo - varchar(20)
					        ),
							( @sCompNo , -- wCompNo - int
					          @sCageCodeIn , -- wCageCodeIn - varchar(14)
					          @sCurDateTime , -- wCurDateTime - datetime2
					          'MTHCOMM_SETTLE' , -- wType - varchar(20)
					          @pSessionID , -- wSessionID - bigint
					          @pYearMth , -- wYearMth - varchar(6)
					          @sAgentCodeIn , -- wAgentCodeIn - varchar(14)
					          @sCurrCode , -- wSettleCurrCode - varchar(3)
					          'CI' , -- wRollTypeCode - varchar(10)
					          @sRolling_CI , -- wRollingAmt - numeric
					          @sCommRate_CI , -- wCommRate - numeric
					          0 , -- wDrinkRate - numeric
					          (@sRolling_CI * @sCommRate_CI) , -- wSettleCommission - numeric
					          0 , -- wSettleDrink - numeric
					          ''  -- wSettleInstantTranNo - varchar(20)
					        ),
							( @sCompNo , -- wCompNo - int
					          @sCageCodeIn , -- wCageCodeIn - varchar(14)
					          @sCurDateTime , -- wCurDateTime - datetime2
					          'MTHCOMM_SETTLE' , -- wType - varchar(20)
					          @pSessionID , -- wSessionID - bigint
					          @pYearMth , -- wYearMth - varchar(6)
					          @sAgentCodeIn , -- wAgentCodeIn - varchar(14)
					          @sCurrCode , -- wSettleCurrCode - varchar(3)
					          'MI' , -- wRollTypeCode - varchar(10)
					          @sRolling_MI , -- wRollingAmt - numeric
					          @sCommRate_MI , -- wCommRate - numeric
					          0 , -- wDrinkRate - numeric
					          (@sRolling_MI * @sCommRate_MI) , -- wSettleCommission - numeric
					          0 , -- wSettleDrink - numeric
					          ''  -- wSettleInstantTranNo - varchar(20)
					        )
				END 

				INSERT INTO dbo.eTelebetTranSettle
				        ( wCompNo ,
				          wCageCodeIn ,
				          wCurDateTime ,
				          wType ,
				          wSessionID ,
				          wYearMth ,
				          wAgentCodeIn ,
				          wSettleCurrCode ,
				          wRollTypeCode ,
				          wRollingAmt ,
				          wCommRate ,
				          wDrinkRate ,
				          wSettleCommission ,
				          wSettleDrink ,
				          wSettleInstantTranNo
				        )
				SELECT srt.wCompNo ,
                       srt.wCageCodeIn ,
                       srt.wCurDateTime ,
                       srt.wType ,
                       srt.wSessionID ,
                       srt.wYearMth ,
                       srt.wAgentCodeIn ,
                       srt.wSettleCurrCode ,
                       srt.wRollTypeCode ,
                       SUM(srt.wRollingAmt) AS wRollingAmt,
                       srt.wCommRate ,
                       srt.wDrinkRate ,
                       SUM(srt.wSettleCommission) AS wSettleCommission,
                       srt.wSettleDrink ,
                       srt.wSettleInstantTranNo 
				FROM @sRtnTable srt
				GROUP BY srt.wCompNo ,
                       srt.wCageCodeIn ,
                       srt.wCurDateTime ,
                       srt.wType ,
                       srt.wSessionID ,
                       srt.wYearMth ,
                       srt.wAgentCodeIn ,
                       srt.wSettleCurrCode ,
                       srt.wRollTypeCode ,
                       srt.wCommRate ,
                       srt.wDrinkRate ,
                       srt.wSettleDrink ,
                       srt.wSettleInstantTranNo
			END
		END
		ELSE
		BEGIN
			-- Create 好E投 B數月結記錄 For 月結 / 即出
			IF (ISNULL(@sBPlayRefNo, '') <> '')
			BEGIN
				;WITH cteBPlayInfo
				AS (
					SELECT TOP 1 @pSessionID AS wSessionID,
						ebpt.wCompNo,
						ebpt.wCageCodeIn,
						ebpt.wAgentCodeIn,
						ebpt.wCurrCode,
						ebptd.wCommRate,
						ebptd.wDrinkRate
					FROM dbo.eBPlayTran ebpt
					INNER JOIN dbo.eBPlayTranDtl ebptd
						ON ebptd.wBPlayTranRID = ebpt.RowID
					WHERE ebptd.wSeqNo = 1
						AND ebpt.wRefNo = @sBPlayRefNo
					),
				cteTelebetInfo
				AS (
					SELECT ettieb.wCompNo,
						ettieb.wCageCodeIn,
						ettieb.wSessionID,
						SUM(ettieb.wRolling) AS wRolling
					FROM dbo.eTelebetTranInfo_EasyBet ettieb
					WHERE ettieb.wSessionID = @pSessionID
						AND ettieb.wYearMth = @pYearMth
						AND ettieb.wType = 'MTH_END_SETTLE'
					GROUP BY ettieb.wCompNo,
						ettieb.wCageCodeIn,
						ettieb.wSessionID
					)
				INSERT INTO dbo.eBPlayTranSettle
						( wRefNo ,
						  wCompNo ,
						  wCurDateTime ,
						  wDate ,
						  wShift ,
						  wAgentCodeIn ,
						  wCommRate ,
						  wRatio ,
						  wCapitalCurrCode ,
						  wCapitalCommission ,
						  wCapitalDrink ,
						  wCapitalExpense ,
						  wCapitalCashOut ,
						  wCapitalDiscountRebate ,
						  wCapitalRealWinLoss ,
						  wCustCurrCode ,
						  wCustCommission ,
						  wCustDrink ,
						  wCustDiscountRebate ,
						  wCustRealWinLoss ,
						  wSettleCurrCode ,
						  wSettleCommission ,
						  wSettleDrink ,
						  wSettleDiscountRebate ,
						  wSettleRealWinLoss ,
						  wSettleRealWinLossDiff ,
						  wSettleCommissionDiff ,
						  wSettleDrinkDiff ,
						  wSettleExchangeDiff ,
						  wCommissionHKD ,
						  wDrinkHKD ,
						  wRealWinLossHKD ,
						  wRealWinLossDiffHKD ,
						  wCommissionDiffHKD ,
						  wDrinkDiffHKD ,
						  wExchangeDiffHKD ,
						  wSettleDateTime ,
						  wType ,
						  wUpdBy ,
						  wUpdDt ,
						  wBPlayTranRID ,
						  wTranDate ,
						  wBPlayAgentCodeIn ,
						  wParticipantName ,
						  wDrinkRate ,
						  wFxRate ,
						  wDiscountRebateRate ,
						  wAirTicketRebate ,
						  wCapitalAirTicketRebate ,
						  wCustAirTicketRebate ,
						  wSettleExpense ,
						  wSettleCashOut ,
						  wSettleAirTicketRebate ,
						  wRemark ,
						  wCapitalTips ,
						  wTableCheckOutAmt ,
						  wDiff ,
						  wRollTranDtlRID ,
						  wRollTranYearMth ,
						  wSettleInstantTranNo
						)
				SELECT @sBPlayRefNo , -- wRefNo - varchar(20)
						  cti.wCompNo , -- wCompNo - int
						  dbo.fnUTC8Now() , -- wCurDateTime - datetime2
						  ecs.wDate , -- wDate - date
						  ecs.wShift , -- wShift - char(1)
						  '' , -- wAgentCodeIn - varchar(14)
						  cbpi.wCommRate , -- wCommRate - numeric
						  NULL , -- wRatio - numeric
						  '' , -- wCapitalCurrCode - varchar(3)
						  NULL , -- wCapitalCommission - numeric
						  NULL , -- wCapitalDrink - numeric
						  NULL , -- wCapitalExpense - numeric
						  NULL , -- wCapitalCashOut - numeric
						  NULL , -- wCapitalDiscountRebate - numeric
						  NULL , -- wCapitalRealWinLoss - numeric
						  '' , -- wCustCurrCode - varchar(3)
						  NULL , -- wCustCommission - numeric
						  NULL , -- wCustDrink - numeric
						  NULL , -- wCustDiscountRebate - numeric
						  NULL , -- wCustRealWinLoss - numeric
						  cbpi.wCurrCode , -- wSettleCurrCode - varchar(3)
						  ROUND(cti.wRolling * (cbpi.wCommRate / 100), 0), -- wSettleCommission - numeric
						  ROUND(cti.wRolling * (cbpi.wDrinkRate / 100), 0), -- wSettleDrink - numeric
						  NULL , -- wSettleDiscountRebate - numeric
						  NULL , -- wSettleRealWinLoss - numeric
						  NULL , -- wSettleRealWinLossDiff - numeric
						  NULL , -- wSettleCommissionDiff - numeric
						  NULL , -- wSettleDrinkDiff - numeric
						  NULL , -- wSettleExchangeDiff - numeric
						  NULL , -- wCommissionHKD - numeric
						  NULL , -- wDrinkHKD - numeric
						  NULL , -- wRealWinLossHKD - numeric
						  NULL , -- wRealWinLossDiffHKD - numeric
						  NULL , -- wCommissionDiffHKD - numeric
						  NULL , -- wDrinkDiffHKD - numeric
						  NULL , -- wExchangeDiffHKD - numeric
						  dbo.fnUTC8Now() , -- wSettleDateTime - datetime2
						  'MTHCOMM_EB' , -- wType - varchar(10)
						  0 , -- wUpdBy - bigint
						  dbo.fnUTC8Now() , -- wUpdDt - datetime2
						  0 , -- wBPlayTranRID - bigint
						  dbo.fnUTC8Now() , -- wTranDate - date
						  cbpi.wAgentCodeIn , -- wBPlayAgentCodeIn - varchar(14)
						  N'' , -- wParticipantName - nvarchar(40)
						  cbpi.wDrinkRate , -- wDrinkRate - numeric
						  NULL , -- wFxRate - numeric
						  NULL , -- wDiscountRebateRate - numeric
						  NULL , -- wAirTicketRebate - numeric
						  NULL , -- wCapitalAirTicketRebate - numeric
						  NULL , -- wCustAirTicketRebate - numeric
						  NULL , -- wSettleExpense - numeric
						  NULL , -- wSettleCashOut - numeric
						  NULL , -- wSettleAirTicketRebate - numeric
						  N'' , -- wRemark - nvarchar(1000)
						  NULL , -- wCapitalTips - numeric
						  NULL , -- wTableCheckOutAmt - numeric
						  NULL , -- wDiff - numeric
						  0 , -- wRollTranDtlRID - bigint
						  @pYearMth , -- wRollTranYearMth - varchar(6)
						  ''  -- wSettleInstantTranNo - varchar(20)
				FROM cteTelebetInfo cti
				INNER JOIN cteBPlayInfo cbpi
					ON cbpi.wSessionID = cti.wSessionID
				LEFT JOIN dbo.eCompShift ecs
					ON ecs.wCompNo = cti.wCompNo
					AND ecs.wCageCodeIn = cti.wCageCodeIn
				WHERE cti.wSessionID = @pSessionID
					AND ecs.wComplete = 0
			END
		END
        
		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END 	

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END

		SELECT wRollTranDtlRid FROM @rtn
	END TRY

	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);
	
		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	IF OBJECT_ID('tempdb..#sDataSet_RolltranDtl') IS NOT NULL
	DROP TABLE #sDataSet_RolltranDtl
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
	DROP TABLE #tmpCurrRate
	IF OBJECT_ID('tempdb..#tmpCardCodeLst') IS NOT NULL
	DROP TABLE #tmpCardCodeLst

END


GO
