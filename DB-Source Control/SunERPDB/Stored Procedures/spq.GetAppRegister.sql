SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAppRegister]
/*
	Description:
	************
	This SP is used to get the registery info for ANY Apps by AppType and MacAddress

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC  [roli].[GetAppRegister] @pAppType = '' , @pMacAddress = ''
	
	*/
    -- inputs here
	@pAppType		VARCHAR(30) = '',
	@pMacAddress	VARCHAR(100) = ''  
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sAppType		VARCHAR(30) = @pAppType,
	@sMacAddress	VARCHAR(100) = @pMacAddress
	
	/*
	DECLARE @sResult TABLE (
		RowID		BIGINT, 
		AppType		VARCHAR(30),
		MacAddress	VARCHAR(100), 
		MachineName NVARCHAR(100), 
		CompNo		INT, 
		CageCodeIn	VARCHAR(14), 
		UpdBy		BIGINT, 
		UpdDT		DATETIME2(7)
	)
	--*/

		SELECT 
		ar.RowID,
		ar.AppType,
        ar.MacAddress,
        ar.MachineName,
        ar.CompNo,
        ar.CageCodeIn,
        ar.UpdBy,
        ar.UpdDT
	FROM dbo.AppRegister ar
	WHERE 
		(@sAppType = '' OR ar.AppType = @sAppType)
		AND 
		(@sMacAddress = '' OR ar.MacAddress = @sMacAddress)		

END
GO
