SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	有消費沒有轉碼的戶口報表
*/
CREATE PROCEDURE [spq].[GetRptAgentExpNoRollingLst] (
	/*
		exec [spq].[GetRptAgentExpNoRollingLst] 'MACAU','mac01',0,'', '', '',''
		exec spq.GetRptAgentExpNoRollingLst 'MACAU','mac01',0, '201510', '','',''
		exec spqGetAgentExpenseWithoutRollingList 'MACAU','mac01',0, '201304', ''


	*/
	@pLocation AS VARCHAR(50) = 'MACAU',
	@pLocationGrp VARCHAR(15) = 'mac01',
	@pCompNo AS INT, -- 0 for all 
	@pCageCodeIn AS VARCHAR(14),
	@pYearMth VARCHAR(6),
	@pLineGrp NVARCHAR(10),
	@pDateTime DATETIME2(7)
	)
AS
BEGIN
	SET NOCOUNT ON;

	--dbml
	--DECLARE @RtnResult TABLE (
	--	wAgentCode NVARCHAR(20),
	--	wAgentCode_Display NVARCHAR(30),
	--	wCName NVARCHAR(50),
	--	wCurCode VARCHAR(3),
	--	wExpAmt NUMERIC(18, 4),
	--	wNonExpAmt NUMERIC(18, 4),
	--	wBFDrinkAmount NUMERIC(18, 4),
	--	wNonBFDrinkAmount NUMERIC(18, 4),
	--	wLocation NVARCHAR(50),
	--	IsShareHolder CHAR(1),
	--	wAccountType VARCHAR(10),
	--	wType VARCHAR(10),
	--	wNumOfExp INT
	--	);
	--SELECT *
	--FROM @RtnResult;
	--RETURN;
	--SET FMTONLY OFF;
	CREATE TABLE #sLineGrpLst (wLineGrp NVARCHAR(10));

	CREATE TABLE #sExcludeAgentLst (wAgentCodeIn VARCHAR(14));

	CREATE TABLE #sAccountType (
		wAgentCodeIn VARCHAR(14), 
		wAgentCount INT,
		wGamblersCount INT,
		wAgentCapital DECIMAL(18,4),
		wGameblersCaptial DECIMAL(18,4),
		wAgentype VARCHAR(20)
	);

	CREATE TABLE #sResult(
		wAgentCodeIn BigInt,
		wAgentCode nvarchar(50),
		wAgentCode_Display nvarchar(50),
		wCName nvarchar(50),
		wCurCode nvarchar(4),
		wExpAmt decimal(18,4),
		wNonExpAmt decimal(18,4),
		wBFDrinkAmount decimal(18,4),
		wNonBFDrinkAmount decimal(18,4),
		wLocation nvarchar(50),
		IsShareHolder nvarchar(50),
		wAccountType  nvarchar(50),
		wType nvarchar(20),
		wNumOfExp int

	)
	--DECLARE @sLineGrpLst TABLE (wLineGrp NVARCHAR(10));
	--    DECLARE @sExcludeAgentLst TABLE (wAgentCodeIn VARCHAR(14));
	DECLARE @sInclude SMALLINT,
		@sDateTime48hrsB4 DATETIME2(7) = DATEADD(hour, - 48, @pDateTime);

	--------------------------------------------------------------------------------------
	INSERT INTO #sExcludeAgentLst
	SELECT wAgentCodeIn
	FROM dbo.mAgent
	WHERE (
			wAgentCode IN ('AA24', 'XX2222', 'XX4444', 'XX5555', 'XX6699', 'ZZ1912', 'ZZ2000', 'ZZ2447', 'ZZ2944', 'ZZ2992')
			OR wAgentCode_Old IN ('AA24', 'XX2222', 'XX4444', 'XX5555', 'XX6699', 'ZZ1912', 'ZZ2000', 'ZZ2447', 'ZZ2944', 'ZZ2992')
			)
		AND wType = 'AGENT';

	--------------------------------------------------------------------------------------
	--- Get LineGrp List
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;

		IF (@pYearMth = '')
		BEGIN
			INSERT INTO #sLineGrpLst
			SELECT DISTINCT a.wLineGrp
			FROM (
				SELECT wLineGrp
				FROM dbo.fnSettleExcludeLineGrp('', LEFT(CONVERT(VARCHAR, @sDateTime48hrsB4, 112), 6), '')
				WHERE wLineGrp != ''
				
				UNION
				
				SELECT wLineGrp
				FROM dbo.fnSettleExcludeLineGrp('', LEFT(CONVERT(VARCHAR, DATEADD(MONTH, 1, @sDateTime48hrsB4), 112), 6), '')
				WHERE wLineGrp != ''
				
				UNION
				
				SELECT wLineGrp
				FROM dbo.fnSettleExcludeLineGrp('', LEFT(CONVERT(VARCHAR, @pDateTime, 112), 6), '')
				WHERE wLineGrp != ''
				
				UNION
				
				SELECT wLineGrp
				FROM dbo.fnSettleExcludeLineGrp('', LEFT(CONVERT(VARCHAR, DATEADD(MONTH, 1, @pDateTime), 112), 6), '')
				WHERE wLineGrp != ''
				) AS a
		END
		ELSE
		BEGIN
			INSERT INTO #sLineGrpLst
			SELECT wLineGrp
			FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, '')
			WHERE wLineGrp != '';
		END
	END;
	ELSE
	BEGIN
		SET @sInclude = 1;

		INSERT INTO #sLineGrpLst
		SELECT @pLineGrp;
	END

	--------------------------------------------------------------------------------------	

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchExpTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eExpTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchExpTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;WITH cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wCageCodeIn, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wCageCodeIn, wShowType from dbo.eRollTran WITH (nolock)
	), cteAllBFTran AS (
	   SELECT ebt.RowID, ebt.wAgentCodeIn, ebt.wCompNo, ebt.wCageCodeIn, ebt.wCurrCode, ebt.wInAmt, ebt.wTotSetAmt, ebt.wExpirePeriod, ebt.wPeriodCodeIn, ebt.wOutAmt, ebt.wStatus, ebt.wItemGrp, ebt.wSettleTranNo, ebt.wExpGroup, ebt.wPeriodCodeIn_Process, ebt.wActionType
	   FROM dbo.eBFTran AS ebt
	   UNION ALL 
	   SELECT vbt.RowID, vbt.wAgentCodeIn, vbt.wCompNo, vbt.wCageCodeIn, vbt.wCurrCode, vbt.wInAmt, vbt.wTotSetAmt, vbt.wExpirePeriod, vbt.wPeriodCodeIn, vbt.wOutAmt, vbt.wStatus, vbt.wItemGrp, vbt.wSettleTranNo, vbt.wExpGroup, vbt.wPeriodCodeIn_Process, vbt.wActionType
	   FROM arch.vwBFTran AS vbt
	), 
	cteAllBFTranSettle AS (
	   SELECT ebts.wBFRID, ebts.wAmount, ebts.wSettleRID FROM dbo.eBFTranSettle AS ebts with (nolock) 
	   UNION ALL
	   SELECT vbts.wBFRID, vbts.wAmount, vbts.wSettleRID FROM arch.vwBFTranSettle AS vbts with (nolock) 
	),
	cteAllExpTran AS (
		  SELECT eet.wVoucherDt, eet.wAmount, eet.wPeriodCodeIn, eet.wAgentCodeIn, eet.wCompNo, eet.wCageCodeIn, eet.wCurDateTime, eet.wExpGroup, eet.wExpType, eet.wCurCode 
		  FROM dbo.eExpTran AS eet
		  UNION ALL
		  SELECT vet.wVoucherDt, vet.wAmount, vet.wPeriodCodeIn, vet.wAgentCodeIn, vet.wCompNo, vet.wCageCodeIn, vet.wCurDateTime, vet.wExpGroup, vet.wExpType, vet.wCurCode 
		  FROM arch.vwExpTran AS vet WHERE @sUseArchExpTran = 'Y'
	),
	TmpRolling
	AS (
		SELECT rt.wAgentCodeIn,
			SUM(isnull(rd.wRolling, 0)) AS wRolling
		FROM dbo.eRollTranDtl rd
		INNER JOIN cteAllRollTran rt
			ON rt.wTranNo = rd.wTranNo
		INNER JOIN dbo.mCompany mc
			ON rd.wCompNo = mc.wCompNo
		INNER JOIN dbo.mCage cg
			ON cg.wCageCodeIn = rt.wCageCodeIn
		WHERE (
				(
					@pYearMth <> ''
					AND rd.wYear + rd.wMonth = @pYearMth
					)
				OR (
					@pYearMth = ''
					AND rd.wRollDateTime > @sDateTime48hrsB4
					AND rd.wRollDateTime < @pDateTime
					)
				)
			AND (
				@pLocation = ''
				OR mc.wLocation = @pLocation
				)
			AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'E')
		GROUP BY rt.wAgentCodeIn
		HAVING SUM(isnull(rd.wRolling, 0)) <> 0
		),
	cteShareHolder
	AS (
		SELECT wAgentCodeIn,
			CASE WHEN SUM(wCapitalAmt) > 0 THEN 'Y' ELSE 'N' END AS IsShareHolder
		FROM dbo.mAgentBal
		GROUP BY wAgentCodeIn
		),
	cteResult
	AS (
		SELECT m.wAgentCodeIn,
			m.wAgentCode,
			m.wAgentCode_Display,
			m.wCName,
			e.wCurCode,
			ROUND(SUM(CASE WHEN mc.wDrinkGrp = 0 AND (@pYearMth <> '' OR e.wVoucherDt BETWEEN @sDateTime48hrsB4 AND @pDateTime)THEN e.wAmount ELSE 0 END), 2) AS wExpAmt,
			ROUND(SUM(CASE WHEN mc.wDrinkGrp = 1 AND (@pYearMth <> '' OR e.wVoucherDt BETWEEN @sDateTime48hrsB4 AND @pDateTime)THEN e.wAmount ELSE 0 END), 2) AS wNonExpAmt,
			m.wSort1,
			m.wSort2,
			m.wSort3,
			mlu.wTitle AS wLocation,
			SUM(CASE WHEN (@pYearMth <> '' OR e.wVoucherDt BETWEEN @sDateTime48hrsB4 AND @pDateTime)THEN 1 ELSE 0 END) AS wNumOfExp,
			m.wAccountType,
			--'AGENT' AS wType
			'' AS wType
		FROM cteAllExpTran e
		INNER JOIN dbo.mSettlePeriod s
			ON s.wPeriodCodeIn = e.wPeriodCodeIn
		LEFT JOIN TmpRolling rd
			ON rd.wAgentCodeIn = e.wAgentCodeIn
		LEFT JOIN dbo.mAgent m
			ON m.wAgentCodeIn = e.wAgentCodeIn
		LEFT JOIN #sLineGrpLst g
			--ON g.wLineGrp = m.wLineGrp
			ON g.wLineGrp IN ( m.wLineGrp,m.wViewGrp)	--20170509  R#30577 加上wLineGrp處理
		LEFT JOIN #sExcludeAgentLst ea
			ON ea.wAgentCodeIn = e.wAgentCodeIn
		LEFT JOIN dbo.mCompany mc
			ON e.wCompNo = mc.wCompNo
		LEFT JOIN dbo.mCage cg
			ON cg.wCageCodeIn = e.wCageCodeIn
		LEFT JOIN dbo.mLookUp mlu
			ON mlu.wCode = mc.wLocation
		WHERE --dbo.fnGetPeriodCodeInYearMth(e.wPeriodCodeIn, 'N', 'N') = @pYearMth 
			((@pYearMth = '' AND ISNULL(rd.wRolling,0) = 0 AND e.wCurDateTime > @sDateTime48hrsB4 AND e.wCurDateTime < @pDateTime)
			OR s.wYear + s.wMonth = @pYearMth)	
			AND (
				@pCompNo = 0
				OR e.wCompNo = @pCompNo
				)
			AND (@pCageCodeIn = '' OR e.wCageCodeIn = @pCageCodeIn)
			AND (
				e.wExpGroup != 'UO'
				OR (
					e.wExpGroup = 'UO'
					AND e.wExpType = 'I'
					)
				)
			AND (rd.wAgentCodeIn IS NULL)
			AND (
				(
					@sInclude = 0
					AND g.wLineGrp IS NULL
					)
				OR (
					@sInclude = 1
					AND g.wLineGrp IS NOT NULL
					)
				)
			AND ea.wAgentCodeIn IS NULL
			AND (
				@pLocation = ''
				OR mc.wLocation = @pLocation
				)
			AND (
				@pLocationGrp = ''
				OR mc.wLocationGrp = @pLocationGrp
				)
		GROUP BY m.wAgentCodeIn,
			m.wAgentCode,
			m.wAgentCode_Display,
			m.wCName,
			m.wSort1,
			m.wSort2,
			m.wSort3,
			rd.wRolling,
			mlu.wTitle,
			e.wCurCode,
			m.wAccountType
		HAVING ROUND(SUM(e.wAmount), 2) <> 0
		),
	cteBFTran
	AS (
		SELECT
			--e.wCompNo,
			e.wAgentCodeIn,
			c.wDrinkGrp,
			wNonBFDrinkAmount = CASE WHEN c.wDrinkGrp = 1 THEN SUM(e.wInAmt - isnull(bfs.wSettleAmt, 0)) ELSE 0 END,
			wBFDrinkAmount = CASE WHEN c.wDrinkGrp = 0 THEN SUM(e.wInAmt - isnull(bfs.wSettleAmt, 0)) ELSE 0 END
		FROM dbo.mSettlePeriod s
		INNER JOIN cteAllBFTran e
			ON s.wPeriodCodeIn = e.wPeriodCodeIn_Process
		INNER JOIN dbo.mCompany c
			ON e.wCompNo = c.wCompNo
		INNER JOIN dbo.mCage cg
			ON cg.wCageCodeIn = e.wCageCodeIn
		INNER JOIN cteResult cr
			ON cr.wAgentCodeIn = e.wAgentCodeIn
		LEFT JOIN (
			SELECT b.wBFRID,
				e.wAgentCodeIn AS wAgentCodeIn,
				SUM(b.wAmount) AS wSettleAmt
			FROM cteAllBFTranSettle b
			INNER JOIN cteAllBFTran e
				ON e.RowID = b.wSettleRID
			INNER JOIN dbo.mSettlePeriod s
				ON s.wPeriodCodeIn = e.wPeriodCodeIn_Process
			INNER JOIN cteResult cr
				ON cr.wAgentCodeIn = e.wAgentCodeIn
			WHERE e.wItemGrp = 'DRINK'
				AND e.wActionType != ''
				AND (
					@pYearMth = ''
					OR s.wYear + s.wMonth <= @pYearMth
					)
				-- Add this to filter all deduct which is create at current month monthend and instant settle,
				-- it is different from 食津累數表, it include the deduct of current month monthend and instant settle
				AND NOT (
					e.wActionType = 'ADJ'
					AND (
						@pYearMth = ''
						OR s.wYear + s.wMonth = @pYearMth
						)
					AND (isnull(e.wSettleTranNo, '') <> '')
					)
			GROUP BY b.wBFRID,
				e.wAgentCodeIn
			) AS bfs
			ON bfs.wBFRID = e.RowID
				AND bfs.wAgentCodeIn = e.wAgentCodeIn
		WHERE e.wItemGrp = 'DRINK'
			AND e.wActionType = ''
			AND (
				(@pYearMth = '' AND cr.wNumOfExp !=0)
				OR s.wYear + s.wMonth <= @pYearMth
				)
			AND (
				e.wExpirePeriod = ''
				OR (
					@pYearMth = ''
					OR e.wExpirePeriod >= @pYearMth
					)
				)
			AND (
				@pCompNo = 0
				OR c.wCompNo = @pCompNo
				)
			AND (
					@pCageCodeIn = '' OR cg.wCageCodeIn = @pCageCodeIn
				)
			AND (
				@pLocation = ''
				OR c.wLocation = @pLocation
				)
			AND (
				@pLocationGrp = ''
				OR c.wLocationGrp = @pLocationGrp
				)
		GROUP BY --e.wCompNo			
			e.wAgentCodeIn,
			c.wDrinkGrp
		),
	cteBFTranGrp
	AS (
		SELECT cbt.wAgentCodeIn,
			SUM(cbt.wNonBFDrinkAmount) AS wNonBFDrinkAmount,
			SUM(cbt.wBFDrinkAmount) AS wBFDrinkAmount,
			cs.IsShareHolder AS IsShareHolder
		FROM cteBFTran cbt
		INNER JOIN cteShareHolder cs
			ON cs.wAgentCodeIn = cbt.wAgentCodeIn
		GROUP BY cbt.wAgentCodeIn, cs.IsShareHolder
		)
	Insert Into #sResult
	SELECT cr.wAgentCodeIn, cr.wAgentCode,
		cr.wAgentCode_Display,
		cr.wCName,
		cr.wCurCode,
		cr.wExpAmt,
		cr.wNonExpAmt,
		wBFDrinkAmount = ISNULL(cbt.wBFDrinkAmount, 0),
		wNonBFDrinkAmount = ISNULL(cbt.wNonBFDrinkAmount, 0),
		cr.wLocation,
		cbt.IsShareHolder,
		cr.wAccountType,
		cr.wType,
		cr.wNumOfExp
	FROM cteResult cr
	LEFT JOIN cteBFTranGrp cbt
		ON cr.wAgentCodeIn = cbt.wAgentCodeIn
		Where @pYearMth <>'' or cr.wCurCode = 'HKD'
	ORDER BY cr.wSort1,
		cr.wSort2,
		cr.wSort3;
