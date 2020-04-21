SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE VIEW [dbo].[vwAgentCard]
AS
SELECT
	ac.RowID, ac.wCompNo, ac.wAgentCodeIn, ac.wMainCardCodeIn, ac.wCardCodeIn, ac.wCardNo, ac.wCName_First, ac.wCName_Last, 
	ac.wEName_First, ac.wEName_Last, ac.wBirthDay, ac.wIdNo, ac.wTelCountryCode, ac.wTelNo, ac.wShowIOU, ac.wShowIOU_DnLv, 
	ac.wShowDeposit, ac.wShowDepositCard, ac.wShowRoll, ac.wShowRoll_DnLv, ac.wShowExp, ac.wShowComm, ac.wShowDrink, 
	ac.wCardPass, ac.wCreditType, ac.wCreditAmt, ac.wRemark, ac.wType, ac.wStatus, ac.wExpireDate, ac.wUpdBy, ac.wUpdDt,ac.wIsReceive, 
    a.wAgentCode, a.wCName AS wAgentCName, a.wNickName AS wAgentNickName, a.wAgentCode_Old AS wAgentCodeOld, a.wLineGrp, a.wViewGrp,
    aMain.wAgentCode AS wMainAgentCode, aMain.wCName AS wMainAgentCName, aMain.wNickName AS wMainAgentNickName,
    acMain.wCardNo AS wMainCardNo,
    (SELECT TOP 1 wBal FROM eAgentCardCashTran WHERE wCardCodeIn = ac.wCardCodeIn ORDER BY wCurDateTime DESC) AS wCashBal,
	lu.wTitle AS wCardType,
    u.wCName AS wUpdByCName, a.wAgentCode_Display
FROM
	mAgentCard ac
LEFT JOIN
	mAgent a ON a.wAgentCodeIn = ac.wAgentCodeIn
LEFT JOIN
	mAgentCard acMain ON acMain.wCardCodeIn = ac.wMainCardCodeIn
LEFT JOIN
	mAgent aMain ON aMain.wAgentCodeIn = acMain.wAgentCodeIn
LEFT JOIN
	mLookup lu WITH (NOLOCK) ON lu.wType = 'CardType' AND lu.wCode = ac.wType
LEFT JOIN
	mUsr u WITH (NOLOCK) ON ac.wUpdBy = u.RowID







GO
