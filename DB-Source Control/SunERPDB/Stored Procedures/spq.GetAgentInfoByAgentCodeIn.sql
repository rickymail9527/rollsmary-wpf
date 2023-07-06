SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentInfoByAgentCodeIn]
(
	
    @pAgentCodeIn AS		NVARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;	

	SELECT ma.wAgentCodeIn AS AgentCodeIn,
			ma.wAgentCode_Display AS AgentCode_Display,
			ma.wCName AS CName,
			ma.wSex AS Sex,
			ma.wLang1 AS  Lang,
			ma.wNationality AS Nationality,
			mae.wProvinceCode AS ProvinceCode,
			mae.wCityCode AS  CityCode, 
			mae.wCountyCode AS CountryCode,
			ma.wAddress AS Address,
			ma.wTel AS Tel,
			ISNULL(intro.wCName,'') IntroducerCName,
			ISNULL(uplv.wAgentCode_Display,'') AS UplvAgentCode_Display,			
			ISNULL(uplv.wCName,'') AS UpLvCName,
			ma.wIDNo AS IDNo,
			ISNULL(ma.wPassptExpiry,'') PassptExpiry,
			ma.wCompNo AS CompNo,
			ma.wCreateDate AS CreateDate
		FROM RollsMary.dbo.mAgent  ma 
		INNER JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn=ma.wAgentCodeIn
		left JOIN RollsMary.dbo.mAgent intro ON intro.wAgentCodeIn=ma.wIntroducerCodeIn
		LEFT JOIN RollsMary.dbo.mAgent uplv ON ma.wUpLvlAgentCodeIn=uplv.wAgentCodeIn
		WHERE ma.wAgentCodeIn=@pAgentCodeIn


						
END
GO
