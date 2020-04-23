SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSDisplayTypeList]
/*
	Description:
	************
	This SP is used to get a list of SMSDisplayTypes based on RecType given

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC [SUNERP].[spq].[GetSMSDisplayTypeList]


	*/
AS
BEGIN
    SELECT 
		dt.RowID,
		dt.DisplayType,
		dt.Title,
		dt.Category,
		dt.RecStatus
	FROM dbo.SMSDisplayType dt
	WHERE
		dt.RecStatus = 'A'
	ORDER BY dt.Seq;
END
GO
