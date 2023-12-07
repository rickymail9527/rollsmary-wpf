SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranCapitalDisplayList]
	/*
		exec [spq].[GetPitTranCapitalDisplayList] 70000000072766
	*/

	@pPitTranRID			BIGINT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	/*
		CAPITAL :
		(計M)								(計C)								(計NN)
		M		- M							C		- C							CH		- 泥
		MM		- MM						WC		- WC
		CMM		- 公司MM						CC		- 卡C
		SM		- 存M						CA		- 現	
		WKM		- 工作碼(M)					CCRD	- 碌卡
											WKC		- 工作碼(卡C)
		
		------------------------------------------------------------------------------------------
		LEAVE :
		唔洗Group

	*/
	-- !!! Return Result !!!
	CREATE TABLE #sCapitalDisplayList (
		RecType				VARCHAR(10),
		DisplayType			CHAR(1),
		PitDate				DATE,
		SeqNo				INT,
		AmtDisplay			NVARCHAR(500)
	)

	CREATE TABLE #sPitCapital (
		PitTranRID			BIGINT,
		RecType				VARCHAR(10),
		Amt_M				NUMERIC(18,4),
		Amt_M_Display		VARCHAR(20),
		Amt_C				NUMERIC(18,4),
		Amt_C_Display		VARCHAR(20),
		Amt_NN				NUMERIC(18,4),
		Amt_NN_Display		VARCHAR(20)
	)

	-- 拎本金
	;WITH cteCapitalAmt AS (
		SELECT 
			ptc.PitTranRID,
			ptc.RecType,
			SUM(CASE WHEN ptc.AmtType IN ('M', 'SM', 'WKM') THEN ptc.Amt ELSE 0 END) / 10000 AS Amt_M,
			SUM(CASE WHEN ptc.AmtType IN ('C', 'WC', 'CC', 'CA', 'CCRD', 'WKC') THEN ptc.Amt ELSE 0 END) / 10000 AS Amt_C,
			SUM(CASE WHEN ptc.AmtType = 'CH' THEN ptc.Amt ELSE 0 END) / 10000 AS Amt_NN
		FROM dbo.PitTranCapital ptc		
		WHERE 
			ptc.PitTranRID = @pPitTranRID
			AND ptc.RecStatus = 'A'
			AND ptc.RecType = 'CAPITAL'
		GROUP BY 
			ptc.PitTranRID,
			ptc.RecType
	)
	INSERT INTO #sPitCapital
	(
	    PitTranRID,
		RecType,
	    Amt_M,
	    Amt_M_Display,
	    Amt_C,
	    Amt_C_Display,
		Amt_NN,
	    Amt_NN_Display
	)
	SELECT 
		cca.PitTranRID,
		RecType,
        cca.Amt_M,
		CASE WHEN cca.Amt_M > 0 THEN CAST(FORMAT(cca.Amt_M , '0.####') AS VARCHAR(10)) + 'M + ' ELSE '' END,
        cca.Amt_C,
		CASE WHEN cca.Amt_C > 0 THEN CAST(FORMAT(cca.Amt_C , '0.####') AS VARCHAR(10)) + 'C + ' ELSE '' END,
		cca.Amt_NN,
		CASE WHEN cca.Amt_NN > 0 THEN CAST(FORMAT(cca.Amt_NN , '0.####') AS VARCHAR(10)) + 'NN + ' ELSE '' END
	FROM cteCapitalAmt cca

	INSERT INTO #sCapitalDisplayList
	(
	    RecType,
	    DisplayType,
	    PitDate,
		SeqNo,
	    AmtDisplay
	)
	SELECT 
        spc.RecType,
		'H',
		NULL,
		0,
		LEFT(Amt_M_Display + spc.Amt_C_Display + spc.Amt_NN_Display, 
		CASE WHEN (LEN(Amt_M_Display + spc.Amt_C_Display + spc.Amt_NN_Display) - 2) > 0 THEN 
			LEN(Amt_M_Display + spc.Amt_C_Display + spc.Amt_NN_Display) - 2 ELSE 0 END)
		AS AmtDisplay
	FROM #sPitCapital spc
		

	-- 詳細
	INSERT INTO #sCapitalDisplayList
	(
	    RecType,
	    DisplayType,
	    PitDate,
		SeqNo,
	    AmtDisplay
	)
	SELECT 		
		ptc.RecType,
		'D',
		ptc.PitDate,
		ptc.SeqNo,
		CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + lui.Title AS AmtDisplay
	FROM dbo.PitTranCapital ptc
	INNER JOIN dbo.LookUpItem lui
		ON lui.RecCode = ptc.AmtType
		AND lui.RecType = 'PIT_CAPITAL_TYPE'
	WHERE 
		ptc.PitTranRID = @pPitTranRID
		AND ptc.RecStatus = 'A'
		AND ptc.RecType = 'CAPITAL'

	INSERT INTO #sCapitalDisplayList
	(
	    RecType,
	    DisplayType,
	    PitDate,
		SeqNo,
	    AmtDisplay
	)
	SELECT 		
		ptc.RecType,
		'D',
		ptc.PitDate,
		ptc.SeqNo,
		ISNULL(lui.Title, '') + CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + lui2.Title AS AmtDisplay
	FROM dbo.PitTranCapital ptc
	LEFT JOIN dbo.LookUpItem lui
		ON lui.RecCode = ptc.LeaveAction
		AND lui.RecType = 'PIT_LEAVE_ACTION'
	INNER JOIN dbo.LookUpItem lui2
		ON lui2.RecCode = ptc.AmtType
		AND lui2.RecType = 'PIT_LEAVE_TYPE'
	WHERE 
		ptc.PitTranRID = @pPitTranRID
		AND ptc.RecStatus = 'A'
		AND ptc.RecType = 'LEAVE'


	INSERT INTO #sCapitalDisplayList
	(
	    RecType,
	    DisplayType,
	    PitDate,
		SeqNo,
	    AmtDisplay
	)
	SELECT 
		scdl.RecType,
		'H',
		NULL,
		0,
		STUFF(
			(SELECT 
				scdl2.AmtDisplay + N' + '
				FROM #sCapitalDisplayList scdl2
				WHERE 
					scdl.RecType = scdl2.RecType
					AND scdl.DisplayType = scdl2.DisplayType
				FOR XML PATH (''))
				, 1, 0, '')  AS CustName_Display
	FROM #sCapitalDisplayList scdl
	WHERE 
		scdl.RecType = 'LEAVE'
		AND scdl.DisplayType = 'D'
		AND SeqNo = 1

	UPDATE scdl SET scdl.AmtDisplay = LEFT(scdl.AmtDisplay, LEN(scdl.AmtDisplay)-1)
	FROM #sCapitalDisplayList scdl
	WHERE 
		scdl.RecType = 'LEAVE'
		AND scdl.DisplayType = 'H'
		AND LEN(scdl.AmtDisplay) > 2

	SELECT 
		scdl.RecType,
        scdl.DisplayType,
        scdl.PitDate,
        scdl.SeqNo,
        scdl.AmtDisplay
	FROM #sCapitalDisplayList scdl
	ORDER BY 
		scdl.RecType, 
		scdl.DisplayType DESC,
		scdl.PitDate,
		scdl.SeqNo
		

	IF OBJECT_ID('tempdb..#sPitCapital') IS NOT NULL 
		DROP TABLE #sPitCapital

	IF OBJECT_ID('tempdb..#sCapitalDisplayList') IS NOT NULL 
		DROP TABLE #sCapitalDisplayList
END




GO
