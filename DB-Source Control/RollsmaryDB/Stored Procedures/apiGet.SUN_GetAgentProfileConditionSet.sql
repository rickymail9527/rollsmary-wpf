SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentProfileConditionSet]
(
   /*
	  API>SUNV2  18.3.1 Get Agent Profile Condition Set  下線戶口條件設定
	  exec [apiGet].[SUN_GetAgentProfileConditionSet] '1000010180'
	  2019-08-05 加DefaultMarkerReturnDay

	*/
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT 
		ISNULL(apcs.RowID,0) AS RowID, 
		apcs.CrtTimestamp, 
		ma.wAgentCodeIn AS AgentCodeIn,  
		apcs.MarkerReturnDay, 
		ISNULL(apcs.IsMappingAssistantContact,'N') AS IsMappingAssistantContact,
	    ISNULL(apcs.IsReceiveCashCheckInSMS,'N') AS IsReceiveCashCheckInSMS, 
		ISNULL(apcs.IsReceivePromoSMS,'N') AS IsReceivePromoSMS, 
		 DefaultMarkerReturnDay = (SELECT MAX(wCreditDay)
									FROM Rollsmary.dbo.eIOUPenaltySet WHERE wAgentCodeIn_Share = apcs.AgentCodeIn AND wStatus = 'O'),
		apcs.UpdBy, 
		apcs.UpdDT
	FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
	LEFT JOIN dbo.AgentProfileConditionSet apcs WITH(NOLOCK)
		ON apcs.AgentCodeIn = ma.wAgentCodeIn AND apcs.ProfileTranType = 'D' AND apcs.RecStatus = 'A'
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
		AND ma.wStatus IN ('A','I')

END

GO
