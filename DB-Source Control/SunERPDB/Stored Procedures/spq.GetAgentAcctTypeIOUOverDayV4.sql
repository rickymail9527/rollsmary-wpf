SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentAcctTypeIOUOverDayV4]
(
/*
OP#35026 取得玩家/代理/股東 欠M天期
*/
	   @pAgentList NVARCHAR(MAX),	
		@pDate  	DATE = null,	
		@pTestMode  INT = 0,--0 r
		@pRtnResult CHAR(1) = 'Y',
	    @pResultJson NVARCHAR(max)  = '' OUTPUT
/*
exec  SUNERP.spq.GetAgentAcctTypeIOUOverDayV4
		N'[{"AgentCodeIn":"2100043860"},
			{"AgentCodeIn":"10000000010002"},
			{"AgentCodeIn":"10000000010090"}]'
	    ,null,0,'Y',''

*/
)
AS
BEGIN
	SET NOCOUNT ON;
	-------Declare-----------
	BEGIN
		DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now();

		CREATE TABLE #sAgentList_GetAgentAcctTypeIOUOverDayV4
		(
			AgentCodeIn  VARCHAR(14),
			RuleGroup    VARCHAR(14) 	
		);

		CREATE TABLE #sNonBadDebtList_GetAgentAcctTypeIOUOverDayV4
		(
			AgentCodeIn  VARCHAR(14)
		);

		--Agent 用於算欠M不超過xx天
		CREATE TABLE #sAgentMarkerDownLineAgent_GetAgentAcctTypeIOUOverDayV4 (
			AgentCodeIn		VARCHAR(14),
			LvlAgentCodeIn		VARCHAR(14)
		);

		--Agent,  欠M多少天, 用於查是否"欠M不超過60天", 只算現時的, 欠M不超過60天的才算
		CREATE TABLE #sAgentIOUOverDayList_GetAgentAcctTypeIOUOverDayV4 (
			AgentCodeIn			VARCHAR(14),
			IOUOverDay			INT,
			IsIOUOverDayInRule  CHAR(1)--Y/N
		);

	END
	-------End Declare-----------

	-------Param In----------------
	BEGIN

		SET @pDate  = ISNULL(@pDate, @sNow);

		INSERT INTO #sAgentList_GetAgentAcctTypeIOUOverDayV4(AgentCodeIn, RuleGroup)
			SELECT *
				FROM OPENJSON(@pAgentList)
				WITH(
					AgentCodeIn  VARCHAR(14),
					RuleGroup    VARCHAR(14) 
				);


	END
	--------End Param In------------------

	--------Main Logic----------------
	BEGIN
  		--找當前的欠M天數 Logic跟spq.GetAgentCreditLabel(查數易左上角的欠M 60天或以上), 算直接授信Agent的下線, 排除其他下線.(經Joe確認@2019-10-17_18:11:13)
		;WITH cteDirectCreditAccLst AS (
					SELECT ma.wAgentCodeIn
					FROM Rollsmary.dbo.mAgent ma
					INNER JOIN #sAgentList_GetAgentAcctTypeIOUOverDayV4 ssal ON ma.wAgentCodeIn = ssal.AgentCodeIn
					WHERE wIsDirectCreditAcc = 'Y'
			),
			cteBadDebtLst AS (
				SELECT mae.wAgentCodeIn
					FROM Rollsmary.dbo.mAgentExt AS mae
					INNER JOIN  cteDirectCreditAccLst cdca ON mae.wAgentCodeIn =  cdca.wAgentCodeIn
					WHERE ISNULL(mae.wCreditBlackList, '') = 'Y'
			)
			INSERT INTO #sNonBadDebtList_GetAgentAcctTypeIOUOverDayV4(AgentCodeIn)
			SELECT cdca.wAgentCodeIn 
				FROM cteDirectCreditAccLst AS cdca
				LEFT JOIN  cteBadDebtLst cbd ON cdca.wAgentCodeIn = cbd.wAgentCodeIn
				WHERE cbd.wAgentCodeIn IS  NULL  -- 除了信貸黑名單的


		DECLARE @sAgentCodeIn VARCHAR(14) = '',
			@sCntAgent INT = 0;

		 SELECT @sCntAgent =  COUNT(1) FROM #sNonBadDebtList_GetAgentAcctTypeIOUOverDayV4;
		 IF @sCntAgent = 1
		 BEGIN
			SELECT TOP 1 @sAgentCodeIn = AgentCodeIn FROM #sNonBadDebtList_GetAgentAcctTypeIOUOverDayV4
		 END

		 IF @sCntAgent > 0
		 BEGIN
			 INSERT INTO #sAgentMarkerDownLineAgent_GetAgentAcctTypeIOUOverDayV4(AgentCodeIn, LvlAgentCodeIn)
				SELECT dcl.wAgentCodeIn,dcl.wLvlAgentCodeIn 
					FROM Rollsmary.dbo.fnGetDirectCreditAccAgentList(IIF(@sCntAgent > 1 ,'',@sAgentCodeIn), IIF(@sCntAgent  > 1,'Y','N'))  dcl
					INNER JOIN #sNonBadDebtList_GetAgentAcctTypeIOUOverDayV4 snbdl ON dcl.wLvlAgentCodeIn = snbdl.AgentCodeIn
		END


		;WITH cteAgentOverdueLst AS (
				SELECT DISTINCT dla.LvlAgentCodeIn AS AgentCodeIn
				FROM Rollsmary.dbo.mAgentIOU iou
				INNER JOIN #sAgentMarkerDownLineAgent_GetAgentAcctTypeIOUOverDayV4 dla
					ON iou.wAgentCodeIn = dla.AgentCodeIn
				WHERE (iou.wOutstanding - iou.wFreezeAmt > 0) --扣除凍結數後仲有餘數的話
				AND iou.wOverdue = 'Y'
				AND ISNULL(iou.wMType,'') <> 'CH' --欠M天數 扣除個人借貸 --2019-10-28_11:03:43  欠M及天數扣除"個人借貸" 參考spq.GetAgentCreditLabel OP#34768 

		)
		--欠M天數
		INSERT INTO #sAgentIOUOverDayList_GetAgentAcctTypeIOUOverDayV4(AgentCodeIn,  IOUOverDay)
			SELECT 
				dla.LvlAgentCodeIn,
				MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @pDate) - ISNULL(iou.wCreditDay, 0) + 1) AS DayPassed
			FROM Rollsmary.dbo.mAgentIOU iou	
			INNER JOIN #sAgentMarkerDownLineAgent_GetAgentAcctTypeIOUOverDayV4 dla
				ON iou.wAgentCodeIn = dla.AgentCodeIn
			INNER JOIN cteAgentOverdueLst saol
				ON saol.AgentCodeIn = dla.LvlAgentCodeIn
			WHERE (iou.wOutstanding - iou.wFreezeAmt > 0)
				AND ISNULL(iou.wMType,'') <> 'CH' --欠M天數 扣除個人借貸 --2019-10-28_11:03:43  欠M及天數扣除"個人借貸" 參考spq.GetAgentCreditLabel OP#34768 
			GROUP BY 
				dla.LvlAgentCodeIn;


		--沒有IOU OverDay的, 方便下面Join, 加回來
		;WITH cteNotInShareIOUOverDayLst AS (
			SELECT ssal.AgentCodeIn, IOUOverDay = 0
				FROM #sAgentList_GetAgentAcctTypeIOUOverDayV4 AS  ssal
				LEFT JOIN #sAgentIOUOverDayList_GetAgentAcctTypeIOUOverDayV4 AS ssiodl ON ssiodl.AgentCodeIn = ssal.AgentCodeIn
				WHERE ssiodl.AgentCodeIn IS NULL
		)
		 INSERT INTO #sAgentIOUOverDayList_GetAgentAcctTypeIOUOverDayV4(AgentCodeIn, IOUOverDay)
			SELECT cnisiodl.AgentCodeIn, cnisiodl.IOUOverDay FROM cteNotInShareIOUOverDayLst cnisiodl;

		IF @pTestMode = 5
		BEGIN
		 SELECT *  FROM #sAgentList_GetAgentAcctTypeIOUOverDayV4
		 SELECT '#sNonBadDebtList_GetAgentAcctTypeIOUOverDayV4',* FROM #sNonBadDebtList_GetAgentAcctTypeIOUOverDayV4
		END

		UPDATE sai
			  SET sai.IsIOUOverDayInRule = IIF(ISNULL(sai.IOUOverDay,0) > 60, 'N','Y')
			FROM #sAgentIOUOverDayList_GetAgentAcctTypeIOUOverDayV4 AS sai

		IF @pRtnResult = 'Y'
		BEGIN
			SELECT sai.AgentCodeIn, sai.IOUOverDay, sai.IsIOUOverDayInRule 
				FROM #sAgentIOUOverDayList_GetAgentAcctTypeIOUOverDayV4 sai
				ORDER BY sai.IOUOverDay desc;
		END
		ELSE	
		BEGIN
			SELECT @pResultJson = (
			  SELECT sai.AgentCodeIn, sai.IOUOverDay, sai.IsIOUOverDayInRule 
				FROM #sAgentIOUOverDayList_GetAgentAcctTypeIOUOverDayV4 sai
				FOR JSON PATH
			);

		END
	END
	--------End Main Logic----------------

	IF OBJECT_ID('tempdb..#sAgentList_GetAgentAcctTypeIOUOverDayV4') IS NOT NULL
		DROP TABLE #sAgentList_GetAgentAcctTypeIOUOverDayV4;
	IF OBJECT_ID('tempdb..#sNonBadDebtList_GetAgentAcctTypeIOUOverDayV4') IS NOT NULL
		DROP TABLE #sNonBadDebtList_GetAgentAcctTypeIOUOverDayV4;
	IF OBJECT_ID('tempdb..#sAgentMarkerDownLineAgent_GetAgentAcctTypeIOUOverDayV4') IS NOT NULL
		DROP TABLE #sAgentMarkerDownLineAgent_GetAgentAcctTypeIOUOverDayV4;
	IF OBJECT_ID('tempdb..#sAgentIOUOverDayList_GetAgentAcctTypeIOUOverDayV4') IS NOT NULL
		DROP TABLE  #sAgentIOUOverDayList_GetAgentAcctTypeIOUOverDayV4;
END
GO
