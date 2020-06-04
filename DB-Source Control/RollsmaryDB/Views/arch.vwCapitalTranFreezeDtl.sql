SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCapitalTranFreezeDtl]
AS
SELECT
    ectfd.RowID,
    ectfd.wAgentCodeIn,
    ectfd.wIOUAgentCodeIn,
    ectfd.wIOURid,
    ectfd.wIOUType,
    ectfd.wIOURefNo,
    ectfd.wStartDate,
    ectfd.wFreezeAmt,
    ectfd.wSettleAmt,
    ectfd.wEndDate,
    ectfd.wCurrCode,
    ectfd.wFxRate,
    ectfd.wFreezeAmtHKD,
    ectfd.wSettleAmtHKD,
    ectfd.wOrgDate,
    ectfd.wOrgRowID
FROM [RollsMary].[dbo].eCapitalTranFreezeDtl AS ectfd
WHERE 1 = 0;








GO
