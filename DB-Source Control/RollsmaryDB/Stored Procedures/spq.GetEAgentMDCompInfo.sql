SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetEAgentMDCompInfo]
(
	@pRefRID BIGINT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.

		SELECT amc.RowID, amc.RefRID AS wRefRID, amc.WorkInfo AS wWorkInfo, amc.Position AS wPosition, amc.CompName AS wCompName, amc.IsListed AS wIsListed, amc.ListedNo AS wListedNo, amc.CompNationality AS wCompNationality, amc.CompScale AS wCompScale,
			amc.Establishment AS wEstablishment, amc.CompType AS wCompType, amc.Business AS wBusiness, amc.CompAsset AS wCompAsset, amc.HasAssetCert AS wHasAssetCert, amc.Nationality AS wNationality, amc.ProvinceCode AS wProvinceCode,
			amc.CityCode AS wCityCode, amc.CountyCode AS wCountyCode, amc.StreetAddr AS wStreetCode, amc.HouseAddr AS wHouse, amc.BuildingAddr AS wBuilding, amc.FloorAddr AS wFloor, amc.BlockAddr AS wBlock, amc.PostCode AS wPostCode,
			cy.wCName AS wNationalityName, cy2.wCName AS wProvinceCName, cy3.wCName AS wCityCName, cy4.wCName AS wCountyCName,amc.BusinessType AS wBusinessType,amc.BusinessCategory AS wBusinessCategory,
			amc.UpdBy AS wUpdBy, amc.UpdDt AS wUpdDt,amc.DialCode AS wDialCode, amc.Tel AS wTel, amc.CountryCode AS wCountryCode, amc.RecStatus AS wStatus,amc.Remark AS wRemark, amc.RegisteredFund AS wRegisteredFund, mu.wCName AS UpdCName, mu.wNickName AS UpdNickName
		FROM SUNERP.dbo.AgentMDCompInfo amc
		LEFT JOIN dbo.mCountry cy ON cy.wCountryCode = amc.Nationality
		LEFT JOIN dbo.mCountryDtl cy2 ON cy2.wCountryDtlCode = amc.ProvinceCode AND cy2.wLevel = 1
		LEFT JOIN dbo.mCountryDtl cy3 ON cy3.wCountryDtlCode = amc.CityCode AND cy3.wLevel = 2
		LEFT JOIN dbo.mCountryDtl cy4 ON cy4.wCountryDtlCode = amc.CountyCode AND cy4.wLevel = 3
		LEFT JOIN dbo.mUsr mu ON mu.RowID = amc.UpdBy
		WHERE amc.RefRID = @pRefRID AND amc.RecStatus = 'A'
END
GO
