SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentLevelByUpLvs]
	@pAgentCodeIns	AS varchar(1000)
AS
		SET NOCOUNT ON;
		SET @pAgentCodeIns = ISNULL(@pAgentCodeIns,'');
		
		SELECT RowID, wAgentCodeIn, wAgentLevel, wLvlAgentCodeIn, wType, wEffectYearMth, wExpireYearMth,wIsShareGrp,wShareLevel,wGroupHasCapital
			FROM [dbo].[mAgentLevel]
			WHERE wLvlAgentCodeIn In (select item from [dbo].[fnSplit] (@pAgentCodeIns,'|')) AND
				 (wExpireYearMth = '');
RETURN 0
GO
