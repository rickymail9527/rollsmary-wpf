SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[CheckCustWinLossSeat_Offline](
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

	 WITH cteAllWriteCustWinLossTran AS (
		SELECT ecwlt.RowID, ecwlt.wCompNo, ecwlt.wCageCodeIn, ecwlt.wRollTranNo, ecwlt.wDate, ecwlt.wCustName, ecwlt.wCapitalRemark, ecwlt.wLeaveRemark, ecwlt.wCustRemark, ecwlt.wLikeRemark,
               ecwlt.wStartTime, ecwlt.wEndTime, ecwlt.wWinLoss, ecwlt.wTableCodeIn, ecwlt.wRealStartTime, ecwlt.wRealEndTime, ecwlt.wStatus, ecwlt.wRemark, ecwlt.wUpdBy, ecwlt.wUpdDt,
               ecwlt.wCapitalAmt, ecwlt.wCustomerRid, ecwlt.wRollingAmt, ecwlt.wBatchNo, ecwlt.wCurrCode, ecwlt.wFxRate, ecwlt.wOperateType, ecwlt.wPlayType, ecwlt.wRouteUsrID, ecwlt.wRouteSessionID,
               ecwlt.wAgentType, ecwlt.wRelateCustWLTranRID, ecwlt.wIsShareGame, ecwlt.wIsGambleTableUp, ecwlt.wGambleTableUpAmt, ecwlt.wPotentialSMS, ecwlt.wSeatType, ecwlt.wOccupiedTable, ecwlt.wGunterLogin,
               ecwlt.wGunterPassword, ecwlt.wSMSRemark, ecwlt.wShowSMSRemark, ecwlt.wMDAgentType, ecwlt.wOpenSMSStatus, ecwlt.wGuid
		FROM RollsMary_Offline.dbo.eCustWinLossTran ecwlt
	 ), cteAllReadCustWinLossTran AS (
		SELECT ecwlt.RowID, ecwlt.wCompNo, ecwlt.wCageCodeIn, ecwlt.wRollTranNo, ecwlt.wDate, ecwlt.wCustName, ecwlt.wCapitalRemark, ecwlt.wLeaveRemark, ecwlt.wCustRemark, ecwlt.wLikeRemark,
               ecwlt.wStartTime, ecwlt.wEndTime, ecwlt.wWinLoss, ecwlt.wTableCodeIn, ecwlt.wRealStartTime, ecwlt.wRealEndTime, ecwlt.wStatus, ecwlt.wRemark, ecwlt.wUpdBy, ecwlt.wUpdDt,
               ecwlt.wCapitalAmt, ecwlt.wCustomerRid, ecwlt.wRollingAmt, ecwlt.wBatchNo, ecwlt.wCurrCode, ecwlt.wFxRate, ecwlt.wOperateType, ecwlt.wPlayType, ecwlt.wRouteUsrID, ecwlt.wRouteSessionID,
               ecwlt.wAgentType, ecwlt.wRelateCustWLTranRID, ecwlt.wIsShareGame, ecwlt.wIsGambleTableUp, ecwlt.wGambleTableUpAmt, ecwlt.wPotentialSMS, ecwlt.wSeatType, ecwlt.wOccupiedTable, ecwlt.wGunterLogin,
               ecwlt.wGunterPassword, ecwlt.wSMSRemark, ecwlt.wShowSMSRemark, ecwlt.wMDAgentType, ecwlt.wOpenSMSStatus, ecwlt.wGuid
		FROM RollsMary.dbo.eCustWinLossTran ecwlt
		LEFT JOIN cteAllWriteCustWinLossTran wcwlt ON wcwlt.RowID = ecwlt.RowID
		WHERE wcwlt.RowID IS NULL
	 ), cteAllCustWinLossTran AS (
		SELECT * FROM cteAllWriteCustWinLossTran
		UNION ALL
		SELECT * FROM cteAllReadCustWinLossTran
	 ), cteAllCustWinLossDtl AS (
		SELECT RowID, wCustWinLossTranRID, wTableCodeIn, wSeatID, wCapital, wWinLoss, wRolling, wUpdBy, wUpdDt FROM RollsMary_Offline.dbo.eCustWinLossDtl
		UNION ALL
		SELECT RowID, wCustWinLossTranRID, wTableCodeIn, wSeatID, wCapital, wWinLoss, wRolling, wUpdBy, wUpdDt FROM RollsMary.dbo.eCustWinLossDtl
	 )
	 SELECT 
		ecwlt.wCustName, 
		ecwlt.wRollTranNo, 
		ecwlt.wTableCodeIn, 
		ecwlt.wSeatType, 
		ecwld.wSeatID 
	FROM cteAllCustWinLossTran ecwlt
	INNER JOIN cteAllCustWinLossDtl ecwld
		ON ecwld.wCustWinLossTranRID = ecwlt.RowID
	WHERE 
		ecwlt.RowID != @pCustWinLossRowID
		AND ecwlt.wSeatType = @pSeatType
		AND ecwlt.wTableCodeIn = @pTableCodeIn
		AND ecwld.wSeatID = @pSeatID
		AND ecwlt.wStatus = 'O'
END
GO
