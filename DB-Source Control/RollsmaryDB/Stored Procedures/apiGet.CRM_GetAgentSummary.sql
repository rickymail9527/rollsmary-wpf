SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[CRM_GetAgentSummary] (
	/*		
		exec [apiGet].[CRM_GetAgentSummary] '1000010180'
		exec [apiGet].[CRM_GetAgentSummary] '4000029818'

	*/
	@pAgentCodeIn AS VARCHAR(14)
	)
AS
BEGIN
	SET NOCOUNT ON

	-- Jay: Clone for VS get DataStructure ------
	
	--DECLARE @sRtnLst TABLE (
	--	RowID                 BIGINT,
	--	--wCompNo               INT,
	--	--wCageCodeIn           VARCHAR(14),
	--	--wLocation             VARCHAR(50),
	--	wCurrCode             NVARCHAR(MAX),
	--	wCurrCName            NVARCHAR(20),
	--	wAgentCodeIn          VARCHAR(14),
	--	wIOUAmount            NUMERIC(20, 4) NOT NULL DEFAULT 0,
	--	wIAmount              NUMERIC(20, 4) NOT NULL DEFAULT 0,
	--	wBAmount              NUMERIC(20, 4) NOT NULL DEFAULT 0,
	--	wRollingAmount        NUMERIC(22, 4) NOT NULL DEFAULT 0,
	--	wRollingAmountPrvMth  NUMERIC(22, 4) NOT NULL DEFAULT 0,
	--	wRollingAmountPrv2Mth NUMERIC(22, 4) NOT NULL DEFAULT 0,
	--	wExpAmount            NUMERIC(20, 4) NOT NULL DEFAULT 0,
	--	wExpAmountPrvMth      NUMERIC(20, 4) NOT NULL DEFAULT 0,
	--	wExpAmountPrv2Mth     NUMERIC(20, 4) NOT NULL DEFAULT 0,
	--	wHoldChipAmt          NUMERIC(20, 4) NOT NULL DEFAULT 0
	--);
	--SELECT *
	--FROM @sRtnLst;
	--RETURN;
	
	-- End ---------------------------------------
	CREATE TABLE #RtnList
	(
		RowID                 BIGINT,
		wCompNo               INT,
		wCageCodeIn           VARCHAR(14),
		wLocation             VARCHAR(50),
		wCurrCode             NVARCHAR(MAX),
		wCurrCName            NVARCHAR(20),
		wAgentCodeIn          VARCHAR(14),
		wIOUAmount            NUMERIC(20, 4) DEFAULT 0,
		wIAmount              NUMERIC(20, 4) DEFAULT 0,
		wBAmount              NUMERIC(20, 4) DEFAULT 0,
		wRollingAmount        NUMERIC(22, 4) DEFAULT 0,
		wRollingAmountPrvMth  NUMERIC(22, 4) DEFAULT 0,
		wRollingAmountPrv2Mth NUMERIC(22, 4) DEFAULT 0,
		wExpAmount            NUMERIC(20, 4) DEFAULT 0,
		wExpAmountPrvMth      NUMERIC(20, 4) DEFAULT 0,
		wExpAmountPrv2Mth     NUMERIC(20, 4) DEFAULT 0,
		wHoldChipAmt          NUMERIC(20, 4) DEFAULT 0
	);


	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	--SELECT * FROM @sRtnLst

	-- Get Current Date of Shift------------------------------------------------	
	DECLARE @sCutOffDate DATETIME
	DECLARE @sYear VARCHAR(4), @sMonth VARCHAR(2)
			,@sYearMth VARCHAR(6)
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
	SET @sCutOffDate = CONVERT(DATE, Getdate())
	--######Testing purpose
	IF @@SERVERNAME = 'V2-DB01'
	BEGIN
		SET @sCutOffDate = '2014-06-28';
	END

	SET @sYear = CONVERT(VARCHAR(4), YEAR(@sCutOffDate))
	SET @sMonth = right('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)),2)
	SET @sYearMth = @sYear + @sMonth;
	-- SHR_MODE ----------------------------------------------------------------	
	CREATE TABLE #sTmpLevelList (wAgentCodeIn varchar(14))

	DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N'

	CREATE TABLE #sCurrRate(
	wCurrCode varchar(3),
	wFxRate numeric(12,6)
	) 

	CREATE TABLE #sRolling 
	(
		wCompNo			INT, 
		wCageCodeIn		VARCHAR(14),
		wCurrCode		VARCHAR(3),
		wAmount			NUMERIC(22, 4) DEFAULT 0,
		wAmountPrvMth	NUMERIC(22, 4) DEFAULT 0,
		wAmountPrv2Mth	NUMERIC(22, 4) DEFAULT 0
	)

	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y'
	BEGIN
		SET @sSHRInterfaceOn = 'Y';

		INSERT INTO #sTmpLevelList
		SELECT wAgentCodeIn
		FROM dbo.fnGetLevelListWithFilter(NULL, @sYear + @sMonth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y')
	END
	ELSE
	BEGIN
		INSERT INTO #sTmpLevelList
		SELECT @pAgentCodeIn
	END
	--------------------------------------------------------------------------------------------------------------------------------
	DECLARE @sShowIOU VARCHAR(1)
		,@sShowIOU_DnLv VARCHAR(1)
		,@sShowDeposit VARCHAR(1)
		,@sShowDepositCard VARCHAR(1)
		,@sShowRoll VARCHAR(1)
		,@sShowRoll_DnLv VARCHAR(1)
	DECLARE @sShowExp VARCHAR(1)
		,@sShowComm VARCHAR(1)
		,@sShowDrink VARCHAR(1)
	DECLARE @sPrvYearMth VARCHAR(6)
		,@sPrv2YearMth VARCHAR(6)
		,@sPrvMthEndExist VARCHAR(1)
		,@sLineGrp NVARCHAR(10)
	--

	--- In ('V','P','Q','F')		
	--Select @sLineGrp = (CASE WHEN wLineGrp In ('V','P','Q','F') THEN wLineGrp ELSE '' END)  
	--		From mAgent Where wAgentCodeIn = @pAgentCodeIn	
	SELECT @sLineGrp = g.wLineGrp
	FROM dbo.mAgent m
	INNER JOIN (
		SELECT wLineGrp
		FROM dbo.fnSettleExcludeLineGrp('', @sYearMth, '')
		) g
		ON g.wLineGrp = m.wLineGrp
	WHERE m.wAgentCodeIn = @pAgentCodeIn

	IF (@sLineGrp IS NULL)
	BEGIN
		SET @sLineGrp = '';
	END

	-- If CardCodeIn is not empty, check which info can show
	SELECT @sShowIOU = 'Y'
		,@sShowIOU_DnLv = 'Y'
		,@sShowDeposit = 'Y'
		,@sShowDepositCard = 'Y'
		,@sShowRoll = 'Y'
		,@sShowRoll_DnLv = 'Y'
		,@sShowExp = 'Y'
		,@sShowComm = 'Y'
		,@sShowDrink = 'Y';

	--- Check Month End Exist 
	-- (if Previous Month End haven't Run, don't show BF Drink of Next Month, Prevent confuse of using Remain BF Drink at Day 1-6)
	SET @sPrvYearMth = Convert(VARCHAR(6), DATEADD(month, - 1, CONVERT(DATETIME, Left(@sYearMth, 4) + '/' + Right(@sYearMth, 2) + '/01')), 112)
	SET @sPrv2YearMth = Convert(VARCHAR(6), DATEADD(month, - 2, CONVERT(DATETIME, Left(@sYearMth, 4) + '/' + Right(@sYearMth, 2) + '/01')), 112)

	IF (@sYearMth <= '201206')
		SET @sPrvMthEndExist = 'Y'
	ELSE
	BEGIN
		SELECT @sPrvMthEndExist = (CASE WHEN COUNT(*) > 0 THEN 'Y' ELSE 'N' END)
		FROM dbo.eSettleTran
		WHERE wYearMth = @sPrvYearMth
			AND wSettleLineGrp = @sLineGrp

		-- For V Line, because no settlement Tran until now
		IF @sLineGrp = 'V'
			SET @sPrvMthEndExist = 'Y'
	END

	--------------------------------------------------------------------------------------------------------------------------------
	--PRINT @sShowRoll 
	--select getdate()


	--Roll within 3 Month
	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType from dbo.eRollTran
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wCompNo, wCageCodeIn, wRolling, wCurrCode, wPeriodCodeIn from dbo.eRollTranDtl
	)
	INSERT INTO #sRolling (wCompNo, wCageCodeIn, wCurrCode, wAmount, wAmountPrvMth, wAmountPrv2Mth)
		 SELECT tmp.wCompNo, tmp.wCageCodeIn, tmp.wCurrCode
				,wAmount = SUM(tmp.wAmount)
				,wAmountPrvMth = SUM(tmp.wAmountPrvMth)
				,wAmountPrv2Mth = SUM(tmp.wAmountPrv2Mth)
			FROM (
				SELECT rd.wCompNo
					, rd.wCageCodeIn
					, rd.wCurrCode AS wCurrCode
					,sum(CASE WHEN s.wYear + s.wMonth = @sYearMth THEN rd.wRolling ELSE 0 END) AS wAmount
					,sum(CASE WHEN s.wYear + s.wMonth = @sPrvYearMth THEN rd.wRolling ELSE 0 END) AS wAmountPrvMth
					,sum(CASE WHEN s.wYear + s.wMonth = @sPrv2YearMth THEN rd.wRolling ELSE 0 END) AS wAmountPrv2Mth
				FROM dbo.mSettlePeriod s with (nolock)
				INNER JOIN cteAllRollTranDtl rd with (nolock)
					ON rd.wPeriodCodeIn = s.wPeriodCodeIn
					AND rd.wCageCodeIn = s.wCageCodeIn
				INNER JOIN cteAllRollTran t with (nolock)
					ON t.wTranNo = rd.wTranNo
				WHERE 
					@sShowRoll = 'Y'
					AND t.wAgentCodeIn = @pAgentCodeIn
					AND s.wYear + s.wMonth IN (@sYearMth, @sPrvYearMth, @sPrv2YearMth)
					AND ISNULL(t.wShowType, '') IN ('', 'BX', 'E')
				GROUP BY rd.wCompNo, rd.wCageCodeIn, rd.wCurrCode
				) tmp
		GROUP BY tmp.wCompNo, tmp.wCageCodeIn, tmp.wCurrCode



	;WITH TmpAllIOUTranDtl
	AS (
		SELECT e.wCompNo
			,e.wCageCodeIn
			,e.wCurrCode AS wCurrCode
			,sum(isnull(e.wAmount, 0) - isnull(e.wTotSetAmt, 0)) AS wAmount
		FROM dbo.eIOUTran e with (nolock)
		WHERE e.wTranType IN ('SO', 'IO', 'CIO')
			AND @sShowIOU = 'Y'
			AND e.wStatus = 'O'
			AND e.wAgentCodeIn = @pAgentCodeIn
		GROUP BY e.wCompNo
			,e.wCageCodeIn
			,e.wCurrCode

		UNION ALL

		SELECT e.wCompNo
			,e.wCageCodeIn
			,'HKD' AS wCurrCode
			,sum(isnull(e.wAmountHKD, 0) - isnull(e.wTotSetAmtHKD, 0)) AS wAmount
		FROM dbo.eSpecialIOUTran e with (nolock)
		WHERE e.wTranType IN ('SO', 'IO', 'CIO', 'TSO', 'CWO')
			AND e.wType IN ('F', 'Y')
			AND @sShowIOU = 'Y'
			AND e.wStatus = 'O'
			AND e.wAgentCodeIn = @pAgentCodeIn
			AND @sSHRInterfaceOn = 'Y'
		GROUP BY e.wCompNo
				,e.wCageCodeIn
		)
		,TmpAllIOUTran
	AS (
		SELECT e.wCompNo
			,e.wCageCodeIn
			,e.wCurrCode
			,sum(isnull(e.wAmount, 0)) AS wAmount
		FROM TmpAllIOUTranDtl e
		GROUP BY e.wCompNo
			,e.wCageCodeIn
			,e.wCurrCode
		)
		,comp (
		wCompNo
		,wLocation
		,wCName
		,wStatus
		,wSortSeq
		,wCurrCode
		,wCurrCodeAvailable
		)
	AS (
		SELECT mc.wCompNo
			,mc.wLocation
			,mc.wCName
			,mc.wStatus
			,mc.wSortSeq
			,CAST(LEFT(mc.wCurrCodeAvailable, CHARINDEX(',', mc.wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX))
			,STUFF(mc.wCurrCodeAvailable, 1, CHARINDEX(',', mc.wCurrCodeAvailable + ','), '')
		FROM dbo.mCompany mc with (nolock)

		UNION ALL

		SELECT comp.wCompNo
			,comp.wLocation
			,comp.wCName
			,comp.wStatus
			,comp.wSortSeq
			,CAST(LEFT(comp.wCurrCodeAvailable, CHARINDEX(',', comp.wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX))
			,STUFF(comp.wCurrCodeAvailable, 1, CHARINDEX(',', comp.wCurrCodeAvailable + ','), '')
		FROM comp
		WHERE comp.wCurrCodeAvailable > ''
		)
		--SELECT * FROM comp
	INSERT INTO #RtnList
	SELECT ROW_NUMBER() OVER (
			ORDER BY comp.wSortSeq
			) AS RowID
		,comp.wCompNo
		,cage.wCageCodeIn
		,comp.wLocation
		,comp.wCurrCode
		,mcc.wCName AS wCurrCName 
		,@pAgentCodeIn AS wAgentCodeIn
		,iou.wAmount AS wIOUAmount
		,chip.wIAmount AS wIAmount
		,chipb.wBAmount AS wBAmount
		,rolling.wAmount AS wRollingAmount
		,rolling.wAmountPrvMth AS wRollingAmountPrvMth
		,rolling.wAmountPrv2Mth AS wRollingAmountPrv2Mth
		,exp.wAmount AS wExpAmount
		,exp.wAmountPrvMth AS wExpAmountPrvMth
		,exp.wAmountPrv2Mth AS wExpAmountPrv2Mth
		,thca.wHoldChipAmt AS wHoldChipAmt
	FROM comp comp
	INNER JOIN dbo.mCage cage with (nolock)
		ON comp.wCompNo = cage.wCompNo
	LEFT JOIN dbo.mCurrency mcc with (nolock)
		ON mcc.wCurrCode = comp.wCurrCode
	LEFT JOIN 
		(
		SELECT wCompNo, wCageCodeIn, wCurrCode
			,Sum(wHoldChipAmt) AS wHoldChipAmt
		FROM dbo.mAgentBal with (nolock)
		WHERE wAgentCodeIn = @pAgentCodeIn
		GROUP BY wCompNo, wCageCodeIn, wCurrCode
		) AS thca
		ON thca.wCurrCode = comp.wCurrCode 
		AND thca.wCompNo = comp.wCompNo
		AND thca.wCageCodeIn = cage.wCageCodeIn
	LEFT JOIN
		-- Get IOU (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
		(
		SELECT TmpAllIOUTran.wCompNo, TmpAllIOUTran.wCageCodeIn, TmpAllIOUTran.wCurrCode
			,SUM(TmpAllIOUTran.wAmount) AS wAmount
		FROM TmpAllIOUTran
		GROUP BY TmpAllIOUTran.wCompNo, TmpAllIOUTran.wCageCodeIn, TmpAllIOUTran.wCurrCode
		) AS iou
		ON iou.wCurrCode = comp.wCurrCode
		AND iou.wCompNo = comp.wCompNo
		AND iou.wCageCodeIn = cage.wCageCodeIn
	LEFT JOIN
		-- Get Deposit (I)
		(
		SELECT wCompNo, wCageCodeIn, wCurrCode AS wCurrCode
			,SUM(isnull(wCashChip, 0) + isnull(wNNChip, 0) - isnull(wTotSetAmt_Cash, 0) - isnull(wTotSetAmt_NN, 0)) AS wIAmount
		FROM dbo.eChipTran with (nolock)
		WHERE 
			 wAgentCodeIn = @pAgentCodeIn
			AND wTranType = 'CS'
			AND wStatus = 'O'
			AND (
				@sShowDeposit = 'Y'
				AND wType = 'I'
				)
		GROUP BY wCompNo, wCageCodeIn, wCurrCode
		) AS chip
		ON chip.wCurrCode = comp.wCurrCode
		AND chip.wCompNo = comp.wCompNo
		AND chip.wCageCodeIn = cage.wCageCodeIn
	LEFT JOIN
		-- Get Deposit (B)
		(
		SELECT mab.wCompNo, mab.wCurrCode AS wCurrCode
			,SUM(mab.wStoreCashChip) AS wBAmount
		FROM dbo.mAgentBal mab with (nolock)
		WHERE 
		mab.wAgentCodeIn = @pAgentCodeIn
		GROUP BY mab.wCompNo, mab.wCurrCode
		) AS chipb
		ON chipb.wCurrCode = comp.wCurrCode
		AND chipb.wCompNo = comp.wCompNo
	LEFT JOIN
		-- Get Rolling
		(
		SELECT	wCompNo, 
				wCageCodeIn,
				wCurrCode,
				wAmount ,
				wAmountPrvMth,
				wAmountPrv2Mth
		FROM 
			#sRolling
		/*
		SELECT wCompNo, tmp.wCurrCode
			,wAmount = SUM(wAmount)
			,wAmountPrvMth = SUM(wAmountPrvMth)
			,wAmountPrv2Mth = SUM(wAmountPrv2Mth)
		FROM (
			SELECT rd.wCompNo
				, rd.wCurrCode AS wCurrCode
				,sum(CASE WHEN s.wYear + s.wMonth = @sYearMth THEN rd.wRolling ELSE 0 END) AS wAmount
				,sum(CASE WHEN s.wYear + s.wMonth = @sPrvYearMth THEN rd.wRolling ELSE 0 END) AS wAmountPrvMth
				,sum(CASE WHEN s.wYear + s.wMonth = @sPrv2YearMth THEN rd.wRolling ELSE 0 END) AS wAmountPrv2Mth
			FROM mSettlePeriod s with (nolock)
			INNER JOIN eRollTranDtl rd with (nolock)
				ON rd.wPeriodCodeIn = s.wPeriodCodeIn
			INNER JOIN eRollTran t with (nolock)
				ON t.wTranNo = rd.wTranNo
			WHERE 
				t.wAgentCodeIn = @pAgentCodeIn
				--AND s.wYear = @sYear
				--AND s.wMonth = @sMonth
				AND s.wYear + s.wMonth IN (@sYearMth, @sPrvYearMth, @sPrv2YearMth)
				AND @sShowRoll = 'Y'
				AND ISNULL(t.wShowType, '') IN ('', 'BX')
			GROUP BY rd.wCompNo,rd.wCurrCode
			) tmp
		GROUP BY wCompNo, wCurrCode
		*/
		) AS rolling
		ON rolling.wCurrCode = comp.wCurrCode
		AND rolling.wCompNo = comp.wCompNo
		AND rolling.wCageCodeIn = cage.wCageCodeIn

	LEFT JOIN
		-- Get Expense ('' - 食飛)
		(
		SELECT tmp.wCompNo, tmp.wCageCodeIn, tmp.wCurCode AS wCurrCode
			,SUM(CASE WHEN tmp.wExpGroup != 'UO' AND s.wYear+s.wMonth = @sYearMth THEN tmp.wAmount ELSE 0 END) AS wAmount
			,SUM(CASE WHEN tmp.wExpGroup != 'UO' AND s.wYear+s.wMonth = @sPrvYearMth THEN tmp.wAmount ELSE 0 END) AS wAmountPrvMth
			,SUM(CASE WHEN tmp.wExpGroup != 'UO' AND s.wYear+s.wMonth = @sPrv2YearMth THEN tmp.wAmount ELSE 0 END) AS wAmountPrv2Mth
			--,SUM(CASE WHEN wExpGroup = 'UO' THEN tmp.wAmount ELSE 0 END) AS wUOAmount
		FROM dbo.mSettlePeriod s with (nolock)
		INNER JOIN dbo.eExpTran tmp with (nolock)
			ON tmp.wPeriodCodeIn = s.wPeriodCodeIn
			AND tmp.wCageCodeIn = s.wCageCodeIn
		WHERE 
			 tmp.wAgentCodeIn = @pAgentCodeIn
			--AND s.wYear = @sYear
			--AND s.wMonth = @sMonth
			AND s.wYear + s.wMonth IN (@sYearMth, @sPrvYearMth, @sPrv2YearMth)
			AND @sShowExp = 'Y'
		GROUP BY tmp.wCompNo, tmp.wCageCodeIn, tmp.wCurCode
		) AS exp
		ON exp.wCurrCode = comp.wCurrCode
		AND exp.wCompNo = comp.wCompNo
		AND exp.wCageCodeIn = cage.wCageCodeIn

	WHERE comp.wStatus <> 'T'
	--select  getdate()
	--ORDER BY comp.wSortSeq;

	--------------------------------------------------------------------------------------------------------------
		/*
		INSERT INTO #sCurrRate
		SELECT mc.wCurrCode, isnull(
		(SELECT TOP 1 wFxRate FROM dbo.mCurrencyPeriod mcp with (nolock)
		WHERE  mc.wCurrCode = mcp.wCurrCode AND mcp.wYearMth = @sYearMth AND mcp.wToCurrCode = 'HKD'),1) 
		FROM dbo.mCurrency mc with (nolock)
		*/

		SELECT ROW_NUMBER() OVER (
				ORDER BY rt.wCurrCode
				) AS RowID
			,rt.wCurrCode
			,rt.wCurrCName AS wCurrCName
			,@pAgentCodeIn AS wAgentCodeIn
			,SUM(ISNULL(rt.wIOUAmount,0)) AS wIOUAmount
			,SUM(ISNULL(rt.wIAmount,0)) AS wIAmount
			,SUM(ISNULL(rt.wBAmount,0)) AS wBAmount
			,SUM(ISNULL(rt.wRollingAmount,0)) AS wRollingAmount
			,SUM(ISNULL(rt.wRollingAmountPrvMth,0)) AS wRollingAmountPrvMth
			,SUM(ISNULL(rt.wRollingAmountPrv2Mth,0)) AS wRollingAmountPrv2Mth
			,SUM(ISNULL(rt.wExpAmount,0)) AS wExpAmount
			,SUM(ISNULL(rt.wExpAmountPrvMth,0)) AS wExpAmountPrvMth
			,SUM(ISNULL(rt.wExpAmountPrv2Mth,0)) AS wExpAmountPrv2Mth
			,SUM(ISNULL(rt.wHoldChipAmt,0)) AS wHoldChipAmt
		FROM #RtnList rt
		GROUP BY
			rt.wCurrCode, wCurrCName
			--SELECT * FROM @sRtnLst

	IF OBJECT_ID('tempdb..#tmpIOUPenalty') IS NOT NULL
		DROP TABLE #tmpIOUPenalty
	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
	IF OBJECT_ID('tempdb..#CommList') IS NOT NULL
		DROP TABLE #CommList		
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sRolling') IS NOT NULL
		DROP TABLE #sRolling
END

SET ANSI_NULLS ON



GO
GRANT EXECUTE ON  [apiGet].[CRM_GetAgentSummary] TO [ITUserSU]
GO
