SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROC [spq].[GetAgentCurrentPointAndCommByAgentList](
/*
OP#28674 用於CRM酒店訂房管理, 取得現時示積分與佣金(港幣)  1. 顯示共通積分 (港幣顯示,單位為萬) 2. 顯示永利積分 (港幣顯示,單位為萬) 3. 顯示傭金 (港幣顯示,單位為萬)

2019-05-24 未完成, 現時從dbo.eAgentCommDrinkDtl取,數據不準, 另外還未轉匯率HKD

exec [spq].[GetAgentCurrentPointAndCommByAgentList] '<DataSet><Record wAgentCodeIn="1000010378" /><Record wAgentCodeIn="1000010601" /></DataSet>'
*/

   @pXML XML --戶口列表, 一次可以取多個
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sYearMth VARCHAR(6) = '',
			@sNow DATETIME2 = dbo.fnUTC8Now(),
			@sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchAgentCommDrinkDtl VARCHAR(1),
			@sUseArchRollTran VARCHAR(1);

	DECLARE @sDataSet_AgentList TABLE(
				wRowNum  BIGINT IDENTITY(1, 1) PRIMARY KEY,
				wAgentCodeIn VARCHAR(14)
	)       
	INSERT INTO @sDataSet_AgentList(wAgentCodeIn)
	SELECT  wAgentCodeIn = T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)')
	FROM @pXML.nodes('/DataSet/Record') T (tmp)

	 SELECT @sYearMth = msp.wYear + msp.wMonth
       FROM dbo.mSettlePeriod msp WITH(NOLOCK)
       WHERE msp.wCompNo = 95 AND @sNow BETWEEN msp.wStartDateTime AND msp.wEndDateTime

	IF ISNULL(@sYearMth,'') = ''
	BEGIN
		SELECT @sYearMth = CONVERT(VARCHAR(6),@sNow,112);
	END

	SET @sTable = 'eAgentCommDrinkDtl';
	SET @sDateTime = @sYearMth + '01';
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                @pDateTime = @sDateTime,	 -- varchar(20)
						@pUseArch = @sUseArchAgentCommDrinkDtl OUTPUT;	--varchar(1)

	SET @sTable = 'eRollTran';
	SET @sDateTime = @sYearMth + '01';
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;WITH cteAllAgentCommDrinkDtl AS (
	   SELECT 
		  eacdd.wCurr,
		  eacdd.wCommOrg,
		  eacdd.wDrinkShareOrg,
		  eacdd.wDrinkNonShareOrg,
		  eacdd.wYearMth,
		  eacdd.wAgentCodeIn
	   FROM dbo.eAgentCommDrinkDtl AS eacdd INNER
	   JOIN  @sDataSet_AgentList al ON al.wAgentCodeIn = eacdd.wAgentCodeIn
	   WHERE eacdd.wYearMth = @sYearMth
	
	   UNION ALL
	   SELECT  
		  vacdd.wCurr,
		  vacdd.wCommOrg,
		  vacdd.wDrinkShareOrg,
		  vacdd.wDrinkNonShareOrg,
		  vacdd.wYearMth,
		  vacdd.wAgentCodeIn
	   FROM arch.vwAgentCommDrinkDtl AS vacdd
	   INNER JOIN  @sDataSet_AgentList al ON al.wAgentCodeIn = vacdd.wAgentCodeIn
	   WHERE @sUseArchAgentCommDrinkDtl = 'Y'
	   		AND vacdd.wYearMth = @sYearMth

	),
	cteAgentCommDrinkDtl
	AS (
		SELECT 	eacdd.wAgentCodeIn,eacdd.wYearMth,
			--SUM(ISNULL(eacdd.wCommOrg, 0))  AS wTotCommHKD, --要轉爲HKD
			--SUM(ISNULL(eacdd.wDrinkShareOrg, 0)) AS wTotSharePointHKD, --要轉爲HKD
			--SUM(ISNULL(eacdd.wDrinkNonShareOrg, 0)) AS wTotWynnPointHKD,  --要轉爲HKD
			SUM(CASE eacdd.wCurr WHEN 'HKD' THEN ISNULL(eacdd.wCommOrg, 0) ELSE ISNULL(eacdd.wCommOrg, 0) * ISNULL(ISNULL(cp1.wFxRate,cp2.wFxRate),1) END)  AS wTotCommHKD, 
			SUM(CASE eacdd.wCurr WHEN 'HKD' THEN ISNULL(eacdd.wDrinkShareOrg, 0) ELSE ISNULL(eacdd.wDrinkShareOrg, 0) * ISNULL(ISNULL(cp1.wFxRate,cp2.wFxRate),1) END) AS wTotSharePointHKD,
			SUM(CASE eacdd.wCurr WHEN 'HKD' THEN ISNULL(eacdd.wDrinkNonShareOrg, 0) ELSE ISNULL(eacdd.wDrinkNonShareOrg, 0) * ISNULL(ISNULL(cp1.wFxRate,cp2.wFxRate),1) END) AS wTotWynnPointHKD  
		FROM cteAllAgentCommDrinkDtl eacdd
		LEFT JOIN (
			SELECT cs.wCurrCode,cs.wFxRate,cs.wFxRateDivide,cs.wToCurrCode
			FROM mCurrencyPeriod cs
			INNER JOIN (
				SELECT wCurrCode,wToCurrCode,Max(wDate) AS wDate 
				FROM mCurrencyPeriod
				WHERE wType = 'DATE' AND wDate <= @sNow
				GROUP BY wCurrCode,wToCurrCode
			) cp ON cp.wCurrCode = cs.wCurrCode AND cp.wToCurrCode = cs.wToCurrCode AND cp.wDate = cs.wDate
			WHERE cs.wType = 'DATE'
		) cp1 ON cp1.wCurrCode = eacdd.wCurr AND cp1.wToCurrCode = 'HKD' 
		LEFT JOIN(
		SELECT cs.wCurrCode, cs.wFxRate, cs.wFxRateDivide, cs.wToCurrCode
			FROM mCurrencyPeriod cs
			INNER JOIN (
			Select wCurrCode, wToCurrCode, Max(wYearMth) as wYearMth
			From mCurrencyPeriod 
			Where wYearMth <= @sYearMth AND wType != 'DATE' Group by wCurrCode, wToCurrCode
          ) cp ON cp.wCurrCode=cs.wCurrCode And cp.wToCurrCode=cs.wToCurrCode And cp.wYearMth=cs.wYearMth AND cs.wType != 'DATE'
		) cp2 ON cp2.wCurrCode = eacdd.wCurr AND cp2.wToCurrCode = 'HKD' 
		GROUP BY eacdd.wAgentCodeIn,eacdd.wYearMth
		)
	SELECT al.wAgentCodeIn, @sYearMth AS YearMth,ISNULL(acdd.wTotSharePointHKD,0) AS wTotSharePointHKD ,
			ISNULL(acdd.wTotWynnPointHKD,0) AS wTotWynnPointHKD,ISNULL(acdd.wTotCommHKD,0) AS wTotCommHKD
		FROM @sDataSet_AgentList al LEFT JOIN	
			cteAgentCommDrinkDtl acdd ON al.wAgentCodeIn = acdd.wAgentCodeIn;



