SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetWalletTranByRowID]
(
/*

		版面: 電投 - > 好易投錢包管理V3
		Remark: 
		exec [spq].[GetTelebetWalletTranByRowID] 0
*/
	@pRowID	BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	 --twt.PitDate 2019-02-01 SCM V3 (OP#23489, [SCM V3] 報表) -> 加多一個Column系TelebetWalletTran入面，想加一個叫場面日期PitDate（根據PitShift入場）
    SELECT  twt.RowID, twt.CompNo, twt.CageCodeIn, twt.CageDate, twt.CageShift, twt.PitDate, twt.CrtTimestamp, twt.AgentCodeIn,ma.wAgentCode_Display AS AgentCode_Display,ma.wAgentCode AS AgentCode,ma.wCName AS AgentCName, twt.TranType, 
			twt.ActionType, twt.StoreType, twt.CapitalType, twt.CurrCode, twt.Ratio, twt.Amount, twt.AmountC, twt.AmountS, twt.AmountI, twt.AmountCI,
			twt.AmountMI, twt.SysStatus, twt.Remark, twt.UUID, twt.UUIDChipB, twt.UUIDMarker, twt.UpdBy, twt.AuthBy, twt.UpdDT, ttdfir.TelebetTranDtlRID
			,ma.wLineGrp as LineGrp , ma.wShareGrp as ShareGrp
	FROM dbo.TelebetWalletTran AS twt
	LEFT JOIN RollsMary.dbo.mAgent AS ma ON twt.AgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.TelebetTranDtlFundInRef ttdfir ON ttdfir.UUID = twt.UUID AND ttdfir.ActionType = 'WALLET'
	WHERE  twt.RowID = @pRowID         

END;
GO
