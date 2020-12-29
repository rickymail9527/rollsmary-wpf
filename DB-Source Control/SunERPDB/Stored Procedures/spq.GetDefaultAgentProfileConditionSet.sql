SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDefaultAgentProfileConditionSet] (
/*
 2019-07-29 16:34:17 OP#31878   dbo.AgentProfileConditionSet 相關的SP去掉批額
*/
	@pAgentCodeIn VARCHAR(14) = ''

	/*
	exec [spq].[GetDefaultAgentProfileConditionSet] '1000010180'
	*/
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT 
		ISNULL(apcs.RowID, 0) AS RowID,
		ma.wAgentCodeIn AS AgentCodeIn,
        ISNULL(apcs.IsBeforeMarkerNotify, 'Y') AS IsBeforeMarkerNotify,
       -- ISNULL(apcs.CreditAmt, 0) AS CreditAmt,
        --ISNULL(apcs.CreditAmtTemp, 0) AS CreditAmtTemp,
       -- ISNULL(apcs.CreditStatus, 'O') AS CreditStatus,
		--ISNULL(apcs.CurrCode,'HKD') AS CurrCode,
        ISNULL(apcs.IsHoldCredit, 0) AS IsHoldCredit,
        ISNULL(apcs.MarkerReturnDay, 0) AS MarkerReturnDay,
        ISNULL(apcs.IsMappingAssistantContact, 'Y') AS IsMappingAssistantContact,
        ISNULL(apcs.IsChipIOrCashNotify, 'Y') AS IsChipIOrCashNotify,
        ISNULL(apcs.IsReceiveCashCheckInSMS, 'Y') AS IsReceiveCashCheckInSMS,
        ISNULL(apcs.IsReceivePromoSMS, 'Y') AS IsReceivePromoSMS
	FROM RollsMary.dbo.mAgent ma
	LEFT JOIN dbo.AgentProfileConditionSet apcs
		ON apcs.AgentCodeIn = ma.wAgentCodeIn 
		AND apcs.RecStatus = 'A'
		AND apcs.ProfileTranType = 'D'
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
		AND ma.wType = 'AGENT'
		AND ma.wStatus IN ('A','I')


END



GO
