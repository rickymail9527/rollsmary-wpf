SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUserAppInfoCount]
(
	@pLatestUpdateTime DATETIME2(7)
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

	SELECT 
		uail.UserRID,
		uail.MacAddress,
		COUNT(*) AS RecCount,
		MAX(uail.UpdDT) AS UpdDT
	FROM dbo.UserAppInfoLog uail
	WHERE 
		uail.RecStatus = 'A'
		AND uail.UpdDT > @pLatestUpdateTime
	GROUP BY 
		uail.UserRID,
        uail.MacAddress

END;


GO
