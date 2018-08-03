SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE  [spq].[GetAgentCreditPreset_AgentCodeIn] 	
	/*
		exec [spq].[GetAgentCreditPreset_AgentCodeIn] ''
	*/

	@pAgentCodeIn	VARCHAR(14)
AS
BEGIN
	SET NOCOUNT ON;

	-- DBML
	--DECLARE @rtn TABLE (
	--	RowID					BIGINT,		
	--	wAgentCodeIn			VARCHAR(14),
	--	wCurrCode				VARCHAR(3),
	--	wStatus					CHAR(1),
	--	wCreditStartDate		DATETIME2(7),
	--	wCreditEndDate			DATETIME2(7),
	--	wRemark					NVARCHAR(50),
	--	wCreditCapitalAmt		NUMERIC(18,4)
	--)
	--SELECT * FROM @rtn r RETURN;


	CREATE TABLE #sTmpCreditTranPreset (
		wRowOrder				INT,
		RowID					BIGINT,		
		wAgentCodeIn			VARCHAR(14),
		wCurrCode				VARCHAR(3),
		wStatus					CHAR(1),
		wCreditStartDate		DATETIME2(7),
		wCreditEndDate			DATETIME2(7),
		wRemark					NVARCHAR(50),
		wCreditCapitalAmt		NUMERIC(18,4)
	)

	CREATE TABLE #sCreditTranPresetLst (
		wRowOrder				INT,
		RowID					BIGINT,		
		wAgentCodeIn			VARCHAR(14),
		wCurrCode				VARCHAR(3),
		wStatus					CHAR(1),
		wCreditStartDate		DATETIME2(7),
		wCreditEndDate			DATETIME2(7),
		wRemark					NVARCHAR(50),
		wCreditCapitalAmt		NUMERIC(18,4)
	)

	Declare @FromDate Datetime;
	Declare @ToDate	Datetime;
	Set @FromDate = DATEADD(mm, DATEDIFF(mm, 0, DATEADD(MONTH, -3, GETDATE())), 0);
	Set @ToDate = GETDATE();

	INSERT INTO #sTmpCreditTranPreset ( wRowOrder, RowID, wAgentCodeIn, wCurrCode, wStatus, wCreditStartDate, wCreditEndDate, wRemark, wCreditCapitalAmt )
	SELECT 
		ROW_NUMBER() OVER (PARTITION BY ectp.wAgentCodeIn, ectp.wCurrCode ORDER BY ectp.wCreditStartDate DESC) AS wRowOrder, 
		ectp.RowID, 
		ectp.wAgentCodeIn, 
		ectp.wCurrCode, 
		ectp.wStatus, 
		ectp.wCreditStartDate,
		ectp.wCreditEndDate, 
		'',
		ectp.wCreditCapitalAmt 
	FROM dbo.eCreditTranPreset ectp
	WHERE 
		(ectp.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
		AND ectp.wCreditTranRefRID IS NOT NULL
	
	-- 拎最新果1條
	INSERT INTO #sCreditTranPresetLst ( wRowOrder, RowID, wAgentCodeIn, wCurrCode, wStatus, wCreditStartDate, wCreditEndDate, wRemark, wCreditCapitalAmt )
	SELECT stctp.wRowOrder, stctp.RowID, stctp.wAgentCodeIn, stctp.wCurrCode, stctp.wStatus, stctp.wCreditStartDate,
			stctp.wCreditEndDate, stctp.wRemark, stctp.wCreditCapitalAmt 
	FROM #sTmpCreditTranPreset stctp
	WHERE 
		stctp.wRowOrder = 1

	-- 取當中最後3個月的變化部份記錄
	;WITH cteEndDateLst AS (
		SELECT 
			stctp.wAgentCodeIn, 
			stctp.wCurrCode, 
			DATEADD(mm, DATEDIFF(mm, 0, DATEADD(MONTH, -3, stctp.wCreditStartDate)), 0) AS wEndDate 
		FROM #sTmpCreditTranPreset stctp
		WHERE stctp.wRowOrder = 2
	)
	INSERT INTO #sCreditTranPresetLst ( wRowOrder, RowID, wAgentCodeIn, wCurrCode, wStatus, wCreditStartDate, wCreditEndDate, wRemark, wCreditCapitalAmt )
	SELECT stctp.wRowOrder, stctp.RowID, stctp.wAgentCodeIn, stctp.wCurrCode, stctp.wStatus, stctp.wCreditStartDate,
			stctp.wCreditEndDate, stctp.wRemark, stctp.wCreditCapitalAmt 
	FROM #sTmpCreditTranPreset stctp
	INNER JOIN cteEndDateLst ce
		ON ce.wAgentCodeIn = stctp.wAgentCodeIn
		AND ce.wCurrCode = stctp.wCurrCode
	WHERE
		stctp.wRowOrder != 1
		AND stctp.wCreditStartDate >= ce.wEndDate

	-- 第1條
	;WITH cteFirstCredit AS (
		SELECT 
			stct.wAgentCodeIn, 
			stct.wCurrCode, 
			MAX(stct.wRowOrder) AS wFirstCreditOrder
		FROM #sTmpCreditTranPreset stct
		WHERE stct.wRowOrder != 1
		GROUP BY stct.wAgentCodeIn, stct.wCurrCode
	)
	INSERT INTO #sCreditTranPresetLst ( wRowOrder, RowID, wAgentCodeIn, wCurrCode, wStatus, wCreditStartDate, wCreditEndDate, wRemark, wCreditCapitalAmt )
	SELECT stctp.wRowOrder, stctp.RowID, stctp.wAgentCodeIn, stctp.wCurrCode, stctp.wStatus, stctp.wCreditStartDate,
			stctp.wCreditEndDate, stctp.wRemark, stctp.wCreditCapitalAmt 
	FROM #sTmpCreditTranPreset stctp
	INNER JOIN cteFirstCredit cf
		ON cf.wAgentCodeIn = stctp.wAgentCodeIn
		AND cf.wCurrCode = stctp.wCurrCode
		AND cf.wFirstCreditOrder = stctp.wRowOrder
	LEFT JOIN #sCreditTranPresetLst sctpl
		ON sctpl.RowID = stctp.RowID
	WHERE 
		sctpl.RowID IS NULL



	SELECT 
		ectp.RowID,
		ectp.wAgentCodeIn,
		ectp.wCurrCode,
		ectp.wStatus,
		ectp.wCreditStartDate,
		ectp.wCreditEndDate,
		N'U可簽額' AS wRemark,
		ectp.wCreditCapitalAmt
	FROM
		#sCreditTranPresetLst ectp 	
	ORDER BY 
		ectp.wAgentCodeIn, ectp.wCurrCode, ectp.wCreditStartDate desc
		
	IF OBJECT_ID('tempdb..#sTmpCreditTranPreset') IS NOT NULL
		DROP TABLE #sTmpCreditTranPreset
	IF OBJECT_ID('tempdb..#sCreditTranPresetLst') IS NOT NULL
		DROP TABLE #sCreditTranPresetLst
END
GO
