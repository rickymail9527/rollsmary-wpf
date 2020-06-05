SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentFollowDtl_SMS_WELCOME_LVL4TO9] (
	/*
		版面: Agent Dtl，新開戶代理及股東下線（4-9層）需要判斷上線是否有VIP跟進人跟進
	*/
	@pAgentCodeIn VARCHAR(14)
	/*
		exec [spq].[GetAgentFollowDtl_SMS_WELCOME_LVL4TO9]  '1000010180'
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sUpLvlAgentCodeIn VARCHAR(14) --上線戶口

	SELECT @sUpLvlAgentCodeIn = wUpLvlAgentCodeIn
	FROM dbo.mAgent
	WHERE wAgentCodeIn = @pAgentCodeIn

	SELECT mfd.wUsrRid, mu.wCName AS wUsrCName, mu.wDept, @pAgentCodeIn AS wAgentCodeIn, @sUpLvlAgentCodeIn AS wUpLvlAgentCodeIn
	FROM dbo.mAgentFollow mf
	INNER JOIN dbo.mAgentFollowDtl mfd ON mfd.wAgentFollowRid = mf.RowID
	INNER JOIN dbo.mUsr mu ON mu.RowID = mfd.wUsrRid
	WHERE mf.wAgentCodeIn = @sUpLvlAgentCodeIn AND
			mf.wStatus = 'A' AND
			mfd.wStatus = 'A' AND
			mfd.wYearMth = '' AND
			mf.wYearMth = '' AND
			mu.wDept = 'HOUSEKEEPER'
END
GO
