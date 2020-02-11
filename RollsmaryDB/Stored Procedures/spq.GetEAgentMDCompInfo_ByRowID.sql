SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetEAgentMDCompInfo_ByRowID]
(
	@pRowID BIGINT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.


	SELECT amc.RowID, amc.wRefRID,wWorkInfo,wPosition,wCompName,wIsListed,wListedNo,wCompNationality,wCompScale,
	    wEstablishment,wCompType,wBusiness,wCompAsset,wHasAssetCert,wNationality,wProvinceCode,
	    wCityCode,wCountyCode,wStreetCode,wHouse,wBuilding,wFloor,wBlock,wPostCode,
		cy.wCName AS wNationalityName, cy2.wCName AS wProvinceCName, cy3.wCName AS wCityCName, cy4.wCName AS wCountyCName,amc.wBusinessType,amc.wBusinessCategory,RecordState = '',
		amc.wUpdBy,amc.wUpdDt,amc.wDialCode,amc.wTel, amc.wCountryCode, amc.wStatus,amc.wRemark,amc.wRegisteredFund,amc.wUpdBy,amc.wUpdDt,mu.wCName AS UpdCName
	FROM eAgentMDCompInfo amc
	LEFT JOIN dbo.mCountry cy ON cy.wCountryCode = amc.wNationality
	LEFT JOIN dbo.mCountryDtl cy2 ON cy2.wCountryDtlCode = amc.wProvinceCode AND cy2.wLevel = 1
	LEFT JOIN dbo.mCountryDtl cy3 ON cy3.wCountryDtlCode = amc.wCityCode AND cy3.wLevel = 2
	LEFT JOIN dbo.mCountryDtl cy4 ON cy4.wCountryDtlCode = amc.wCountyCode AND cy4.wLevel = 3
    LEFT JOIN dbo.mUsr mu ON mu.RowID = amc.wUpdBy
	WHERE amc.RowID = @pRowID AND amc.wStatus = 'A'

END
GO
