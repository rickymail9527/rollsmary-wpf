CREATE PROCEDURE [spq].[GetCustWinLossReading]
/*
	版面：IPAD抄錶
	Remark: 抄錶下面的庄、閒等List
	
	EXEC [spq].[GetCustWinLossReading] 1
*/
	@pCustWinLossTranRID	BIGINT
AS
    SET NOCOUNT ON;
	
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
	FROM dbo.eCustWinLossReading ecwldr
		 LEFT OUTER JOIN dbo.mTable AS d WITH (NOLOCK)
		ON d.wTableCodeIn = ecwldr.wTableCodeIn
	WHERE ecwldr.wCustWinLossTranRID = @pCustWinLossTranRID AND ecwldr.wStatus = 'A';

RETURN 0

