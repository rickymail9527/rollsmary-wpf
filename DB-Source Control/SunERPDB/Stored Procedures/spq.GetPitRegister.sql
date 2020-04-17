SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitRegister]
	@pMacAddress	VARCHAR(100) = ''   -- ALL / 有pass野
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sMacAddress VARCHAR(100) = @pMacAddress

	/*
	DECLARE @sResult TABLE (
		RowID		BIGINT, 
		MacAddress	VARCHAR(100), 
		MachineName NVARCHAR(100), 
		CompNo		INT, 
		CageCodeIn	VARCHAR(14), 
		UpdBy		BIGINT, 
		UpdDT		DATETIME2(7)
	)
	--*/

   
	SELECT 
		pr.RowID,
        pr.MacAddress,
        pr.MachineName,
        pr.CompNo,
        pr.CageCodeIn,
        pr.UpdBy,
        pr.UpdDT
	FROM dbo.PitRegister pr
	WHERE 
		(@sMacAddress = '' OR pr.MacAddress = @sMacAddress)		
	
END

GO
