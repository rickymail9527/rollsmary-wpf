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
			ISNULL(ami.wRefRID, 0) AS wRefRID ,
			ami.wAgentCodeIn,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wCName ELSE ma.wCName END) AS wCName,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wEName ELSE ma.wEName END) AS wEName,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wNickName ELSE ma.wNickName END) AS wNickName,
			ami.wFeature,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wSex ELSE ma.wSex END) AS wSex,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wBirthDate ELSE ma.wBirthDate END) AS wBirthDate,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wAgentType ELSE ma.wAgentType END) AS wAgentType,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wAccountType ELSE ma.wAccountType END) AS wAccountType,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wNationality ELSE ma.wNationality END) AS wNationality,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wIDType ELSE ma.wIDType END) AS wIDType,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wIDNo ELSE ma.wIDNo END) AS wIDNo,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wPassptExpiry ELSE ma.wPassptExpiry END) AS wPassptExpiry,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wLang1 ELSE ma.wLang1 END) AS wLang1,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wEmail ELSE ma.wEmail END) AS wEmail,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wSMS_Remark ELSE ma.wSMS_Remark END) AS wSMS_Remark,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wQQ ELSE ma.wQQ END) AS wQQ,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wWeChat ELSE ma.wWeChat END) AS wWeChat,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wWhatsapp ELSE ma.wWhatsapp END) AS wWhatsapp,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wLine ELSE ma.wLine END) AS wLine,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wProvinceCode ELSE mae.wProvinceCode END) AS wProvinceCode,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wCityCode ELSE mae.wCityCode END) AS wCityCode,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN ami.wCountyCode ELSE mae.wCountyCode END) AS wCountyCode,
			ami.wAddress,
			ami.wPostCode,
		    ami.wAccountBook,
			ami.wAccountBookRemark,
			ami.wCharacter,
			ami.wAgentExperience,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN cy5.wCName ELSE cy.wCName END) AS wNationalityName, 
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN cy6.wCName ELSE cy2.wCName END) AS wProvinceCName, 
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN cy7.wCName ELSE cy3.wCName END) AS wCityCName, 
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN cy8.wCName ELSE cy4.wCName END) AS wCountyCName, 
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN lang2.wCName ELSE lang.wCName END) AS wLangName,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN eam.wDeptRid ELSE caf.wDeptRid END) AS wDeptRid,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN eam.wTeamRid ELSE caf.wTeamRid END) AS wTeamRid,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' AND @pIsNew = 'N' THEN eam.wFollowBy ELSE caf.wUsrRid END) AS wFollowBy,
			eam.wFollowDt,
			caf.wRole,
			ami.wLoyaltyRating,
			ami.wFundSourceRemark
		FROM dbo.mAgent ma
		LEFT JOIN dbo.eAgentMD eam ON eam.wAgentCodeIn = ma.wAgentCodeIn AND (@pRefRID IS NULL OR eam.RowID = @pRefRID)
		LEFT JOIN dbo.eAgentMDInfo ami ON ma.wAgentCodeIn = ami.wAgentCodeIn AND ami.wRefRID = eam.RowID
		LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN dbo.mCountry cy ON cy.wCountryCode = ma.wNationality
		LEFT JOIN dbo.mCountryDtl cy2 ON cy2.wCountryDtlCode = mae.wProvinceCode AND cy2.wLevel = 1
		LEFT JOIN dbo.mCountryDtl cy3 ON cy3.wCountryDtlCode = mae.wCityCode AND cy3.wLevel = 2
		LEFT JOIN dbo.mCountryDtl cy4 ON cy4.wCountryDtlCode = mae.wCountyCode AND cy4.wLevel = 3
		LEFT JOIN dbo.mCountry cy5 ON cy5.wCountryCode = ami.wNationality AND ISNULL(ami.wNationality,'') <> ''
		LEFT JOIN dbo.mCountryDtl cy6 ON cy6.wCountryDtlCode = ami.wProvinceCode AND cy6.wLevel = 1 AND ISNULL(ami.wProvinceCode,'') <> ''
		LEFT JOIN dbo.mCountryDtl cy7 ON cy7.wCountryDtlCode = ami.wCityCode AND cy7.wLevel = 2 AND ISNULL(ami.wCityCode,'') <> ''
		LEFT JOIN dbo.mCountryDtl cy8 ON cy8.wCountryDtlCode = ami.wCountyCode AND cy8.wLevel = 3 AND ISNULL(ami.wCountyCode,'') <> ''
		LEFT JOIN dbo.mAgentLang lang ON lang.wLangCode = ma.wLang1
		LEFT JOIN dbo.mAgentLang lang2 ON lang2.wLangCode = ami.wLang1 AND ISNULL(ami.wLang1,'') <> ''
		LEFT JOIN cteAgentFollow caf ON ma.wAgentCodeIn = caf.wAgentCodeIn
		WHERE 
		(ma.wAgentCodeIn = @pAgentCodeIn) --AND eam.RowID = @pRefRID AND ami.wRefRID = @pRefRID
	END
	ELSE
	BEGIN
		SELECT ISNULL(ami.RowID, 0) AS RowID , 
			ISNULL(ami.wRefRID, 0) AS wRefRID ,
			ami.wAgentCodeIn,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wCName ELSE ma.wCName END) AS wCName,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wEName ELSE ma.wEName END) AS wEName,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wNickName ELSE ma.wNickName END) AS wNickName,
			ami.wFeature,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wSex ELSE ma.wSex END) AS wSex,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wBirthDate ELSE ma.wBirthDate END) AS wBirthDate,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wAgentType ELSE ma.wAgentType END) AS wAgentType,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wAccountType ELSE ma.wAccountType END) AS wAccountType,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wNationality ELSE ma.wNationality END) AS wNationality,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wIDType ELSE ma.wIDType END) AS wIDType,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wIDNo ELSE ma.wIDNo END) AS wIDNo,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wPassptExpiry ELSE ma.wPassptExpiry END) AS wPassptExpiry,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wLang1 ELSE ma.wLang1 END) AS wLang1,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wEmail ELSE ma.wEmail END) AS wEmail,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wSMS_Remark ELSE ma.wSMS_Remark END) AS wSMS_Remark,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wQQ ELSE ma.wQQ END) AS wQQ,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wWeChat ELSE ma.wWeChat END) AS wWeChat,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wWhatsapp ELSE ma.wWhatsapp END) AS wWhatsapp,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wLine ELSE ma.wLine END) AS wLine,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wProvinceCode ELSE mae.wProvinceCode END) AS wProvinceCode,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wCityCode ELSE mae.wCityCode END) AS wCityCode,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN ami.wCountyCode ELSE mae.wCountyCode END) AS wCountyCode,
			ami.wAddress,
			ami.wPostCode,
		    ami.wAccountBook,
			ami.wAccountBookRemark,
			ami.wCharacter,
			ami.wAgentExperience,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN cy5.wCName ELSE cy.wCName END) AS wNationalityName, 
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN cy6.wCName ELSE cy2.wCName END) AS wProvinceCName, 
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN cy7.wCName ELSE cy3.wCName END) AS wCityCName, 
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN cy8.wCName ELSE cy4.wCName END) AS wCountyCName, 
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN lang2.wCName ELSE lang.wCName END) AS wLangName,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN eam.wDeptRid ELSE 0 END) AS wDeptRid,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN eam.wTeamRid ELSE 0 END) AS wTeamRid,
			(CASE WHEN ISNULL(eam.wStatus,'') = '' OR ISNULL(eam.wAgentCodeIn,'') = '' THEN eam.wFollowBy ELSE 0 END) AS wFollowBy,
			eam.wFollowDt,
			'' as wRole,
			ami.wLoyaltyRating,
			ami.wFundSourceRemark
		FROM dbo.eAgentMD eam
		LEFT JOIN dbo.mAgent ma ON eam.wAgentCodeIn = ma.wAgentCodeIn AND (@pRefRID IS NULL OR eam.RowID = @pRefRID)
		LEFT JOIN dbo.eAgentMDInfo ami ON ami.wRefRID = eam.RowID
		LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN dbo.mCountry cy ON cy.wCountryCode = ma.wNationality
		LEFT JOIN dbo.mCountryDtl cy2 ON cy2.wCountryDtlCode = mae.wProvinceCode AND cy2.wLevel = 1
		LEFT JOIN dbo.mCountryDtl cy3 ON cy3.wCountryDtlCode = mae.wCityCode AND cy3.wLevel = 2
		LEFT JOIN dbo.mCountryDtl cy4 ON cy4.wCountryDtlCode = mae.wCountyCode AND cy4.wLevel = 3
		LEFT JOIN dbo.mCountry cy5 ON cy5.wCountryCode = ami.wNationality AND ISNULL(ami.wNationality,'') <> ''
		LEFT JOIN dbo.mCountryDtl cy6 ON cy6.wCountryDtlCode = ami.wProvinceCode AND cy6.wLevel = 1 AND ISNULL(ami.wProvinceCode,'') <> ''
		LEFT JOIN dbo.mCountryDtl cy7 ON cy7.wCountryDtlCode = ami.wCityCode AND cy7.wLevel = 2 AND ISNULL(ami.wCityCode,'') <> ''
		LEFT JOIN dbo.mCountryDtl cy8 ON cy8.wCountryDtlCode = ami.wCountyCode AND cy8.wLevel = 3 AND ISNULL(ami.wCountyCode,'') <> ''
		LEFT JOIN dbo.mAgentLang lang ON lang.wLangCode = ma.wLang1
		LEFT JOIN dbo.mAgentLang lang2 ON lang2.wLangCode = ami.wLang1 AND ISNULL(ami.wLang1,'') <> ''
		WHERE 
		(eam.wIDNo = @pIDNo)
	END

END

GO
