SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetRptBusinessRollingSum] (
	@pAgentCodeIn AS VARCHAR(14),
	@pLocationGrp AS VARCHAR(15),
	@pCurrCode AS VARCHAR(3),
    @pCompanies	AS VARCHAR(200),
	@pMthAddition INT = 0 ,
	@pYearMth AS VARCHAR(6),
	@pVIP int = 0,
	@pGolden int = 0,
	@pNormal int = 0,
	@pHolder int = 0,
	@pRollingOperate int = 0,
	@pRollingForeign int = 0, 
	@pMarketLevelType VARCHAR(20),
	@pRtnCur VARCHAR(3)
	
	/*
		版面: 業績報表
	*/
	/*
		exec [test].[GetRptBusinessRollingSum] '', '', '', '10,15,16,18,19,21,22,23,24,25,26,27,28,29,30,31,33,34,35,36,37,38,40,50,60,61,62,70,80,85,86,90,95,96', 0, '201506', 1, 1, 1, 1, 1, 1, 'EMPTY', ''
	*/
	)
AS
BEGIN
	SET NOCOUNT ON

	/*
	DECLARE @rtn TABLE(
		wAgentCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(40),
		wAgentCode_Old NVARCHAR(40),
		wCName NVARCHAR(60),
		wAgentLevel INT,
		wUpLvlAgentCode NVARCHAR(40),
		wUpLvlAgentCode_Old NVARCHAR(40),
		wAccountType VARCHAR(10),
		wAccountTypeStr NVARCHAR(100),
		wShowType VARCHAR(3),
		wYearMth VARCHAR(6),
		wCurrCode VARCHAR(3),
		wRecType VARCHAR(1),
		wRollingAmt DECIMAL(22, 4),
		wRollingAmtHKD DECIMAL(22, 4),
		wAgentType varchar(15)
	)
	SELECT * FROM @rtn RETURN
	--*/
	
	CREATE TABLE #sRollingDetails (
		wAgentCodeIn VARCHAR(14),
		wShowType VARCHAR(3),
		wYearMth VARCHAR(6),
		wCurrCode VARCHAR(3),
		wRecType VARCHAR(1),
		wRollingAmt DECIMAL(22, 4),
		wRollingAmtHKD DECIMAL(22, 4)
	)

	CREATE TABLE #sShareHolderList (
		wAgentCodeIn VARCHAR(14)
    )

	CREATE TABLE #sAgentTypeRatioLst
	(
		wAgentCodeIn varchar(14),
		wAgentCount int,
		wGamblersCount int,
		wAgentCapital numeric(22,4),
		wGamblersCapital numeric(22,4),
		wAgentType varchar(15)
	)

	CREATE TABLE #sTmpGrpLevelList (
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14)
	)

	CREATE TABLE #sTmpUpLevelList (
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14)
	)

	----------------------------------------------------------------------------
	DECLARE @sCurYearMth VARCHAR(6),
			@sCount INT = 0,
			@sAgentLvl INT,
			@sGrpAgentLvl INT

	DECLARE @sCompList TABLE
	(
		wCompNo Int
	);

    Insert into @sCompList Select item from dbo.fnSplit(@pCompanies, ',');
	Delete from @sCompList Where wCompNo is null;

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

	----------------------------------------------------------------------------
	-- Insert share holder agent list
	INSERT INTO #sShareHolderList
	        ( wAgentCodeIn )
	SELECT mab.wAgentCodeIn
	FROM dbo.mAgentBal mab
	GROUP BY mab.wAgentCodeIn
	HAVING SUM(mab.wCapitalAmt) > 0
		OR SUM(mab.wForeignCapitalAmt) > 0
	
	----------------------------------------------------------------------------
	--Add the period range in temp table
	WHILE (@sCount <= @pMthAddition)
	BEGIN 
		SET @sCurYearMth = ( CONVERT(NVARCHAR(6), DATEADD(MONTH, - @sCount, convert(DATETIME, @pYearMth + '01')), 112) )
		--Insert the agent level list
		TRUNCATE TABLE #sTmpGrpLevelList
		TRUNCATE TABLE #sTmpUpLevelList

		SET @sAgentLvl = 4
		SET @sGrpAgentLvl = 3

		INSERT #sTmpUpLevelList
		SELECT mal.wAgentCodeIn,
			mal.wLvlAgentCodeIn
		FROM mAgentLevel mal
		WHERE (
				mal.wAgentLevel = @sAgentLvl
				OR (
					mal.wLvlAgentCodeIn = mal.wAgentCodeIn
					AND mal.wAgentLevel = @sAgentLvl - 1
					)
				)
			AND (
				wEffectYearMth <= @sCurYearMth
				AND (
					wExpireYearMth = ''
					OR wExpireYearMth >= @sCurYearMth
					)
				)

		INSERT #sTmpUpLevelList
		SELECT mal.wAgentCodeIn,
			mal.wLvlAgentCodeIn
		FROM dbo.mAgentLevel mal
		INNER JOIN (
			SELECT mal.wAgentCodeIn,
				mal.wAgentLevel
			FROM mAgentLevel mal
			WHERE mal.wIsShareGrp = 'Y'
				AND mal.wShareLevel = '2'
				AND (
					wEffectYearMth <= @sCurYearMth
					AND (
						wExpireYearMth = ''
						OR wExpireYearMth >= @sCurYearMth
						)
					)
				AND mal.wGroupHasCapital = 1
			) am
			ON mal.wAgentLevel = am.wAgentLevel + 1
				AND mal.wLvlAgentCodeIn = am.wAgentCodeIn
				AND (
					wEffectYearMth <= @sCurYearMth
					AND (
						wExpireYearMth = ''
						OR wExpireYearMth >= @sCurYearMth
						)
					)

		INSERT #sTmpGrpLevelList
		SELECT mal.wAgentCodeIn,
			mal.wLvlAgentCodeIn
		FROM mAgentLevel mal
		WHERE mal.wAgentLevel = @sGrpAgentLvl
			AND (
				wEffectYearMth <= @sCurYearMth
				AND (
					wExpireYearMth = ''
					OR wExpireYearMth >= @sCurYearMth
					)
				)
		
		----------------------------------------------------------------------------
		--Insert A Rolling individual in return table
		INSERT INTO #sRollingDetails (
			wAgentCodeIn,
			wShowType,
			wYearMth,
			wCurrCode,
			wRecType,
			wRollingAmt,
			wRollingAmtHKD
			)
		SELECT mabrm.wAgentCodeIn,
			'A',
			mabrm.wYearMth,
			mabrm.wCurrCode,
			'I',
			SUM(mabrm.wRolling - mabrm.wRollingBPlay + (mabrm.wRollingInstantSettled *-1)),
			SUM(mabrm.wRollingHKD - mabrm.wRollingBPlayHKD + (mabrm.wRollingInstantSettledHKD *-1))
		FROM dbo.mAgentBalRollingMth mabrm
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = mabrm.wCompNo
		INNER JOIN @sCompList scl
			ON scl.wCompNo = mabrm.wCompNo
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = mabrm.wAgentCodeIn
		LEFT JOIN dbo.mAgentExt mae
			ON mae.wAgentCodeIn = ma.wAgentCodeIn
		WHERE mabrm.wYearMth = @sCurYearMth
			AND (mabrm.wRolling - mabrm.wRollingBPlay + (mabrm.wRollingInstantSettled *-1)) <> 0
			AND (mabrm.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
			AND (mabrm.wCurrCode = @pCurrCode OR @pCurrCode = '')
			AND (
				(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
				OR
				(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
				OR
				(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
				OR
				(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
				OR
				(@pAgentCodeIn <> '')
				)
			AND (ISNULL(mae.wMarketLevelType, 'EMPTY') = @pMarketLevelType OR 
				@pMarketLevelType = 'EMPTY')  
		GROUP BY mabrm.wAgentCodeIn,
			mabrm.wYearMth,
			mabrm.wCurrCode

		----------------------------------------------------------------------------
		--Insert A Rolling individual with down line in return table

		;WITH cteARolling AS (
			SELECT mabrm.wAgentCodeIn,
				mabrm.wYearMth,
				mabrm.wCurrCode,
				SUM(mabrm.wRolling - mabrm.wRollingBPlay + (mabrm.wRollingInstantSettled *-1) ) AS wRolling,
				SUM(mabrm.wRollingHKD - mabrm.wRollingBPlayHKD + (mabrm.wRollingInstantSettledHKD *-1) ) AS wRollingHKD
			FROM dbo.mAgentBalRollingMth mabrm
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = mabrm.wCompNo
			INNER JOIN @sCompList scl
				ON scl.wCompNo = mabrm.wCompNo
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = mabrm.wAgentCodeIn
			LEFT JOIN dbo.mAgentExt mae
				ON mae.wAgentCodeIn = ma.wAgentCodeIn
			WHERE mabrm.wYearMth = @sCurYearMth
				AND (mabrm.wRolling - mabrm.wRollingBPlay + (mabrm.wRollingInstantSettled *-1)) <> 0
				AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
				AND (mabrm.wCurrCode = @pCurrCode OR @pCurrCode = '')
				AND (
					(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
					OR
					(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
					OR
					(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
					OR
					(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
					OR
					(@pAgentCodeIn <> '')
					)
				AND (ISNULL(mae.wMarketLevelType, 'EMPTY') = @pMarketLevelType OR 
					@pMarketLevelType = 'EMPTY') 
			GROUP BY mabrm.wAgentCodeIn,
				mabrm.wYearMth,
				mabrm.wCurrCode
		)
		INSERT INTO #sRollingDetails (
			wAgentCodeIn,
			wShowType,
			wYearMth,
			wCurrCode,
			wRecType,
			wRollingAmt,
			wRollingAmtHKD
			)
		SELECT stll.wLvlAgentCodeIn,
			'A',
			car.wYearMth,
			car.wCurrCode,
			'D',
			SUM(car.wRolling),
			SUM(car.wRollingHKD)
		FROM cteARolling car
		INNER JOIN #sTmpGrpLevelList stll
			ON stll.wAgentCodeIn = car.wAgentCodeIn
		GROUP BY stll.wLvlAgentCodeIn,
			car.wYearMth,
			car.wCurrCode

		----------------------------------------------------------------------------
		--Insert B Rolling individual in return table
		INSERT INTO #sRollingDetails (
			wAgentCodeIn,
			wShowType,
			wYearMth,
			wCurrCode,
			wRecType,
			wRollingAmt,
			wRollingAmtHKD
			)
		SELECT mabrm.wAgentCodeIn,
			'B',
			mabrm.wYearMth,
			mabrm.wCurrCode,
			'I',
			SUM(mabrm.wRollingBPlay),
			SUM(mabrm.wRollingBPlayHKD)
		FROM dbo.mAgentBalRollingMth mabrm
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = mabrm.wCompNo
		INNER JOIN @sCompList scl
			ON scl.wCompNo = mabrm.wCompNo
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = mabrm.wAgentCodeIn
		LEFT JOIN dbo.mAgentExt mae
			ON mae.wAgentCodeIn = ma.wAgentCodeIn
		WHERE mabrm.wYearMth = @sCurYearMth
			AND (mabrm.wRollingBPlay) <> 0
			AND (mabrm.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
			AND (mabrm.wCurrCode = @pCurrCode OR @pCurrCode = '')
			AND (
				(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
				OR
				(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
				OR
				(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
				OR
				(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
				OR
				(@pAgentCodeIn <> '')
				)
			AND (ISNULL(mae.wMarketLevelType, 'EMPTY') = @pMarketLevelType OR 
				@pMarketLevelType = 'EMPTY') 
		GROUP BY mabrm.wAgentCodeIn,
			mabrm.wYearMth,
			mabrm.wCurrCode
			
		----------------------------------------------------------------------------
		--Insert B Rolling individual with down line in return table

		;WITH cteBRolling AS (
			SELECT mabrm.wAgentCodeIn,
				mabrm.wYearMth,
				mabrm.wCurrCode,
				SUM(mabrm.wRollingBPlay) AS wRolling,
				SUM(mabrm.wRollingBPlayHKD) AS wRollingHKD
			FROM dbo.mAgentBalRollingMth mabrm
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = mabrm.wCompNo
			INNER JOIN @sCompList scl
				ON scl.wCompNo = mabrm.wCompNo
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = mabrm.wAgentCodeIn
			LEFT JOIN dbo.mAgentExt mae
				ON mae.wAgentCodeIn = ma.wAgentCodeIn
			WHERE mabrm.wYearMth = @sCurYearMth
				AND (mabrm.wRollingBPlay) <> 0
				AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
				AND (mabrm.wCurrCode = @pCurrCode OR @pCurrCode = '')
				AND (
					(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
					OR
					(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
					OR
					(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
					OR
					(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
					OR
					(@pAgentCodeIn <> '')
					)
				AND (ISNULL(mae.wMarketLevelType, 'EMPTY') = @pMarketLevelType OR 
					@pMarketLevelType = 'EMPTY')  
			GROUP BY mabrm.wAgentCodeIn,
				mabrm.wYearMth,
				mabrm.wCurrCode
		)
		INSERT INTO #sRollingDetails (
			wAgentCodeIn,
			wShowType,
			wYearMth,
			wCurrCode,
			wRecType,
			wRollingAmt,
			wRollingAmtHKD
			)
		SELECT stll.wLvlAgentCodeIn,
			'B',
			car.wYearMth,
			car.wCurrCode,
			'D',
			SUM(car.wRolling),
			SUM(car.wRollingHKD)
		FROM cteBRolling car
		INNER JOIN #sTmpGrpLevelList stll
				ON stll.wAgentCodeIn = car.wAgentCodeIn
			GROUP BY stll.wLvlAgentCodeIn,
				car.wYearMth,
				car.wCurrCode

		----------------------------------------------------------------------------
		IF (@pRollingOperate <> 0)
		BEGIN
			--Insert Y(Operate) Rolling individual in return table
			INSERT INTO #sRollingDetails (
				wAgentCodeIn,
				wShowType,
				wYearMth,
				wCurrCode,
				wRecType,
				wRollingAmt,
				wRollingAmtHKD
				)
			SELECT eotd.wAgentCodeIn,
				'Y',
				(msp.wYear + msp.wMonth) AS wYearMth,
				eotd.wCustCurrCode,
				'I',
				SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100)),
				SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate_Mth, (eotd.wCustFxRate / eotd.wCustFxRateDiv)))
			FROM dbo.eOperateTranDtl eotd
			INNER JOIN dbo.mSettlePeriod msp
				ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = eotd.wCompNo
			INNER JOIN @sCompList scl
				ON scl.wCompNo = eotd.wCompNo
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = eotd.wAgentCodeIn
			LEFT JOIN dbo.mAgentExt mae
				ON mae.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN #tmpCurrRate curr
				ON eotd.wCustCurrCode = curr.wCurrCode
			WHERE eotd.wStatusOperate NOT IN ('4', '9')
				AND eotd.wAgentCodeIn <> ''
				AND eotd.wRolling <> 0
				AND (msp.wYear + msp.wMonth) = @sCurYearMth
				AND (eotd.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
				AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
				AND (eotd.wCustCurrCode = @pCurrCode OR @pCurrCode = '')
				AND (
					(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
					OR
					(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
					OR
					(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
					OR
					(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
					OR
					(@pAgentCodeIn <> '')
					)
				AND (ISNULL(mae.wMarketLevelType, 'EMPTY') = @pMarketLevelType OR 
					@pMarketLevelType = 'EMPTY')   
			GROUP BY eotd.wAgentCodeIn,
				(msp.wYear + msp.wMonth),
				eotd.wCustCurrCode

			----------------------------------------------------------------------------
			--Insert Y(Operate) Rolling individual with down line in return table
			;WITH cteYRolling AS (
				SELECT eotd.wAgentCodeIn,
					(msp.wYear + msp.wMonth) AS wYearMth,
					eotd.wCustCurrCode AS wCurrCode,
					SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100)) AS wRolling,
					SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate_Mth, (eotd.wCustFxRate / eotd.wCustFxRateDiv))) AS wRollingHKD
				FROM dbo.eOperateTranDtl eotd
				INNER JOIN dbo.mSettlePeriod msp
					ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
				INNER JOIN dbo.mCompany mc
					ON mc.wCompNo = eotd.wCompNo
				INNER JOIN @sCompList scl
					ON scl.wCompNo = eotd.wCompNo
				INNER JOIN dbo.mAgent ma
					ON ma.wAgentCodeIn = eotd.wAgentCodeIn
				LEFT JOIN dbo.mAgentExt mae
					ON mae.wAgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN #tmpCurrRate curr
					ON eotd.wCustCurrCode = curr.wCurrCode
				WHERE eotd.wStatusOperate NOT IN ('4', '9')
					AND eotd.wAgentCodeIn <> ''
					AND eotd.wRolling <> 0
					AND (msp.wYear + msp.wMonth) = @sCurYearMth
					AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
					AND (eotd.wCustCurrCode = @pCurrCode OR @pCurrCode = '')
					AND (
						(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
						OR
						(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
						OR
						(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
						OR
						(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
						OR
						(@pAgentCodeIn <> '')
						)
					AND (ISNULL(mae.wMarketLevelType, 'EMPTY') = @pMarketLevelType OR 
						@pMarketLevelType = 'EMPTY')    
				GROUP BY eotd.wAgentCodeIn,
					(msp.wYear + msp.wMonth),
					eotd.wCustCurrCode
			)
			INSERT INTO #sRollingDetails (
				wAgentCodeIn,
				wShowType,
				wYearMth,
				wCurrCode,
				wRecType,
				wRollingAmt,
				wRollingAmtHKD
				)
			SELECT stll.wLvlAgentCodeIn,
				'Y',
				car.wYearMth,
				car.wCurrCode,
				'D',
				SUM(car.wRolling),
				SUM(car.wRollingHKD)
			FROM cteYRolling car
			INNER JOIN #sTmpGrpLevelList stll
				ON stll.wAgentCodeIn = car.wAgentCodeIn
			GROUP BY stll.wLvlAgentCodeIn,
				car.wYearMth,
				car.wCurrCode
		END

		----------------------------------------------------------------------------
		IF (@pRollingForeign <> 0)
		BEGIN
			--Insert F(Foreign) Rolling individual in return table
			INSERT INTO #sRollingDetails (
				wAgentCodeIn,
				wShowType,
				wYearMth,
				wCurrCode,
				wRecType,
				wRollingAmt,
				wRollingAmtHKD
				)
			SELECT eotd.wAgentCodeIn,
				'F',
				(msp.wYear + msp.wMonth) AS wYearMth,
				eotd.wCapitalCurrCode,
				'I',
				SUM(eotd.wRolling),
				SUM(eotd.wRolling * mfgs.wCustFxRate / mfgs.wCustFxRateDiv)
			FROM dbo.eForeignTranDtl eotd
			INNER JOIN dbo.mForeignGameSite mfgs
				ON eotd.wGameSite = mfgs.wGameSiteCode
			INNER JOIN dbo.mSettlePeriod msp
				ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = eotd.wCompNo
			INNER JOIN @sCompList scl
				ON scl.wCompNo = eotd.wCompNo
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = eotd.wAgentCodeIn
			LEFT JOIN dbo.mAgentExt mae
				ON mae.wAgentCodeIn = ma.wAgentCodeIn
			WHERE eotd.wStatusForeign NOT IN ('4', '9')
				AND eotd.wAgentCodeIn <> ''
				AND eotd.wRolling <> 0
				AND (msp.wYear + msp.wMonth) = @sCurYearMth
				AND (eotd.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
				AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
				AND (eotd.wCustCurrCode = @pCurrCode OR @pCurrCode = '')
				AND (
					(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
					OR
					(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
					OR
					(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
					OR
					(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
					OR
					(@pAgentCodeIn <> '')
					)
				AND (ISNULL(mae.wMarketLevelType, 'EMPTY') = @pMarketLevelType OR 
					@pMarketLevelType = 'EMPTY')  
			GROUP BY eotd.wAgentCodeIn,
				(msp.wYear + msp.wMonth),
				eotd.wCapitalCurrCode

			----------------------------------------------------------------------------
			--Insert F(Foreign) Rolling individual with down line in return table
			;WITH cteYRolling AS (
				SELECT eotd.wAgentCodeIn,
					(msp.wYear + msp.wMonth) AS wYearMth,
					eotd.wCapitalCurrCode AS wCurrCode,
					SUM(eotd.wRolling) AS wRolling,
					SUM(eotd.wRolling * mfgs.wCustFxRate / mfgs.wCustFxRateDiv) AS wRollingHKD
				FROM dbo.eForeignTranDtl eotd
				INNER JOIN dbo.mForeignGameSite mfgs
					ON eotd.wGameSite = mfgs.wGameSiteCode
				INNER JOIN dbo.mSettlePeriod msp
					ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
				INNER JOIN dbo.mCompany mc
					ON mc.wCompNo = eotd.wCompNo
				INNER JOIN @sCompList scl
					ON scl.wCompNo = eotd.wCompNo
				INNER JOIN dbo.mAgent ma
					ON ma.wAgentCodeIn = eotd.wAgentCodeIn
				LEFT JOIN dbo.mAgentExt mae
					ON mae.wAgentCodeIn = ma.wAgentCodeIn
				WHERE eotd.wStatusForeign NOT IN ('4', '9')
					AND eotd.wAgentCodeIn <> ''
					AND eotd.wRolling <> 0
					AND (msp.wYear + msp.wMonth) = @sCurYearMth
					AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
					AND (eotd.wCustCurrCode = @pCurrCode OR @pCurrCode = '')
					AND (
						(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
						OR
						(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
						OR
						(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
						OR
						(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
						OR
						(@pAgentCodeIn <> '')
						)
					AND (ISNULL(mae.wMarketLevelType, 'EMPTY') = @pMarketLevelType OR 
						@pMarketLevelType = 'EMPTY')   
				GROUP BY eotd.wAgentCodeIn,
					(msp.wYear + msp.wMonth),
					eotd.wCapitalCurrCode
			)
			INSERT INTO #sRollingDetails (
				wAgentCodeIn,
				wShowType,
				wYearMth,
				wCurrCode,
				wRecType,
				wRollingAmt,
				wRollingAmtHKD
				)
			SELECT stll.wLvlAgentCodeIn,
				'F',
				car.wYearMth,
				car.wCurrCode,
				'D',
				SUM(car.wRolling),
				SUM(car.wRollingHKD)
			FROM cteYRolling car
			INNER JOIN #sTmpGrpLevelList stll
				ON stll.wAgentCodeIn = car.wAgentCodeIn
			GROUP BY stll.wLvlAgentCodeIn,
				car.wYearMth,
				car.wCurrCode

		END

		--NEXT
		SET @sCount += 1;
	END
	----------------------------------------------------------------------------
	-- Get Agent/Gambler Ratio
	INSERT INTO #sAgentTypeRatioLst (wAgentCodeIn, wAgentCount, wGamblersCount, wAgentCapital, wGamblersCapital, wAgentType)
	EXEC [spq].[GetAgentTypeRatioV2] @pAgentCodeIn,'','',0


	----------------------------------------------------------------------------
	--Return result set
	IF (@pRtnCur = 'Y')
	BEGIN
		;WITH cteHKDRolling AS (
			SELECT stal.wAgentCodeIn ,
                   stal.wShowType ,
                   stal.wYearMth ,
                   stal.wRecType ,
                   SUM(stal.wRollingAmt) AS wRollingAmt ,
                   SUM(stal.wRollingAmtHKD) AS wRollingAmtHKD
			FROM #sRollingDetails stal
			GROUP BY stal.wAgentCodeIn,
				stal.wShowType,
				stal.wYearMth,
				stal.wRecType
		)
		SELECT ma.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Old,
			ma.wCName,
			ma.wAgentLevel,
			ma2.wAgentCode AS wUpLvlAgentCode,
			ma2.wAgentCode_Old AS wUpLvlAgentCode_Old,
			ma.wAccountType,
			mlu.wTitle AS wAccountTypeStr,
			stal.wShowType,
			stal.wYearMth,
			'HKD' AS wCurrCode,
			stal.wRecType,
			stal.wRollingAmt,
			stal.wRollingAmtHKD,
			tr.wAgentType
		FROM cteHKDRolling stal
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = stal.wAgentCodeIn
		INNER JOIN dbo.mAgent ma2
			ON ma.wUpLvlAgentCodeIn = ma2.wAgentCodeIn
		LEFT JOIN dbo.mLookUp mlu
			ON ma.wAccountType = mlu.wCode
				AND mlu.wType = 'AGENT_ACCT_TYPE'
				AND mlu.wActive = 'Y'
		LEFT JOIN #sAgentTypeRatioLst tr
			ON ma.wAgentCodeIn = tr.wAgentCodeIn
		ORDER BY ma.wAgentCode,
			ma.wAgentLevel,
			stal.wYearMth,
			stal.wShowType,
			stal.wRecType
	END
    ELSE
	BEGIN
		SELECT ma.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Old,
			ma.wCName,
			ma.wAgentLevel,
			ma2.wAgentCode AS wUpLvlAgentCode,
			ma2.wAgentCode_Old AS wUpLvlAgentCode_Old,
			ma.wAccountType,
			mlu.wTitle AS wAccountTypeStr,
			stal.wShowType,
			stal.wYearMth,
			stal.wCurrCode,
			stal.wRecType,
			stal.wRollingAmt,
			stal.wRollingAmtHKD,
			tr.wAgentType
		FROM #sRollingDetails stal
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = stal.wAgentCodeIn
		INNER JOIN dbo.mAgent ma2
			ON ma.wUpLvlAgentCodeIn = ma2.wAgentCodeIn
		LEFT JOIN dbo.mLookUp mlu
			ON ma.wAccountType = mlu.wCode
				AND mlu.wType = 'AGENT_ACCT_TYPE'
				AND mlu.wActive = 'Y'
		LEFT JOIN #sAgentTypeRatioLst tr
			ON ma.wAgentCodeIn = tr.wAgentCodeIn
		ORDER BY ma.wAgentCode,
			ma.wAgentLevel,
			stal.wYearMth,
			stal.wShowType,
			stal.wRecType
	END

	----------------------------------------------------------------------------
	IF OBJECT_ID('tempdb..#sRollingDetails') IS NOT NULL
		DROP TABLE #sRollingDetails

	IF OBJECT_ID('tempdb..#sShareHolderList') IS NOT NULL
		DROP TABLE #sShareHolderList

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate

	IF OBJECT_ID('tempdb..#sAgentTypeRatioLst') IS NOT NULL
		DROP TABLE #sAgentTypeRatioLst

	IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
		DROP TABLE #sTmpGrpLevelList

	IF OBJECT_ID('tempdb..#sTmpUpLevelList') IS NOT NULL
		DROP TABLE #sTmpUpLevelList
END
GO
