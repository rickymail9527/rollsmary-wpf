SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRecentAgentBenefitsListV2]
	@pAgentCodeIn	VARCHAR(14) = ''

	/*
	版面: 顯示禮遇清單
	OP: 35995 PitPad 客人有最近禮遇和訂務popup (禮遇部分)
	OP: 35186 [場面V3] 需要新增 "會籍禮遇清單"
	exec [spq].[GetRecentAgentBenefitsListV2] '10000000015860'
	參考[spq].[GetGiftSummaryList]
	若凍結, 唔出
	*/
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
	DECLARE 
    @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn;	

	/*
	DECLARE @sResult TABLE (
			RowID	BIGINT,
			AgentCodeIn VARCHAR(14) ,
			AgentCodeDisplay  NVARCHAR(50),
			ConditionValue VARCHAR(50) ,
			BenefitTypeName NVARCHAR(100) ,
			CountUnused INT ,
			CountExchanging INT ,
			BGColor			VARCHAR(15),
			FontColor		VARCHAR(15), 
			UsedTime		DATETIME2(7)
	)
	SELECT * FROM @sResult
	return;
	*/
	
	CREATE TABLE #sLabelColorList (		ConditionValue	VARCHAR(50) ,		BGColor			VARCHAR(15),
		FontColor		VARCHAR(15)	)	INSERT INTO #sLabelColorList ( ConditionValue ,
	                               BGColor ,
	                               FontColor )
	VALUES 
	( 'G01' , -- ConditionValue - varchar(50)
	'168,75,255' , -- BGColor - varchar(15)
	'0,0,0'   -- FontColor - varchar(15)
	),	( 'G02' , -- ConditionValue - varchar(50)
	'255,231,152' , -- BGColor - varchar(15)
	'0,0,0'   -- FontColor - varchar(15)
	),	( 'G03' , -- ConditionValue - varchar(50)
	'255,197,0' , -- BGColor - varchar(15)
	'0,0,0'   -- FontColor - varchar(15)
	),	( 'G04' , -- ConditionValue - varchar(50)
	'238,238,238' , -- BGColor - varchar(15)
	'0,0,0'   -- FontColor - varchar(15)
	),	( 'G05' , -- ConditionValue - varchar(50)
	'178,178,178' , -- BGColor - varchar(15)
	'0,0,0'   -- FontColor - varchar(15)
	),	( 'G06' , -- ConditionValue - varchar(50)
	'0,0,0' , -- BGColor - varchar(15)
	'255,255,255'   -- FontColor - varchar(15)
	),	( 'A01' , -- ConditionValue - varchar(50)
	'255,0,0' , -- BGColor - varchar(15)
	'0,0,0'   -- FontColor - varchar(15)
	),	( 'A02' , -- ConditionValue - varchar(50)
	'255,197,0' , -- BGColor - varchar(15)
	'0,0,0'   -- FontColor - varchar(15)
	),	( 'A03' , -- ConditionValue - varchar(50)
	'178,178,178' , -- BGColor - varchar(15)
	'0,0,0'   -- FontColor - varchar(15)
	),	( 'A04' , -- ConditionValue - varchar(50)
	'0,0,0' , -- BGColor - varchar(15)
	'255,255,255'   -- FontColor - varchar(15)
	),	( 'S01' , -- ConditionValue - varchar(50)
	'0,75,165' , -- BGColor - varchar(15)
	'255,255,255'   -- FontColor - varchar(15)
	),	( 'S02' , -- ConditionValue - varchar(50)
	'0,0,0' , -- BGColor - varchar(15)
	'255,255,255'   -- FontColor - varchar(15)
	)	;WITH cteGithTranHis AS (		SELECT gth.RefRID, MAX(gth.RowID) AS RowID FROM dbo.GiftTranHistory AS gth		WHERE gth.RecStatus = 'A' AND gth.GiftStatus = 'REDEEMED'		--ORDER BY gth.RowID DESC		GROUP BY gth.RefRID	),	cteGiftFreezeLog AS (		SELECT TOP 1 CurrentFreezeType, AgentCodeIn	
        FROM dbo.GiftFreezeLog
        WHERE AgentCodeIn = @sAgentCodeIn
        AND Category = 'GIFT'
        ORDER BY CrtTimeStamp DESC	)	 SELECT
		@sAgentCodeIn AS AgentCodeIn,
        -- Ticket
        gs.GiftTicketRID,
        GiftTicketName = ISNULL(CONCAT(gtt.Name, '-', acctType2.Title) , ''),
        -- Deatil
        gs.RowID,
        GiftSummaryNo = gs.GiftSummaryNo,
        IssuedAccountType = gs.IssuedAccountType,
        IssuedAccountTypeDesc = ISNULL(acctType.Title, ''),
        gs.IsUnlimited,
        Qty = CASE WHEN gs.IsUnlimited = 1 THEN 0 ELSE gs.Qty END,
        gs.OnHoldQty,
        gs.UsedQty,
        RemainingQty = CASE WHEN gs.IsUnlimited = 1 THEN -1 ELSE gs.RemainingQty END,
		UsedTime = gth.LogDT
    INTO #tmp_Dataset
    FROM dbo.GiftSummary gs
	LEFT JOIN dbo.GiftTran AS gt ON gt.GiftSummaryRID = gs.RowID
	LEFT JOIN cteGithTranHis AS ctegth ON gt.RowID = ctegth.RefRID
	LEFT JOIN dbo.GiftTranHistory AS gth ON gth.RowID = ctegth.RowID 
    LEFT JOIN dbo.LookUpItem categoryDesc ON categoryDesc.RecType = 'GIFT_TICKET_CATEGORY_CODE' AND categoryDesc.RecCode =  gs.CategoryCode AND categoryDesc.RecStatus = 'A'
    LEFT JOIN dbo.LookUpItem acctType ON acctType.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType.RecCode =  gs.IssuedAccountType AND acctType.RecStatus = 'A'
    LEFT JOIN dbo.LookUpItem acctType2 ON acctType2.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType2.RecCode = gs.GiftTicketAcctType AND acctType2.RecStatus = 'A'
   	LEFT JOIN dbo.LookUpItem acquiredSource ON acquiredSource.RecType = 'GIFT_ACQUIRING_SOURCE' AND acquiredSource.RecCode =  gs.AcquiredSource AND acquiredSource.RecStatus = 'A'
	LEFT JOIN dbo.GiftTicketTranslation gtt ON gtt.GiftTicketRID = gs.GiftTicketRID AND gtt.LanguageCode = 'zh-TW' AND gtt.RecStatus = 'A'
	LEFT JOIN cteGiftFreezeLog freezeDetal ON freezeDetal.AgentCodeIn = gs.AgentCodeIn
    --OUTER APPLY(
    --    SELECT TOP 1 *	
    --    FROM dbo.GiftFreezeLog
    --    WHERE AgentCodeIn = gs.AgentCodeIn
    --    AND Category = 'GIFT'
    --    ORDER BY CrtTimeStamp DESC
    --) freezeDetal
    --OUTER APPLY (
    --    SELECT TOP 1 * 
    --    FROM dbo.GiftTicketTranslation gtt
    --    WHERE gtt.GiftTicketRID = gs.GiftTicketRID
    --    AND gtt.LanguageCode = 'zh-TW'
    --) translation
    WHERE gs.RecStatus = 'A'
    AND gs.AgentCodeIn = @sAgentCodeIn
    AND (gs.RemainingQty > 0 OR gs.IsUnlimited = 1)
    AND gs.SummaryStatus = 'ACTIVE'
    AND (freezeDetal.CurrentFreezeType IS NULL OR (freezeDetal.CurrentFreezeType <> 'HOLD' AND freezeDetal.CurrentFreezeType <> 'FREEZE'))
    OPTION (RECOMPILE)	SELECT 
	tmp_d.RowID,
	tmp_d.AgentCodeIn, 
	ma.wAgentCode_Display AS AgentCodeDisplay,
	tmp_d.IssuedAccountType AS ConditionValue,
    tmp_d.GiftTicketName AS BenefitTypeName,
    tmp_d.RemainingQty AS CountUnused,	tmp_d.OnHoldQty AS CountExchanging,	ISNULL(slcl.BGColor, '') AS BGColor,
	ISNULL(slcl.FontColor, '') AS FontColor,	tmp_d.UsedTime	FROM #tmp_Dataset tmp_d	INNER JOIN RollsMary.dbo.mAgent AS ma	ON ma.wAgentCodeIn = tmp_d.AgentCodeIn	LEFT JOIN #sLabelColorList slcl
	ON tmp_d.IssuedAccountType = slcl.ConditionValue		
	IF OBJECT_ID('tempdb..#sLabelColorList') IS NOT NULL 
		DROP TABLE #sLabelColorList
	IF OBJECT_ID('tempdb..#tmp_Dataset') IS NOT NULL 
		DROP TABLE #tmp_Dataset

   
END;


GO
