SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomer_ByRowID_WebApi]
	@pRowID	 BIGINT

	--EXEC  [spq].[GetCustomer_ByRowID_WebApi]   10085
	--2020-06-30,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 
AS
BEGIN
	SET NOCOUNT ON;
	;WITH cteData
	AS(
		SELECT mc.RowID,
			mc.wCompNo,
			mc.wCageCodeIn,
			ma.wAgentCode,
			mc.wAgentCodeIn,
			ma.wCName AS wAgentCName,
			ma.wEName AS wAgentEName,
			mc.wCustCName,
			mc.wCustEName,
			mc.wIDNo,
			mc.wNickName,
			mc.wFeatureRemark,
			mc.wAddress,
			mc.wOccupation,
			mc.wPost,
			mc.wSex,
			mc.wBirthDate,
			mc.wBirthNationality,
			mc.wIDType,
			mc.wIDNationality,
			--CASE WHEN (mcp.wIDCopy IS NULL OR  mcp.wIDCopy = '') THEN 'N' ELSE 'Y' END AS wHavephoto,
			CASE WHEN (e.wFileData IS NULL OR  e.wFileData = '') THEN 'N' ELSE 'Y' END AS wHavephoto,
			mu.wCName,
			mc.wStatus,
			mc.wLikeRemark,
			mc.wUpdBy,
			mc.wUpdDt,
			ma.wLineGrp,
			ma.wViewGrp,
			ma.wAgentCode_Display,
			ma.wAgentCode_Old,
			--mcp.wIDCopy,
			e.wFileData AS wIDCopy,
			mc.wGroup,
			mc.wImportRid,
			mc.wTelbCurrCode,
			wTelbWrittenLang,
			mc.wIsTelbet,
			mc.wTelbCustomerID,
			mc.wTelbPw,
			mc.wTelbSMS,
			mc.wTelbCreditType,
			mc.wTelbCredit,
			mc.wTelbExpireDate,
			'N' AS wIsSetCustomerID,
			'N' AS wIsSetPassword,
			'N' AS wIsSetShadowPw,
			a.wTelBChip,
			mc.wType,
			mc.wEliteCodeIn,
			mc.wGameOpUserId,
			mc.wTelbBPlayRatio,
			mc.wTelbCustomerNumID,
			mc.wTelbShadowLoginID,
			mc.wTelbShadowLoginPw,
			mc.wCreateDateTime,
			mc.wTelbNotifyAgent,
			mc.wIsSysTelbPw,
			mc.wRemark,
			mc.wIsTelbPremiumAcc,
			mc.wUpLvlCustomerRid,
			mc.wTelbAcctVer,
			mc.wPlatform
		FROM dbo.mCustomer AS mc
		LEFT JOIN (
			SELECT mcb.wCustomerRID,
				SUM(mcb.wTelBChip) AS wTelBChip
			FROM dbo.mCustomerBal mcb
			WHERE mcb.wCurrCode = 'CNY'
			GROUP BY mcb.wCustomerRID
			) a
			ON mc.RowID = a.wCustomerRID
		OUTER APPLY (
			SELECT TOP 1 ed.wFileData,
				ed.wRefRID
			FROM RollsMary_Doc.dbo.eDocument AS ed
			WHERE ed.wType ='ID'
				AND  ed.wSizeType = 'M'
				AND  ed.wStatus = 'A'
				AND  mc.RowID = ed.wRefRID 
			ORDER BY ed.wUpdDt DESC 
			) AS e
		LEFT OUTER JOIN dbo.mAgent AS ma
			ON mc.wAgentCodeIn = ma.wAgentCodeIn
		LEFT OUTER JOIN dbo.mUsr AS mu
			ON mc.wUpdBy = mu.RowID
	)
	SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName, wFeatureRemark, wLikeRemark, wAddress,wOccupation, wPost, 
		   wSex, wBirthDate, wBirthNationality, wIDType, wIDNationality, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn, wGroup, wImportRid,wIsTelbet,
		   wTelbCustomerID,wTelbPw,wTelbSMS,wTelbCreditType,wTelbCredit,wTelbExpireDate,wTelbCurrCode,wTelbWrittenLang,wAgentCode_Old,wIsSetCustomerID,wIsSetPassword,wIsSetShadowPw,
		   wGameOpUserId, wTelbBPlayRatio, wTelbCustomerNumID, wTelbShadowLoginID, wTelbShadowLoginPw, wCreateDateTime, wTelbNotifyAgent, wIsSysTelbPw, wRemark, wIsTelbPremiumAcc, wUpLvlCustomerRid, wTelbAcctVer,
		   cd.wPlatform
		FROM cteData cd
		WHERE RowID = @pRowID;
END
GO
