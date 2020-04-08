SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetAgentPoint](
-- exec spq.GetAgentPoint '<DataSet><Record wAgentCodeIn="1000010378" /><Record wAgentCodeIn="1000010601" /></DataSet>'
   @pXML XML 
)
AS
BEGIN
SET NOCOUNT ON;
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
0.0 AS wCommAmt
FROM @vDataSet_TemDataForSet ds
LEFT JOIN ctePointSum ebt ON ds.wAgentCodeIn = ebt.wAgentCodeIn 
END
GO
