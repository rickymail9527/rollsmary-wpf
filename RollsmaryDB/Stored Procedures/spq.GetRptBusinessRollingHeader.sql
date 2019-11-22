SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptBusinessRollingHeader] (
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
	@pMarketLevelType VARCHAR(20)
	/*
		版面: 業績報表
	*/
	/*
		exec [spq].[GetRptBusinessRollingHeader] '', '', '', '10,15,16,18,19,21,22,23,24,25,26,27,28,29,30,31,33,34,35,36,37,38,40,50,60,61,62,70,80,85,86,90,95,96', 3, '201510', 0, 0, 0, 0, 1, 1, ''
	*/
	)
AS
BEGIN
	SET NOCOUNT ON
	
	/*
	DECLARE @rtn TABLE(
	    wAgentCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wAgentCode NVARCHAR(40),
		wAgentCode_Old NVARCHAR(40),
		wCName NVARCHAR(60),
		wAgentLevel INT,
		wUpLvlAgentCode NVARCHAR(40),
		wUpLvlAgentCode_Old NVARCHAR(40),
		wAccountType VARCHAR(10),
		wAccountTypeStr NVARCHAR(100)
	)
	SELECT * FROM @rtn
	RETURN
	--*/

	CREATE TABLE #sTmpLevelList (
		wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
		wShareLevel INT,
		wLevel INT
		)

	CREATE TABLE #sTmpLevelListOwn (
		wAgentCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(20),
		wAgentCode_Display NVARCHAR(60),
		wAgentCName NVARCHAR(100),
		wSort1 NVARCHAR(20),
		wSort2 NVARCHAR(20),
		wSort3 NVARCHAR(20),
		wShareLevel INT,
		wLineGrp NVARCHAR(10),
		wViewGrp NVARCHAR(10),
		)
	
	CREATE TABLE #sShareHolderList (
		wAgentCodeIn VARCHAR(14)
    )

	CREATE TABLE #sTmpAgentList (
		wAgentCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3)
	)
	----------------------------------------------------------------------------
	DECLARE @sCurYearMth VARCHAR(6)
	DECLARE @sCount INT = 0

	DECLARE @sCompList TABLE
	(
		wCompNo Int
	);

    Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompanies, ',');
	Delete from @sCompList Where wCompNo is null;
	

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
	--Loop YearMth for get target agent
	WHILE (@sCount <= @pMthAddition)
	BEGIN 
		SET @sCurYearMth = ( CONVERT(NVARCHAR(6), DATEADD(MONTH, - @sCount, convert(DATETIME, @pYearMth + '01')), 112) )

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(@sCurYearMth)

		
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchForeignTran VARCHAR(1);
			

		SET @sTable = 'eForeignTran';
		SET @sDateTime = @sCurYearMth;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchForeignTran OUTPUT;	--varchar(1)



		TRUNCATE TABLE #sTmpLevelList
		TRUNCATE TABLE #sTmpLevelListOwn

		INSERT INTO #sTmpLevelList
		SELECT vs.wAgentCodeIn,
			vs.wLvlAgentCodeIn,
			vs.wShareLevel,
			0 AS mAgentLevel
		FROM dbo.fnGetLevelListWithFilter(NULL, @sCurYearMth, 'N', 'Y', '', @pAgentCodeIn, 0, 'Y') vs

		INSERT #sTmpLevelListOwn
		SELECT vs.wAgentCodeIn,
			m.wAgentCode,
			m.wAgentCode_Display,
			m.wCName,
			m.wSort1,
			m.wSort2,
			m.wSort3,
			vs.wShareLevel,
			m.wLineGrp,
			m.wViewGrp
		FROM dbo.mAgentLevel vs
		LEFT JOIN dbo.mAgent m
			ON m.wAgentCodeIn = vs.wAgentCodeIn
		WHERE (
				vs.wEffectYearMth <= @sCurYearMth
				AND (
					vs.wExpireYearMth = ''
					OR vs.wExpireYearMth >= @sCurYearMth
					)
				)
			AND vs.wAgentCodeIn = vs.wLvlAgentCodeIn
			
		--------------------------------------------------------------
		--individual
		INSERT INTO #sTmpAgentList (
			wAgentCodeIn,
			wCurrCode
		)
		SELECT mabrm.wAgentCodeIn,
			mabrm.wCurrCode
		FROM dbo.mAgentBalRollingMonth mabrm
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = mabrm.wCompNo
		INNER JOIN @sCompList scl
			ON scl.wCompNo = mabrm.wCompNo
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = mabrm.wAgentCodeIn
		LEFT JOIN dbo.mAgentExt mae
			ON mae.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN mAgentIdentity mi 
			ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
		WHERE mabrm.wYearMth = @sCurYearMth
			AND (
				(mabrm.wRollingAPlay) <> 0 -- Have A Rolling
				OR (mabrm.wRollingBPlay) <> 0			   -- Have B Rolling
				)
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
				)
			AND ((CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) = @pMarketLevelType OR @pMarketLevelType = '') 
		GROUP BY mabrm.wAgentCodeIn,
			mabrm.wCurrCode

		--------------------------------------------------------------
		--With down line
		;WITH cteRolling
		AS (
			SELECT mabrm.wAgentCodeIn,
				mabrm.wCurrCode
			FROM dbo.mAgentBalRollingMonth mabrm
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = mabrm.wCompNo
			INNER JOIN @sCompList scl
				ON scl.wCompNo = mabrm.wCompNo
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = mabrm.wAgentCodeIn
			LEFT JOIN dbo.mAgentExt mae
				ON mae.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN mAgentIdentity mi 
				ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
			WHERE mabrm.wYearMth = @sCurYearMth
				AND (
					(mabrm.wRollingAPlay) <> 0 -- Have A Rolling
					OR (mabrm.wRollingBPlay) <> 0			   -- Have B Rolling
					)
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
					)
				AND ((CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) = @pMarketLevelType OR @pMarketLevelType = '') 
			GROUP BY mabrm.wAgentCodeIn,
				mabrm.wCurrCode
			)
		INSERT INTO #sTmpAgentList (
			wAgentCodeIn,
			wCurrCode
		)
		SELECT ma.wAgentCodeIn, 
			car.wCurrCode
		FROM cteRolling car
		INNER JOIN #sTmpLevelList stll
			ON stll.wAgentCodeIn = car.wAgentCodeIn
		LEFT JOIN #sTmpLevelListOwn stllo
			ON stllo.wAgentCodeIn = car.wAgentCodeIn
		LEFT JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = stll.wLvlAgentCodeIn
		WHERE (
				stll.wShareLevel IS NULL
				OR stll.wShareLevel = stllo.wShareLevel
				)
		GROUP BY ma.wAgentCodeIn, 
			car.wCurrCode
			
		--------------------------------------------------------------
		
		IF (@pRollingOperate <> 0)
		BEGIN
			--Insert Y(Operate) Rolling individual in return table
			WITH cteAllOperateTranDtl AS (
				SELECT eotd.wAgentCodeIn, eotd.wCapitalCurrCode, eotd.wPeriodCodeIn, eotd.wCageCodeIn, eotd.wCompNo, eotd.wStatusOperate, eotd.wRolling FROM dbo.eOperateTranDtl AS eotd
				-- UNION ALL
				-- SELECT votd.wAgentCodeIn, votd.wCapitalCurrCode, votd.wPeriodCodeIn, votd.wCageCodeIn, votd.wCompNo, votd.wStatusOperate, votd.wRolling FROM arch.vwOperateTranDtl AS votd
		     )
			INSERT INTO #sTmpAgentList (
				wAgentCodeIn,
				wCurrCode
			)
			SELECT eotd.wAgentCodeIn,
				eotd.wCapitalCurrCode
			FROM cteAllOperateTranDtl eotd
			INNER JOIN dbo.mSettlePeriod msp
				ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
				AND msp.wCageCodeIn = eotd.wCageCodeIn
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = eotd.wCompNo
			INNER JOIN @sCompList scl
				ON scl.wCompNo = eotd.wCompNo
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = eotd.wAgentCodeIn
			LEFT JOIN dbo.mAgentExt mae
				ON mae.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN mAgentIdentity mi 
				ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
			WHERE eotd.wStatusOperate NOT IN ('4', '9')
				AND eotd.wAgentCodeIn <> ''
				AND eotd.wRolling <> 0
				AND (msp.wYear + msp.wMonth) = @sCurYearMth
				AND (eotd.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
				AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
				AND (eotd.wCapitalCurrCode = @pCurrCode OR @pCurrCode = '')
				AND (
					(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
					OR
					(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
					OR
					(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
					OR
					(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
					)
				AND ((CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) = @pMarketLevelType OR @pMarketLevelType = '')  
			GROUP BY eotd.wAgentCodeIn,
				eotd.wCapitalCurrCode

			--------------------------------------------------------------
			--With down line
			;WITH cteAllOperateTranDtl AS (
				SELECT eotd.wAgentCodeIn, eotd.wCapitalCurrCode, eotd.wPeriodCodeIn, eotd.wCageCodeIn, eotd.wCompNo, eotd.wStatusOperate, eotd.wRolling FROM dbo.eOperateTranDtl AS eotd
				-- UNION ALL
				-- SELECT votd.wAgentCodeIn, votd.wCapitalCurrCode, votd.wPeriodCodeIn, votd.wCageCodeIn, votd.wCompNo, votd.wStatusOperate, votd.wRolling FROM arch.vwOperateTranDtl AS votd
		     ),
			cteRolling
			AS (
				SELECT eotd.wAgentCodeIn,
					eotd.wCapitalCurrCode AS wCurrCode
				FROM cteAllOperateTranDtl eotd
				INNER JOIN dbo.mSettlePeriod msp
					ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
					AND msp.wCageCodeIn = eotd.wCageCodeIn
				INNER JOIN dbo.mCompany mc
					ON mc.wCompNo = eotd.wCompNo
				INNER JOIN @sCompList scl
					ON scl.wCompNo = eotd.wCompNo
				INNER JOIN dbo.mAgent ma
					ON ma.wAgentCodeIn = eotd.wAgentCodeIn
				LEFT JOIN dbo.mAgentExt mae
					ON mae.wAgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN mAgentIdentity mi 
					ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
				WHERE eotd.wStatusOperate NOT IN ('4', '9')
					AND eotd.wAgentCodeIn <> ''
					AND eotd.wRolling <> 0
					AND (msp.wYear + msp.wMonth) = @sCurYearMth
					AND (eotd.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
					AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
					AND (eotd.wCapitalCurrCode = @pCurrCode OR @pCurrCode = '')
					AND (
						(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
						OR
						(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
						OR
						(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
						OR
						(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
						)
					AND ((CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) = @pMarketLevelType OR @pMarketLevelType = '')  
				GROUP BY eotd.wAgentCodeIn,
					eotd.wCapitalCurrCode
				)
			INSERT INTO #sTmpAgentList (
				wAgentCodeIn,
				wCurrCode
			)
			SELECT ma.wAgentCodeIn, 
				car.wCurrCode
			FROM cteRolling car
			INNER JOIN #sTmpLevelList stll
				ON stll.wAgentCodeIn = car.wAgentCodeIn
			LEFT JOIN #sTmpLevelListOwn stllo
				ON stllo.wAgentCodeIn = car.wAgentCodeIn
			LEFT JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = stll.wLvlAgentCodeIn
			WHERE (
					stll.wShareLevel IS NULL
					OR stll.wShareLevel = stllo.wShareLevel
					)
			GROUP BY ma.wAgentCodeIn, 
				car.wCurrCode
			
		END

		----------------------------------------------------------------------------
		IF (@pRollingForeign <> 0)
		BEGIN
			--Insert F(Foreign) Rolling individual in return table
			WITH cteAllForeignTranDtl AS (
				SELECT eftd.wAgentCodeIn, eftd.wCapitalCurrCode, eftd.wPeriodCodeIn, eftd.wCageCodeIn, eftd.wCompNo, eftd.wStatusForeign, eftd.wRolling FROM dbo.eForeignTranDtl AS eftd
				UNION ALL
				SELECT vftd.wAgentCodeIn, vftd.wCapitalCurrCode, vftd.wPeriodCodeIn, vftd.wCageCodeIn, vftd.wCompNo, vftd.wStatusForeign, vftd.wRolling FROM arch.vwForeignTranDtl AS vftd WHERE @sUseArchForeignTran = 'Y'
			)
			INSERT INTO #sTmpAgentList (
				wAgentCodeIn,
				wCurrCode
			)
			SELECT eotd.wAgentCodeIn,
				eotd.wCapitalCurrCode
			FROM cteAllForeignTranDtl eotd
			INNER JOIN dbo.mSettlePeriod msp
				ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
				AND msp.wCageCodeIn = eotd.wCageCodeIn
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = eotd.wCompNo
			INNER JOIN @sCompList scl
				ON scl.wCompNo = eotd.wCompNo
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = eotd.wAgentCodeIn
			LEFT JOIN dbo.mAgentExt mae
				ON mae.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN mAgentIdentity mi 
				ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
			WHERE eotd.wStatusForeign NOT IN ('4', '9')
				AND eotd.wAgentCodeIn <> ''
				AND eotd.wRolling <> 0
				AND (msp.wYear + msp.wMonth) = @sCurYearMth
				AND (eotd.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
				AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
				AND (eotd.wCapitalCurrCode = @pCurrCode OR @pCurrCode = '')
				AND (
					(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
					OR
					(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
					OR
					(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
					OR
					(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
					)
				AND ((CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END)  = @pMarketLevelType OR @pMarketLevelType = '')  
			GROUP BY eotd.wAgentCodeIn,
				eotd.wCapitalCurrCode

			--------------------------------------------------------------
			--With down line
			;WITH cteAllForeignTranDtl AS (
				SELECT eftd.wAgentCodeIn, eftd.wCapitalCurrCode, eftd.wPeriodCodeIn, eftd.wCageCodeIn, eftd.wCompNo, eftd.wStatusForeign, eftd.wRolling FROM dbo.eForeignTranDtl AS eftd
				UNION ALL
				SELECT vftd.wAgentCodeIn, vftd.wCapitalCurrCode, vftd.wPeriodCodeIn, vftd.wCageCodeIn, vftd.wCompNo, vftd.wStatusForeign, vftd.wRolling FROM arch.vwForeignTranDtl AS vftd WHERE @sUseArchForeignTran = 'Y'
			),
			cteRolling
			AS (
				SELECT eotd.wAgentCodeIn,
					eotd.wCapitalCurrCode AS wCurrCode
				FROM cteAllForeignTranDtl eotd
				INNER JOIN dbo.mSettlePeriod msp
					ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
					AND msp.wCageCodeIn = eotd.wCageCodeIn
				INNER JOIN dbo.mCompany mc
					ON mc.wCompNo = eotd.wCompNo
				INNER JOIN @sCompList scl
					ON scl.wCompNo = eotd.wCompNo
				INNER JOIN dbo.mAgent ma
					ON ma.wAgentCodeIn = eotd.wAgentCodeIn
				LEFT JOIN dbo.mAgentExt mae
					ON mae.wAgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN mAgentIdentity mi 
					ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
				WHERE eotd.wStatusForeign NOT IN ('4', '9')
					AND eotd.wAgentCodeIn <> ''
					AND eotd.wRolling <> 0
					AND (msp.wYear + msp.wMonth) = @sCurYearMth
					AND (eotd.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
					AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
					AND (eotd.wCapitalCurrCode = @pCurrCode OR @pCurrCode = '')
					AND (
						(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
						OR
						(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
						OR
						(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
						OR
						(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
						)
					AND ((CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) = @pMarketLevelType OR @pMarketLevelType = '')  
				GROUP BY eotd.wAgentCodeIn,
					eotd.wCapitalCurrCode
				)
			INSERT INTO #sTmpAgentList (
				wAgentCodeIn,
				wCurrCode
			)
			SELECT ma.wAgentCodeIn, 
				car.wCurrCode
			FROM cteRolling car
			INNER JOIN #sTmpLevelList stll
				ON stll.wAgentCodeIn = car.wAgentCodeIn
			LEFT JOIN #sTmpLevelListOwn stllo
				ON stllo.wAgentCodeIn = car.wAgentCodeIn
			LEFT JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = stll.wLvlAgentCodeIn
			WHERE (
					stll.wShareLevel IS NULL
					OR stll.wShareLevel = stllo.wShareLevel
					)
			GROUP BY ma.wAgentCodeIn, 
				car.wCurrCode
			
		END

		--------------------------------------------------------------

		-- Next 
		SET @sCount += 1;
	END

	;WITH cteTmpAgentList
	AS (
		SELECT stal.wAgentCodeIn, stal.wCurrCode
		FROM #sTmpAgentList stal
		GROUP BY stal.wAgentCodeIn, stal.wCurrCode
		)
	SELECT ma.wAgentCodeIn,
		stal.wCurrCode,
		ma.wAgentCode,
		ma.wAgentCode_Old,
		ma.wCName,
		ma.wAgentLevel,
		ma2.wAgentCode AS wUpLvlAgentCode,
		ma2.wAgentCode_Old AS wUpLvlAgentCode_Old,
		ma.wAccountType,
		mlu.wTitle AS wAccountTypeStr
	FROM cteTmpAgentList stal
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = stal.wAgentCodeIn
	INNER JOIN dbo.mAgent ma2
		ON ma.wUpLvlAgentCodeIn = ma2.wAgentCodeIn
	LEFT JOIN dbo.mLookUp mlu
		ON ma.wAccountType = mlu.wCode
			AND mlu.wType = 'AGENT_ACCT_TYPE'
			AND mlu.wActive = 'Y'
	ORDER BY ma.wAgentCode, ma.wAgentLevel

	----------------------------------------------------------------------------
	IF OBJECT_ID('tempdb..#sShareHolderList') IS NOT NULL
		DROP TABLE #sShareHolderList;

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

	IF OBJECT_ID('tempdb..#sTmpLevelListown') IS NOT NULL
		DROP TABLE #sTmpLevelListown

	IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
		DROP TABLE #sTmpAgentList
		
END
GO
