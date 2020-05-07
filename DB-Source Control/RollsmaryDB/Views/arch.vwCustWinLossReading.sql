SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCustWinLossReading]
AS
SELECT
    ecwlr.RowID,
    ecwlr.wCustWinLossTranRID,
    ecwlr.wSeqNo,
    ecwlr.wCurDateTime,
    ecwlr.wTableCodeIn,
    ecwlr.wBanker_NN,
    ecwlr.wBanker_Cash,
    ecwlr.wPlayer_NN,
    ecwlr.wPlayer_Cash,
    ecwlr.wBankerPair_NN,
    ecwlr.wBankerPair_Cash,
    ecwlr.wPlayerPair_NN,
    ecwlr.wPlayerPair_Cash,
    ecwlr.wTie_NN,
    ecwlr.wTie_Cash,
    ecwlr.wIn_NN,
    ecwlr.wIn_Cash,
    ecwlr.wOut_NN,
    ecwlr.wOut_Cash,
    ecwlr.wTableAmt_NN,
    ecwlr.wTableAmt_Cash,
    ecwlr.wWinLoss_NN,
    ecwlr.wWinLoss_Cash,
    ecwlr.wRolling_NN,
    ecwlr.wRolling_Cash,
    ecwlr.wAmtType,
    ecwlr.wIsCapital,
    ecwlr.wStatus,
    ecwlr.wCustWinLossRemarkRID,
    ecwlr.wCustWinLossRemarkVoidRID,
    ecwlr.wFortuneNum,
    ecwlr.wUpdBy,
    ecwlr.wUpdDt
FROM [RollsMary].[dbo].eCustWinLossReading AS ecwlr
WHERE 1 = 0;








GO
