SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetLookUpItemList]
/*
	Description:
	************
	This SP is used to get a list of LookUpItems based on RecType given

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC [SUNERP].[spq].[GetLookUpItemList] 'PIT_CAPITAL_TYPE'


	*/
    @pRecType VARCHAR(30)
AS
BEGIN
	DECLARE @sRecType	VARCHAR(30) = @pRecType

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
	FROM dbo.LookUpItem lui
	WHERE lui.RecType = @sRecType
	AND lui.RecStatus = 'A'
	ORDER BY lui.SeqNo

END
GO
