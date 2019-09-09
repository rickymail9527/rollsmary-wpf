SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [testvipRpt].[vwSettleTranInstant_VIP] AS 
WITH cteCurrencyPeriodToHKD AS (
	SELECT * FROM dbo.mCurrencyPeriod mcp
	where mcp.wType = 'DATE'
	AND mcp.wToCurrCode = 'HKD'
	AND mcp.wDate IS NOT NULL
)
SELECT 
estids.RowID,
estids.wAgentCodeIn AS wAgentCodeIn,
eti.wPaidCompNo AS wCompNo,
eti.wPaidDate AS wDatetime,
estids.wShowType AS wType,
estids.wCurrCode AS wCurrCode,
mcp.wFxRateDivide AS wFxRate,
CONVERT(numeric(18, 4),estids.wComm) AS wAmount,
CONVERT(numeric(18, 4),(estids.wComm * ISNULL(mcp.wFxRateDivide,(SELECT TOP 1 mcp.wFxRateDivide FROM cteCurrencyPeriodToHKD mcp WHERE mcp.wDate < eti.wPaidDate ORDER BY mcp.wDate DESC)))) AS wAmountHKD
FROM 
dbo.eSettleTranInstant eti INNER JOIN 
dbo.eSettleTranInstantDtlSum estids ON eti.wSettleTranNo = estids.wSettleTranNo LEFT JOIN 
cteCurrencyPeriodToHKD mcp ON estids.wCurrCode = mcp.wCurrCode AND mcp.wDate = eti.wPaidDate AND mcp.wCompNo = eti.wPaidCompNo
WHERE estids.wTranType = 'D' AND estids.wType = 'NORMAL' AND eti.wPaidDate IS NOT NULL

GO
