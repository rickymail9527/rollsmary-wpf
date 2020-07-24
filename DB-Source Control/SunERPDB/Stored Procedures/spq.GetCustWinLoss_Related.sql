SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetCustWinLoss_Related] (
	-- EXEC [spq].[GetCustWinLoss_Related] 10000000020425
	@pRowID BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sRelatedID BIGINT;

	;WITH cteAllCustWinLossTran AS (
		SELECT RowID, wRelateCustWLTranRID FROM RollsMary.dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wRelateCustWLTranRID FROM RollsMary.arch.vwCustWinLossTran AS vcwlt WITH (nolock)
	)
	SELECT @sRelatedID = ecwlt2.wRelateCustWLTranRID
	FROM cteAllCustWinLossTran AS ecwlt2
	WHERE ecwlt2.RowID = @pRowID;

	;WITH cteAllCustWinLossTran AS (
		SELECT RowID,
		   wCompNo,
		   wCageCodeIn,
		   wRollTranNo,
		   wDate,
		   wCustName,
		   wCapitalRemark,
		   wLeaveRemark,
		   wCustRemark,
		   wLikeRemark,
		   wStartTime,
		   wEndTime,
		   wWinLoss,
		   wTableCodeIn,
		   wRealStartTime,
		   wRealEndTime,
		   wStatus,
		   wRemark,
		   wUpdBy,
		   wUpdDt,
		   wCapitalAmt,
		   wCustomerRid,
		   wRollingAmt,
		   wBatchNo,
		   wCurrCode,
		   wFxRate,
		   wOperateType,
		   wPlayType,
		   wRouteUsrID,
		   wRouteSessionID,
		   wAgentType,
		   wRelateCustWLTranRID,
		   wIsShareGame,
		   wIsGambleTableUp,
		   wGambleTableUpAmt,
		   wPotentialSMS,
		   wSeatType,
		   wOccupiedTable,
		   wGunterLogin,
		   wGunterPassword,
		   wSMSRemark,
		   wShowSMSRemark 
		FROM RollsMary.dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
		UNION ALL
		SELECT RowID,
		   wCompNo,
		   wCageCodeIn,
		   wRollTranNo,
		   wDate,
		   wCustName,
		   wCapitalRemark,
		   wLeaveRemark,
		   wCustRemark,
		   wLikeRemark,
		   wStartTime,
		   wEndTime,
		   wWinLoss,
		   wTableCodeIn,
		   wRealStartTime,
		   wRealEndTime,
		   wStatus,
		   wRemark,
		   wUpdBy,
		   wUpdDt,
		   wCapitalAmt,
		   wCustomerRid,
		   wRollingAmt,
		   wBatchNo,
		   wCurrCode,
		   wFxRate,
		   wOperateType,
		   wPlayType,
		   wRouteUsrID,
		   wRouteSessionID,
		   wAgentType,
		   wRelateCustWLTranRID,
		   wIsShareGame,
		   wIsGambleTableUp,
		   wGambleTableUpAmt,
		   wPotentialSMS,
		   wSeatType,
		   wOccupiedTable,
		   wGunterLogin,
		   wGunterPassword,
		   wSMSRemark,
		   wShowSMSRemark  
		FROM RollsMary.arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
	)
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
	FROM cteAllCustWinLossTran AS ecwlt
	WHERE ecwlt.RowID = @pRowID
		  OR (ecwlt.wRelateCustWLTranRID = @sRelatedID AND ISNULL(@sRelatedID, 0) <> 0)
		  OR (ecwlt.RowID = @sRelatedID AND ISNULL(@sRelatedID, 0) <> 0);

END;


GO
