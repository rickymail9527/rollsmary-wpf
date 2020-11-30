SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentAuthTelStatusList]
(
	/*
	   Finance App
	   12.2 Get Agent Auth Tel Status List  授權人-獲取授權人電話狀態列表

	   EXEC [apiGet].[Finance_GetAgentAuthTelStatusList]  '10000000015883'
	*/

	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


	SELECT  ma.wAgentCode, 
			ma.wAgentCode_Display,
			ma.wAgentCodeIn, 
			ma.wCName, 
			eust.RowID,
			eust.wCustomerRid,
			eust.wType,
			eust.wUserLineGrp,
			eust.wDialCode, 
			eust.wTel, 
			eust.wSMSGrp,
			eust.wSeq,
			eust.wManageLvlAgentCodeIn,
			eust.wCountryCode,
			eust.wSunBinding,
			eust.wUpdBy,
			eust.wUpdDt,
			eust.wStatus,
			ma.wNickName, 
			ISNULL(faali.IsActive, 'N') AS IsActive
	FROM RollsMary.dbo.eUsrSMSTel eust 
		LEFT JOIN SUNERP.dbo.FinanceAppsLoginInfo faali ON eust.wTel = faali.Tel AND eust.wDialCode = faali.DialCode AND faali.IsActive = 'Y'
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = eust.wAgentCodeIn
	WHERE eust.wAgentCodeIn = @pAgentCodeIn  AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus = 'A'
END
GO
