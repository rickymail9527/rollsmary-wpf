SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentSettingByAgentCodeIn]
	@pAgentCodeIn VARCHAR(14)=''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


	SELECT ma.wAgentCodeIn  AgentCodeIn,
		   mae.wRollSMSUnderAgent  RollSMSUnderAgent,
		   mae.wIsAgentNameChanged  IsAgentNameChanged,
		   mae.wLabelCashSecretPlay LabelCashSecretPlay,
		   mae.wLabelCreditSecretPlay LabelCreditSecretPlay,
		   mae.wLabelIsFreeMargin LabelIsFreeMargin,
		   mae.wIsExtGrp IsExtGrp,
		   mae.wIsSunAppTransfer IsSunAppTransfer,
		   mae.wSunAppTransferLimit SunAppTransferLimit,
		   ma.wStoreLock StoreLock,
		   ma.wStoreNoInt StoreNoInt,
		   ma.wNoIVR NoIVR,
		   mae.wFreeHandlingFee FreeHandlingFee,
		   ma.wStoreNegative StoreNegative,
		   ma.wStoreNegativeAmt StoreNegativeAmt,
		   mae.wInternalUse InternalUse,
		   mae.wStoreOutPeriodLimit StoreOutPeriodLimit,
		   mae.wStoreOutPeriodLimitAmt StoreOutPeriodLimitAmt,
		   mae.wStoreOutOneTimeLimit StoreOutOneTimeLimit,
		   mae.wStoreOutOneTimeLimitAmt StoreOutOneTimeLimitAmt
	FROM RollsMary.dbo.mAgent ma
	INNER JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn=ma.wAgentCodeIn
	WHERE ma.wAgentCodeIn=@pAgentCodeIn


END

GO
