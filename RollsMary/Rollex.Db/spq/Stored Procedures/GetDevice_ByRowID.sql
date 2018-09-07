CREATE PROCEDURE [spq].[GetDevice_ByRowID]
	@pRowID	Bigint
AS
	SET NOCOUNT ON;
	SELECT RowID, wDeviceID, wCompNo, wUsageType, wDeviceType, wRemarks
		FROM [dbo].[mDevice]
		WHERE RowID = @pRowID;

RETURN 0