SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentProfileConditionSetByAgentCodeIn]
(
   /*
    取得某個戶口的個人化設定
    版面：RollsMary -> 轉碼 -> 賬房轉碼
	2019-06-28 更改取下線方式
	2019-07-29 17:00 OP#31878   dbo.AgentProfileConditionSet 相關的SP去掉批額
	2019-08-20 R#61525,OP#32952 股東下線設定 附屬功能 提示優化, 如股東沒有開啟股東下線功能，不提示股東下線相關提示

    EXEC [spq].[GetAgentProfileConditionSetByAgentCodeIn] '1000031235'
   */

   @pAgentCodeIn  VARCHAR(14)
)
AS
BEGIN
SET NOCOUNT ON;

	DECLARE @sEnableAppsSetting VARCHAR(1) = 'N'

	--判斷股東有沒有開啟股東下線功能
	IF dbo.fnGetAgentIsShare(@pAgentCodeIn,'N') = 'Y'
	BEGIN
		SET @sEnableAppsSetting = dbo.fnGetIsAgentEnableAppsSettingOnAgentProfileSet(@pAgentCodeIn,'N')
	END
	ELSE
	BEGIN
		SET @sEnableAppsSetting = dbo.fnGetIsAgentEnableAppsSettingOnAgentProfileSet(@pAgentCodeIn,'Y')
	END

	IF @sEnableAppsSetting = 'Y'
	BEGIN
		--如果自己設定不存在，取上線設定
		IF EXISTS (SELECT 1 FROM [dbo].[AgentProfileConditionSet] WHERE AgentCodeIn = @pAgentCodeIn AND RecStatus = 'A' AND IsDefaultSetting = 'N' AND ProfileTranType = 'I')
		BEGIN
			SELECT ap.RowID, ap.CrtTimestamp, ap.AgentCodeIn, ap.ProfileTranType, ap.IsDefaultSetting, ap.IsBeforeMarkerNotify, 
					ap.IsHoldCredit, ap.MarkerReturnDay, ap.IsMappingAssistantContact, ap.IsChipIOrCashNotify, 
					ap.IsReceiveCashCheckInSMS, ap.IsReceivePromoSMS, ap.RecStatus, ap.UpdBy, ap.UpdDT 
			FROM  RollsMary.dbo.mAgent ma WITH(NOLOCK)
			INNER JOIN [dbo].[AgentProfileConditionSet] ap 
					ON ap.AgentCodeIn = ma.wAgentCodeIn AND RecStatus = 'A' AND IsDefaultSetting = 'N' AND ProfileTranType = 'I'
			WHERE ma.wAgentCodeIn = @pAgentCodeIn AND
				ma.wStatus IN('A','I') AND 
				ma.wType = 'AGENT'  AND
				ma.wIsShareGrp = ''
		END
		ELSE
		BEGIN
			SELECT ap.RowID, ap.CrtTimestamp, ap.AgentCodeIn, ap.ProfileTranType, ap.IsDefaultSetting, ap.IsBeforeMarkerNotify, 
					ap.IsHoldCredit, ap.MarkerReturnDay, ap.IsMappingAssistantContact, ap.IsChipIOrCashNotify, 
					ap.IsReceiveCashCheckInSMS, ap.IsReceivePromoSMS, ap.RecStatus, ap.UpdBy, ap.UpdDT 
			FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
			INNER JOIN [dbo].[AgentProfileConditionSet] ap 
				ON ap.AgentCodeIn = ma.wUpLvlAgentCodeIn AND RecStatus = 'A' AND ProfileTranType = 'D'
			WHERE ma.wAgentCodeIn = @pAgentCodeIn AND
				ma.wStatus IN('A','I') AND 
				ma.wType = 'AGENT'  AND
				ma.wIsShareGrp = ''
		END
	END
END
GO
