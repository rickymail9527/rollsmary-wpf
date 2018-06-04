SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentShareGrp]
(
	@pAgentCodeIn AS			VARCHAR(14)		--- eOperateTranDtl RowID
)
AS
BEGIN
	SELECT 
		 ISNULL(a.wAgentCode_Old,'') AS wAgentLine
	FROM 	
		mAgentLevel al 
	INNER JOIN
		mAgentLevel alGrp ON al.wShareLevel = alGrp.wShareLevel AND alGrp.wAgentCodeIn = al.wAgentCodeIn AND alGrp.wIsShareGrp = 'Y'
	INNER JOIN
		mAgent a ON alGrp.wLvlAgentCodeIn = a.wAgentCOdeIn AND a.wShareGrp != ''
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
	
END
GO
