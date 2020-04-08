SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUN_GetAgentProfileConditionSet]
(
   /*
	  API>SUNV2  18.3.1 Get Agent Profile Condition Set  下線戶口條件設定
	  2019-08-05 加DefaultMarkerReturnDay
	  2019-08-05 14:30 DefaultMarkerReturnDay 改為從罰息設定取
	  2019-08-05 15:13:50  加上ISNULL wCreditDay 
	  2019-08-07 23:13:00 Check時DefaultCreditDay改爲Max最大,因爲最大才合理, 找不到用Default=20


	 exec [apiGet].[SUN_GetAgentProfileConditionSet] '1000010180'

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
		ISNULL(ps.wCreditDay,20) AS DefaultMarkerReturnDay,--   2019-08-07 23:13:00 Check時DefaultCreditDay改爲Max最大,因爲最大才合理, 找不到用Default=20
		apcs.UpdBy, 
		apcs.UpdDT
	FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
	LEFT JOIN dbo.AgentProfileConditionSet apcs WITH(NOLOCK)
		ON apcs.AgentCodeIn = ma.wAgentCodeIn AND apcs.ProfileTranType = 'D' AND apcs.RecStatus = 'A'
    LEFT JOIN (SELECT wAgentCodeIn_Share,MAX(wCreditDay) AS  wCreditDay   -- 2019-08-07 23:13:00 Check時DefaultCreditDay改爲Max最大,因爲最大才合理, 找不到用Default=20
	           FROM [RollsMary].dbo.eIOUPenaltySet 
			   WHERE wStatus = 'O'
			   GROUP BY wAgentCodeIn_Share)  AS ps ON ps.wAgentCodeIn_Share =  ma.wAgentCodeIn
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
		AND ma.wStatus IN ('A','I')

END

GO
