SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetEditableLookUpItemTypes]
AS
BEGIN
	
    SELECT 
		lui.RecCode, 
		lui.Title
	FROM 
		dbo.LookUpItem lui
	WHERE
		lui.RecStatus = 'A'
	AND
		lui.RecType = 'EDITABLE_TYPE'
	ORDER BY lui.SeqNo
END
GO
