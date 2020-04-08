SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE VIEW [test].[vwCapitalTranFreezeDtl]
AS
SELECT 
RowID
,wAgentCodeIn
,wIOUAgentCodeIn
,wIOURid
,wIOUType
,wIOURefNo
,wStartDate
,wFreezeAmt
,wSettleAmt
,wEndDate
,wCurrCode
,wFxRate
,wFreezeAmtHKD
,wSettleAmtHKD
,wOrgDate
,wOrgRowID
FROM eCapitalTranFreezeDtl





GO
