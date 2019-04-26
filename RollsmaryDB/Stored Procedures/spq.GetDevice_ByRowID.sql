SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDevice_ByRowID]
	@pRowID	Bigint
AS
	SET NOCOUNT ON;
	SELECT RowID, wDeviceID, wCageCodeIn, wCompNo, wUsageType, wDeviceType, wRemarks,wCurDateTime, wUpdDt , wUpdBy, wStatus
		FROM [dbo].[mDevice]
		WHERE RowID = @pRowID;

RETURN 0

GO
