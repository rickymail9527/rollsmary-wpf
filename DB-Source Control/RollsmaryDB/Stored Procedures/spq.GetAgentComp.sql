SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentComp]
	/*
		客人禮遇 - 場面V3用
	*/
    @pAgentCodeIn VARCHAR(14) = '1000031235'
AS
BEGIN
	SET NOCOUNT ON;       
	
	SELECT  
		g.wUpdDt AS UpdDt,
		ISNULL(mc.wTitle, '') AS Category,
        ISNULL(msc.wTitle, '') AS SubCategory,
		g.wRecipient AS Recipient,
		md.wCName AS ReqDeptName,
		ISNULL(uUpdr.wCName, '') AS ReqStaffName,
		ISNULL(mgc.wTitle, '') AS Reason,
		g.wCurrCode AS CurrCode,
		g.wAmount AS Amount,
		ISNULL(g.wCost, 0) AS Cost,
		ISNULL(uUpd.wCName, '') AS UpdByName,
		g.wIsReceived AS IsReceived
    FROM CRM.dbo.eGift g
	INNER JOIN dbo.mDepartment md
		ON md.wCode = g.wReqDeptCd
		AND md.wUserLineGrp = ''
	LEFT JOIN CRM.dbo.mLookUp mc 
		ON mc.wCode = g.wType
        AND mc.wType = 'GIFT_TYPE'
        AND mc.wLangCd = 'zh-TW'
    LEFT JOIN CRM.dbo.mLookUp msc 
		ON msc.wCode = g.wSubType
        AND msc.wType = 'GIFT_SUB_TYPE'
        AND msc.wLangCd = 'zh-TW'
	LEFT JOIN CRM.dbo.mLookUp mgc 
		ON mgc.wCode = g.wReasonCd
        AND mgc.wType = 'GIFT_REASON'
        AND mgc.wLangCd = 'zh-tw'
	LEFT JOIN dbo.mUsr uUpd 
		ON uUpd.RowID = g.wUpdBy
	LEFT JOIN dbo.mUsr uUpdr
		ON uUpdr.RowID = g.wReqStaffRid
	WHERE   
		g.wReqAgentCodeIn = @pAgentCodeIn
	ORDER BY g.wUpdDt DESC

END
GO
