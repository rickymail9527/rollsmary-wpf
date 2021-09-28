SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentRelation_CreditControlDisplay]
/*
	Description:
	************
	This SP is used to get related agents of an agent with some creditcontrol info

	Remarks: 
	********
	
	Example Execution:
	******************
	[spq].[GetAgentRelation_CreditControlDisplay] '1000010317', 'N'
	*/
    @pAgentCodeIn VARCHAR(14),
	@pOtherAgent CHAR(1) = 'N'	-- N = 相關戶口 | Y = 其他戶口
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
			@sOtherAgent CHAR(1) = @pOtherAgent,
    		@sNow		DATETIME2,
			@sToday		DATE,
			@sMaxTagDate	DATE;
	    
    SET @sNow = dbo.fnUTC8Now()
	SET @sToday =  CAST(@sNow AS DATE)
	SELECT @sMaxTagDate = MAX(ccts.TagDate) FROM dbo.CreditControlTagSnapshot ccts

	/*
	DECLARE @sResult TABLE
	(
		AgentCodeIn varchar(14),
		AgentCode_Display nvarchar(30),
		Relation		VARCHAR(30),
		CName nvarchar(50),
		LatestContactDT			DATE,
		RecStatus				CHAR(1),			-- 狀態 (個RecStatus 跟返V4 list)
		OverdueHKD				NUMERIC(18,4),		-- 總過期欠款 (萬) (跟返V4 list)
		DayPassed				INT,				-- 最長天期 (跟返V4 list)
		AmountHKD				NUMERIC(18,4),		-- 借貸 (萬) (跟返V4 list)
		CreditAmt				NUMERIC(18,4),		-- 信貸額 (萬)
		HaveSolution			VARCHAR(1)			-- 方案	
	)
	*/



	CREATE TABLE #sExcludeLineGrp (
    	wLineGrp			NVARCHAR(10) PRIMARY KEY
    )

	-- 要包括: Q線16年7月份開始的M單, R線除銀2場館的M單
	INSERT INTO #sExcludeLineGrp(wLineGrp)
	SELECT wLineGrp FROM [dbo].[fnAgentCreditControlUpDownOtherLineList]()

	-- sRelateAgent
	CREATE TABLE #sRelateAgent (
		AgentCodeIn varchar(14),
		AgentCode_Display nvarchar(30),
		Relation	VARCHAR(30),
		CName nvarchar(50)
	)

	-- updated on 30/10/2019
	CREATE TABLE #sCurrRate_CreditAmt
	(
		CurrCode VARCHAR(3)
		,FxRate DECIMAL(18,6)
		,ToCurrCode VARCHAR(3)
	)

	-- added on 27/12/2019 -- 個RecStatus 跟返V4 list
	CREATE TABLE #sCreditControlTagSnapshot (
		TagDate					DATE,
		FunctionFilterRid		BIGINT,
		AgentCodeIn				varchar(14),
		SeqNo					int
	)

	--- mAgentIOU  -> wAmountHKD
	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	);

	--IOU相關用既CurrList
	INSERT INTO #sCurrRate_IOU
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate,
	    RateType
	)	
	SELECT 
		wToCurr AS wCurrCode,
		wCurr AS wToCurrCode,
		1 / ISNULL(wFxRate,1) AS wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())

	-- CreditAmt 相關用既CurrList
	INSERT INTO #sCurrRate_CreditAmt
	(
	    CurrCode,
	    FxRate,
	    ToCurrCode

	)
	SELECT 
	wCurrCode AS CurrCode,
    wFxRate AS FxRate,
    wToCurrCode AS ToCurrCode
	FROM RollsMary.[dbo].[fnGetCurrList_All]('', '', '', '')


	


	-- main Logic here
	;WITH cteAgentRelation AS (
	   SELECT wRelation, wRelateAgentCodeIn, wAgentCodeIn, wStatus FROM RollsMary.dbo.eAgentRelation AS ear WHERE
			ear.wAgentCodeIn = @sAgentCodeIn
		AND
			ear.wStatus = 'A'  
		AND
			((@sOtherAgent = 'N' AND ear.wRelation IN ('AGENT', 'NORELATION'))
			OR
			(@sOtherAgent = 'Y' AND ear.wRelation NOT IN ('AGENT', 'NORELATION')))    
	   UNION ALL
	   SELECT wRelation, wRelateAgentCodeIn, wAgentCodeIn, wStatus FROM RollsMary.arch.vwAgentRelation AS vwar WHERE
			vwar.wAgentCodeIn = @sAgentCodeIn
		AND
			vwar.wStatus = 'A'  
		AND
			((@sOtherAgent = 'N' AND vwar.wRelation IN ('AGENT', 'NORELATION'))
			OR
			(@sOtherAgent = 'Y' AND vwar.wRelation NOT IN ('AGENT', 'NORELATION')))    
	), cteSys_RelateAgent AS(
		SELECT CASE WHEN ag_Relate.wType = 'AUTH' THEN ag_Relate.wUpLvlAgentCodeIn ELSE ag_Relate.wAgentCodeIn END AS wAgentCodeIn
			,ag_Relate.wAgentCode
			,ag_Relate.wAgentCode_Display
			 ,wRelation = 'AGENT'
		FROM RollsMary.dbo.mAgent ag
		INNER JOIN RollsMary.dbo.mAgent ag_Relate
			ON ag.wAgentCodeIn != ag_Relate.wAgentCodeIn
				AND ag.wCName = ag_Relate.wCName
				AND (
					ag.wIDNo = ag_Relate.wIDNo
					OR ag.wBirthDate = ag_Relate.wBirthDate
					)
				AND (ag_Relate.wUpLvlAgentCodeIn != ag.wAgentCodeIn)
		INNER JOIN RollsMary.dbo.mAgent ag_Relate_Agent
			ON ag_Relate.wUpLvlAgentCodeIn = ag_Relate_Agent.wAgentCodeIn 
		WHERE ag.wAgentCodeIn = @sAgentCodeIn
		AND @sOtherAgent = 'N'
		AND ag_Relate.wStatus != 'T'
		--如果唔係AGENT 要CHECK 對應AGENT 係咪停用
		AND (ag_Relate_Agent.wStatus != 'T' OR ag_Relate.wType = 'AGENT')
	), 
	cteSys_RelateAgentWithNames AS (
		-- get the CNames of the AgentCodeIns resulted in cteSys_RelateAgent
		SELECT 
		csra.wAgentCodeIn,
        csra.wAgentCode,
        csra.wAgentCode_Display,
        csra.wRelation,
		ma.wCName
		FROM cteSys_RelateAgent csra
		INNER JOIN 
		Rollsmary.dbo.mAgent ma
		ON csra.wAgentCodeIn = ma.wAgentCodeIn
	),
	
	cteUsr_RelateAgent AS(
		SELECT ag.wAgentCodeIn AS AgentCodeIn
			,ag.wAgentCode AS AgentCode
			,ag.wAgentCode_Display AS AgentCode_Display
			,ar.wRelation AS Relation
			,ag.wCName AS CName
		FROM cteAgentRelation ar
		INNER JOIN RollsMary.dbo.mAgent ag
			ON ar.wRelateAgentCodeIn = ag.wAgentCodeIn
		INNER JOIN RollsMary.dbo.mAgent arag
			ON ar.wAgentCodeIn = arag.wAgentCodeIn
		WHERE
			ag.wStatus != 'T'
		AND
			arag.wStatus != 'T'
		
		UNION ALL
		SELECT 
		crawn.wAgentCodeIn,
        crawn.wAgentCode,
        crawn.wAgentCode_Display,
        crawn.wRelation,
        crawn.wCName
		FROM cteSys_RelateAgentWithNames crawn
	)
	INSERT INTO #sRelateAgent
	(
	    AgentCodeIn,
	    AgentCode_Display,
		Relation,
	    CName
	)
	SELECT 
	cura.AgentCodeIn,
    cura.AgentCode_Display,
    cura.Relation,
    cura.CName
	FROM cteUsr_RelateAgent cura
	GROUP BY cura.AgentCodeIn , cura.AgentCode_Display, cura.Relation ,cura.CName

	
	INSERT INTO #sCreditControlTagSnapshot
	(
	    TagDate,
	    FunctionFilterRid,
	    AgentCodeIn,
		SeqNo
	)	
	SELECT 
		ccs.TagDate ,
		ccs.FunctionFilterRid ,
		ccs.AgentCodeIn,
		ff.SeqNo
	FROM
	#sRelateAgent sra 
	INNER JOIN dbo.CreditControlTagSnapshot ccs
		ON sra.AgentCodeIn = ccs.AgentCodeIn
	INNER JOIN dbo.FunctionFilter ff
		ON ccs.FunctionFilterRid = ff.RowID
	WHERE 
		TagDate = @sMaxTagDate
		AND ff.IsGenTag = 'Y'
	

	-- before result selection
	;WITH cteAllContact AS (
		SELECT 
		ccc.RowID,
		ccc.AgentCodeIn,
		ccc.ContactDate,
		ISNULL(ccs.Solution, N'') AS Solution,
		ccc.NextFollowDate,
		ccc.RecStatus,
		ccc.CrtTimestamp,
		ccc.UpdDT,
		ccc.IOUOutstanding,
		ccc.IOUOverdue,
		ccc.DayPassed,
		ccc.HaveSolution
		FROM SUNERP.dbo.CreditControlContact ccc
		INNER JOIN
			#sRelateAgent sra ON ccc.AgentCodeIn = sra.AgentCodeIn
		LEFT JOIN SUNERP.dbo.CreditControlSolution ccs
			ON ccc.SolutionRID = ccs.RowID AND ccs.RecStatus = 'A'
		WHERE ccc.RecStatus = 'A'

	),
	cteIOUList AS (
		SELECT 
		miou.wAgentCodeIn,
		ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END, 1) AS wAmountHKD,
		CASE WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END ELSE 0 END AS wOverdueHKD,
		CASE WHEN miou.wMType IN ('Y','F')
						  THEN  
								DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
						  ELSE
								DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
						  END AS wDayPassed
		FROM 
		RollsMary.dbo.mAgent ma 
		LEFT JOIN RollsMary.dbo.mAgentIOU miou
			ON miou.wAgentCodeIn = ma.wAgentCodeIn
		INNER JOIN #sRelateAgent sra 
			ON ma.wAgentCodeIn = sra.AgentCodeIn
		LEFT JOIN #sCurrRate_IOU scr 
			ON miou.wCurrCode = scr.CurrCode
		LEFT JOIN #sExcludeLineGrp filLineGrp 
			ON ma.wLineGrp = filLineGrp.wLineGrp
		WHERE 
			miou.wCheckOutDateTime IS NOT NULL
			AND
				(
					(
					ma.wLineGrp = 'Q'
					AND miou.wCurDateTime > CAST('30-JUN-2016' AS DATETIME))
				OR (
					ma.wLineGrp = 'R'
					AND miou.wCompNo != 29)
				OR (filLineGrp.wLineGrp IS NULL And ma.wLineGrp Not In ('Q','R')))
			AND miou.wMType <> 'CH'
	),
	cteIOUALL AS (
		SELECT
		cil.wAgentCodeIn,
		SUM(cil.wAmountHKD) AS wAmountHKD,
		SUM(cil.wOverdueHKD) AS wOverdueHKD,
		MAX(cil.wDayPassed) AS wDayPassed
		FROM cteIOUList cil	
		GROUP BY 
			cil.wAgentCodeIn		
	),
	cteCreditAmt AS (
		SELECT
		sra.AgentCodeIn AS wAgentCodeIn,
		SUM(ect.wCreditAmt * 1/scrca.FxRate) AS CreditAmt,
		SUM((ect.wCreditAmt + ISNULL(ect.wCreditCapitalAmt,0) + ect.wCapitalAmt + ISNULL(ect.wMthInterestAmt, 0) + ISNULL(ect.wMasterCasinoCreditAmt, 0) ) * 1/scrca.FxRate) AS TotalCreditAmt
		FROM  
		RollsMary.dbo.eCreditTran ect
		INNER JOIN #sRelateAgent sra
			ON sra.AgentCodeIn = ect.wAgentCodeIn
		INNER JOIN #sCurrRate_CreditAmt scrca  -- updated on 30/10/2019
			ON scrca.CurrCode = 'HKD'
			AND ect.wCurrCode = scrca.ToCurrCode
		WHERE ect.wStatus = 'O'
		GROUP BY sra.AgentCodeIn

	),
	cteFollowingStatus AS ( --added on 30/10/2019 
		SELECT 
			ccc.AgentCodeIn, 
			CASE WHEN ccc.NextFollowDate > @sToday THEN 'T'
				WHEN CONVERT(DATE, ccc.UpdDT) >= @sToday THEN 'P' 
				ELSE 'W' 
			END AS RecStatus
		FROM #sCreditControlTagSnapshot ccts		
		INNER JOIN dbo.CreditControlContact ccc
			ON ccc.AgentCodeIn = ccts.AgentCodeIn
		WHERE 
			ccc.RecStatus = 'A'
			AND ccts.SeqNo = -1
	)
	SELECT
		sra.AgentCodeIn,
		ISNULL(sra.AgentCode_Display, '') AS AgentCode_Display,
		sra.Relation,
		sra.CName,
		c.ContactDate AS LatestContactDT,
		ISNULL(cfs.RecStatus,'N') AS RecStatus,
		ISNULL(cioua.wOverdueHKD,0) AS OverdueHKD,
		ISNULL(cioua.wDayPassed, 0) AS DayPassed,
		ISNULL(cioua.wAmountHKD, 0) AS AmountHKD,
		ISNULL(cca.TotalCreditAmt, 0) AS CreditAmt, --  呢個係總信貸額, FRONTEND 唔洗改名住  updated on 08/01/2019
		ISNULL(c.HaveSolution,'N') AS HaveSolution -- updated on 19/03/2020
	FROM #sRelateAgent sra 
	LEFT JOIN cteIOUALL cioua
		ON sra.AgentCodeIn = cioua.wAgentCodeIn
	LEFT JOIN 
		cteCreditAmt cca ON sra.AgentCodeIn = cca.wAgentCodeIn
	LEFT JOIN
    	cteAllContact c ON c.AgentCodeIn = sra.AgentCodeIn
	LEFT JOIN
		cteFollowingStatus cfs ON cfs.AgentCodeIn = sra.AgentCodeIn

	ORDER BY
		c.CrtTimestamp DESC,
		sra.AgentCode_Display 

	IF OBJECT_ID('tempdb..#sExcludeLineGrp') IS NOT NULL
		DROP TABLE #sExcludeLineGrp
	IF OBJECT_ID('tempdb..#sRelateAgent') IS NOT NULL
		DROP TABLE #sRelateAgent
	IF OBJECT_ID('tempdb..#sCreditControlTagSnapshot') IS NOT NULL
		DROP TABLE #sCreditControlTagSnapshot
	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
		DROP TABLE #sCurrRate_IOU
	IF OBJECT_ID('tempdb..#sCurrRate_CreditAmt') IS NOT NULL
		DROP TABLE #sCurrRate_CreditAmt

END
GO
