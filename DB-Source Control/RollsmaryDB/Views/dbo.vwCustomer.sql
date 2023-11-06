SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO










CREATE VIEW [dbo].[vwCustomer]
AS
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
	ma.wAgentCode_Src,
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
	mc.wTelbBPlayRatio,
	mc.wTelbCustomerNumID,
	mc.wTelbShadowLoginID,
	mc.wTelbShadowLoginPw,
	mc.wTelbCreditType AS wTelbCashType,
	mc.wTelbNotifyAgent,
	mc.wGameOpUserId,
	mc.wIsSysTelbPw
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






GO
