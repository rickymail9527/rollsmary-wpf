SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCreditTranPreset]
AS
SELECT
    ectp.RowID,
    ectp.wCompNo,
    ectp.wAgentCodeIn,
    ectp.wCurrCode,
    ectp.wStatus,
    ectp.wCreditStartDate,
    ectp.wCreditEndDate,
    ectp.wCreditCapitalAmt,
    ectp.wURemark,
    ectp.wCreditCapitalAmt_Org,
    ectp.wURemark_Org,
    ectp.wRemark,
    ectp.wUpdBy,
    ectp.wUpdDt,
    ectp.wAuthBy,
    ectp.wCreditTranRefRID,
    ectp.wCreditPresetEndRID
FROM [RollsMary].[dbo].eCreditTranPreset AS ectp
WHERE 1 = 0;








GO
