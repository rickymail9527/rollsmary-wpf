SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[GetCompActiveUserNum]
/*
	Description:
	************
	sunpeople 實時在場數API

	在sunpeople 上需要有方法可以查看現在場館的實時數.

	-- OP#44054, 實時在場數功能移除部分顯示場館 (四季, 巴黎人, 利澳, 柬埔寨金界, 銀河2, 新葡京)

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [apiGet].[GetCompActiveUserNum] 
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
		ActiveUserNum		INT,
		TotalActiveUserNum	INT,
		UpdDT				DATETIME2(7)
	)

	SELECT * FROM @sResult RETURN;
	*/

	CREATE TABLE #sPitShift(
		CompNo			INT,
		CageCodeIn		VARCHAR(14),
		PitDate			DATE,
		EndDT			DATETIME2(7)
	)

	CREATE TABLE #sPitTranCount(
		CompNo			INT,
		CageCodeIn		VARCHAR(14),
		ActiveUserNum   INT
	)


	DECLARE 
	@sCurrShiftEndDT DATETIME2(7) = dbo.fnShiftCurrEndDT(),
	@sUpdDT DATETIME2(7) = dbo.fnUTC8Now()

	-- 拎哂唔同場的現更
	INSERT INTO #sPitShift
	(
		CompNo,
		CageCodeIn,
	    PitDate,
	    EndDT
	)
	SELECT 
		ps.CompNo,
		ps.CageCodeIn,
		ps.PitDate,
		ps.EndDT
	FROM dbo.PitShift ps
	WHERE 
	ps.EndDT = @sCurrShiftEndDT 

	INSERT INTO #sPitTranCount
	(
	    CompNo,
	    CageCodeIn,
	    ActiveUserNum
	)
	SELECT 
		pt.CompNo,
		pt.CageCodeIn,
		COUNT(pt.RecStatus) AS ActiveUserNum
	FROM dbo.PitTran pt
	INNER JOIN #sPitShift sps 
		ON sps.CompNo = pt.CompNo
		AND sps.CageCodeIn = pt.CageCodeIn
		AND pt.PitDate <= sps.PitDate -- 現更/之前入場
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = pt.AgentCodeIn -- 跟 GetPitTranWinLossSum
	WHERE pt.RecStatus = 'A' -- 在場
	GROUP BY pt.CompNo, pt.CageCodeIn

	;WITH cteResult AS (
		SELECT 
			c.wCompNo AS CompNo,
			c.wCName AS CompName,
			mc.wCageCodeIn AS CageCodeIn,
			mc.wCName AS CageName,
			ISNULL(sptc.ActiveUserNum, 0) AS ActiveUserNum,
			c.wSortSeq AS SortSeq
		FROM RollsMary.dbo.mCompany AS c
		INNER JOIN RollsMary.dbo.mCage mc
			ON mc.wCompNo = c.wCompNo
		LEFT JOIN #sPitTranCount AS sptc
			ON sptc.CageCodeIn = mc.wCageCodeIn
		WHERE
		c.wStatus = 'A'
		AND mc.wStatus = 'A'
		/* OP 42341 隱藏部份場館*/
		-- OP#44054
		AND mc.wCageCodeIn IN (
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
	),
	cteCount AS (
		SELECT 
			SUM(cr.ActiveUserNum) AS TotalActiveUserNum 
		FROM cteResult cr
	)
	SELECT
		cr.CompNo,
		cr.CompName,
		cr.CageCodeIn,
		cr.CageName,
		cr.ActiveUserNum,
		ct.TotalActiveUserNum,
		@sUpdDT AS UpdDT
	FROM cteResult cr, cteCount ct
	ORDER BY cr.SortSeq

	
	
	IF OBJECT_ID('tempdb..#sPitShift') IS NOT NULL
		DROP TABLE #sPitShift
	IF OBJECT_ID('tempdb..#sPitTranCount') IS NOT NULL
		DROP TABLE #sPitTranCount

		

END
GO
