SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetIsAgentEnableAppsSettingOnAgentProfileSet] 
(
/*
  OP#30231 個人化修改Phase2 查某個戶口/是否EnableAppsSetting
  2019-06-21 Create
  select [dbo].[fnGetIsAgentEnableAppsSettingOnAgentProfileSet] ('1000010180','N')
*/
   @pAgentCodeIn VARCHAR(14),
   @pIsDownLine VARCHAR(1) = 'N'  --N/Y  N 查戶口自己  Y查上線
)
RETURNS VARCHAR(1)
AS
BEGIN
	DECLARE @sEnableAppsSetting VARCHAR(1) = 'N',
			@slvlAgentCodeIn VARCHAR(14);
	IF @pIsDownLine = 'Y'
	BEGIN
		SELECT @slvlAgentCodeIn = ma.wUpLvlAgentCodeIn  FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn;
		IF @slvlAgentCodeIn IS NOT NULL
		BEGIN
			SELECT @sEnableAppsSetting = aps.EnableAppsSetting FROM dbo.AgentProfileSet aps WHERE aps.AgentCodeIn = @slvlAgentCodeIn;
		END
	END
	ELSE
    BEGIN
		SELECT @sEnableAppsSetting = aps.EnableAppsSetting FROM dbo.AgentProfileSet aps WHERE aps.AgentCodeIn = @pAgentCodeIn;
	END
	RETURN @sEnableAppsSetting;
END
GO
