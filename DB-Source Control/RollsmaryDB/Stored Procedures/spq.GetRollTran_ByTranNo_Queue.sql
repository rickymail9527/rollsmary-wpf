SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollTran_ByTranNo_Queue]
(
/*Get 所有Field  [eRollTran],
	For Sync to Cali sp ,*/
	@pTranNo varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	/*舊代碼 eRollTran _rollTran = pDb.eRollTran.Where(c => c.wTranNo == _apiRollTranDtl.wTranNo).FirstOrDefault();
	*/
	;With cteAllRollTran AS
	(
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, 
		wAgentCodeIn, wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, 
		wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, 
		wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, wTableType, wRefNoOperate, wRefNoForeign,
		 wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType  from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, 
		wAgentCodeIn, wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, 
		wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, 
		wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, wTableType, wRefNoOperate, wRefNoForeign,
		 wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType  from dbo.eRollTran WITH (nolock)
	)
	SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, 
		wAgentCodeIn, wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, 
		wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, 
		wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, wTableType, wRefNoOperate, wRefNoForeign,
		 wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType 
	FROM cteAllRollTran WITH (nolock)
		WHERE wTranNo = @pTranNo
END
GO
