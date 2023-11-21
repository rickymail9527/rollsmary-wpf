SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [mtb].[GetTelbCustomer_ByRowID] @pRowID BIGINT

--EXEC [spq].[GetTelbCustomer_ByRowID]  10085
--2020-06-30,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 
AS
BEGIN
    SET NOCOUNT ON;
    ;WITH cteData
    AS (SELECT mc.RowID,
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
               CASE
                   WHEN
                   (
                       e.wFileData IS NULL
                       OR e.wFileData = ''
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END AS wHavephoto,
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
               mc.wTelbBPlayRatio,
               mc.wTelbCustomerNumID,
               mc.wTelbShadowLoginID,
               mc.wTelbShadowLoginPw,
               ma.wTelbCashType,
               mc.wType,
               mc.wEliteCodeIn,
               mc.wGameOpUserId,
               mc.wUpLvlCustomerRid,
               mc.wPlatform,
               mc.wIsTelbPremiumAcc
        FROM RollsMary.dbo.mCustomer AS mc
            LEFT JOIN
            (
                SELECT mcb.wCustomerRID,
                       SUM(mcb.wTelBChip) AS wTelBChip
                FROM RollsMary.dbo.mCustomerBal mcb
                WHERE mcb.wCurrCode = 'CNY'
                GROUP BY mcb.wCustomerRID
            ) a
                ON mc.RowID = a.wCustomerRID
            OUTER APPLY
        (
            SELECT TOP 1
                   ed.wFileData,
                   ed.wRefRID
            FROM RollsMary_Doc.dbo.eDocument AS ed
            WHERE ed.wType = 'ID'
                  AND ed.wRefTable = 'mCustomer'
                  AND ed.wSizeType = 'M'
                  AND ed.wStatus = 'A'
                  AND mc.RowID = ed.wRefRID
            ORDER BY ed.wUpdDt DESC
        ) AS e
            LEFT OUTER JOIN RollsMary.dbo.mAgent AS ma
                ON mc.wAgentCodeIn = ma.wAgentCodeIn
            LEFT OUTER JOIN RollsMary.dbo.mUsr AS mu
                ON mc.wUpdBy = mu.RowID)
    SELECT RowID,
           wCompNo AS CompNo,
           wCageCodeIn AS CageCodeIn,
           wAgentCode AS AgentCode,
           wAgentCodeIn AS AgentCodeIn,
           wAgentCName AS AgentCName,
           wAgentEName AS AgentEName,
           wCustCName AS CustCName,
           wCustEName AS CustEName,
           wIDNo AS IDNo,
           wNickName AS NickName,
           wFeatureRemark AS FeatureRemark,
           wAddress AS Address,
           wOccupation AS Occupation,
           wPost AS Post,
           wSex AS Sex,
           wBirthDate AS BirthDate,
           wBirthNationality AS BirthNationality,
           wIDType AS IDType,
           wIDNationality AS IDNationality,
           wHavephoto AS Havephoto,
           wCName AS CName,
           wStatus AS RecStatus,
           wLikeRemark AS LikeRemark,
           wUpdBy AS UpdBy,
           wUpdDt AS UpdDt,
           wLineGrp AS LineGrp,
           wViewGrp AS ViewGrp,
           wAgentCode_Display AS AgentCode_Display,
           wAgentCode_Old AS AgentCode_Old,
           wIDCopy AS IDCopy,
           wGroup AS CustGroup,
           wImportRid AS ImportRid,
           wTelbCurrCode AS TelbCurrCode,
           wTelbWrittenLang AS TelbWrittenLang,
           wIsTelbet AS IsTelbet,
           wTelbCustomerID AS TelbCustomerID,
           wTelbPw AS TelbPw,
           wTelbSMS AS TelbSMS,
           wTelbCreditType AS TelbCreditType,
           wTelbCredit AS TelbCredit,
           wTelbExpireDate AS TelbExpireDate,
           wIsSetCustomerID AS IsSetCustomerID,
           wIsSetPassword AS IsSetPassword,
           wIsSetShadowPw AS IsSetShadowPw,
           wTelBChip AS TelBChip,
           wTelbBPlayRatio AS TelbBPlayRatio,
           wTelbCustomerNumID AS TelbCustomerNumID,
           wTelbShadowLoginID AS TelbShadowLoginID,
           wTelbShadowLoginPw AS TelbShadowLoginPw,
           wTelbCashType AS TelbCashType,
           wType AS RecType,
           wEliteCodeIn AS EliteCodeIn,
           wGameOpUserId AS GameOpUserId,
           wUpLvlCustomerRid AS UpLvlCustomerRid,
           cd.wPlatform AS CustPlatform,
           cd.wIsTelbPremiumAcc AS IsTelbPremiumAcc
    FROM cteData cd
    WHERE RowID = @pRowID;
END;
GO
