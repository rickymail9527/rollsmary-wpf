SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetLookUpItemListByTypes]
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
		lui.Title,
		lui.RecDesc,
		lui.RecStatus,
		lui.UpdBy,
		lui.UpdDT,
		lui.UserLineGrp,
		lui.ParentCode,
		lui.CanEdit,
		lui.CanSelect
	FROM 
		dbo.LookUpItem lui
	LEFT JOIN 
		@sRecTypeTable recTypes
	ON
		lui.RecType = recTypes.RecType
	WHERE
		(@sRecTypes = '' OR recTypes.RecType IS NOT NULL)
	AND 
		lui.RecStatus = 'A'
	AND
		lui.CanSelect = 'Y'
	ORDER BY lui.SeqNo

END
GO
