SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetCompNoByPublicIPLatLong]
(	
	@pPublicIP		VARCHAR(20),
	@pLatitude		numeric(11, 6),
	@pLongitude		numeric(11, 6)			

	--EXEC  [spq].[GetCompNoByPublicIPLatLong] '2.2.2.3',NULL,null
	--EXEC  [spq].[GetCompNoByPublicIPLatLong] '2.2.2.4',22.376000,114.139000

	--SELECT TOP 1 wCompNo FROM mCompanyPublicIP WHERE wSitePublicIP = '2.2.2.3'
	--SELECT * FROM mCompanyCoverage where
)
AS
BEGIN
	SET NOCOUNT ON
	
	DECLARE @CompNo AS int;

	
	SELECT TOP 1 @CompNo = wCompNo FROM dbo.mCompanyPublicIP WHERE wSitePublicIP = @pPublicIP AND wStatus = 'A';

	IF(@CompNo = 0 OR @CompNo = 99  OR @CompNo IS NULL)
    BEGIN
	 SELECT TOP 1 @CompNo = wCompNo FROM mCompanyCoverage cc
	 WHERE cc.wRadius > geography::Point(@pLatitude, @pLongitude, 4326).STDistance(geography::Point(@pLatitude, @pLongitude, 4326))
	 AND cc.wStatus = 'A'
	 --IF(@CompNo != 0 OR @CompNo != 99  OR @CompNo IS NOT NULL)
		--SELECT @CompNo;
	END

	IF(@CompNo = 0 OR @CompNo = 99  OR @CompNo IS NULL)
	BEGIN
		SET @CompNo = 99
	END
    
	SELECT @CompNo AS wCompNo;
    
END

GO
