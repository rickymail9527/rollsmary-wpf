SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SCMv3_ActionSetTelebetRolling] (
/*
	2019-07-17 現在E城的SP, 預設COMPNO ,這個SP用改, 因爲@pMainCompNo會當CompNo直接用於TelebetRollTran等查Data
	
*/
	@pMainCompNo	INT,
	@pAdmissionID	BIGINT,
	@pPitDate		DATE,
	@pRtnTable		CHAR(1), -- Y | N
	@pNonceToken	VARCHAR(64),
	@pRollTranRid	BIGINT = 0 OUTPUT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT

	/*
	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200);
	EXEC [telb].[SCMv3_ActionSetTelebetRolling] @pMainCompNo = 10,             -- int
	                                            @pAdmissionID = 3146,            -- bigint
	                                            @pPitDate = '2018-11-09',     -- date
	                                            @pNonceToken = '',            -- varchar(64)
	                                            @pErrCode = @pErrCode OUTPUT, -- int
	                                            @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	
	SELECT @pErrCode, @pErrMsg
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sCnt INT = 0

	SELECT @sCnt = COUNT(1) 
	FROM SUNERP.dbo.TelebetRollTran trt
	WHERE trt.AdmissionID = @pAdmissionID
		AND trt.PitDate = @pPitDate
		AND trt.CompNo = @pMainCompNo

	IF (@sCnt > 0)
	BEGIN
		SET @pErrCode = 0
		SET @pErrMsg = ''

		SELECT @pRollTranRid = ert.RowID
		FROM dbo.eRollTran ert
		WHERE ert.wTelbSessionID = @pAdmissionID
			AND ert.wCompNo = @pMainCompNo

		RETURN;
	END
	-- Start Checking
	--IF (
	--		(
	--			SELECT ISNULL(SUM(tghb.RollingAmt), 0) AS RollingAmt
	--			FROM SUNERP.dbo.TelebetGameHistBal tghb
	--			WHERE tghb.AdmissionID = @pAdmissionID
	--			) <> (
	--			SELECT ISNULL(SUM(ttds.Rolling), 0) AS Rolling
	--			FROM SUNERP.dbo.TelebetTranDailySettlement ttds
	--			WHERE ttds.AdmissionID = @pAdmissionID
	--			)
	--		)
	--BEGIN
	--	SET @pErrCode = 7018
	--	SET @pErrMsg = N'交易有誤'
	--	RETURN;
	--END

	IF (
			SELECT COUNT(1)
			FROM SUNERP.dbo.TelebetTranDailySettlement ttds
			WHERE ttds.AdmissionID = @pAdmissionID
				AND (
					ttds.RollingC < 0
					OR ttds.RollingS < 0
					OR ttds.RollingI < 0
					OR ttds.RollingCI < 0
					OR ttds.RollingMI < 0
					)
			) > 0
	BEGIN
		SET @pErrCode = 7018
		SET @pErrMsg = N'交易有誤'
		RETURN;
	END
		
	-- End Checking
	-------------------------------------------------------
	DECLARE @rtn TABLE (
		wRollTranDtlRid BIGINT
	)

	-------------------------------------------------------
	CREATE TABLE #sDataSet_RolltranDtl (
		wRowNum BIGINT IDENTITY,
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

		wSendSMS CHAR(1), wSettleCurrCode VARCHAR(3)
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
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')
	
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
	-- PropsChip CardCode List
	DECLARE @sPropsChipCardCodeLst TABLE (
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wRollTranRid BIGINT,
		wCardCode NVARCHAR(10),
		wCurrCode VARCHAR(3)
	)

	-------------------------------------------------------
	DECLARE 
		@sBeginTranCount INT = 0,
		@sCageCodeIn VARCHAR(14),
		@sTelebetTranRatio NUMERIC(18,4),
		@sTelbTranVer INT,
		@sCurrCode VARCHAR(3),
		@sRefNoBPlay VARCHAR(30),
		@sRefNoOperate VARCHAR(30),
		@sShowType VARCHAR(5),
		--@sChipCode VARCHAR(10),
		@sUUID VARCHAR(30) = dbo.fnGetGuid(@pMainCompNo,'TRT'),
		@sAdmissionIDRemark NVARCHAR(60),
		@sAgentCodeIn VARCHAR(14) = '',
		@sPROPSAgentCodeIn VARCHAR(14) = '',
		@sRollDateTime DATETIME2(7) = dbo.fnUTC8Now(),
		
		@curAgentCodeIn BIGINT,
		@curCompNo int,
		@sXMLStr NVARCHAR(MAX) = '',
		@sRollTranRID BIGINT,
        @sRollTranDtlRID BIGINT,
		@sIsExtGrpAgent VARCHAR(1) = 'N',

		@sCount INT,
		@sRecCount INT = 0,
		@sRuningIndex INT = 1

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	BEGIN TRY
		SELECT @sCageCodeIn = tcs.CageCodeIn
		FROM SUNERP.dbo.TelebetCompSet tcs
		WHERE tcs.CompNo = @pMainCompNo

		SELECT 
			@sAgentCodeIn = tt.AgentCodeIn,
			@sTelebetTranRatio = tt.Ratio,
			@sTelbTranVer = tt.TelbTranVer,
			@sCurrCode = tt.CurrCode
		FROM SUNERP.dbo.TelebetTran tt
		WHERE tt.AdmissionID = @pAdmissionID
		
		SELECT @sRefNoBPlay = ISNULL(ttpti.RefNo, '') FROM SUNERP.dbo.TelebetTranPlayTypeInfo ttpti WHERE ttpti.AdmissionID = @pAdmissionID AND ttpti.PlayType = 'BPLAY'
		SELECT @sRefNoOperate = ISNULL(ttpti.RefNo, '') FROM SUNERP.dbo.TelebetTranPlayTypeInfo ttpti WHERE ttpti.AdmissionID = @pAdmissionID AND ttpti.PlayType = 'OPERATE'
		IF (SELECT COUNT(1) FROM RollsMary.dbo.mAgentExt mae WHERE mae.wAgentCodeIn = @sAgentCodeIn AND mae.wIsExtGrp = 'Y') > 0
		BEGIN
			SET @sIsExtGrpAgent = 'Y'
		END

		IF (@sIsExtGrpAgent = 'Y')
		BEGIN
			SET @sShowType = 'BG'
		END
		ELSE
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

		IF (@sTelbTranVer = 1)
		BEGIN
			--SET @sChipCode = 'TB'
			SET @sAdmissionIDRemark = N'[入場編號:' + CAST(@pAdmissionID AS NVARCHAR(10)) + ']'

			SELECT @sPROPSAgentCodeIn = mst.wValue 
			FROM dbo.mSysTable mst
			WHERE mst.wItemCode = 'PROPS_CHIP_ACCT_SCMV3'

			--SELECT @sPROPSAgentCodeIn = ma.wAgentCodeIn
			--FROM dbo.mAgent ma
			--WHERE ma.wAgentCode_Old = 'EH88889'
			--	AND ma.wType = 'AGENT'
		END
		ELSE
		BEGIN
			--SET @sChipCode = 'NEB'
			SET @sAdmissionIDRemark = N'[入場編號:' + CAST(@pAdmissionID AS NVARCHAR(10)) + ']'

			SELECT @sPROPSAgentCodeIn = mst.wValue 
			FROM dbo.mSysTable mst
			WHERE mst.wItemCode = 'PROPS_CHIP_ACCT'

			--SELECT @sPROPSAgentCodeIn = ma.wAgentCodeIn
			--FROM dbo.mAgent ma
			--WHERE ma.wAgentCode_Old = 'EH88888'
			--	AND ma.wType = 'AGENT'


		END

		-------------------------------------------------------
		-- Get CurDate PropsChip Rolling Card
		--INSERT INTO @sPropsChipCardCodeLst
		--(
		--    wCompNo,
		--    wCageCodeIn,
		--    wRollTranRid,
		--    wCardCode,
		--    wCurrCode
		--)
		--SELECT 
		--	ert.wCompNo,
		--	ert.wCageCodeIn,
		--	ert.RowID,
		--	ert.wCardCode,
		--	ert.wCurrCode
		--FROM dbo.eRollTran ert
		--WHERE ert.wDate = @pPitDate
		--	AND ert.wAgentCodeIn = @sPROPSAgentCodeIn	
		--	AND ert.wCompNo = @pMainCompNo	
		--GROUP BY 
		--	ert.wCompNo,
		--	ert.wCageCodeIn,
		--	ert.RowID,
		--	ert.wCardCode,
		--	ert.wCurrCode

		-------------------------------------------------------
		-- Daily Rolling list
		;WITH cteRollTran AS (
			SELECT TOP 1 * 
			FROM dbo.eRollTran ert
			WHERE ert.wTelbSessionID = @pAdmissionID
			AND ert.wCompNo = @pMainCompNo
		)
		INSERT INTO #sDataSet_RolltranDtl
		        ( 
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
				  wSendSMS, wSettleCurrCode
		        )
		SELECT 
		    ISNULL(ert.RowID, 0), 0, ttds.CompNo, ttds.CageCodeIn, ISNULL(ert.wTranNo, ''),
			ROW_NUMBER() OVER (PARTITION BY ttds.CompNo ORDER BY tt.RowID ), 
			ttds.PitDate, '3', @sRollDateTime, '',
			ttds.Rolling, 0, 0, @sAdmissionIDRemark , 'NORM',
			1000000000, @sRollDateTime, 0, 0, ttds.PitYear,
			ttds.PitMonth, '', ISNULL(ert.wCardCode, ''), CONCAT(ttds.CompNo, '_', ttds.PitYear, ttds.PitMonth, '_', RIGHT(ttds.CageCodeIn, 3)), tt.CurrCode,
			curr.wFxRate_Mth, IIF(@sTelbTranVer = 1, tcs.TelebetChipCode, tcs.EasyBetChipCode), '1', '', NULL,
			tt.AgentCodeIn, '', '' ,'', '',
			'', '', '', '', '',
			'', 
			0, 0, 0, 0, 0,
			0, 0, 0, 0, 0,
			CAST((ttds.RollingC/ttds.Rolling) AS NUMERIC(18,4)),
			CAST((ttds.RollingS/ttds.Rolling) AS NUMERIC(18,4)),
			CAST((ttds.RollingI/ttds.Rolling) AS NUMERIC(18,4)),
			CAST((ttds.RollingCI/ttds.Rolling) AS NUMERIC(18,4)),
			CAST((ttds.RollingMI/ttds.Rolling) AS NUMERIC(18,4)),
			'',@sRefNoOperate,'', @sRefNoBPlay,'',
			'','',1,(ttds.Rolling * curr.wFxRate_Mth), @pAdmissionID,
			'','TEL','','',0,
			0, 0, @sShowType,
			'N', tt.CurrCode
		FROM SUNERP.dbo.TelebetTranDailySettlement ttds
		INNER JOIN SUNERP.dbo.TelebetTran tt
			ON tt.AdmissionID = ttds.AdmissionID
		INNER JOIN SUNERP.dbo.TelebetCompSet tcs
			ON ttds.CompNo = tcs.CompNo 
				AND ttds.CageCodeIn = tcs.CageCodeIn
		LEFT JOIN dbo.eCompShift ecs
			ON ecs.wCompNo = ttds.CompNo
				AND ecs.wCageCodeIn = ttds.CageCodeIn
				AND ecs.wComplete = 0
		LEFT JOIN #tmpCurrRate curr
			ON tt.CurrCode = curr.wCurrCode
		LEFT JOIN cteRollTran ert
			ON ert.wTelbSessionID = ttds.AdmissionID
				AND ert.wCompNo = ttds.CompNo
				AND ert.wCageCodeIn = ttds.CageCodeIn
		WHERE ttds.AdmissionID = @pAdmissionID
			AND ttds.PitDate = @pPitDate
			AND ttds.CompNo = @pMainCompNo
			AND ttds.Rolling > 0

		IF( SELECT COUNT(1) FROM #sDataSet_RolltranDtl AS sdsrd
			LEFT JOIN SUNERP.dbo.TelebetRollCombo AS tc 
			ON tc.ChipCode = sdsrd.wChipCode 
			AND tc.CurrCode = sdsrd.wCurrCode
			AND tc.ShowType = sdsrd.wShowType
			AND tc.YearMth = ''--IIF(sdsrd.wYear + sdsrd.wMonth = @sCurYearMth, '', sdsrd.wYear + sdsrd.wMonth)--sdsrd.wYear + sdsrd.wMonth
			AND sdsrd.wCompNo = tc.CompNo 
			AND tc.CageCodeIn = sdsrd.wCageCodeIn 
			AND tc.TelbTranVer = @sTelbTranVer  
			WHERE ISNULL(tc.FxRateChip,0) = 0
		) > 0
		BEGIN
			RAISERROR (N'沒有轉碼比例數據', 16, 1);
		END
				
		------------------------------------------------------------------------------------------------
		-- JJ88889 [電投] / JJ88888 [好運來] 
		INSERT INTO #sDataSet_RolltranDtl
			( 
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
		SELECT 
				0 , RowID , sdsrd.wCompNo , sdsrd.wCageCodeIn , '',
				wSeqNo , wDate , wShift , @sRollDateTime , wCashType ,
				--wRolling * -1 / IIF(@sCurrCode = 'KRW', 100, 1),
				wRolling * -1 * IIF(ISNULL(tc.ChipCode,'') = '', 1, tc.FxRateChip),  
				wDailyBal , wMthBal , wRemark , wSetType ,
				wUpdBy , wUpdDt , wPrtPage , wPrtRow , wYear ,
				wMonth , wIOURefNo , '' , wPeriodCodeIn , 'PHP',
				wFxRate , wChipCode , wCounter , wAgentStaffName , wRollTranRolling ,
				@sPROPSAgentCodeIn , wAgentCode , wAgentCode_Old , wAgentCode_Src , wCName ,
				wAgentCode_Display , wLineGrp , wSort1 , wSort2 , wSort3 ,
				wCageCName , 
				wCashAmt , wCapitalAmt , wIOUAmt , wCIOUAmt , wMIOUAmt ,
				wCashRatioAmt , wCapitalRatioAmt , wIOURatioAmt , wCIOURatioAmt , wMIORatioAmt ,
				1 , 0 , 0 , 0 , 0 ,
				wUpdCName , '' , '' , '', wSettleInstantTranNo ,
				wIsMthInterestRoll , wIsLocalCapital , sdsrd.wFxRateChip , 
				--wRollingHKD * -1 / IIF(@sCurrCode = 'KRW', 100, 1) ,
				wRollingHKD * -1 * IIF(ISNULL(tc.ChipCode, '') = '', 1, tc.FxRateChip), 
				NULL, wCustType , wPlayType , wRollSource , wGuid , wTableCheckOutAmt ,
				wTips , wWinLoss , 'BE', 'N', 'PHP'
		FROM #sDataSet_RolltranDtl sdsrd
		--LEFT JOIN @sPropsChipCardCodeLst spcccl
		--	ON spcccl.wCompNo = sdsrd.wCompNo
		--		AND spcccl.wCageCodeIn = sdsrd.wCageCodeIn
		--		AND spcccl.wCurrCode = sdsrd.wCurrCode
		LEFT JOIN SUNERP.dbo.TelebetRollCombo AS tc 
			ON tc.ChipCode = sdsrd.wChipCode 
			AND tc.CurrCode = sdsrd.wCurrCode
			AND tc.ShowType = sdsrd.wShowType
			AND tc.YearMth = ''--IIF(sdsrd.wYear + sdsrd.wMonth = @sCurYearMth, '', sdsrd.wYear + sdsrd.wMonth)--sdsrd.wYear + sdsrd.wMonth
			AND sdsrd.wCompNo = tc.CompNo 
			AND tc.CageCodeIn = sdsrd.wCageCodeIn 
			AND tc.TelbTranVer = @sTelbTranVer

		--SELECT * FROM #sDataSet_RolltranDtl
		--SELECT * FROM dbo.mCompany AS mc
		------------------------------------------------------------------------------------------------
		-- Update CardCode 
		INSERT INTO @sCompCardCodeLst (
			wSeqNo,
			wAgentCodeIn,
			wCompNo,
			wChipCode,
			wCardCode
			)
		SELECT ROW_NUMBER() OVER (
				PARTITION BY ds.wAgentCodeIn, ds.wCompNo ORDER BY ds.wChipCode
				),
			ds.wAgentCodeIn,
			ds.wCompNo,
			ds.wChipCode,
			''
		FROM #sDataSet_RolltranDtl ds
		WHERE ds.wTranNo = ''
		GROUP BY ds.wAgentCodeIn,
			ds.wCompNo,
			ds.wChipCode

		DECLARE @merge_cursor CURSOR
		SET @merge_cursor = CURSOR FAST_FORWARD FOR SELECT wAgentCodeIn, wCompNo, COUNT(1) AS wCount FROM @sCompCardCodeLst GROUP BY wAgentCodeIn, wCompNo
				
		OPEN @merge_cursor
				
		FETCH NEXT FROM @merge_cursor INTO @curAgentCodeIn, @curCompNo, @sCount
				
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF (@sTelebetTranRatio = 0)
			BEGIN
				INSERT INTO #tmpCardCodeLst ( wCardCode, wIsNewCode )
				EXEC spq.GetCardCode_EasyBet 
					@pCompNo = @curCompNo, -- int
					@pAgentCodeIn = @curAgentCodeIn, -- varchar(14)
					@pType = '', -- varchar(10)
					@pRefNo = '', -- varchar(20)
					@pCount = @sCount
			END
			ELSE
			BEGIN
				INSERT INTO #tmpCardCodeLst ( wCardCode, wIsNewCode )
				EXEC spq.GetCardCode_EasyBet 
					@pCompNo = @curCompNo, -- int
					@pAgentCodeIn = @curAgentCodeIn, -- varchar(14)
					@pType = 'BPLAY', -- varchar(10)
					@pRefNo = '', -- varchar(20)
					@pCount = @sCount
			END

			UPDATE scccl
			SET scccl.wCardCode = c.wCardCode
			FROM @sCompCardCodeLst scccl
			INNER JOIN #tmpCardCodeLst c
				ON c.RowID = scccl.wSeqNo
			WHERE scccl.wCompNo = @curCompNo
				AND scccl.wAgentCodeIn = @curAgentCodeIn

			TRUNCATE TABLE #tmpCardCodeLst

			FETCH NEXT FROM @merge_cursor INTO @curAgentCodeIn, @curCompNo, @sCount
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
				AND scccl.wAgentCodeIn = sdsrd.wAgentCodeIn
		WHERE sdsrd.wTranNo = ''

		IF (
			SELECT SUM(sdsrd.wRolling) FROM #sDataSet_RolltranDtl sdsrd
		) <> 0 
		BEGIN
			RAISERROR (N'轉碼數不符', 16, 1);
		END
		--RETURN;
		------------------------------------------------------------------------------------------------
		-- Insert into eRollTranDtl
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN;
		END;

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
					@sUUID AS wGuid,
					sdsrd.wTableCheckOutAmt,
					sdsrd.wTips,
					sdsrd.wWinLoss,
					sdsrd.wShowType,
					'Y' AS wIsTelebetV3RollingProcess,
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
				@pErrCode = @pErrCode OUT, -- int
				@pErrMsg = @pErrMsg OUT,-- nvarchar(200)
				@pRollTranRID = @sRollTranRID OUT, -- bigint
				@pRollTranDtlRID = @sRollTranDtlRID OUT -- bigint

			IF @pErrCode > 0 BEGIN

				DECLARE @sErrorMsg NVARCHAR(MAX)
				SET @sErrorMsg = @sXMLStr + N' ' + @pErrMsg
				EXEC spa.WriteErrorLog 
					@pMainCompNo,
					@pMainCompNo,
					'SCMv3_SET_TELEBET_ROLLING',
					@sErrorMsg,
					0,
					''
				RAISERROR (@pErrMsg, 16, 1);
			END 
				
			SET @sRuningIndex = @sRuningIndex + 1;
		END 

		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END 	
		ELSE
		BEGIN
			IF (SELECT COUNT(1) FROM @rtn r) > 0
			BEGIN
				DECLARE @sTelebetRollTranRid BIGINT = 0
				EXEC spa.GetRowId @pMainCompNo, 'TelebetRollTran', @sTelebetRollTranRid OUTPUT
				-- Insert into TelebetRollTran, For checking process done
				INSERT INTO SUNERP.dbo.TelebetRollTran
				(
					RowID,
					AdmissionID,
					CompNo,
					CageCodeIn,
					PitDate,
					UUID
				)
				VALUES
				(   
					@sTelebetRollTranRid,         -- RowID - bigint
					@pAdmissionID,         -- AdmissionID - bigint
					@pMainCompNo,
					@sCageCodeIn,        -- CageCodeIn - varchar(14)
					@pPitDate, -- PitDate - date
					@sUUID         -- UUID - varchar(30)
					)

				-- Insert into TelebetDtl, For cage check rolling exchange record
				DECLARE 
					@vXMLSetTelebetTran NVARCHAR(MAX) = '',
					@vTelebetTranDtlRid BIGINT,
					@vZoneCD VARCHAR(10);

				SELECT TOP 1 @vZoneCD = tcs.ZoneCD
				FROM SUNERP.dbo.TelebetCompSet tcs
				WHERE tcs.CompNo = @pMainCompNo

				SET @vXMLSetTelebetTran = CONCAT(N'<DataSet>
						<Record AdmissionID="', @pAdmissionID , '" ZoneCD="', @vZoneCD ,'" RefRID="', @sTelebetRollTranRid ,'" />
					</DataSet>');
				EXEC SUNERP.spa.SetProcessTelebetTran @pMainCompNo = @pMainCompNo,                     -- int
												@pActionType = 'ROLLING',                      -- varchar(20)
												@pXML = @vXMLSetTelebetTran,                     -- xml
												@pUpdBy = 1000000000,                            -- bigint
												@pTestMode = 0,                                  -- int
												@pNonceToken = '',                               -- varchar(64)
												@pErrCode = @pErrCode OUTPUT,                    -- int
												@pErrMsg = @pErrMsg OUTPUT,                      -- nvarchar(200)
												@pTelebetTranDtlRid = @vTelebetTranDtlRid OUTPUT -- bigint

				IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg, 11, 1);
				END

				-- Output RollTranRid
				SELECT TOP 1 @pRollTranRid = ert.RowID 
				FROM @rtn r
				INNER JOIN dbo.eRollTranDtl ertd
					ON ertd.RowID = r.wRollTranDtlRid
				INNER JOIN dbo.eRollTran ert
					ON ert.wTranNo = ertd.wTranNo
				WHERE ertd.wAgentCodeIn = @sAgentCodeIn
			END
		END 

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END

		IF (@pRtnTable = 'Y')
		BEGIN
			SELECT wRollTranDtlRid FROM @rtn
		END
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

END






GO
