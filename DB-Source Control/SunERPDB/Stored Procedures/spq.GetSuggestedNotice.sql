SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSuggestedNotice]
	@pAgentCodeIn			VARCHAR(14)
AS
BEGIN
	
--	SET NOCOUNT ON;
	/*
		Create @result Table(
			SuggestedTitle VARCHAR(30),
			SuggestedGrp VARCHAR(30)
		)

		CREDIT_NOTICE_TITLE
		CREDIT_NOTICE_GRP
	*/
	


	--DECLARE @pAgentCodeIn		VARCHAR(14) = '1000010021'
	
	DECLARE
		@sAgentCodeIn			VARCHAR(14) = @pAgentCodeIn,
		@sSuggestedGrp			VARCHAR(30) = '',
		@sSuggestedTitle		VARCHAR(30) = '',
		@sSuugestedTitleCN		NVARCHAR(30) = ''

	CREATE TABLE #sCreditControlSolutionStatus (
	RowNum      INT,
	RowID		BIGINT,
	SolutionStatus VARCHAR(15)
	)

	CREATE TABLE #sAgentLabelSnapshot (
	AgentCodeIn	VARCHAR(14),
	LabelCode	VARCHAR(30)
	)

	CREATE TABLE #sCREDIT_NOTICE_GRP (
	RecCode VARCHAR(30), 
	Title	NVARCHAR(50)
	)
	
	CREATE TABLE #smAgentIOU ( --for cal 無簽碼戶口, 和過日期數
	AgentCodeIn			VARCHAR(14),
	wOutstanding		NUMERIC(18,4),
	wCheckOutDateTime	DATETIME2(7),
	wCreditDay			INT,
	wMType				varchar(5),
	wFreezeAmt			NUMERIC(18,4),
	wRefNo				VARCHAR(15)
	)
	
	CREATE TABLE #sOverDueMarker (
	AgentCodeIn			VARCHAR(14),
	wRefNo				VARCHAR(15),
	wCheckOutDateTime	DATETIME2(7),
	wCreditDay			INT,
	wOutstanding		NUMERIC(18,4),
	wFreezeAmt			NUMERIC(18,4),
	OverDueDays			INT, --過期天數
	LastRtnDays			INT --無還款天數

	)


	--過期天數,,要計而家仲未還得清既數?

	CREATE TABLE #sIOUTran (
	RowID BIGINT, 
	wCreditDay INT,
	wCheckOutDateTime DATETIME2(7), 
	wCurDateTime DATETIME2(7), 
	wStatus char(1),
	wAmount numeric(18, 4), 
	wTotSetAmt numeric(18, 4), 
	wRateType char(1),
	wFxRate numeric(12, 6), 
	wRefNo varchar(15),
	wDate DATE, 
	wAgentCodeIn varchar(14), 
	wTranType varchar(5), 
	wCurrCode varchar(3)
	
	)

	CREATE TABLE #sLastRtnDate (
	RowNum	BIGINT,
	wType	VARCHAR(15),
	wRefNo	VARCHAR(15),
	wDate	DATE,
	wCurDateTime DATETIME2(7)
	)

	CREATE TABLE #sSpecialIOUTran (
	RowID BIGINT, 
	wCreditDay INT,
	wCheckOutDateTime DATETIME2(7), 
	wCurDateTime DATETIME2(7), 
	wStatus char(1),
	wAmount numeric(18, 4), 
	wTotSetAmt numeric(18, 4), 
	wRateType char(1),
	wFxRate numeric(12, 6), 
	wRefNo varchar(15),
	wDate DATE, 
	wAgentCodeIn varchar(14), 
	wTranType varchar(5), 
	wCurrCode varchar(3),
	wSettleCurrCode varchar(3)
	)


	DECLARE @sFailSolutionCount INT = 0,
	@sAppointmentStatus VARCHAR(10) = '',
	@sVaildContactRID BIGINT = 0,
	@sCannotContactDate		DATE,
	@sNoticeDate			DATE,
	@sHaveSolution			CHAR(1),
	@sPresidentAppointment	CHAR(1),
	@sNoIOU					CHAR(1) = 'Y',
	@sSolutionStatus		VARCHAR(15) ,
	@sToday					DATE = dbo.fnUTC8Now()


	INSERT INTO #smAgentIOU
	(
	    AgentCodeIn,
	    wOutstanding,
	    wCheckOutDateTime,
	    wCreditDay,
		wMType,
		wFreezeAmt,
		wRefNo
	)
	SELECT 
	mai.wAgentCodeIn,
	wOutstanding,
	wCheckOutDateTime,
	wCreditDay,
	wMType,
	wFreezeAmt,
	wRefNo
	FROM RollsMary.dbo.mAgentIOU mai
	WHERE mai.wAgentCodeIn = @sAgentCodeIn

	--有簽碼戶口
	IF (SELECT COUNT(1) FROM #smAgentIOU WHERE wOutstanding <> 0) > 0 BEGIN --有M未還List COUNT數 => 0
	    SELECT @sNoIOU = 'N'      		
	END

	--過期M單
	INSERT INTO #sOverDueMarker
	(
	    AgentCodeIn,
	    wRefNo,
	    wCheckOutDateTime,
	    wCreditDay,
		wOutstanding,
	    wFreezeAmt,
	    OverDueDays,
		LastRtnDays
	)
	SELECT DISTINCT
			smai.AgentCodeIn,	
			smai.wRefNo,
			smai.wCheckOutDateTime,
			smai.wCreditDay,
			smai.wOutstanding,
			smai.wFreezeAmt,
			DATEDIFF(DAY,DATEADD(DAY, smai.wCreditDay, smai.wCheckOutDateTime), @sToday),  --過期天數
			0
		FROM #smAgentIOU smai
		WHERE 
			smai.wMType IN ('IOU', 'Y', 'F')		
			AND DATEADD(DAY, smai.wCreditDay, smai.wCheckOutDateTime) <= @sToday
			AND wOutstanding <> 0
			AND smai.wOutstanding - smai.wFreezeAmt > 0 
		
	--SELECT * FROM #sOverDueMarker

	
	INSERT INTO #sLastRtnDate
	(
	    RowNum,
	    wType,
	    wRefNo,
	    wDate,
	    wCurDateTime
	)
	SELECT ROW_NUMBER() OVER (PARTITION BY eit.wRefNo ORDER BY eit.wCurDateTime DESC ) AS RowNum,
	'eIOUTran' AS wType,
	eit.wRefNo,
	wDate,
	eit.wCurDateTime
	FROM #sOverDueMarker sodm
	INNER JOIN RollsMary.dbo.eIOUTran eit
	ON eit.wRefNo = sodm.wRefNo
	AND eit.wAgentCodeIn = @sAgentCodeIn
	WHERE RIGHT(eit.wTranType,1) = 'R' 
	--ORDER BY eit.wCurDateTime desc
	UNION ALL
	SELECT ROW_NUMBER() OVER (PARTITION BY esit.wRefNo ORDER BY esit.wCurDateTime DESC ) AS RowNum,
	'eSpecialIOUTran' AS wType,
	esit.wRefNo,
	wDate,
	esit.wCurDateTime
	FROM #sOverDueMarker sodm
	INNER JOIN RollsMary.dbo.eSpecialIOUTran esit
	ON esit.wRefNo = sodm.wRefNo
	AND esit.wAgentCodeIn = @sAgentCodeIn
	WHERE RIGHT(esit.wTranType,1) = 'R' 
	

	UPDATE sodm 
	SET sodm.LastRtnDays = DATEDIFF(DAY, slrd.wDate, @sToday)
	FROM #sOverDueMarker sodm
	INNER JOIN #sLastRtnDate slrd
	ON slrd.wRefNo = sodm.wRefNo
		

	DECLARE @sOverDueDays30To9999 CHAR(1) = 'N',
	@sOverDueDays100To9999 CHAR(1) = 'N',
	@sOverDueDays60To99 CHAR(1) = 'N',
	@sOverDueDays31To59 CHAR(1) = 'N',
	@sLastRtnDays46To9999 CHAR(1) = 'N',
	@sLastRtnDays1To45 CHAR(1) = 'N'

	IF (SELECT COUNT(1) FROM #sOverDueMarker WHERE OverDueDays BETWEEN 30 AND 9999) > 0 BEGIN
	SELECT @sOverDueDays30To9999 = 'Y'
	END
	IF (SELECT COUNT(1) FROM #sOverDueMarker WHERE OverDueDays BETWEEN 100 AND 9999) > 0 BEGIN
	SELECT @sOverDueDays100To9999 = 'Y'
	END
	IF (SELECT COUNT(1) FROM #sOverDueMarker WHERE OverDueDays BETWEEN 60 AND 99) > 0 BEGIN
	SELECT @sOverDueDays60To99 = 'Y'
	END
	IF (SELECT COUNT(1) FROM #sOverDueMarker WHERE OverDueDays BETWEEN 31 AND 59) > 0 BEGIN
	SELECT @sOverDueDays31To59 = 'Y'
	END
	IF (SELECT COUNT(1) FROM #sOverDueMarker WHERE LastRtnDays BETWEEN 46 AND 9999) > 0 BEGIN
	SELECT @sLastRtnDays46To9999 = 'Y'
	END
	IF (SELECT COUNT(1) FROM #sOverDueMarker WHERE LastRtnDays BETWEEN 1 AND 45) > 0 BEGIN
	SELECT @sLastRtnDays1To45 = 'Y'
	END




	SELECT TOP 1 @sNoticeDate = NoticeDate FROM dbo.CreditControlNotice WHERE AgentCodeIn = @sAgentCodeIn
	ORDER BY CrtTimestamp desc

	
	SELECT @sVaildContactRID = RowID, 
	@sAppointmentStatus = AppointmentStatus,
	@sCannotContactDate = CannotContactDate,
	@sHaveSolution = HaveSolution,
	@sPresidentAppointment = PresidentAppointment
	FROM dbo.CreditControlContact
	WHERE AgentCodeIn = @sAgentCodeIn AND
	RecStatus = 'A'

	INSERT INTO #sCREDIT_NOTICE_GRP
	(
	    RecCode,
	    Title
	)
	SELECT RecCode, Title 
	FROM dbo.LookUpItem 
	WHERE RecType = 'CREDIT_NOTICE_GRP' AND RecStatus = 'A'

	INSERT INTO #sAgentLabelSnapshot
	(
	    AgentCodeIn,
	    LabelCode
	)
	SELECT
	@sAgentCodeIn,
	LabelCode
	FROM dbo.AgentLabelSnapshot 
	WHERE AgentCodeIn = @sAgentCodeIn 

	;WITH cteSolutionStatus AS (
	SELECT TOP 4  ROW_NUMBER() OVER (ORDER BY CrtTimestamp DESC) AS RowNum , RowID,SolutionStatus FROM dbo.CreditControlSolution
	WHERE AgentCodeIn = @sAgentCodeIn
	ORDER BY CrtTimestamp desc
	)
	INSERT INTO #sCreditControlSolutionStatus
	(
	    RowNum,
	    RowID,
	    SolutionStatus
	)
	SELECT * FROM cteSolutionStatus 
	WHERE cteSolutionStatus.SolutionStatus = 'FAIL'
		

	SELECT @sFailSolutionCount = COUNT(1)
	FROM #sCreditControlSolutionStatus

	SELECT TOP 1 @sSolutionStatus = SolutionStatus
	FROM dbo.CreditControlSolution 
	WHERE AgentCodeIn = @sAgentCodeIn AND RecStatus = 'A'


	IF @sFailSolutionCount > 0 BEGIN
	--1.總裁約見後加重不達標戶口 (約見狀態:不成功,  最近4次方案不達標)
	IF @sFailSolutionCount = 4 AND @sAppointmentStatus = 'FAIL' BEGIN 
	    SELECT @sSuggestedTitle = 'PRESAGGRAVATEFAILACC'      		
		GOTO casegroup
	END

	--2.總裁約見後不達標戶口 (最近4次方案不達標)
	IF @sFailSolutionCount = 4 BEGIN
	    SELECT @sSuggestedTitle = 'PRESFAILACC'      		
		GOTO casegroup
	END

	--3.加重不達標戶口 (約見狀態:不成功, 最近3次方案不達標)
	IF  @sAppointmentStatus = 'FAIL' AND @sFailSolutionCount = 3 AND (SELECT COUNT(1) FROM #sCreditControlSolutionStatus WHERE RowNum IN(1,2,3)) = 3 BEGIN
	    SELECT @sSuggestedTitle = 'AGGRAVATEFAILACC'      		
		GOTO casegroup
	END

	--4.部門約見後方案不達標戶口 (最近3次方案不達標)
	IF  @sFailSolutionCount = 3 AND (SELECT COUNT(1) FROM #sCreditControlSolutionStatus WHERE RowNum IN(1,2,3)) = 3 BEGIN
	    SELECT @sSuggestedTitle = 'DEPTSOLUTIONFAILACC'      		
		GOTO casegroup
	END

	--5.方案重複不達標戶口 (最近2次方案不達標)
	IF  @sFailSolutionCount = 2 AND (SELECT COUNT(1) FROM #sCreditControlSolutionStatus WHERE RowNum IN(1,2)) = 2 BEGIN
	    SELECT @sSuggestedTitle = 'SOLUTIONREPEATFAILACC'      		
		GOTO casegroup
	END

	--6.方案不達標戶口 (最近1次方案不達標)
	IF  @sFailSolutionCount = 1 AND (SELECT COUNT(1) FROM #sCreditControlSolutionStatus WHERE RowNum = 1 ) = 1 BEGIN
	    SELECT @sSuggestedTitle = 'SOLUTIONFAILACC'      		
		GOTO casegroup
	END
	END
	--7.失聯戶口 (聯絡記錄中 從 XXXX-XX-XX 開始聯絡不上 有輸入, 由通報日期對上7日連續聯繫不上)
	IF @sCannotContactDate IS NOT NULL AND DATEADD(DAY, 7, @sCannotContactDate) <= @sNoticeDate BEGIN
	SELECT @sSuggestedTitle = 'DISCONNECTACC'      		
	GOTO casegroup
	END

	--8.無方案戶口 (沒有方案)
	IF @sCannotContactDate IS NOT NULL AND DATEADD(DAY, 7, @sCannotContactDate) <= @sNoticeDate BEGIN
	SELECT @sSuggestedTitle = 'NOSOLUTIONACC'      		
	GOTO casegroup
	END

	--9.約見不成功戶口 (約見狀態:不成功)
	IF @sAppointmentStatus = 'FAIL' BEGIN
	SELECT @sSuggestedTitle = 'APPOINTFAILACC'      		
	GOTO casegroup
	END
	
	--10.資產處置戶口 (標籖: 資產處置戶口)
	IF (SELECT COUNT(1) 
	FROM #sAgentLabelSnapshot
	WHERE LabelCode = 'ASSETDISPOSALACC' ) > 0 
	BEGIN
	SELECT @sSuggestedTitle = 'ASSETACC'      		
	GOTO casegroup
	END

	--11.方案拖延戶口 (有方案跟進中戶口  有延期)
	IF (SELECT COUNT(1) 
	FROM dbo.CreditControlSolution 
	WHERE  AgentCodeIn = @sAgentCodeIn AND RecStatus = 'A' AND Postpone > 0 AND SolutionStatus = 'FOLLOWUP') > 0 
	BEGIN
	SELECT @sSuggestedTitle = 'SOLUTIONPROCRASTACC'      		
	GOTO casegroup
	END

	--12. 關注戶口 (約見狀態:已安排, 方案:有, 方案跟進中, 標籤:總裁關注戶口)
	IF  @sAppointmentStatus = 'SUCCESS' AND @sHaveSolution = 'Y' AND @sSolutionStatus = 'FOLLOWUP' AND
	(SELECT COUNT(1) 
	FROM #sAgentLabelSnapshot
	WHERE LabelCode = 'ATTENTIONACC') > 0
	BEGIN
	SELECT @sSuggestedTitle = 'ATTENTIONACC'      		
	GOTO casegroup
	END

	--13.總裁約見後方案跟進中戶口	(約見狀態:已安排, 方案:有, 約見日期加入可剔選是次約見是否總裁約見(如是, 屬此標籤)
	IF @sAppointmentStatus = 'SUCCESS' AND @sHaveSolution = 'Y' 
	BEGIN
		IF @sPresidentAppointment = 'Y' BEGIN
		SELECT @sSuggestedTitle = 'PRESSOLUTIONFOLLOWUPACC'      		
		GOTO casegroup
		END
	--14.部門約見後方案跟進中戶口	(約見狀態:已安排, 方案:有, 約見日期加入可剔選是次約見是否總裁約見(如非, 屬此標籤))
		ELSE IF  @sPresidentAppointment = 'N' BEGIN
		SELECT @sSuggestedTitle = 'DEPTSOLUTIONFOLLOWUPACC'      		
		GOTO casegroup
		END
	END

	--15.客戶訴訟跟進戶口	(訴訟情況有內容或有標籤：訴訟戶口)
	IF (SELECT COUNT(1) 
	FROM dbo.CreditControlContactDtl
	WHERE ContactRID = @sVaildContactRID AND RecType = 'LITIGATE' AND RecRemark != '') > 0 
	OR (SELECT COUNT(1) 
	FROM #sAgentLabelSnapshot
	WHERE LabelCode = 'LITIGATEACC') > 0
	BEGIN
	SELECT @sSuggestedTitle = 'LITIGATEACC'      		
	GOTO casegroup
	END


	--16.方案跟進中戶口 (有方案跟進中戶口)
	IF (SELECT COUNT(1) 
	FROM dbo.CreditControlSolution 
	WHERE  AgentCodeIn = @sAgentCodeIn AND RecStatus = 'A' AND SolutionStatus = 'FOLLOWUP') > 0 
	BEGIN
	SELECT @sSuggestedTitle = 'SOLUTIONFOLLOWUPACC'      		
	GOTO casegroup
	END

	------------------------------------------------------------------
	casegroup:
	
	--1. 關注客戶追蹤群 (約見狀態:已安排,方案:有,顯示有簽碼戶口)
	IF  @sAppointmentStatus = 'SUCCESS' AND @sHaveSolution = 'Y' AND @sNoIOU = 'N' BEGIN
	SELECT @sSuggestedGrp = RecCode FROM #sCREDIT_NOTICE_GRP	
	WHERE Title = N'關注客戶追蹤群'
	SELECT @sSuugestedTitleCN = N'關注客戶追蹤群'
	GOTO caseOutput
	END

	--2. 加重不達標群	 (約見狀態:不成功,過期天數:30至9999,無還款天數:46至9999,顯示有簽碼戶口)
	IF  @sAppointmentStatus = 'FAIL' AND @sOverDueDays30To9999 = 'Y' AND @sLastRtnDays46To9999 = 'Y' AND @sNoIOU = 'N' BEGIN
	SELECT @sSuggestedGrp = RecCode FROM #sCREDIT_NOTICE_GRP	
	WHERE Title = N'加重不達標群'
	SELECT @sSuugestedTitleCN = N'加重不達標群'
	GOTO caseOutput
	END

	--3. 安排約見客戶追蹤群 (約見狀態:安排中,顯示有簽碼戶口)
	IF  @sAppointmentStatus = 'INPROGRESS'  AND @sNoIOU = 'N' BEGIN
	SELECT @sSuggestedGrp = RecCode FROM #sCREDIT_NOTICE_GRP	
	WHERE Title = N'安排約見客戶追蹤群'
	SELECT @sSuugestedTitleCN = N'安排約見客戶追蹤群'
	GOTO caseOutput
	END

	--4. 客戶訴訟群組	 (標籖:顯示有簽碼戶口,訴訟戶口)
	IF @sNoIOU = 'N' AND 
	(SELECT COUNT(1) FROM #sAgentLabelSnapshot WHERE LabelCode = 'LITIGATEACC') > 0 BEGIN
	SELECT @sSuggestedGrp = RecCode FROM #sCREDIT_NOTICE_GRP	
	WHERE Title = N'客戶訴訟群組'
	SELECT @sSuugestedTitleCN = N'客戶訴訟群組'
	GOTO caseOutput
	END
	
	--5. 老闆約見後方案不達標群	(約見狀態:已安排  方案:不達標,顯示有簽碼戶口)
	IF  @sAppointmentStatus = 'SUCCESS' AND @sSolutionStatus = 'FAIL' AND @sNoIOU = 'N' BEGIN
	SELECT @sSuggestedGrp = RecCode FROM #sCREDIT_NOTICE_GRP	
	WHERE Title = N'老闆約見後方案不達標群'
	SELECT @sSuugestedTitleCN = N'老闆約見後方案不達標群'
	GOTO caseOutput
	END

	--6. 資產處置中群 	(標籖:顯示有簽碼  ,資產處置戶口)
	IF  @sNoIOU = 'N' AND 
	(SELECT COUNT(1) FROM #sAgentLabelSnapshot WHERE LabelCode = 'ASSETDISPOSALACC' ) > 0 
	BEGIN
	SELECT @sSuggestedGrp = RecCode FROM #sCREDIT_NOTICE_GRP	
	WHERE Title = N'資產處置中群'
	SELECT @sSuugestedTitleCN = N'資產處置中群'
	GOTO caseOutput
	END

	IF @sLastRtnDays1To45 = 'Y' AND @sNoIOU = 'N' BEGIN --FOR 7-15
		IF (SELECT COUNT(1) FROM #sAgentLabelSnapshot WHERE LabelCode = 'CAPITAL' ) > 0  BEGIN --for 7-9
	--7. 股東過期100天以上追蹤群	(身份股東,過期天數:100至9999,無還款天數:1至45,標籖:顯示有簽碼戶口)
			IF  @sOverDueDays100To9999 = 'Y' 
			BEGIN
			SELECT @sSuggestedGrp = RecCode FROM #sCREDIT_NOTICE_GRP	
			WHERE Title = N'股東過期100天以上追蹤群'
			SELECT @sSuugestedTitleCN = N'股東過期100天以上追蹤群'
			GOTO caseOutput
			END

	--8. 股東過期60天以上追蹤群	(身份股東,過期天數:60至99,無還款天數:1至45標籖:顯示有簽碼戶口)
			IF  @sOverDueDays60To99 = 'Y' 
			BEGIN
			SELECT @sSuggestedGrp = RecCode FROM #sCREDIT_NOTICE_GRP	
			WHERE Title = N'股東過期60天以上追蹤群'
			SELECT @sSuugestedTitleCN = N'股東過期60天以上追蹤群'
			GOTO caseOutput
			END

	--9. 股東過期30天以上追蹤群	(身份股東,過期天數:31至59,無還款天數:1至45標籖:顯示有簽碼戶口)
			IF  @sOverDueDays31To59 = 'Y' 
			BEGIN
			SELECT @sSuggestedGrp = RecCode FROM #sCREDIT_NOTICE_GRP	
			WHERE Title = N'股東過期30天以上追蹤群'
			SELECT @sSuugestedTitleCN = N'股東過期30天以上追蹤群'
			GOTO caseOutput
			END
		END
		IF (SELECT COUNT(1) FROM #sAgentLabelSnapshot WHERE LabelCode = 'AGENT' ) > 0  BEGIN --for 10-12
	--10. 代理過期100天以上追蹤群	(身份代理,過期天數:100至9999,無還款天數:1至45,顯示有簽碼戶口)
			IF @sOverDueDays100To9999 = 'Y' 
			BEGIN
			SELECT @sSuggestedGrp = RecCode FROM #sCREDIT_NOTICE_GRP	
			WHERE Title = N'代理過期100天以上追蹤群'
			SELECT @sSuugestedTitleCN = N'代理過期100天以上追蹤群'
			GOTO caseOutput
			END
	--11. 代理過期60天以上追蹤群	(身份代理,過期天數:60至99,無還款天數:1至45,標籖:顯示有簽碼戶口)
			IF @sOverDueDays60To99 = 'Y' 
			BEGIN
			SELECT @sSuggestedGrp = RecCode FROM #sCREDIT_NOTICE_GRP	
			WHERE Title = N'代理過期60天以上追蹤群'
			SELECT @sSuugestedTitleCN = N'代理過期60天以上追蹤群'
			GOTO caseOutput
			END

	--12. 代理過期30天以上追蹤群	(身份代理,過期天數:31至59,無還款天數:1至45,標籖:顯示有簽碼戶口)
			IF @sOverDueDays31To59 = 'Y' 
			BEGIN
			SELECT @sSuggestedGrp = RecCode FROM #sCREDIT_NOTICE_GRP	
			WHERE Title = N'代理過期30天以上追蹤群'
			SELECT @sSuugestedTitleCN = N'代理過期30天以上追蹤群'
			GOTO caseOutput
			END
		END
		IF (SELECT COUNT(1) FROM #sAgentLabelSnapshot WHERE LabelCode = 'GAMBLERS' ) > 0  BEGIN --for 10-12

	--13. 玩家過期100天以上追蹤群	(類型玩家,過期天數:100至9999,無還款天數:1至45,顯示有簽碼戶口)
			IF @sOverDueDays100To9999 = 'Y' 
			BEGIN
			SELECT @sSuggestedGrp = RecCode FROM #sCREDIT_NOTICE_GRP	
			WHERE Title = N'玩家過期100天以上追蹤群'
			SELECT @sSuugestedTitleCN = N'玩家過期100天以上追蹤群'
			GOTO caseOutput
			END

	--14. 玩家過期60天以上追蹤群	(類型玩家,過期天數:60至99,無還款天數:1至45,顯示有簽碼戶口)
			IF @sOverDueDays60To99 = 'Y' 
			BEGIN
			SELECT @sSuggestedGrp = RecCode FROM #sCREDIT_NOTICE_GRP	
			WHERE Title = N'玩家過期60天以上追蹤群'
			SELECT @sSuugestedTitleCN = N'玩家過期60天以上追蹤群'
			GOTO caseOutput
			END

	--15. 玩家過期30天以上追蹤群	(類型玩家,過期天數31至59,無還款天數:1至45,顯示有簽碼戶口)
			IF @sOverDueDays31To59 = 'Y' 
			BEGIN
			SELECT @sSuggestedGrp = RecCode FROM #sCREDIT_NOTICE_GRP	
			WHERE Title = N'玩家過期30天以上追蹤群'
			SELECT @sSuugestedTitleCN = N'玩家過期30天以上追蹤群'
			GOTO caseOutput
			END
		END
	
	END
	
	
	------------------------------------------------------------------
	caseOutput:
	SELECT @sSuggestedTitle AS SuggestedTitle, @sSuggestedGrp AS SuggestedGrp, @sSuugestedTitleCN AS SuugestedTitleCN


	
	IF OBJECT_ID('tempdb..#sCreditControlSolutionStatus') IS NOT NULL
        DROP TABLE #sCreditControlSolutionStatus;
	IF OBJECT_ID('tempdb..#sAgentLabelSnapshot') IS NOT NULL
        DROP TABLE #sAgentLabelSnapshot;
	IF OBJECT_ID('tempdb..#sCREDIT_NOTICE_GRP') IS NOT NULL
        DROP TABLE #sCREDIT_NOTICE_GRP;
	IF OBJECT_ID('tempdb..#smAgentIOU') IS NOT NULL
        DROP TABLE #smAgentIOU;	
	IF OBJECT_ID('tempdb..#sIOUTran') IS NOT NULL
		DROP TABLE #sIOUTran;	
	IF OBJECT_ID('tempdb..#sSpecialIOUTran') IS NOT NULL
		DROP TABLE #sSpecialIOUTran;	
	IF OBJECT_ID('tempdb..#sOverDueMarker') IS NOT NULL
		DROP TABLE #sOverDueMarker;	
	IF OBJECT_ID('tempdb..#sLastRtnDate') IS NOT NULL
		DROP TABLE #sLastRtnDate;	
END				
GO
