SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentGiftSummary](
	/*
		2019-12-03 OP#34857 API : /apisuncrm/V1/GetAgentGiftSummary

		EXEC [apiGet].[SUNCRM_GetAgentGiftSummary] '1000010180'
		Remark:参考sp: [CRM].[spq].[GetGiftLst], 參考界面是：市場推廣-->送禮/特批管理
	*/
	@pAgentCodeIn	VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	Declare @sTmpRtn TABLE  (
		MDAccommodationCount INT NOT NULL,
		MDAccommodationAmount NUMERIC(18,0) NOT NULL,
		MDAccommodationLatestDate VARCHAR(10) NOT NULL, --因為為NULL的時候要""，所以直接用VARCHAR(10)

		AccommodationCount INT NOT NULL,
		AccommodationAmount NUMERIC(18,0) NOT NULL,
		AccommodationLatestDate VARCHAR(10) NOT NULL, --因為為NULL的時候要為""，所以直接用VARCHAR(10)

		GiftCount INT NOT NULL,
		GiftAmount NUMERIC(18,0) NOT NULL,
		GiftLatestDate VARCHAR(10) NOT NULL, --因為為NULL的時候要為""，所以直接用VARCHAR(10)

		TrafficCount INT NOT NULL,
		TrafficAmount NUMERIC(18,0) NOT NULL,
		TrafficLatestDate VARCHAR(10) NOT NULL, --因為為NULL的時候要為""，所以直接用VARCHAR(10)

		FnbCount INT NOT NULL,
		FnbAmount NUMERIC(18,0) NOT NULL,
		FnbLatestDate VARCHAR(10) NOT NULL, --因為為NULL的時候要為""，所以直接用VARCHAR(10)

		TicketCount INT NOT NULL,
		TicketAmount NUMERIC(18,0) NOT NULL,
		TicketLatestDate VARCHAR(10) NOT NULL, --因為為NULL的時候要為""，所以直接用VARCHAR(10)

		OtherCount INT NOT NULL,
		OtherAmount NUMERIC(18,0) NOT NULL,
		OtherLatestDate VARCHAR(10) NOT NULL --因為為NULL的時候要為""，所以直接用VARCHAR(10)
	)
	--Select * from @sTmpRtn RETURN

	--月匯率參考sp: [RollsMary].[util].[RecalAgentBalRollingDay]
	CREATE TABLE #sTmpCurrRate(
		CurrCode VARCHAR(3),
		FxRate_Mth DECIMAL(18, 6)
	);

	INSERT INTO #sTmpCurrRate
	(
	    CurrCode,
	    FxRate_Mth
	)
	SELECT fgcla.wCurrCode, fgcla.wFxRate_Mth
	FROM RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla;

	DECLARE @sAgentList TABLE(
		AgentCodeIn VARCHAR(14)
	)

	DECLARE @sTmpType TABLE(
		RecType VARCHAR(30),
		RecSubType VARCHAR(30)
	)

	INSERT INTO @sAgentList
	(
	    AgentCodeIn
	)
	VALUES
	(@pAgentCodeIn)

	INSERT INTO @sTmpType
	(
	    RecType,
	    RecSubType
	)
	VALUES
	('Accommodation','0209'), --房間
	('Accommodation','0214'), --長房

	('Gift','0201'), --升級禮品
	('Gift','0204'), --生日禮物
	('Gift','0225'), --開戶禮品
	('Gift','0240'), --入股禮物
	('Gift','0206'), --見面禮
	('Gift','0218'), --風褸
	('Gift','0210'), --披肩
	('Gift','0233'), --禮券
	('Gift','0202'), --充電寶
	('Gift','0208'), --其他禮物

	('Traffic','0207'), --車務
	('Traffic','0223'), --船票
	('Traffic','0228'), --機票
	('Traffic','0213'), --直升機票
	('Traffic','0205'), --私人飛機
	('Traffic','0235'), --旅遊套票
	('Traffic','0236'), --導遊服務
	('Traffic','0239'), --簽證服務
	('Traffic','0217'), --流動登機服務
	('Traffic','0237'), --機場貴賓服務
	('Traffic','0238'), --警察開路
	('Traffic','0212'), --泊車券

	('Fnb','0211'), --果盤
	('Fnb','0219'), --食單
	('Fnb','0220'), --香煙
	('Fnb','0224'), --場面食單
	('Fnb','0230'), --餐點
	('Fnb','0241'), --酒水

	('Ticket','0215'), --門票

	('Other','0231'), --應酬消費
	('Other','0232'), --應酬送禮
	('Other','0229'), --積分
	('Other','0203'), --外團線開卡
	('Other','0216'), --附屬卡
	('Other','0234'), --舊戶口開卡
	('Other','0226'), --黑卡換七層卡
	('Other','0227'), --撤銷
	('Other','0221'), --掛失重發
	('Other','0222') --現金轉碼大激賞

	;WITH cteGift AS(
		SELECT egt.wReqAgentCodeIn, egt.wRefTableRid, egt.wRefTableName, egt.wSubType, egt.wDate, egt.wCurrCode, egt.wAmount, 
			   CASE WHEN egt.wOriActionType IN ('', 'C', 'COMPLETE', 'EX', 'OPEN') THEN 1
					WHEN egt.wOriActionType IN ('REFUND', 'RF') THEN -1
					ELSE 0 END AS wCount 
		FROM @sAgentList sal
		INNER JOIN CRM.dbo.eGift egt ON egt.wReqAgentCodeIn = sal.AgentCodeIn AND egt.wType = '02' AND egt.wStatus = 'A'
	)
	INSERT INTO @sTmpRtn
	(
	    MDAccommodationCount,
	    MDAccommodationAmount,
	    MDAccommodationLatestDate,
	    AccommodationCount,
	    AccommodationAmount,
	    AccommodationLatestDate,
	    GiftCount,
	    GiftAmount,
	    GiftLatestDate,
	    TrafficCount,
	    TrafficAmount,
	    TrafficLatestDate,
	    FnbCount,
	    FnbAmount,
	    FnbLatestDate,
	    TicketCount,
	    TicketAmount,
	    TicketLatestDate,
	    OtherCount,
	    OtherAmount,
	    OtherLatestDate
	)
	SELECT ISNULL(SUM(IIF(stt.RecType = 'Accommodation' AND ma.wAgentCode_Old IN ('ZZ2992','ZZ29992','ZZ2994'),ISNULL(egt.wCount,0),0)),0) AS MDAccommodationCount,
		   ISNULL(ROUND(SUM(IIF(stt.RecType = 'Accommodation' AND ma.wAgentCode_Old IN ('ZZ2992','ZZ29992','ZZ2994'),ISNULL(egt.wAmount,0) * ISNULL(stcr.FxRate_Mth,1),0)),0),0) AS MDAccommodationAmount,
		   ISNULL(CONVERT(VARCHAR(10),MAX(IIF(stt.RecType = 'Accommodation' AND ma.wAgentCode_Old IN ('ZZ2992','ZZ29992','ZZ2994'),egt.wDate,NULL))),'') AS MDAccommodationLatestDate,

		   ISNULL(SUM(IIF(stt.RecType = 'Accommodation' AND ma.wAgentCode_Old NOT IN ('ZZ2992','ZZ29992','ZZ2994'),ISNULL(egt.wCount,0),0)),0) AS AccommodationCount,
		   ISNULL(ROUND(SUM(IIF(stt.RecType = 'Accommodation' AND ma.wAgentCode_Old NOT IN ('ZZ2992','ZZ29992','ZZ2994'),ISNULL(egt.wAmount,0) * ISNULL(stcr.FxRate_Mth,1),0)),0),0) AS AccommodationAmount,
		   ISNULL(CONVERT(VARCHAR(10),MAX(IIF(stt.RecType = 'Accommodation' AND ma.wAgentCode_Old NOT IN ('ZZ2992','ZZ29992','ZZ2994'),egt.wDate,NULL))),'') AS AccommodationLatestDate,

		   ISNULL(SUM(IIF(stt.RecType = 'Gift',ISNULL(egt.wCount,0),0)),0) AS GiftCount,
		   ISNULL(ROUND(SUM(IIF(stt.RecType = 'Gift',ISNULL(egt.wAmount,0) * ISNULL(stcr.FxRate_Mth,1),0)),0),0) AS GiftAmount,
		   ISNULL(CONVERT(VARCHAR(10),MAX(IIF(stt.RecType = 'Gift',egt.wDate,NULL))),'') AS GiftLatestDate,

		   ISNULL(SUM(IIF(stt.RecType = 'Traffic',ISNULL(egt.wCount,0),0)),0) AS TrafficCount,
		   ISNULL(ROUND(SUM(IIF(stt.RecType = 'Traffic',ISNULL(egt.wAmount,0) * ISNULL(stcr.FxRate_Mth,1),0)),0),0) AS TrafficAmount,
		   ISNULL(CONVERT(VARCHAR(10),MAX(IIF(stt.RecType = 'Traffic',egt.wDate,NULL))),'') AS TrafficLatestDate,

		   ISNULL(SUM(IIF(stt.RecType = 'Fnb',ISNULL(egt.wCount,0),0)),0) AS FnbCount,
		   ISNULL(ROUND(SUM(IIF(stt.RecType = 'Fnb',ISNULL(egt.wAmount,0) * ISNULL(stcr.FxRate_Mth,1),0)),0),0) AS FnbAmount,
		   ISNULL(CONVERT(VARCHAR(10),MAX(IIF(stt.RecType = 'Fnb',egt.wDate,NULL))),'') AS FnbLatestDate,

		   ISNULL(SUM(IIF(stt.RecType = 'Ticket',ISNULL(egt.wCount,0),0)),0) AS TicketCount,
		   ISNULL(ROUND(SUM(IIF(stt.RecType = 'Ticket',ISNULL(egt.wAmount,0) * ISNULL(stcr.FxRate_Mth,1),0)),0),0) AS TicketAmount,
		   ISNULL(CONVERT(VARCHAR(10),MAX(IIF(stt.RecType = 'Ticket',egt.wDate,NULL))),'') AS TicketLatestDate,

		   ISNULL(SUM(IIF(stt.RecType = 'Other' OR stt.RecType IS NULL,ISNULL(egt.wCount,0),0)),0) AS OtherCount,
		   ISNULL(ROUND(SUM(IIF(stt.RecType = 'Other' OR stt.RecType IS NULL,ISNULL(egt.wAmount,0) * ISNULL(stcr.FxRate_Mth,1),0)),0),0) AS OtherAmount,
		   ISNULL(CONVERT(VARCHAR(10),MAX(IIF(stt.RecType = 'Other' OR stt.RecType IS NULL,egt.wDate,NULL))),'') AS OtherLatestDate
	FROM @sAgentList sal
	LEFT JOIN cteGift egt ON egt.wReqAgentCodeIn = sal.AgentCodeIn 
	LEFT JOIN CRM.dbo.eBooking eb ON eb.RowID = egt.wRefTableRid AND egt.wRefTableName = 'eBooking'
	LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = eb.wDebitAgentCodeIn --判斷扣數戶口
	LEFT JOIN @sTmpType stt ON stt.RecSubType = egt.wSubType
	LEFT JOIN #sTmpCurrRate stcr ON stcr.CurrCode = egt.wCurrCode
	GROUP BY sal.AgentCodeIn

	SELECT *
	FROM @sTmpRtn
	
	IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
		DROP TABLE #sTmpCurrRate;
END

GO
