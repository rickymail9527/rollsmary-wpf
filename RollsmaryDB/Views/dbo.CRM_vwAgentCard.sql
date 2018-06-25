SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[CRM_vwAgentCard] 
AS

SELECT 
	ac.RowID, ac.wMainCardCodeIn, ac.wCardCodeIn, ac.wCardNo, ac.wCName_First, ac.wCName_Last, ac.wEName_First, ac.wEName_Last, ac.wBirthDay, ac.wIdNo, ac.wTelCountryCode, ac.wTelNo, ac.wShowIOU, ac.wShowIOU_DnLv, ac.wShowDeposit, ac.wShowDepositCard, ac.wShowRoll, ac.wShowRoll_DnLv, ac.wShowExp, ac.wShowComm, ac.wShowDrink, ac.wCardPass, ac.wCreditType, ac.wCreditAmt, ac.wRemark, ac.wType, ac.wStatus, ac.wExpireDate, ac.wUpdDt, 
    a.wAgentCode
FROM
	mAgentCard ac
LEFT JOIN
	mAgent a ON a.wAgentCodeIn = ac.wAgentCodeIn AND a.wAgentCode LIKE 'B%'




GO
