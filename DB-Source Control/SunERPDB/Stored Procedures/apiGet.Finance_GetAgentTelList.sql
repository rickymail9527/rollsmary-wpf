SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentTelList]
(
/*
	15.1 .Get Agent Tel List  BO 獲取戶口的電話列表

	EXEC [apiGet].[Finance_GetAgentTelList] @pType = '', @pStatus = '', @pSearchOption = N''
*/
	@pType			VARCHAR(50),	-- AUTH, AGENT
	@pStatus		VARCHAR(10),    -- A, I, T
	@pSearchOption  NVARCHAR(50)    -- Search for wAgentCode/ wAgentCode_Old/ wCName/ wDialCode+wTel
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT DISTINCT
		eust.wSeq, 
		eust.wCountryCode,
		eust.wDialCode,
		eust.wTel,
		eust.wAgentCodeIn,
		CASE WHEN ali.AgentCodeIn IS NULL THEN 'I' WHEN ali.IsActive = 'Y' THEN 'A' ELSE 'T' END AS AppsStatus,
		ISNULL(ali.NeedSpecialOTP, 'N') AS NeedSpecialOTP,
		'Y' AS SunBinding,
		ma.wAgentCode_Old,
		ma.wAgentCode,
		ma.wCName,
		ma.wType,
		ma.wAuthIdentity,
		ma.wSex,
		ma.wStatus AS wAccountStatus,
		ISNULL(mlu.wTitle,'') AS wAccountTypeTitle,
		ISNULL(mlu.wDescr,'') AS wAccountTypeDesc
	FROM Rollsmary.dbo.eUsrSMSTel eust
	INNER JOIN RollsMary.dbo.mAgent ma ON eust.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wCode =  ma.wAccountType
	LEFT JOIN SUNERP.dbo.FinanceAppsLoginInfo ali ON ali.AgentCodeIn = eust.wAgentCodeIn AND ali.DialCode = eust.wDialCode AND ali.Tel = eust.wTel AND IsActive = 'A'
	INNER JOIN string_split(@pType, ',') t ON (ISNULL(t.value, '')  = '' OR ma.wType = t.value)
	INNER JOIN string_split(@pStatus, ',') s ON (ISNULL(s.value, '')  = '' OR ma.wStatus = s.value)
	WHERE eust.wSMSGrp ='TEL_GRP_APP'
	AND   eust.wStatus <> 'T'
	AND  (@pSearchOption = '' 
			OR
			(	ma.wAgentCode	           LIKE '%' + @pSearchOption + '%' 
			 OR ma.wAgentCode_Old          LIKE '%' + @pSearchOption + '%' 
			 OR ma.wCName                  LIKE '%' + @pSearchOption + '%' 
			 OR eust.wDialCode + eust.wTel LIKE '%' + @pSearchOption + '%'
			)
		 )
	ORDER BY eust.wSeq, eust.wTel

	
END





GO
