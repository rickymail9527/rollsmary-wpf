SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustWinLossReading]
/*
	版面：IPAD抄錶
	Remark: 抄錶下面的庄、閒等List
	
	EXEC [spq].[GetCustWinLossReading] 1
*/
	@pCustWinLossTranRID	BIGINT
AS
    SET NOCOUNT ON;
	
	;WITH cteAllCustWinLossReading AS (
		SELECT RowID, wCustWinLossTranRID, wSeqNo, wCurDateTime, wTableCodeIn, wBanker_NN, wBanker_Cash, wPlayer_NN, wPlayer_Cash, 
		wBankerPair_NN, wBankerPair_Cash, wPlayerPair_NN, wPlayerPair_Cash, wTie_NN, wTie_Cash, wIn_NN, wIn_Cash, wOut_NN, wOut_Cash, 
		wTableAmt_NN, wTableAmt_Cash, wWinLoss_NN, wWinLoss_Cash, wRolling_NN, wRolling_Cash, wIsCapital, wCustWinLossRemarkRID,
		wUpdBy, wUpdDt, wCustWinLossRemarkVoidRID, wFortuneNum, wAmtType, wStatus
		FROM dbo.eCustWinLossReading AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCustWinLossTranRID, wSeqNo, wCurDateTime, wTableCodeIn, wBanker_NN, wBanker_Cash, wPlayer_NN, wPlayer_Cash, 
		wBankerPair_NN, wBankerPair_Cash, wPlayerPair_NN, wPlayerPair_Cash, wTie_NN, wTie_Cash, wIn_NN, wIn_Cash, wOut_NN, wOut_Cash, 
		wTableAmt_NN, wTableAmt_Cash, wWinLoss_NN, wWinLoss_Cash, wRolling_NN, wRolling_Cash, wIsCapital, wCustWinLossRemarkRID,
		wUpdBy, wUpdDt, wCustWinLossRemarkVoidRID, wFortuneNum, wAmtType, wStatus 
		FROM arch.vwCustWinLossReading AS vct WITH (nolock)
	)
	SELECT 
		ecwldr.RowID, 
		wCustWinLossTranRID, 
		wSeqNo, 
		wCurDateTime, 
		ecwldr.wTableCodeIn, 
		wBanker_NN, 
		wBanker_Cash, 
		wPlayer_NN, 
		wPlayer_Cash, 
		wBankerPair_NN, 
		wBankerPair_Cash, 
		wPlayerPair_NN, 
		wPlayerPair_Cash, 
		wTie_NN, 
		wTie_Cash, 
		wIn_NN, 
		wIn_Cash, 
		wOut_NN, 
		wOut_Cash, 
		wTableAmt_NN, 
		wTableAmt_Cash, 
		wWinLoss_NN, 
		wWinLoss_Cash, 
		wRolling_NN, 
		wRolling_Cash, 
		wIsCapital, 
		wCustWinLossRemarkRID, 
		ecwldr.wUpdBy, 
		ecwldr.wUpdDt,
		d.wTableCName AS wTableName,
		d.wRoomCName,
		wCustWinLossRemarkVoidRID,
		wFortuneNum,
		ecwldr.wAmtType,
		ecwldr.wStatus
	FROM cteAllCustWinLossReading ecwldr
		 LEFT OUTER JOIN dbo.mTable AS d WITH (NOLOCK)
		ON d.wTableCodeIn = ecwldr.wTableCodeIn
	WHERE ecwldr.wCustWinLossTranRID = @pCustWinLossTranRID AND ecwldr.wStatus = 'A';

RETURN 0

GO
