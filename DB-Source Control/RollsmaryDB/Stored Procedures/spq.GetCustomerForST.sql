SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerForST]
	@pCustomerRid  BIGINT
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteData AS 
		(
			SELECT      mc.RowID, mc.wCompNo,mc.wCageCodeIn, ma.wAgentCode, mc.wAgentCodeIn,ma.wCName AS wAgentCName,
						ma.wEName AS wAgentEName, mc.wCustCName, mc.wCustEName, mc.wIDNo, mc.wNickName, mc.wFeatureRemark, mc.wAddress, 
						mc.wOccupation, mc.wPost, mc.wSex, mc.wBirthDate, mc.wBirthNationality, mc.wIDType, mc.wIDNationality, CASE WHEN (mcp.wIDCopy IS NULL OR  mcp.wIDCopy = '') 
						THEN 'N' ELSE 'Y' END AS wHavephoto, mu.wCName, mc.wStatus, mc.wLikeRemark, mc.wUpdBy, mc.wUpdDt, ma.wLineGrp, ma.wAgentCode_Display, ma.wAgentCode_Old,
						mcp.wIDCopy, mc.wGroup, mc.wImportRid,
						mc.wTelbCurrCode,wTelbWrittenLang,
						mc.wIsTelbet,mc.wTelbCustomerID,mc.wTelbPw,mc.wTelbSMS,mc.wTelbCreditType,mc.wTelbCredit,mc.wTelbExpireDate,'N' AS wIsSetCustomerID,'N' AS wIsSetPassword
			FROM    dbo.mCustomer AS mc LEFT OUTER JOIN
					dbo.mCustomerPhoto AS mcp ON mc.RowID = mcp.wRefRid LEFT OUTER JOIN
					dbo.mAgent AS ma ON mc.wAgentCodeIn = ma.wAgentCodeIn LEFT OUTER JOIN
					dbo.mUsr AS mu ON mc.wUpdBy = mu.RowID
			)
		SELECT TOP 1 * FROM cteData 
			WHERE RowID = @pCustomerRid
END
GO
