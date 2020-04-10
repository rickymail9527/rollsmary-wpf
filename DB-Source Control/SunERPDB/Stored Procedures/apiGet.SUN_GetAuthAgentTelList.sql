SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAuthAgentTelList](
	@pAgentCodeIn	VARCHAR(14) = ''
	/*
		版面：個人化設定Api-->16.Get Auth Agent Tel List接收電話時段getAgentProfileTelList
		
		EXEC [apiGet].[SUN_GetAuthAgentTelList] '1000050200'
	*/
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT ma.wUpLvlAgentCodeIn AS AgentCodeIn, ma.wAgentCodeIn AS AuthAgentCodeIn, eust.RowID AS UsrSMSTelRID, CONCAT('+',eust.wDialCode,eust.wTel) AS Tel,
	ma.wCName AS AuthCName
	FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
	INNER JOIN RollsMary.dbo.eUsrSMSTel eust WITH(NOLOCK) ON eust.wAgentCodeIn = ma.wAgentCodeIn
	WHERE (ma.wUpLvlAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AUTH') AND
		   ma.wStatus = 'A' AND
		   eust.wSMSGrp LIKE N'Tel_%' AND
           eust.wStatus <> 'T'
	ORDER BY ma.wUpdDt DESC

END
GO
