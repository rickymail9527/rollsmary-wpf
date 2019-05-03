CREATE PROCEDURE [spq].[GetRollTran_ByTranNoAgentCodeIn_Queue]
(
	/*Get所有Field, 等於 Select * from [eRollTran]
		For Sync to Cali sp 
	*/
	@pTranNo varchar(14),
	@pAgentCodeIn varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	/* From 舊代碼 eRollTran _rollTran = pDb.eRollTran.Where(c => c.wTranNo == _winLossTran.wRollTranNo && c.wAgentCodeIn == _winLossTran.wAgentCodeIn).FirstOrDefault(); */
	SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, 
		wAgentCodeIn, wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, 
		wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, 
		wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, wTableType, wRefNoOperate, wRefNoForeign,
		 wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType 
	FROM [dbo].[eRollTran]
		WHERE wTranNo = @pTranNo AND wAgentCodeIn = @pAgentCodeIn;
END
