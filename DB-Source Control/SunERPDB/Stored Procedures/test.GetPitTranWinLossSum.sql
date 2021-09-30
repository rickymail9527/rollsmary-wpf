SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure


CREATE PROCEDURE [test].[GetPitTranWinLossSum] (
	/*
	版面： MARY客人列表中總上下數(footer)
	Desc: 不計算PitDate +1數
	EXEC [spq].[GetPitTranWinLossSum] 80, '8000000001', '', ''


	*/
	@pCompNo	BIGINT = 0,
	@pCageCodeIn	VARCHAR(14) = '',
	@pPitDate	 DATE = ''

)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sCompNo	BIGINT = @pCompNo,
	@sCageCodeIn	VARCHAR(14) = @pCageCodeIn,
	@sPitDate	 DATE = @pPitDate

/*
	DECLARE @sResult TABLE (
		TotalCust		INT, 
		PresentCust		INT, 
		LeftCust		INT, 
		CurrCode		VARCHAR(50), 
		TotalWinLoss	NUMERIC(18,4), 
		Win				NUMERIC(18,4), 
		Loss			NUMERIC(18,4),
		PitDate			DATE,
	)
	--*/

	-- no pitdate then get the latest 更
	--CREATE TABLE #sPitTran (
	--	RowID				BIGINT,
	--	CompNo				INT,
	--	RecStatus			CHAR(1),
	--	CurrCode			VARCHAR(3),
	--)

	--CREATE TABLE #sCustomerNum (
	--	CompNo				INT,
	--	TotalCust			INT, 
	--	PresentCust			INT, 
	--	LeftCust			INT
	--)

	--CREATE TABLE #sWinLoss (
	--	CompNo				INT,
	--	PitTranRID			BIGINT,
	--	WinLoss				NUMERIC(18,4), 
	--	CurrCode			VARCHAR(50)
	--)

	--CREATE TABLE #sPitTranRoll (
	--	PitTranRID		BIGINT,
	--	PitDate			DATE,
	--	CurrCode		VARCHAR(3),
	--	WinLoss			NUMERIC(18,4)
	--)

	DECLARE @sPitShift TABLE (
		CompNo			INT,
		CageCodeIn		VARCHAR(14),
		PitDate			DATE,
		StartDT			DATETIME2(7),
		EndDT			DATETIME2(7)
	)

	DECLARE @sPitTranList TABLE (
		RowID BIGINT, 
		CompNo INT,
		CageCodeIn VARCHAR(14),
		RecStatus CHAR(1),
		CurrCode VARCHAR(3),
		PitDate DATE,
		CheckOutPitDate DATE
	)
	
	
	

	DECLARE 
		@sCurrShiftEndDT DATETIME2(7) = dbo.fnShiftCurrEndDT()

	INSERT INTO @sPitShift
	(
		CompNo,
		CageCodeIn,
	    PitDate,
	    StartDT,
	    EndDT
	)
	SELECT 
		ps.CompNo,
		ps.CageCodeIn,
		ps.PitDate,
		ps.StartDT,
		ps.EndDT
	FROM dbo.PitShift ps
	WHERE 
		ps.CompNo = @sCompNo
		AND ps.CageCodeIn = @sCageCodeIn
		AND ((ps.EndDT = @sCurrShiftEndDT AND @sPitDate = '')
		OR (ps.PitDate = @sPitDate AND @sPitDate <> ''))

	--如果冇入@sPitDate, 拎現更
	IF @sPitDate = ''
	BEGIN
		SELECT
			@sPitDate = PitDate
		FROM @sPitShift	
	END

		INSERT INTO @sPitTranList
		(
		    RowID,
		    CompNo,
			CageCodeIn,
		    RecStatus,
		    CurrCode,
		    PitDate
		)
		SELECT 
		pt.RowID,
		pt.CompNo,
		pt.CageCodeIn,
		pt.RecStatus,
		pt.CurrCode,
		pt.PitDate
		FROM dbo.PitTran pt
		INNER JOIN @sPitShift sps 
		ON sps.CompNo = pt.CompNo
		AND sps.CageCodeIn = pt.CageCodeIn		
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = pt.AgentCodeIn
		WHERE (
		(pt.RecStatus = 'A' AND pt.PitDate <= @sPitDate) -- 重在場 --added on 28/5/2019
		OR (pt.RecStatus = 'T' AND 
			--((pt.CheckOutDT >= sps.StartDT AND pt.CheckOutDT <= sps.EndDT) -- 當日離場
			--OR (pt.CheckInDT <= sps.StartDT AND pt.CheckOutDT > sps.EndDT) -- 已離場 + 當日在場
			--OR (pt.CheckInDT >= sps.StartDT AND pt.CheckInDT <= sps.EndDT) -- 已離場 + 當日入場
			--	)
			(pt.PitDate <= @sPitDate AND  pt.CheckOutPitDate >=  @sPitDate) --已離場(包括當日離場,當日在場,當日入場) --added on 27/5/2019
			)
		)	

	--INSERT INTO #sPitTran
	--(	RowID,
	--    CompNo,
	--    RecStatus,
	--    CurrCode
	--)
	--SELECT
	--	pt.RowID, 
	--	pt.CompNo,
	--	pt.RecStatus,
	--	pt.CurrCode
	--FROM dbo.PitTran pt
	--INNER JOIN #sPitShift sps 
	--	ON sps.CompNo = pt.CompNo
	--	AND sps.CageCodeIn = pt.CageCodeIn
	--WHERE (
	--		(pt.RecStatus = 'A' AND pt.PitDate <= @sPitDate) -- 重在場 --added on 28/5/2019
	--		OR (pt.RecStatus = 'T' AND 
	--			--((pt.CheckOutDT >= sps.StartDT AND pt.CheckOutDT <= sps.EndDT) -- 當日離場
	--			--OR (pt.CheckInDT <= sps.StartDT AND pt.CheckOutDT > sps.EndDT) -- 已離場 + 當日在場
	--			--OR (pt.CheckInDT >= sps.StartDT AND pt.CheckInDT <= sps.EndDT) -- 已離場 + 當日入場
	--			--	)
	--			(pt.PitDate <= @sPitDate AND  pt.CheckOutPitDate >=  @sPitDate) --已離場(包括當日離場,當日在場,當日入場) --added on 27/5/2019
	--			)
	--		)	

	--INSERT INTO #sCustomerNum
	--(
	--    CompNo,
	--    TotalCust,
	--    PresentCust,
	--    LeftCust
	--)
	--SELECT 
	--	spt.CompNo, 
	--	COUNT(spt.RecStatus) AS TotalCust,
	--	SUM(CASE WHEN spt.RecStatus = 'A' THEN 1 ELSE 0 END) AS PresentCust,
	--	SUM(CASE WHEN spt.RecStatus = 'T' THEN 1 ELSE 0 END) AS LeftCust
	--FROM #sPitTran spt	
	--GROUP BY spt.CompNo

	--;WITH cteTmpPitTranRoll AS (
	--	SELECT 
	--		ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID, ptr.PitDate ORDER BY ptr.CrtTimestamp DESC) AS RowNum, 
	--		ptr.PitTranRID, 
	--		pt.CompNo, 		
	--		ptr.PitDate, 		
	--		pt.CurrCode, 
	--		ptr.WinLoss 
	--	FROM PitTranRoll ptr
	--	INNER JOIN #sPitTran pt
	--		ON pt.RowID = ptr.PitTranRID
	--	WHERE 
	--		ptr.PitDate = @sPitDate
	--)	
	--INSERT INTO #sWinLoss
	--(
	--    CompNo,
	--    PitTranRID,
	--    WinLoss,
	--    CurrCode
	--)
	


	--;WITH cteWinLossDetail AS (
	--	SELECT 
	--		swl.CompNo,
	--		swl.CurrCode,
	--		SUM(swl.WinLoss) AS TotalWinLoss ,
	--		SUM(CASE WHEN swl.WinLoss > 0 THEN swl.WinLoss ELSE 0 END) AS Win,
	--		SUM(CASE WHEN swl.WinLoss <= 0 THEN swl.WinLoss ELSE 0 END) AS Loss		
	--	FROM #sWinLoss swl
	--	GROUP BY 
	--		swl.CompNo,
	--		swl.CurrCode
	--)
	SELECT 
		DISTINCT
        scn.TotalCust,
        scn.PresentCust,
        scn.LeftCust,
        ISNULL(cwd.CurrCode, '') AS CurrCode,
		ISNULL(cwd.TotalWinLoss, 0) AS TotalWinLoss,
		ISNULL(cwd.Win, 0) AS Win,
		ISNULL(cwd.Loss, 0) AS Loss,
		@sPitDate AS PitDate
	FROM (
		SELECT 
			spt.CompNo, 
			COUNT(spt.RecStatus) AS TotalCust,
			SUM(CASE WHEN spt.RecStatus = 'A' THEN 1 ELSE 0 END) AS PresentCust,
			SUM(CASE WHEN spt.RecStatus = 'T' THEN 1 ELSE 0 END) AS LeftCust
		FROM (
			SELECT
				pt.RowID, 
				pt.CompNo,
				pt.RecStatus,
				pt.CurrCode
			FROM @sPitTranList pt
			--INNER JOIN @sPitShift sps 
			--	ON sps.CompNo = pt.CompNo
			--	AND sps.CageCodeIn = pt.CageCodeIn
			--WHERE (
			--		(pt.RecStatus = 'A' AND pt.PitDate <= @sPitDate) -- 重在場 --added on 28/5/2019
			--		OR (pt.RecStatus = 'T' AND 
			--			--((pt.CheckOutDT >= sps.StartDT AND pt.CheckOutDT <= sps.EndDT) -- 當日離場
			--			--OR (pt.CheckInDT <= sps.StartDT AND pt.CheckOutDT > sps.EndDT) -- 已離場 + 當日在場
			--			--OR (pt.CheckInDT >= sps.StartDT AND pt.CheckInDT <= sps.EndDT) -- 已離場 + 當日入場
			--			--	)
			--			(pt.PitDate <= @sPitDate AND  pt.CheckOutPitDate >=  @sPitDate) --已離場(包括當日離場,當日在場,當日入場) --added on 27/5/2019
			--			)
			--		)
		) spt	
		GROUP BY spt.CompNo
	) scn
	LEFT JOIN (
	SELECT 
		swl.CompNo,
		swl.CurrCode,
		SUM(swl.WinLoss) AS TotalWinLoss ,
		SUM(CASE WHEN swl.WinLoss > 0 THEN swl.WinLoss ELSE 0 END) AS Win,
		SUM(CASE WHEN swl.WinLoss <= 0 THEN swl.WinLoss ELSE 0 END) AS Loss		
	FROM (
	SELECT 
		ptr.CompNo,
        ptr.PitTranRID,
        ptr.WinLoss,
        ptr.CurrCode        
	FROM (
		SELECT 
			ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID, ptr.PitDate ORDER BY ptr.CrtTimestamp DESC) AS RowNum, 
			ptr.PitTranRID, 
			pt.CompNo, 		
			ptr.PitDate, 		
			pt.CurrCode, 
			ptr.WinLoss 
		FROM PitTranRoll ptr
		INNER JOIN (
			SELECT
				pt.RowID, 
				pt.CompNo,
				pt.RecStatus,
				pt.CurrCode
			FROM @sPitTranList pt
			--INNER JOIN @sPitShift sps 
			--	ON sps.CompNo = pt.CompNo
			--	AND sps.CageCodeIn = pt.CageCodeIn
			--WHERE (
			--		(pt.RecStatus = 'A' AND pt.PitDate <= @sPitDate) -- 重在場 --added on 28/5/2019
			--		OR (pt.RecStatus = 'T' AND 
			--			--((pt.CheckOutDT >= sps.StartDT AND pt.CheckOutDT <= sps.EndDT) -- 當日離場
			--			--OR (pt.CheckInDT <= sps.StartDT AND pt.CheckOutDT > sps.EndDT) -- 已離場 + 當日在場
			--			--OR (pt.CheckInDT >= sps.StartDT AND pt.CheckInDT <= sps.EndDT) -- 已離場 + 當日入場
			--			--	)
			--			(pt.PitDate <= @sPitDate AND  pt.CheckOutPitDate >=  @sPitDate) --已離場(包括當日離場,當日在場,當日入場) --added on 27/5/2019
			--			)
			--		)
		) pt
			ON pt.RowID = ptr.PitTranRID
		WHERE 
			ptr.PitDate = @sPitDate) ptr 
		WHERE ptr.RowNum = 1
	) swl
	GROUP BY 
		swl.CompNo,
		swl.CurrCode) cwd 
	ON cwd.CompNo = scn.CompNo

	
	--IF OBJECT_ID('tempdb..#sPitTran') IS NOT NULL 
	--	DROP TABLE #sPitTran

	--IF OBJECT_ID('tempdb..#sWinLoss') IS NOT NULL 
	--	DROP TABLE #sWinLoss

	--IF OBJECT_ID('tempdb..#sCustomerNum') IS NOT NULL 
	--	DROP TABLE #sCustomerNum

	--IF OBJECT_ID('tempdb..#sPitShift') IS NOT NULL 
	--	DROP TABLE #sPitShift

	--IF OBJECT_ID('tempdb..#sPitTranRoll') IS NOT NULL 
	--	DROP TABLE #sPitTranRoll
END











GO
