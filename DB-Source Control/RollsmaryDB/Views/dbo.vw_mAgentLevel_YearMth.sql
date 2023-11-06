SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE View [dbo].[vw_mAgentLevel_YearMth]

AS
    SELECT wAgentCodeIn,
	   wAgentLevel,
	   [wEffectYearMth],
	   [wExpireYearMth],   
       wLvlAgentCodeIn,
	   wIsShareGrp,
	   wShareLevel
    FROM dbo.mAgentLevel

GO
