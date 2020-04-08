SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROC [spq].[GetPokerCompanyLst]
/*
  獲取玩poker的場的公司
*/
AS
BEGIN
SET NOCOUNT ON;
	SELECT mt.RowID, mt.wCompNo, mt.wCageCodeIn, mt.wTableCodeIn, mt.wRoomCName, mt.wRoomEName, mt.wTableCName, mt.wTableEName, mt.wRemark, mt.wStatus, mt.wUpdBy, mt.wUpdDt, mt.wGameRid
	FROM RollsMary.dbo.mTable AS mt
	INNER JOIN RollsMary.dbo.mLookUp AS mlu
		ON mlu.wSeqNo = mt.wGameRid
		   AND mlu.wType = 'GAMETYPE'
	WHERE mlu.wCode = 'POKER' AND mt.wStatus = 'O';
END
GO
