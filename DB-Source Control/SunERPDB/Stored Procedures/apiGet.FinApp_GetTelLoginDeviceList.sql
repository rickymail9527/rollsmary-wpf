SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetTelLoginDeviceList]
(
/*
	15.9 Get Tel Login Device List [BO] 獲取電話登入設備列表

	EXEC [apiGet].[FinApp_GetTelLoginDeviceList] @pDialCode = '86', @pTel = '77777777', @pPageSize = 10, @pPageNum = 1
*/
	@pDialCode      VARCHAR(5),
	@pTel			VARCHAR(20),
	@pPageSize      INT = 50, 
	@pPageNum       INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
		@sNow         DATETIME2 = dbo.fnUTC8Now(),
		@sTotalCount  INT = 0

	DECLARE @sLoginDeviceList TABLE(
		RowID           BIGINT,
		DeviceType      NVARCHAR(20),
		DeviceName      NVARCHAR(100),
		CrtTimestamp    DATETIME2(7),
		LogoutTimestamp DATETIME2(7)
	)

	INSERT INTO @sLoginDeviceList
	SELECT 
		RowID,
		DeviceType,
		DeviceName, 
		CrtTimestamp,
		CASE WHEN RecStatus = 'T' THEN UpdDT ELSE NULL END AS LogoutTimestamp
	FROM [dbo].[FinAppRefreshToken] fart
	WHERE DialCode = @pDialCode 
	AND Tel = @pTel
	   
	SELECT @sTotalCount = COUNT(1) FROM @sLoginDeviceList

	SELECT *, @sTotalCount AS TotalCount FROM @sLoginDeviceList ldl
	ORDER BY ldl.RowID DESC OFFSET @pPageSize * (@pPageNum -1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY

END
GO
