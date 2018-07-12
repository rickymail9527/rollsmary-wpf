SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spaUpdateAgentLevelWhenCreditCapitalChange]
(
	@pAgentCodeIn		AS VARCHAR(14),
    @pHasCapital		AS BIT
)
AS
BEGIN
	SET NOCOUNT ON;
    
    UPDATE
    	alChild
    SET
		wGroupHasCapital = @pHasCapital
    FROM
    	mAgentLevel al
    INNER JOIN
    	mAgentLevel alChild ON al.wAgentCodeIn = alChild.wLvlAgentCodeIn AND al.wShareLevel = alChild.wShareLevel
    WHERE
    	al.wLvlAgentCodeIn = @pAgentCodeIn
    AND
    	al.wExpireYearMth = '' AND alChild.wExpireYearMth = ''
    AND
    	alChild.wGroupHasCapital != @pHasCapital
    
END




GO
