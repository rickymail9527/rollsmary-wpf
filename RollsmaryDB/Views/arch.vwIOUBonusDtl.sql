SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwIOUBonusDtl]
AS
SELECT
    eibd.RowID,
    eibd.wCompNo,
    eibd.wRollTranNo,
    eibd.wYearMth_Create,
    eibd.wAgentCodeIn_Gain,
    eibd.wRolling,
    eibd.wComm_Cash,
    eibd.wComm_IOU,
    eibd.wComm_Share,
    eibd.wComm_CIOU,
    eibd.wPartialPercentage,
    eibd.wCommGain_Cash,
    eibd.wCommGain_IOU,
    eibd.wCommGain_Share,
    eibd.wCommGain_CIOU,
    eibd.wYearMth_Complete,
    eibd.wSettleTranNo,
    eibd.wType,
    eibd.wStatus,
    eibd.wUpdBy,
    eibd.wUpdDt,
    eibd.wRollTypeCode,
    eibd.wCurrCode,
    eibd.wFxRate,
    eibd.wFxRateCurrToLocal,
    eibd.wFxRateDivideCurrToLocal,
    eibd.wRollingOrg,
    eibd.wComm_MIOU,
    eibd.wCommGain_MIOU
FROM [RollsMary].[dbo].eIOUBonusDtl AS eibd
WHERE 1 = 0;








GO
