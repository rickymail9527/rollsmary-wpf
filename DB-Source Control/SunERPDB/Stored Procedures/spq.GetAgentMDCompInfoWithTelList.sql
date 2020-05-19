SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentMDCompInfoWithTelList]
(
	@pRefRID BIGINT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.

		SELECT amc.RowID, amc.RefRID,WorkInfo,Position,CompName,IsListed,ListedNo,CompNationality,CompScale,
			Establishment,CompType,CompAsset,HasAssetCert,Nationality,ProvinceCode,
			CityCode,CountyCode,StreetAddr,HouseAddr,BuildingAddr,FloorAddr,BlockAddr,PostCode,
			cy.wCName AS NationalityName, cy2.wCName AS ProvinceCName, cy3.wCName AS CityCName, cy4.wCName AS CountyCName,amc.BusinessType,amc.BusinessCategory,
			amc.UpdBy,amc.UpdDt,amc.Tel, amc.CountryCode, amc.RecStatus,amc.Remark,amc.RegisteredFund,mu.wCName AS UpdCName, mu.wNickName AS UpdNickName,
			amt.RowID AS TelRowID, amt.Tel AS CompTel, amt.Seq AS TelSeq, amt.CountryCode AS TelCountryCode, amt.Relation AS TelRelation, 
			amt.CrtBy AS TelCrtBy, telCrt.wCName AS TelCrtByCName, amt.CrtDt AS TelCrtDt, amt.UpdBy AS TelUpdBy, telUpd.wCName AS TelUpdByCName, amt.UpdDt AS TelUpdDt
		FROM AgentMDCompInfo amc WITH(NOLOCK)
		LEFT JOIN RollsMary.dbo.mCountry cy WITH(NOLOCK) ON cy.wCountryCode = amc.Nationality
		LEFT JOIN RollsMary.dbo.mCountryDtl cy2 WITH(NOLOCK) ON cy2.wCountryDtlCode = amc.ProvinceCode AND cy2.wLevel = 1
		LEFT JOIN RollsMary.dbo.mCountryDtl cy3 WITH(NOLOCK) ON cy3.wCountryDtlCode = amc.CityCode AND cy3.wLevel = 2
		LEFT JOIN RollsMary.dbo.mCountryDtl cy4 WITH(NOLOCK) ON cy4.wCountryDtlCode = amc.CountyCode AND cy4.wLevel = 3
		LEFT JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = amc.UpdBy
		LEFT JOIN dbo.AgentMDTel amt WITH(NOLOCK)
		LEFT JOIN RollsMary.dbo.mUsr telCrt WITH(NOLOCK) ON telCrt.RowID = amt.CrtBy
		LEFT JOIN RollsMary.dbo.mUsr telUpd WITH(NOLOCK) ON telUpd.RowID = amt.UpdBy
		ON
			amt.RecType = 'COMP'
		AND
			amt.RefRID = amc.RowID
		AND
			amt.RecStatus = 'A'
		WHERE amc.RefRID = @pRefRID AND amc.RecStatus = 'A'
		ORDER BY
			amc.RowID, amt.Seq, amt.RowID
END
GO
