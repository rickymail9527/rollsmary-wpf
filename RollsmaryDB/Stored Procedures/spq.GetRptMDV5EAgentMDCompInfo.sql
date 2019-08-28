SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV5EAgentMDCompInfo]
(
	@pAgentCodeIn varchar(14)
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.

	DECLARE @pRefRID bigint

	SELECT TOP 1 @pRefRID = RowID FROM dbo.eAgentMD eam WHERE eam.wAgentCodeIn = @pAgentCodeIn AND eam.wStatus = 'C'
	ORDER BY eam.wCurDateTime DESC

	SELECT amc.RowID, amc.wRefRID,wWorkInfo,wPosition,wCompName,wIsListed,wListedNo,wCompNationality,wCompScale,
	    wEstablishment,wCompType,wBusiness,wCompAsset,wHasAssetCert,wNationality,wProvinceCode,
	    wCityCode,wCountyCode,wStreetCode,wHouse,wBuilding,wFloor,wBlock,wPostCode,amc.wBusinessType,amc.wBusinessCategory,
		cy.wCName AS wNationalityName, cy2.wCName AS wProvinceCName, cy3.wCName AS wCityCName, cy4.wCName AS wCountryCName
	FROM eAgentMDCompInfo amc
	LEFT JOIN dbo.mCountry cy ON cy.wCountryCode = amc.wNationality
	LEFT JOIN dbo.mCountryDtl cy2 ON cy2.wCountryDtlCode = amc.wProvinceCode AND cy2.wLevel = 1
	LEFT JOIN dbo.mCountryDtl cy3 ON cy3.wCountryDtlCode = amc.wCityCode AND cy3.wLevel = 2
	LEFT JOIN dbo.mCountryDtl cy4 ON cy4.wCountryDtlCode = amc.wCountyCode AND cy4.wLevel = 3
	WHERE amc.wRefRID = @pRefRID AND amc.wStatus='A'

END

GO
