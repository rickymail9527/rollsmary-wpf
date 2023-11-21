SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV5AgentMDCompInfo]
(
	@pAgentCodeIn varchar(14)
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.

	DECLARE @pRefRID bigint

	SELECT TOP 1 @pRefRID = RowID FROM dbo.AgentMD eam WHERE eam.AgentCodeIn = @pAgentCodeIn AND eam.RecStatus = 'C'
	ORDER BY eam.CurDateTime DESC

	SELECT amc.RowID, amc.RefRID,WorkInfo,Position,CompName,IsListed,ListedNo,CompNationality,CompScale,
	    Establishment,CompType,Business,CompAsset,HasAssetCert,Nationality,ProvinceCode,
	    CityCode,CountyCode,StreetAddr,HouseAddr,BuildingAddr,FloorAddr,BlockAddr,PostCode,amc.BusinessType,amc.BusinessCategory,
		amc.Remark,amc.RegisteredFund,
		cy.wCName AS NationalityName, cy2.wCName AS ProvinceCName, cy3.wCName AS CityCName, cy4.wCName AS CountryCName
	FROM dbo.AgentMDCompInfo amc
	LEFT JOIN RollsMary.dbo.mCountry cy ON cy.wCountryCode = amc.Nationality
	LEFT JOIN RollsMary.dbo.mCountryDtl cy2 ON cy2.wCountryDtlCode = amc.ProvinceCode AND cy2.wLevel = 1
	LEFT JOIN RollsMary.dbo.mCountryDtl cy3 ON cy3.wCountryDtlCode = amc.CityCode AND cy3.wLevel = 2
	LEFT JOIN RollsMary.dbo.mCountryDtl cy4 ON cy4.wCountryDtlCode = amc.CountyCode AND cy4.wLevel = 3
	WHERE amc.RefRID = @pRefRID AND amc.RecStatus='A'

END

GO
