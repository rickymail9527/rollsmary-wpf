SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetEAgentMDInfo]
(
	@pRefRID bigint,
	@pAgentCodeIn varchar(14),
	@pIDNo varchar(50) = '',
	@pIsNew VARCHAR(1) = 'N'
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	IF ISNULL(@pAgentCodeIn,'') <> '' BEGIN
		;WITH cteAgentFollow AS (
			SELECT TOP 1 maf.wAgentCodeIn, maf.wDeptRid, maf.wTeamRid, mafd.wUsrRid, ISNULL(mafd2.wUpdDt,mafd.wUpdDt) AS wFollowDt, etm.wRole
			FROM dbo.mAgent ma
			INNER JOIN dbo.mAgentFollow maf ON maf.wAgentCodeIn = ma.wAgentCodeIn
			INNER JOIN dbo.mAgentFollowDtl mafd ON mafd.wAgentFollowRid = maf.RowID AND maf.wYearMth = mafd.wYearMth AND mafd.wStatus = maf.wStatus
			INNER JOIN dbo.mDepartment md ON md.RowID = maf.wDeptRid
			LEFT JOIN dbo.mAgentFollowDtl mafd2 ON mafd2.RowID = mafd.wOrgRID
			INNER JOIN dbo.eTeamMembers etm ON etm.wTeamRID = maf.wTeamRid AND etm.wUsrRID = mafd.wUsrRid AND etm.wYearMth = maf.wYearMth
			WHERE maf.wYearMth = '' AND md.wCode = 'DEVELOP' AND mafd.wIsMainInCharge = 'Y' AND maf.wStatus = 'A'
			AND ma.wAgentCodeIn = @pAgentCodeIn
		)
		SELECT ISNULL(ami.RowID, 0) AS RowID , 
			ISNULL(ami.RefRID, 0) AS wRefRID ,
			ma.wAgentCodeIn,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.CName ELSE ma.wCName END) AS wCName,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.EName ELSE ma.wEName END) AS wEName,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.NickName ELSE ma.wNickName END) AS wNickName,
			ami.Feature AS wFeature,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.Sex ELSE ma.wSex END) AS wSex,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.BirthDate ELSE ma.wBirthDate END) AS wBirthDate,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.AgentType ELSE ma.wAgentType END) AS wAgentType,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.AccountType ELSE ma.wAccountType END) AS wAccountType,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.Nationality ELSE ma.wNationality END) AS wNationality,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.IDType ELSE ma.wIDType END) AS wIDType,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.IDNo ELSE ma.wIDNo END) AS wIDNo,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.PassptExpiry ELSE ma.wPassptExpiry END) AS wPassptExpiry,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.Lang1 ELSE ma.wLang1 END) AS wLang1,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.Email ELSE ma.wEmail END) AS wEmail,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.SMS_Remark ELSE ma.wSMS_Remark END) AS wSMS_Remark,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.QQ ELSE ma.wQQ END) AS wQQ,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.WeChat ELSE ma.wWeChat END) AS wWeChat,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.Whatsapp ELSE ma.wWhatsapp END) AS wWhatsapp,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.Line ELSE ma.wLine END) AS wLine,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.ProvinceCode ELSE mae.wProvinceCode END) AS wProvinceCode,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.CityCode ELSE mae.wCityCode END) AS wCityCode,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN ami.CountyCode ELSE mae.wCountyCode END) AS wCountyCode,
			ami.Address AS wAddress,
			ami.PostCode AS wPostCode,
		    ami.AccountBook AS wAccountBook,
			ami.AccountBookRemark AS wAccountBookRemark,
			ami.Character AS wCharacter,
			ami.AgentExperience AS wAgentExperience,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN cy5.wCName ELSE cy.wCName END) AS wNationalityName, 
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN cy6.wCName ELSE cy2.wCName END) AS wProvinceCName, 
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN cy7.wCName ELSE cy3.wCName END) AS wCityCName, 
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN cy8.wCName ELSE cy4.wCName END) AS wCountyCName, 
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN lang2.wCName ELSE lang.wCName END) AS wLangName,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN eam.DeptRid ELSE caf.wDeptRid END) AS wDeptRid,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN eam.TeamRid ELSE caf.wTeamRid END) AS wTeamRid,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' AND @pIsNew = 'N' THEN eam.FollowBy ELSE caf.wUsrRid END) AS wFollowBy,
			eam.FollowDt AS wFollowDt,
			caf.wRole,
			ami.LoyaltyRating AS wLoyaltyRating,
			ami.FundSourceRemark AS wFundSourceRemark
		FROM dbo.mAgent ma
		LEFT JOIN SUNERP.dbo.AgentMD eam ON eam.AgentCodeIn = ma.wAgentCodeIn AND (@pRefRID IS NULL OR eam.RowID = @pRefRID)
		LEFT JOIN SUNERP.dbo.AgentMDInfo ami ON ma.wAgentCodeIn = ami.AgentCodeIn AND ami.RefRID = eam.RowID
		LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN dbo.mCountry cy ON cy.wCountryCode = ma.wNationality
		LEFT JOIN dbo.mCountryDtl cy2 ON cy2.wCountryDtlCode = mae.wProvinceCode AND cy2.wLevel = 1
		LEFT JOIN dbo.mCountryDtl cy3 ON cy3.wCountryDtlCode = mae.wCityCode AND cy3.wLevel = 2
		LEFT JOIN dbo.mCountryDtl cy4 ON cy4.wCountryDtlCode = mae.wCountyCode AND cy4.wLevel = 3
		LEFT JOIN dbo.mCountry cy5 ON cy5.wCountryCode = ami.Nationality AND ISNULL(ami.Nationality,'') <> ''
		LEFT JOIN dbo.mCountryDtl cy6 ON cy6.wCountryDtlCode = ami.ProvinceCode AND cy6.wLevel = 1 AND ISNULL(ami.ProvinceCode,'') <> ''
		LEFT JOIN dbo.mCountryDtl cy7 ON cy7.wCountryDtlCode = ami.CityCode AND cy7.wLevel = 2 AND ISNULL(ami.CityCode,'') <> ''
		LEFT JOIN dbo.mCountryDtl cy8 ON cy8.wCountryDtlCode = ami.CountyCode AND cy8.wLevel = 3 AND ISNULL(ami.CountyCode,'') <> ''
		LEFT JOIN dbo.mAgentLang lang ON lang.wLangCode = ma.wLang1
		LEFT JOIN dbo.mAgentLang lang2 ON lang2.wLangCode = ami.Lang1 AND ISNULL(ami.Lang1,'') <> ''
		LEFT JOIN cteAgentFollow caf ON ma.wAgentCodeIn = caf.wAgentCodeIn
		WHERE 
		(ma.wAgentCodeIn = @pAgentCodeIn) --AND eam.RowID = @pRefRID AND ami.wRefRID = @pRefRID
	END
	ELSE
	BEGIN
		SELECT ISNULL(ami.RowID, 0) AS RowID , 
			ISNULL(ami.RefRID, 0) AS wRefRID ,
			ma.wAgentCodeIn,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.CName ELSE ma.wCName END) AS wCName,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.EName ELSE ma.wEName END) AS wEName,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.NickName ELSE ma.wNickName END) AS wNickName,
			ami.Feature AS wFeature,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.Sex ELSE ma.wSex END) AS wSex,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.BirthDate ELSE ma.wBirthDate END) AS wBirthDate,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.AgentType ELSE ma.wAgentType END) AS wAgentType,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.AccountType ELSE ma.wAccountType END) AS wAccountType,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.Nationality ELSE ma.wNationality END) AS wNationality,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.IDType ELSE ma.wIDType END) AS wIDType,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.IDNo ELSE ma.wIDNo END) AS wIDNo,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.PassptExpiry ELSE ma.wPassptExpiry END) AS wPassptExpiry,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.Lang1 ELSE ma.wLang1 END) AS wLang1,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.Email ELSE ma.wEmail END) AS wEmail,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.SMS_Remark ELSE ma.wSMS_Remark END) AS wSMS_Remark,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.QQ ELSE ma.wQQ END) AS wQQ,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.WeChat ELSE ma.wWeChat END) AS wWeChat,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.Whatsapp ELSE ma.wWhatsapp END) AS wWhatsapp,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.Line ELSE ma.wLine END) AS wLine,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.ProvinceCode ELSE mae.wProvinceCode END) AS wProvinceCode,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.CityCode ELSE mae.wCityCode END) AS wCityCode,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN ami.CountyCode ELSE mae.wCountyCode END) AS wCountyCode,
			ami.Address AS wAddress,
			ami.PostCode AS wPostCode,
		    ami.AccountBook AS wAccountBook,
			ami.AccountBookRemark AS wAccountBookRemark,
			ami.Character AS wCharacter,
			ami.AgentExperience AS wAgentExperience,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN cy5.wCName ELSE cy.wCName END) AS wNationalityName, 
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN cy6.wCName ELSE cy2.wCName END) AS wProvinceCName, 
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN cy7.wCName ELSE cy3.wCName END) AS wCityCName, 
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN cy8.wCName ELSE cy4.wCName END) AS wCountyCName, 
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN lang2.wCName ELSE lang.wCName END) AS wLangName,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN eam.DeptRid ELSE 0 END) AS wDeptRid,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN eam.TeamRid ELSE 0 END) AS wTeamRid,
			(CASE WHEN ISNULL(eam.RecStatus,'') = '' OR ISNULL(eam.AgentCodeIn,'') = '' THEN eam.FollowBy ELSE 0 END) AS wFollowBy,
			eam.FollowDt AS wFollowDt,
			'' as wRole,
			ami.LoyaltyRating AS wLoyaltyRating,
			ami.FundSourceRemark AS wFundSourceRemark
		FROM SUNERP.dbo.AgentMD eam
		LEFT JOIN dbo.mAgent ma ON eam.AgentCodeIn = ma.wAgentCodeIn AND (@pRefRID IS NULL OR eam.RowID = @pRefRID)
		LEFT JOIN SUNERP.dbo.AgentMDInfo ami ON ami.RefRID = eam.RowID
		LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN dbo.mCountry cy ON cy.wCountryCode = ma.wNationality
		LEFT JOIN dbo.mCountryDtl cy2 ON cy2.wCountryDtlCode = mae.wProvinceCode AND cy2.wLevel = 1
		LEFT JOIN dbo.mCountryDtl cy3 ON cy3.wCountryDtlCode = mae.wCityCode AND cy3.wLevel = 2
		LEFT JOIN dbo.mCountryDtl cy4 ON cy4.wCountryDtlCode = mae.wCountyCode AND cy4.wLevel = 3
		LEFT JOIN dbo.mCountry cy5 ON cy5.wCountryCode = ami.Nationality AND ISNULL(ami.Nationality,'') <> ''
		LEFT JOIN dbo.mCountryDtl cy6 ON cy6.wCountryDtlCode = ami.ProvinceCode AND cy6.wLevel = 1 AND ISNULL(ami.ProvinceCode,'') <> ''
		LEFT JOIN dbo.mCountryDtl cy7 ON cy7.wCountryDtlCode = ami.CityCode AND cy7.wLevel = 2 AND ISNULL(ami.CityCode,'') <> ''
		LEFT JOIN dbo.mCountryDtl cy8 ON cy8.wCountryDtlCode = ami.CountyCode AND cy8.wLevel = 3 AND ISNULL(ami.CountyCode,'') <> ''
		LEFT JOIN dbo.mAgentLang lang ON lang.wLangCode = ma.wLang1
		LEFT JOIN dbo.mAgentLang lang2 ON lang2.wLangCode = ami.Lang1 AND ISNULL(ami.Lang1,'') <> ''
		WHERE 
		(eam.IDNo = @pIDNo)
	END

END


GO
