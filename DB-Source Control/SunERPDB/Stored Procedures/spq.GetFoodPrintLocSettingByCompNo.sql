SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetFoodPrintLocSettingByCompNo]
(
	@pCompNo	INT
	/*
	打印地點LIST
	exec spq.GetFoodPrintLocSettingByCompNo 10
	*/
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	
	/*
	DECLARE @sResult TABLE (
		RowID				BIGINT,
		CompNo				VARCHAR(20),
		PrintLocationName	nvarchar(200),
		PrintType			VARCHAR(50),
		PrintLocation		VARCHAR(1000)
	)
	--*/

	DECLARE @sCompNo INT = @pCompNo
	SELECT fpls.RowID,
           fpls.CompNo,
           fpls.PrintLocationName,
           fpls.PrintType,
           fpls.PrintLocation
		   FROM dbo.FoodPrintLocSetting AS fpls
		   WHERE fpls.CompNo = @sCompNo


END

GO
