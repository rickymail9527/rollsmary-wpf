SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [testvipRpt].[vwBonusGiftRecord_VIP] AS 

SELECT a.rowId, a.wCompNo, b.wDeptCode_CRM AS wReqDeptCode_CRM, a.wReqAgentCodeIn, a.wDate, a.wRecipient, 
a.wCurrCode, a.wAmount, c.wTitle AS wType, d.wTitle AS wSubType, a.wRemark, a.wIsReceived, 
a.wCost, a.wStatus, a.wUpdDt, a.wReqCounterRid, a.wReqStaffRid, a.wReasonCd
FROM 
crm.[testvipRpt].[vwGift] a
INNER JOIN rollsmary.dbo.mDepartment b ON a.wReqDeptCd = b.wCode AND b.wUserLineGrp = ''
LEFT JOIN crm.[testvipRpt].[vwMLookup] c ON a.wType = c.wCode AND c.wType = 'GIFT_TYPE' AND c.wLangCd = 'zh-tw'
LEFT JOIN crm.[testvipRpt].[vwMLookup] d ON a.wSubType = d.wCode AND d.wType = 'GIFT_SUB_TYPE' AND d.wLangCd = 'zh-tw';






GO
