
CREATE PROCEDURE [spq].[GetCustWinLoss_Related] (
	-- EXEC [spq].[GetCustWinLoss_Related] 10000000020425
	@pRowID BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sRelatedID BIGINT;

	SELECT @sRelatedID = ecwlt2.wRelateCustWLTranRID
	FROM dbo.eCustWinLossTran AS ecwlt2
	WHERE ecwlt2.RowID = @pRowID;

	SELECT ecwlt.RowID,
		   ecwlt.wCompNo,
		   ecwlt.wCageCodeIn,
		   ecwlt.wRollTranNo,
		   ecwlt.wDate,
		   ecwlt.wCustName,
		   ecwlt.wCapitalRemark,
		   ecwlt.wLeaveRemark,
		   ecwlt.wCustRemark,
		   ecwlt.wLikeRemark,
		   ecwlt.wStartTime,
		   ecwlt.wEndTime,
		   ecwlt.wWinLoss,
		   ecwlt.wTableCodeIn,
		   ecwlt.wRealStartTime,
		   ecwlt.wRealEndTime,
		   ecwlt.wStatus,
		   ecwlt.wRemark,
		   ecwlt.wUpdBy,
		   ecwlt.wUpdDt,
		   ecwlt.wCapitalAmt,
		   ecwlt.wCustomerRid,
		   ecwlt.wRollingAmt,
		   ecwlt.wBatchNo,
		   ecwlt.wCurrCode,
		   ecwlt.wFxRate,
		   ecwlt.wOperateType,
		   ecwlt.wPlayType,
		   ecwlt.wRouteUsrID,
		   ecwlt.wRouteSessionID,
		   ecwlt.wAgentType,
		   ecwlt.wRelateCustWLTranRID,
		   ecwlt.wIsShareGame,
		   ecwlt.wIsGambleTableUp,
		   ecwlt.wGambleTableUpAmt,
		   ecwlt.wPotentialSMS,
		   ecwlt.wSeatType,
		   ecwlt.wOccupiedTable,
		   ecwlt.wGunterLogin,
		   ecwlt.wGunterPassword,
		   ecwlt.wSMSRemark,
		   ecwlt.wShowSMSRemark
	FROM dbo.eCustWinLossTran AS ecwlt
	WHERE ecwlt.RowID = @pRowID
		  OR (ecwlt.wRelateCustWLTranRID = @sRelatedID AND ISNULL(@sRelatedID, 0) <> 0)
		  OR (ecwlt.RowID = @sRelatedID AND ISNULL(@sRelatedID, 0) <> 0);

END;