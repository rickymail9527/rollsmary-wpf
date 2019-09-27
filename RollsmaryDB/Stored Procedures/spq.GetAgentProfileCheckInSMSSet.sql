SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentProfileCheckInSMSSet]
(
   /*
	  版面：sms 獲取下線接收現金開工信息設定
	  exec [spq].[GetAgentProfileCheckInSMSSet] '1000010180'
	  2019-06-28 更改取下線方式
	  2019-08-20 R#61525,OP#32952 股東下線設定 附屬功能 提示優化, 如股東沒有開啟股東下線功能，不提示股東下線相關提示

	*/
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sEnableAppsSetting VARCHAR(1) = 'N'

	--判斷股東有沒有開啟股東下線功能
	IF SUNERP.dbo.fnGetAgentIsShare(@pAgentCodeIn,'N') = 'Y'
	BEGIN
		SET @sEnableAppsSetting = SUNERP.dbo.fnGetIsAgentEnableAppsSettingOnAgentProfileSet(@pAgentCodeIn,'N')
	END
	ELSE
	BEGIN
		SET @sEnableAppsSetting = SUNERP.dbo.fnGetIsAgentEnableAppsSettingOnAgentProfileSet(@pAgentCodeIn,'Y')
	END

	;WITH cteAgentLvl AS (
		SELECT ma.wAgentCodeIn,
		  ma.wUpLvlAgentCodeIn,
		  ma.wAgentCode, 
		  ma.wCName
		FROM RollsMary.dbo.mAgent ma
		WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AGENT' 
		  AND (ma.wStatus = 'A' OR ma.wStatus = 'I') AND ma.wIsShareGrp = ''
	)
	SELECT al.wAgentCodeIn, al.wUpLvlAgentCodeIn AS wLvlAgentCodeIn, wIsReceiveCashCheckInSMS = 
		   CASE WHEN @sEnableAppsSetting = 'Y' AND ap1.RowID IS NOT NULL THEN ap1.IsReceiveCashCheckInSMS 
				WHEN @sEnableAppsSetting = 'Y' AND ap2.RowID IS NOT NULL THEN ap2.IsReceiveCashCheckInSMS 
				ELSE 'N' END 
	FROM cteAgentLvl al
	LEFT JOIN SUNERP.dbo.AgentProfileConditionSet ap1 
		   ON ap1.AgentCodeIn = al.wAgentCodeIn 
		  AND ap1.IsDefaultSetting = 'N'
		  AND ap1.ProfileTranType = 'I' 
		  AND ap1.RecStatus = 'A'
	LEFT JOIN SUNERP.dbo.AgentProfileConditionSet ap2 
		   ON ap2.AgentCodeIn = al.wUpLvlAgentCodeIn 
		  AND ap2.ProfileTranType = 'D' 
		  AND ap2.RecStatus = 'A'
END
GO
