SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentProfileSetting]
(
   /*
	  API>SUNV2  18.8  getAgentProfileSetting  取得APP Setting

	  2019-06-23 Create
	  2019-06-27 是否是股東

	  exec [apiGet].[SUN_GetAgentProfileSetting] '1000010180'
	  exec [apiGet].[SUN_GetAgentProfileSetting] '1000010180000'

	*/
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON
	

	;WITH cteParamInValue AS ( --沒有Value時也要Default 
		SELECT @pAgentCodeIn AS AgentCodeIn
	),
	cteAgentProfileSet AS (
		SELECT aps.AgentCodeIn,
               aps.EnableAppsSetting,
               aps.UpdBy,
               aps.UpdDT
		FROM dbo.AgentProfileSet aps
		WHERE aps.AgentCodeIn = @pAgentCodeIn
	)
	SELECT pv.AgentCodeIn,
           ISNULL(aps.EnableAppsSetting,'N') AS EnableAppsSetting,
		   IsShareHolder = dbo.fnGetAgentIsShare(pv.AgentCodeIn,'N'),--是否是股東
           aps.UpdBy,
           aps.UpdDT
		FROM cteParamInValue pv
		LEFT JOIN cteAgentProfileSet aps
		ON 1 = 1


END
GO
