SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentLastEntryGift]
(
	@pAgentCodeIn varchar(14) = ''
)
AS
BEGIN
	/*
	exec [apiGet].[SUNCRM_GetAgentLastEntryGift] '1000010180'
	*/

	SET NOCOUNT ON;

	SELECT TOP (1)
		g.RowID AS RowID,
		t.wTitle AS wTitle, --類別
		st.wTitle AS wSubTitle, --副類別
		g.wUpdDt AS wUpdDt, --更新時間
		usr.wCName AS wUpdByName, --經手人
		g.wIsReceived AS wIsReceived, --是否接收
		g.wRemark AS wRemark, --備註
		g.wAmount AS wAmount,
		g.wStatus AS wStatus --狀態
	FROM CRM.dbo.eGift g
	LEFT JOIN CRM.dbo.mLookUp t ON t.wType='GIFT_TYPE' AND t.wCode = g.wType AND t.wLangCd = 'zh-TW'
	LEFT JOIN CRM.dbo.mLookUp st ON st.wType='GIFT_SUB_TYPE' AND st.wParentCode = g.wType AND st.wLangCd = 'zh-TW'
	LEFT JOIN dbo.mUsr usr ON usr.RowID = g.wUpdBy
	WHERE g.wReasonCd='ENTRY_GIFT' AND g.wReqAgentCodeIn = @pAgentCodeIn
	ORDER BY g.wUpdDt DESC;
END
GO
