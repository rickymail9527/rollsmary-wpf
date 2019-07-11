
CREATE PROCEDURE [apiGet].[SCM_GetCustSummary] (
	/*
		exec [apiGet].[SCM_GetCustSummary] N'', '', 0, 0, 'A', 1, 20
	*/
	@pSearchStr NVARCHAR(50),
	@pAgentCodeIn VARCHAR(14),
	@pCustomerRid BIGINT,
	@pUpLvlCustomerRid BIGINT,
	@pStatus CHAR(1),
	@pPageNumber INT = 1,
	@pPageSize INT = 20
	)
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT mc.RowID ,
           mc.wCompNo ,
           mc.wCageCodeIn ,
           mc.wAgentCodeIn ,
           mc.wCustCName ,
           mc.wCustEName ,
           mc.wNickName ,
           mc.wFeatureRemark ,
           mc.wLikeRemark ,
           mc.wAddress ,
           mc.wOccupation ,
           mc.wPost ,
           mc.wSex ,
           mc.wBirthDate ,
           mc.wBirthNationality ,
           mc.wIDType ,
           mc.wIDNationality ,
           mc.wStatus ,
           mc.wType ,
           mc.wUpdBy ,
           mc.wUpdDt ,
           mc.wIDNo ,
           mc.wEliteCodeIn ,
           mc.wGroup ,
           mc.wImportRid ,
           mc.wIsTelbet ,
           mc.wTelbCustomerID ,
           mc.wTelbPw ,
           mc.wTelbSMS ,
           mc.wTelbCreditType ,
           mc.wTelbCredit ,
           mc.wTelbExpireDate ,
           mc.wTelbCurrCode ,
           mc.wTelbWrittenLang ,
           mc.wGameOpUserId ,
           mc.wTelbBPlayRatio ,
           mc.wTelbCustomerNumID ,
           mc.wTelbShadowLoginID ,
           mc.wTelbShadowLoginPw ,
           mc.wCreateDateTime ,
           mc.wTelbNotifyAgent ,
           mc.wIsSysTelbPw ,
           mc.wToUpdateRID ,
           mc.wRemark ,
           mc.wIsTelbPremiumAcc ,
           mc.wUpLvlCustomerRid
	FROM dbo.mCustomer mc
	WHERE (
			mc.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND (
			mc.RowID = @pCustomerRid
			OR @pCustomerRid = 0
			)
		AND (
			mc.wUpLvlCustomerRid = @pUpLvlCustomerRid
			OR @pUpLvlCustomerRid = 0
			)
		AND (
			mc.wStatus = @pStatus
			OR @pStatus = ' '
			)
		AND (
			mc.wTelbCustomerID LIKE '%' + @pSearchStr + '%'
			OR mc.wTelbCustomerNumID LIKE '%' + @pSearchStr + '%'
			OR mc.wCustCName LIKE N'%' + @pSearchStr + N'%'
			OR mc.wGameOpUserId LIKE '%' + @pSearchStr + '%'
			)
		AND mc.wIsTelbet = 'Y'
		AND mc.wTelbAcctVer = 2
	ORDER BY mc.wCreateDateTime DESC OFFSET (@pPageNumber - 1) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY

END