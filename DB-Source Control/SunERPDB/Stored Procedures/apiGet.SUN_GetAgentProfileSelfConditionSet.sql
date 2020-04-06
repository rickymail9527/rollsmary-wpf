SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUN_GetAgentProfileSelfConditionSet]
(
   /*
	  API>SUNV2  18.6.2 Get Agent Profile SelfConditionSet    下線獨立戶口設置 （本戶口設定）

	  --2019-06-27  20:20 AgentProfileConditionSet 沒有Data SET Default Value

	  exec [apiGet].[SUN_GetAgentProfileSelfConditionSet] '1000010180'
	   exec [apiGet].[SUN_GetAgentProfileSelfConditionSet] '1000010182'
	*/
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON

	;WITH cteAgent AS(
	  SELECT ma.wAgentCodeIn AS AgentCodeIn,
	       ma.wAgentCode AS AgentCode ,
		   ma.wCName AS AgentCName 
		   FROM [RollsMary].dbo.mAgent ma WITH (NOLOCK) 
		   WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AGENT' AND ma.wStatus IN('A','T')
	)
	SELECT ma.AgentCodeIn,
	       ma.AgentCode ,
		   ma.AgentCName,
		   RowID = ISNULL(ap.RowID,0),
		   ap.CrtTimestamp, 
		   IsDefaultSetting = ISNULL(ap.IsDefaultSetting,'Y'), 
		    IsBeforeMarkerNotify =	ISNULL(ap.IsBeforeMarkerNotify, 'N'),
			IsMappingAssistantContact = ISNULL(ap.IsMappingAssistantContact,'N'), 
			IsChipIOrCashNotify = ISNULL(ap.IsChipIOrCashNotify,'N'), 
	        IsReceiveCashCheckInSMS = ISNULL(ap.IsReceiveCashCheckInSMS,'N'), 
		    IsReceivePromoSMS = ISNULL(ap.IsReceivePromoSMS,'N'),
		    ap.UpdBy, 
			ap.UpdDT
    FROM cteAgent ma WITH (NOLOCK) 
	LEFT JOIN [dbo].[AgentProfileConditionSet] ap ON ma.AgentCodeIn=ap.AgentCodeIn AND ap.RecStatus = 'A' AND ap.ProfileTranType = 'I' 


END


GO
