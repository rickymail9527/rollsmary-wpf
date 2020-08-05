SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerForST]
	@pCustomerRid  BIGINT

	--EXEC  [spq].[GetCustomerForST]  10085
	--2020-06-30,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteData AS 
		(
			SELECT      mc.RowID, mc.wCompNo,mc.wCageCodeIn, ma.wAgentCode, mc.wAgentCodeIn,ma.wCName AS wAgentCName,
						ma.wEName AS wAgentEName, mc.wCustCName, mc.wCustEName, mc.wIDNo, mc.wNickName, mc.wFeatureRemark, mc.wAddress, 
						mc.wOccupation, mc.wPost, mc.wSex, mc.wBirthDate, mc.wBirthNationality, mc.wIDType, mc.wIDNationality,CASE WHEN (e.wFileData IS NULL OR  e.wFileData = '') THEN 'N' ELSE 'Y' END AS wHavephoto,
						mu.wCName, mc.wStatus, mc.wLikeRemark, mc.wUpdBy, mc.wUpdDt, ma.wLineGrp, ma.wAgentCode_Display, ma.wAgentCode_Old,
						e.wFileData AS wIDCopy, mc.wGroup, mc.wImportRid,
						mc.wTelbCurrCode,wTelbWrittenLang,
						mc.wIsTelbet,mc.wTelbCustomerID,mc.wTelbPw,mc.wTelbSMS,mc.wTelbCreditType,mc.wTelbCredit,mc.wTelbExpireDate,'N' AS wIsSetCustomerID,'N' AS wIsSetPassword
			FROM    dbo.mCustomer AS mc
					OUTER APPLY (
						SELECT TOP 1 ed.wFileData,
							ed.wRefRID
						FROM RollsMary_Doc.dbo.eDocument AS ed
						WHERE ed.wType ='ID'
							AND  ed.wRefTable = 'mCustomer'
							AND  ed.wSizeType = 'M'
							AND  ed.wStatus = 'A'
							AND  mc.RowID = ed.wRefRID 
						ORDER BY ed.wUpdDt DESC 
						) AS e  LEFT OUTER JOIN
					dbo.mAgent AS ma ON mc.wAgentCodeIn = ma.wAgentCodeIn LEFT OUTER JOIN
					dbo.mUsr AS mu ON mc.wUpdBy = mu.RowID
			)
		SELECT TOP 1 * FROM cteData 
			WHERE RowID = @pCustomerRid
END
GO
