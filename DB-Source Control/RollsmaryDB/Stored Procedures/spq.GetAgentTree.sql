SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentTree]
(
	@pAgentCodeIn			VARCHAR(14),
    @pShowSelf				CHAR = 'N'
)
AS
BEGIN
	SET NOCOUNT ON;
    
    SELECT
    	a.wAgentCodeIn, a.wAgentLevel, a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, a.wCName, a.wAgentCode_Display
    FROM
    	mAgentLevel al
    INNER JOIN
    	mAgent a ON al.wLvlAgentCodeIn = a.wAgentCodeIn
    WHERE
    	al.wAgentCodeIn = @pAgentCodeIn
    AND
    	al.wExpireYearMth = ''
    AND
    	(@pShowSelf = 'Y' OR al.wAgentCodeIn != al.wLvlAgentCodeIn)
    ORDER BY
    	a.wAgentLevel
END


GO
