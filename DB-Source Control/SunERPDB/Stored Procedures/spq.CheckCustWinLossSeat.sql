SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[CheckCustWinLossSeat](
	/*
		版面: 場面管理

		EXEC [spq].[CheckCustWinLossSeat] '1000020035', 8, 'SIT', 10000000020201
	*/
    @pTableCodeIn VARCHAR(14),
	@pSeatID INT,
	@pSeatType VARCHAR(5),
	@pCustWinLossRowID BIGINT
)
AS
BEGIN
     SET NOCOUNT ON; 

	 SELECT 
		ecwlt.wCustName, 
		ecwlt.wRollTranNo, 
		ecwlt.wTableCodeIn, 
		ecwlt.wSeatType, 
		ecwld.wSeatID 
	FROM RollsMary.dbo.eCustWinLossTran ecwlt
	INNER JOIN RollsMary.dbo.eCustWinLossDtl ecwld
		ON ecwld.wCustWinLossTranRID = ecwlt.RowID
	WHERE 
		ecwlt.RowID != @pCustWinLossRowID
		AND ecwlt.wSeatType = @pSeatType
		AND ecwlt.wTableCodeIn = @pTableCodeIn
		AND ecwld.wSeatID = @pSeatID
		AND ecwlt.wStatus = 'O'
END
GO
