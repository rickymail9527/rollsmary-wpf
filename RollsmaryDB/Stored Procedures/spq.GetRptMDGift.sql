SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE   [spq].[GetRptMDGift] 
(
	
	@pAgentCodeIn varchar(14)
)
AS
BEGIN
	--DECLARE @RESULT TABLE 
	--(
	--	wDate DATE,
	--	wCost numeric(18,4),
	--	wRecipient nvarchar(50),
	--	wType nvarchar(50),
	--	wSubType nvarchar(50),
	--	wRemark nvarchar(200)

	--) 
	--select * from @RESULT
	--return;
	
	SELECT g.wDate, ISNULL(wCost,0) AS wCost, wRecipient, ml1.wTitle AS wType, ml2.wTitle AS wSubType, wRemark 
	INTO #sTmpGift
	FROM crm.dbo.eGift g
	LEFT JOIN crm.dbo.mLookUp ml1
	ON g.wType = ml1.wCode AND ml1.wType = 'GIFT_TYPE' AND ml1.wStatus ='A' AND ml1.wLangCd ='zh-tw'
	LEFT JOIN crm.dbo.mLookUp ml2
	ON g.wType = ml2.wParentCode AND g.wSubType = ml2.wCode AND ml2.wType = 'GIFT_SUB_TYPE' AND ml2.wStatus ='A' AND ml2.wLangCd ='zh-tw'
	WHERE g.wStatus = 'A' AND wReqAgentCodeIn = @pAgentCodeIn
	
	DECLARE @LastGiftDate DATE;

	SELECT @LastGiftDate = MAX(wDate) FROM #sTmpGift;

	SELECT * 
	FROM #sTmpGift 
	WHERE wDate >= DATEADD(DAY, -90, @LastGiftDate) AND wDate <= @LastGiftDate
	
	IF object_id('tempdb..#sTmpGift') IS NOT NULL
			DROP TABLE #sTmpGift

	
	 
END
GO