-------------------------------------------------
--Get Account type 
		 
	INSERT INTO #sAccountType 
	EXEC spq.GetAgentTypeRatioV2 '','','',0
	
---------------------------------------
--Final	 Result
	SELECT RT.wAgentCode, RT.wAgentCode_Display, RT.wCName, RT.wCurCode, RT.wExpAmt,
		RT.wNonExpAmt, RT.wBFDrinkAmount, RT.wNonBFDrinkAmount, RT.wLocation, RT.IsShareHolder, RT.wAccountType,
		ISNULL(ACT.wAgentype, RT.wType) AS wType, RT.wNumOfExp
		FROM #sResult RT
		LEFT JOIN #sAccountType ACT
		ON RT.wAgentCodeIn = ACT.wAgentCodeIn

	/*
	/* EDMX use */
    DECLARE @sRtnLst TABLE
    (
    	wAgentCode			NVARCHAR(18),
		wAgentCode_Display	NVARCHAR(40),
		wCName				NVARCHAR(30),
		wExpAmt				NUMERIC(18,4) DEFAULT 0, -- 消費
        wNonExpAmt			NUMERIC(18,4) DEFAULT 0, -- 消費(永利)
		wBFDrinkAmount		NUMERIC(18,4) DEFAULT 0, -- 食津累數
		wNonBFDrinkAmount	NUMERIC(18,4) DEFAULT 0 -- 食津累數(永利)
	);
	select * from @sRtnLst;
*/
	IF OBJECT_ID('tempdb..#sLineGrpLst') IS NOT NULL
		DROP TABLE #sLineGrpLst;

	IF OBJECT_ID('tempdb..#sExcludeAgentLst') IS NOT NULL
		DROP TABLE #sExcludeAgentLst;

	IF OBJECT_ID('tempdb..#sAccountType') IS NOT NULL
		DROP TABLE #sAccountType;

	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult;
END;


GO
