SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetAgentShareGrp] (
	@pAgentCodeIn			AS		VARCHAR(14)
)
RETURNS VARCHAR(14)
AS
BEGIN
	DECLARE @sRtn AS VARCHAR(14) = '';
	SELECT 
		 @sRtn = ISNULL(a.wAgentCodeIn,'') 
	FROM 	
		RollsMary.dbo.mAgentLevel al 
	INNER JOIN
		RollsMary.dbo.mAgentLevel alGrp ON al.wShareLevel = alGrp.wShareLevel AND alGrp.wAgentCodeIn = al.wAgentCodeIn AND alGrp.wIsShareGrp = 'Y'
	INNER JOIN
		RollsMary.dbo.mAgent a ON alGrp.wLvlAgentCodeIn = a.wAgentCOdeIn AND a.wShareGrp != ''
	WHERE
		al.wAgentCodeIn = @pAgentCodeIn
    AND 
    	al.wAgentCodeIn = al.wLvlAgentCodeIn 
    AND 
    	al.wExpireYearMth = ''
    AND
    	alGrp.wExpireYearMth = ''
	ORDER BY
		alGrp.wAgentLevel DESC

	RETURN @sRtn;
END
GO