/*
DECLARE
        @sYearMth VARCHAR(6) = CONVERT(VARCHAR(6),YEAR(GETDATE()) * 100 + MONTH(GETDATE()));

DECLARE @vDataSet_TemDataForSet TABLE(
			wRowNum  BIGINT IDENTITY(1, 1) PRIMARY KEY,
			wAgentCodeIn VARCHAR(14)
)       
INSERT INTO @vDataSet_TemDataForSet(wAgentCodeIn)
SELECT  wAgentCodeIn = T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)')
FROM @pXML.nodes('/DataSet/Record') T (tmp)

;WITH ctePointSum AS (
	SELECT  ebt.wAgentCodeIn, ebt.wCurrCode,SUM(ISNULL(ebt.wInAmt,0) - ISNULL(ebt.wTotSetAmt,0)) AS Point,CASE WHEN ebt.wPointType = 'WYNN_POINT' THEN N'永利(通用)' WHEN ebt.wPointType = 'WYNN_NONSHARE_POINT' THEN N'永利(不通用)' ELSE N'通用' END AS wDrinkGrpStr
	FROM  [RollsMary].dbo.eBFTran ebt   
	INNER JOIN [RollsMary].dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ebt.wPeriodCodeIn_Process
	WHERE ebt.wActionType = ''AND ebt.wItemGrp = 'DRINK' AND ebt.wStatus = 'O' 
	      AND msp.wYear + msp.wMonth <= @sYearMth
		  AND ebt.wExpirePeriod >= @sYearMth
    GROUP BY ebt.wAgentCodeIn,ebt.wCurrCode,CASE WHEN ebt.wPointType = 'WYNN_POINT' THEN N'永利(通用)' WHEN ebt.wPointType = 'WYNN_NONSHARE_POINT' THEN N'永利(不通用)' ELSE N'通用' END
)
SELECT  ds.wAgentCodeIn,ebt.wCurrCode,
CASE ISNULL(ebt.wDrinkGrpStr,'') WHEN  N'永利(通用)' THEN ISNULL(ebt.Point,0)/10000 ELSE 0 END AS wWynnSharePoint,
CASE ISNULL(ebt.wDrinkGrpStr,'') WHEN  N'永利(不通用)' THEN ISNULL(ebt.Point,0)/10000 ELSE 0 END AS wWynnNoSharePoint,
CASE WHEN ISNULL(ebt.wDrinkGrpStr,'') <> N'永利(通用)' AND ISNULL(ebt.wDrinkGrpStr,'') <> N'永利(不通用)' THEN ISNULL(ebt.Point,0)/10000  ELSE 0 END AS wSharePoint,
0 AS wCommAmt
FROM @vDataSet_TemDataForSet ds
LEFT JOIN ctePointSum ebt ON ds.wAgentCodeIn = ebt.wAgentCodeIn 
*/
END

--select * from  [RollsMary].dbo.eBFTran where wStatus = 'O' 


GO
