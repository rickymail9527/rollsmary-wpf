SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentProfileConditionSet] (
/*
  版面: OP#30672  SunERP->本戶同下線 GET 個SETTING  
  2019-06-26 CreditAmt修改
  2019-07-26 去掉CreditStatus，CreditAmt，CreditAmtTemp，CurrCode 字段

  	exec [spq].[GetAgentProfileConditionSet] '1000010180'
*/
	@pAgentCodeIn VARCHAR(14) = ''

)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT 
		ISNULL(apcs.RowID, 0) AS RowID,
		ma.wAgentCodeIn AS AgentCodeIn,
		ISNULL(apcs.IsDefaultSetting, 'Y') AS IsDefaultSetting,
        ISNULL(apcs.IsBeforeMarkerNotify, 'Y') AS IsBeforeMarkerNotify,
		--CASE apcs.CreditStatus WHEN 'C' THEN apcs.CreditAmt ELSE apcs.CreditAmtTemp END AS CreditAmt, 
        --ISNULL(apcs.CreditStatus, 'O') AS CreditStatus,
		--ISNULL(apcs.CurrCode,'HKD') AS CurrCode,
        ISNULL(apcs.IsHoldCredit, 'N') AS IsHoldCredit,
        ISNULL(apcs.MarkerReturnDay, 0) AS MarkerReturnDay,
        ISNULL(apcs.IsMappingAssistantContact, 'Y') AS IsMappingAssistantContact,
        ISNULL(apcs.IsChipIOrCashNotify, 'Y') AS IsChipIOrCashNotify,
        ISNULL(apcs.IsReceiveCashCheckInSMS, 'Y') AS IsReceiveCashCheckInSMS,
        ISNULL(apcs.IsReceivePromoSMS, 'Y') AS IsReceivePromoSMS
	FROM RollsMary.dbo.mAgent ma
	LEFT JOIN dbo.AgentProfileConditionSet apcs
		ON apcs.AgentCodeIn = ma.wAgentCodeIn
		AND apcs.RecStatus = 'A'
		AND apcs.ProfileTranType = 'I'
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
		AND ma.wType = 'AGENT'


END



GO
