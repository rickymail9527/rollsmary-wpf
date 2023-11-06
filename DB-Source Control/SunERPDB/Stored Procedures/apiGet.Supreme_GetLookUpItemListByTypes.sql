SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Supreme_GetLookUpItemListByTypes]
/*
	Description:
	************
	This SP is used to get a list of LookUpItems based on RecType given

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC [SUNERP].[spq].[GetLookUpItemListByTypes] '|PIT_CAPITAL_TYPE|'


	*/
    @pRecTypes		VARCHAR(1000)
AS
BEGIN
	DECLARE @sRecTypes VARCHAR(1000) = ISNULL(@pRecTypes, '')
	DECLARE @sRecTypeTable TABLE (
		RecType VARCHAR(30) NOT NULL
	)
	INSERT INTO
		@sRecTypeTable
	SELECT item FROM dbo.fnSplit(@sRecTypes,'|') WHERE item <> ''

    SELECT 
		lui.RowID,
		lui.RecType,
		lui.RecCode,
		lui.SeqNo,
		lui.Title
	FROM 
		dbo.LookUpItem lui
	LEFT JOIN 
		@sRecTypeTable recTypes
	ON
		lui.RecType = recTypes.RecType
	WHERE
		( recTypes.RecType IS NOT NULL)
	AND 
		lui.RecStatus = 'A'
	AND
		lui.CanSelect = 'Y'
	ORDER BY lui.RecType,lui.SeqNo

END
GO
