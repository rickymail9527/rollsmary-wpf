SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[FinApp_GetDeviceHash]
(
/*
	EXEC [apiGet].[FinApp_GetDeviceHash] @pDeviceType = 'ios' 
										   
*/
    @pDeviceType VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT
		[Hash]
	FROM [dbo].[FinAppDeviceHash] WITH (NOLOCK)
	WHERE DeviceType = @pDeviceType
	
END
GO
