SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBPlayExchangeLog]
AS
SELECT
    ebpel.RowID,
    ebpel.wBPlayRefNo,
    ebpel.wSeqNo,
    ebpel.wTranType,
    ebpel.wAgentCodeIn,
    ebpel.wCashChip,
    ebpel.wRemark,
    ebpel.wAgentCode,
    ebpel.wCName,
    ebpel.wGuidGen,
    ebpel.wGuidVoid,
    ebpel.wStatus,
    ebpel.wCurrCode,
    ebpel.wRequestLog
FROM [RollsMary].[dbo].eBPlayExchangeLog AS ebpel
WHERE 1 = 0;








GO
