SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMDAgentFollow_TripSMS] (
/*
	版面：OP#15350 
		  MD客戶的行程訊息在發送時要轉一份給戶口目前的跟進人 (sunpoeple sms)(要包含所有跟進人, 不分department )
		  這個可以看一下 [spa].[SetSMSDtl], @pSMSProvider = 'SUNPPL_ID' 這個位置, NAME = mUsr - ADACCOUNT
	EXEC [spq].[GetMDAgentFollow_TripSMS] '1000010180'
*/
    @pAgentCodeIn VARCHAR(14)
	)
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT af.wAgentCodeIn,mu.RowID,mu.wADAccount
	FROM dbo.mAgentFollow af
	INNER JOIN dbo.mAgentFollowDtl afd ON afd.wAgentFollowRid = af.RowID
	INNER JOIN dbo.mUsr mu ON mu.RowID = afd.wUsrRid
	WHERE af.wAgentCodeIn = @pAgentCodeIn AND
		  af.wStatus = 'A' AND
		  afd.wStatus = 'A' AND
		  afd.wYearMth = '' AND
		  ISNULL(mu.wADAccount,'') <> ''
END
GO
