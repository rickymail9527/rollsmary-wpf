SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompRealTimePitCount]
/*
	Description:
	************

	前身 apiGet.GetCompActiveUserNum
	notes from v1:
	sunpeople 實時在場數API
	在sunpeople 上需要有方法可以查看現在場館的實時數.
	-- OP#44054, 實時在場數功能移除部分顯示場館 (四季, 巴黎人, 利澳, 柬埔寨金界, 銀河2, 新葡京)
	-- OP#44758, 實時在場數 改用Calendar Datetime

	new SP name: GetCompRealTimePitCount 
	基本上係 GetCompActiveUserNumV2

	V2 notes:
	Location 用TEMP TABLE 裝住 做FILTER

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetCompRealTimePitCount] 
	*/
    
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		CompNo				INT,
		CompName			NVARCHAR(30),
		CageCodeIn			VARCHAR(14),
		CageName			NVARCHAR(30),
		CompLocation		VARCHAR(50),
		LocationName		NVARCHAR(50),
		PitCount			INT,
		PitLeaveCount		INT, -- 個一更時間內CHECKOUT 就計
		TotalPitCount		INT,
		UpdDT				DATETIME2(7)
	)

	SELECT * FROM @sResult RETURN;
	*/

	--CREATE TABLE #sPitShift(
	--	CompNo			INT,
	--	CageCodeIn		VARCHAR(14),
	--	PitDate			DATE,
	--	-- StartDT			DATETIME2(7),
	--	EndDT			DATETIME2(7)
	--)

	CREATE TABLE #sCompCage (
		CompNo		INT,
		CompName	NVARCHAR(30),
		CageCodeIn	VARCHAR(14),
		CageName	NVARCHAR(30),
		CompLocation	VARCHAR(50),
		CompSeqNo		INT
	)

	-- Location 用TEMP TABLE 裝住 做FILTER
	-- 隱藏部份場館 後應該 得 澳門, 越南, 菲律賓
	CREATE TABLE #sLocation (
		CompLocation	VARCHAR(50),
		Title		NVARCHAR(50),
		SeqNo		INT
	)

	CREATE TABLE #sPitTranCount(
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		PitCount			INT,
		PitLeaveCount		INT
	)

	CREATE TABLE #sCompCustDisplay (
		CageCodeIn			VARCHAR(14),
		CompDisplayName		NVARCHAR(30)
	)

	INSERT INTO #sCompCustDisplay
	(
	    CageCodeIn,
	    CompDisplayName
	)
	VALUES
	( '6100000001', N'永利' ),
	( '1600000001', N'MGM' ),
	( '8600000001', N'美獅' ),
	( '3400000002', N'晨麗' ),
	( '3600000002', N'COD' ),
	( '2100000001', N'銀河' )

	DECLARE 
		@sCurrShiftEndDT	DATETIME2(7) = dbo.fnShiftCurrEndDT(),
		@sUpdDT				DATETIME2(7) = dbo.fnUTC8Now(),
		@sCurrDate			DATETIME2(7) = CONVERT(DATE, dbo.fnUTC8Now());

	
	INSERT INTO #sCompCage
	(
	    CompNo,
	    CompName,
	    CageCodeIn,
	    CageName,
		CompLocation,
		CompSeqNo
	)
	SELECT
		c.wCompNo AS CompNo,
		c.wCName AS CompName,
		mc.wCageCodeIn AS CageCodeIn,
		mc.wCName AS CageName,
		c.wLocation AS CompLocation,
		c.wSortSeq AS CompSeqNo
	FROM RollsMary.dbo.mCompany AS c
	INNER JOIN RollsMary.dbo.mCage AS mc
		ON mc.wCompNo = c.wCompNo
	WHERE
		/* OP 42341 隱藏部份場館*/
		-- OP#44054
		mc.wCageCodeIn IN (
			'1000000001',
			'1600000001',
			'2100000001',
			--'2500000001',			
			'2700000001',
			'2800000001',			
			'3600000002',
			'3400000002',			
			'4300000001',
			'5000000001',			
			'5500000001',
			'6100000001',
			'7000000001',
			--'8500000001',
			'8600000001',
			'9000000001'
		) 
		AND c.wStatus = 'A'
		AND mc.wStatus = 'A'

	INSERT INTO #sLocation
	(
	    CompLocation,
	    Title,
	    SeqNo
	)
	SELECT DISTINCT
	scc.CompLocation,
	ml.wTitle AS Title,
	CASE	
		WHEN scc.CompLocation = 'macau' THEN 1 
		WHEN scc.CompLocation = 'vietnam' THEN 2
		WHEN scc.CompLocation = 'philippines' THEN 3
	END AS SeqNo
	FROM #sCompCage AS scc
	LEFT JOIN [RollsMary].dbo.mLookUp ml
		ON scc.CompLocation = ml.wCode
	WHERE ml.wType = 'COUNTRY'
    AND ml.wActive = 'Y'


	-- 拎哂唔同場的現更
	--INSERT INTO #sPitShift
	--(
	--	CompNo,
	--	CageCodeIn,
	--    PitDate,
	--	-- StartDT,
	--    EndDT
	--)
	--SELECT 
	--	ps.CompNo,
	--	ps.CageCodeIn,
	--	ps.PitDate,
	--	--ps.StartDT,
	--	ps.EndDT
	--FROM dbo.PitShift ps
	--INNER JOIN #sCompCage scc
	--	ON scc.CageCodeIn = ps.CageCodeIn 
	--	AND scc.CompNo = ps.CompNo
	--WHERE 
	--	ps.EndDT = @sCurrShiftEndDT 


	;WITH ctePitTran AS (
		--SELECT
		--	pt.CompNo,
		--	pt.CageCodeIn,
		--	CASE
		--		WHEN pt.RecStatus = 'A' THEN 'PITCOUNT' ELSE 'PITLEAVECOUNT'
		--	END AS RecType
		--FROM dbo.PitTran AS pt
		--INNER JOIN #sPitShift sps 
		--	ON sps.CompNo = pt.CompNo
		--	AND sps.CageCodeIn = pt.CageCodeIn
		--	AND pt.PitDate <= sps.PitDate -- 現更/之前入場
		--INNER JOIN RollsMary.dbo.mAgent ma 
		--	ON ma.wAgentCodeIn = pt.AgentCodeIn -- 跟 GetPitTranWinLossSum
		--WHERE 
		--(pt.RecStatus = 'A' -- 在場
		--OR (pt.RecStatus = 'T' -- 離場
		--	AND pt.CheckOutPitDate >= sps.PitDate)  
		--)
		-- 改用Calendar Date
		SELECT
			pt.CompNo,
			pt.CageCodeIn,
			CASE
				WHEN pt.RecStatus = 'A' THEN 'PITCOUNT' ELSE 'PITLEAVECOUNT'
			END AS RecType
		FROM dbo.PitTran AS pt		
		INNER JOIN RollsMary.dbo.mAgent ma 
			ON ma.wAgentCodeIn = pt.AgentCodeIn -- 跟 GetPitTranWinLossSum
		WHERE 
		(pt.RecStatus = 'A' -- 在場
		OR (pt.RecStatus = 'T' -- 離場
			AND pt.CheckOutDT >= @sCurrDate)  
		)
	),
	ctePitCount AS (
		SELECT 
			pt.CompNo,
			pt.CageCodeIn,
			COUNT(1) AS PitCount
		FROM ctePitTran pt
		WHERE pt.RecType = 'PITCOUNT'
		GROUP BY pt.CompNo, pt.CageCodeIn
	),
	ctePitLeaveCount AS (
		SELECT 
			pt.CompNo,
			pt.CageCodeIn,
			COUNT(1) AS PitLeaveCount
		FROM ctePitTran pt
		WHERE pt.RecType = 'PITLEAVECOUNT'
		GROUP BY pt.CompNo, pt.CageCodeIn
	)
	INSERT INTO #sPitTranCount
	(
	    CompNo,
	    CageCodeIn,
	    PitCount,
	    PitLeaveCount
	)
	SELECT
		scc.CompNo,
		scc.CageCodeIn,
		ISNULL(cpc.PitCount, 0) AS PitCount,
		ISNULL(cplc.PitLeaveCount, 0) AS PitLeaveCount
	FROM #sCompCage AS scc
	LEFT JOIN ctePitCount cpc
		ON scc.CompNo = cpc.CompNo 
		AND scc.CageCodeIn = cpc.CageCodeIn
	LEFT JOIN ctePitLeaveCount cplc
		ON scc.CompNo = cplc.CompNo 
		AND scc.CageCodeIn = cplc.CageCodeIn
	
	-- SELECT * FROM #sPitTranCount AS sptc
	
	;WITH cteResult AS (
		SELECT
			scc.CompNo,
			ISNULL(sccd.CompDisplayName, scc.CompName) AS CompName,
			scc.CageCodeIn,
			ISNULL(sccd.CompDisplayName, scc.CageName) AS CageName,
			scc.CompLocation,
			sl.Title AS LocationName,
			sptc.PitCount,
			sptc.PitLeaveCount,
			sl.SeqNo AS LocationSeqNo,
			scc.CompSeqNo
		FROM #sCompCage AS scc
		INNER JOIN #sPitTranCount AS sptc
			ON scc.CompNo = sptc.CompNo 
			AND scc.CageCodeIn = sptc.CageCodeIn
		INNER JOIN #sLocation AS sl
			ON sl.CompLocation = scc.CompLocation
		LEFT JOIN #sCompCustDisplay sccd
			ON sccd.CageCodeIn = scc.CageCodeIn
	),
	cteCount AS (
		SELECT 
			SUM(cr.PitCount + cr.PitLeaveCount) AS TotalPitCount 
		FROM cteResult cr
	)
	
	SELECT
		cr.CompNo,
		cr.CompName,
		cr.CageCodeIn,
		cr.CageName,
		cr.CompLocation,
		cr.LocationName,
		cr.PitCount,
		cr.PitLeaveCount,
		cr.LocationSeqNo,
		cr.CompSeqNo,
		cc.TotalPitCount,
		@sUpdDT AS UpdDT
	FROM cteResult cr , cteCount cc
	ORDER BY 
		cr.LocationSeqNo , cr.CompSeqNo
	
	
	
	--IF OBJECT_ID('tempdb..#sPitShift') IS NOT NULL
	--	DROP TABLE #sPitShift
	IF OBJECT_ID('tempdb..#sCompCage') IS NOT NULL
		DROP TABLE #sCompCage
	IF OBJECT_ID('tempdb..#sLocation') IS NOT NULL
		DROP TABLE #sLocation
	IF OBJECT_ID('tempdb..#sPitTranCount') IS NOT NULL
		DROP TABLE #sPitTranCount
	IF OBJECT_ID('tempdb..#sCompCustDisplay') IS NOT NULL
		DROP TABLE #sCompCustDisplay
END
GO
