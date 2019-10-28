SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name : Mark>
-- Create date: <Create Date,, 01/19/2015>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[spqGetOperateCompCreditDtl]
	/*
		exec spqGetOperateCompCreditDtl '51,52'
	*/
	@pCompLst VARCHAR(100)
AS
BEGIN
	SET NOCOUNT ON;

------------------------------------------------------------------------------------------------------------
	DECLARE @sCurrMthStartDateTime DATETIME2,
		@sCurrMthEndDateTime DATETIME2,
		@sDate DATETIME2

------------------------------------------------------------------------------------------------------------
	DECLARE @CurrMthSettleGame TABLE (
		wOperateCompNo int,
		wSettleGameCnt int
	)

	DECLARE @CurrMthNonSettleGame TABLE (
		wOperateCompNo int,
		wNonSettleGameCnt int
	)

	DECLARE @CurrMthWinLoss TABLE (
		wOperateCompNo int,
		wWinLoss decimal(18,4)
	)

	DECLARE @CurrMthUsedCredit TABLE (
		wOperateCompNo int,
		wUsedCredit decimal(18,4)
	)

	DECLARE @CurrMthCredit TABLE (
		wOperateCompNo int,
		wCredit decimal(18,4)
	)

	DECLARE @CurrDayOnSite TABLE (
		wOperateCompNo int,
		wOnSiteCnt int
	)

	DECLARE @CurrDayParticipate TABLE (
		wOperateCompNo int,
		wDayParticipateCnt int
	)

	DECLARE @CurrMthParticipate TABLE (
		wOperateCompNo int,
		wMthParticipateCnt int
	)
------------------------------------------------------------------------------------------------------------
	SET @sCurrMthStartDateTime = DATEADD(MONTH, DATEDIFF(MONTH, 0, GetDate()), 0)
	SET @sCurrMthEndDateTime = DATEADD(s, - 1, DATEADD(mm, DATEDIFF(m, 0, GetDate()) + 1, 0))
	SET @sDate = CONVERT(CHAR(10), GetDate(), 126)

	--SELECT @sCurrMthStartDateTime, @sCurrMthEndDateTime, @sDate
------------------------------------------------------------------------------------------------------------
	-- All operate company in this current month start credit (本月月頭保證金數)
	--SELECT * FROM dbo.mOperateComp moc

------------------------------------------------------------------------------------------------------------
	-- Current month settle play (本月已結算場數)
	INSERT INTO @CurrMthSettleGame (wOperateCompNo, wSettleGameCnt)
	SELECT moc.RowID AS wOperateComp, Count(*) AS wCurrMthSettleTran
	FROM mOperateComp moc
	INNER JOIN eOperateTranComp eotc
		ON eotc.wOperateCompRID = moc.RowID
	INNER JOIN eOperateTran eot
		ON eot.RowID = eotc.wOperateTranRID
	WHERE eot.wCurDateTime BETWEEN @sCurrMthStartDateTime AND @sCurrMthEndDateTime
		AND eot.wStatus = 4
	GROUP BY moc.RowID

------------------------------------------------------------------------------------------------------------
	-- Current month non-settle play (本月未結算場數)
	INSERT INTO @CurrMthNonSettleGame(wOperateCompNo, wNonSettleGameCnt)
	SELECT moc.RowID AS wOperateComp, Count(*) AS wCurrMthNonSettleTran
	FROM mOperateComp moc
	INNER JOIN eOperateTranComp eotc
		ON eotc.wOperateCompRID = moc.RowID
	INNER JOIN eOperateTran eot
		ON eot.RowID = eotc.wOperateTranRID
	WHERE eot.wCurDateTime BETWEEN @sCurrMthStartDateTime AND @sCurrMthEndDateTime
		AND eot.wStatus IN (2, 3)
	GROUP BY moc.RowID

------------------------------------------------------------------------------------------------------------
	-- Current month settle tran winloss amount (本月累計上下數)
	INSERT INTO @CurrMthWinLoss(wOperateCompNo, wWinLoss)
	SELECT wOperateCompRID AS wOperateComp, sum(wRealWinLossHKD) AS wCurrWinLoss
	FROM eOperateTranSettle
	WHERE wType = 'COMP'
		AND wCurDateTime BETWEEN @sCurrMthStartDateTime AND @sCurrMthEndDateTime
	GROUP BY wOperateCompRID

------------------------------------------------------------------------------------------------------------
	-- Current month already use credit (本月已用保證金)
	-- select * from eOperateCompCredit
	INSERT INTO @CurrMthUsedCredit(wOperateCompNo, wUsedCredit)
	SELECT wOperateCompRID AS wOperateComp, sum(wCredit * - 1) AS wCurrMthUseCredit
	FROM eOperateCompCredit
	WHERE wCurDateTime BETWEEN @sCurrMthStartDateTime AND @sCurrMthEndDateTime
		AND dbo.eOperateCompCredit.wCredit < 0
	GROUP BY wOperateCompRID

------------------------------------------------------------------------------------------------------------
	-- Current month able use credit (本月可用保證金)
	INSERT INTO @CurrMthCredit(wOperateCompNo, wCredit)
	SELECT oc.RowID AS wOperateComp, wCreditBalHKD = ISNULL(occ.wCreditBalHKD, 0)
	FROM mOperateComp oc
	LEFT JOIN eOperateCompCredit occ
		ON oc.RowID = occ.wOperateCompRID
			AND occ.wStatus = 'O'

------------------------------------------------------------------------------------------------------------
	-- (當日在場數)
	INSERT INTO @CurrDayOnSite(wOperateCompNo, wOnSiteCnt)
	SELECT moc.RowID AS wOperateComp, Count(*) AS wCurrDateOnSite
	FROM mOperateComp moc
	INNER JOIN eOperateTranComp eotc
		ON eotc.wOperateCompRID = moc.RowID
	INNER JOIN eOperateTran eot
		ON eot.RowID = eotc.wOperateTranRID
	WHERE CONVERT(CHAR(10), eot.wCurDateTime, 126) = @sDate
		AND eot.wStatus IN (2, 3)
	GROUP BY moc.RowID

------------------------------------------------------------------------------------------------------------
	-- (當日參加場數)
	INSERT INTO @CurrDayParticipate(wOperateCompNo, wDayParticipateCnt)
	SELECT moc.RowID AS wOperateComp, Count(*) AS wCurrDayParticipate
	FROM mOperateComp moc
	INNER JOIN eOperateTranComp eotc
		ON eotc.wOperateCompRID = moc.RowID
	INNER JOIN eOperateTran eot
		ON eot.RowID = eotc.wOperateTranRID
	WHERE CONVERT(CHAR(10), eot.wCurDateTime, 126) = @sDate
		AND eot.wStatus IN (2, 3, 4)
	GROUP BY moc.RowID

	------------------------------------------------------------------------------------------------------------
	-- (當月參加場數)
	INSERT INTO @CurrMthParticipate(wOperateCompNo, wMthParticipateCnt)
	SELECT moc.RowID AS wOperateComp, Count(*) AS wCurrMthJoinOperate
	FROM mOperateComp moc
	INNER JOIN eOperateTranComp eotc
		ON eotc.wOperateCompRID = moc.RowID
	INNER JOIN eOperateTran eot
		ON eot.RowID = eotc.wOperateTranRID
	WHERE CONVERT(CHAR(10), eot.wCurDateTime, 126) BETWEEN @sCurrMthStartDateTime AND @sCurrMthEndDateTime
		AND eot.wStatus IN (2, 3, 4)
	GROUP BY moc.RowID
------------------------------------------------------------------------------------------------------------
    -- Return result
	SELECT moc.RowID,
		   moc.wCName, 
		   moc.wCredit AS wStartCredit, 
		   isnull(f.wCredit, 0) AS wRunBalCredit,
		   isnull(b.wSettleGameCnt, 0) AS wSettleGameCnt, 
		   isnull(c.wNonSettleGameCnt, 0) AS wNonSettleGameCnt,
		   isnull(f.wCredit, 0) AS wWinLoss,
		   isnull(e.wUsedCredit, 0) AS wUsedCredit,
		   isnull(f.wCredit, 0) + moc.wCredit AS wAvailableCredit,
		   isnull(g.wOnSiteCnt, 0) AS wOnSiteCnt,
		   isnull(h.wDayParticipateCnt, 0) AS wDayParticipateCnt,
		   isnull(i.wMthParticipateCnt, 0) AS wMthParticipateCnt
	FROM dbo.mOperateComp moc
	LEFT JOIN @CurrMthSettleGame b ON b.wOperateCompNo = moc.RowID
	LEFT JOIN @CurrMthNonSettleGame c ON c.wOperateCompNo = moc.RowID
	--LEFT JOIN @CurrMthWinLoss d ON d.wOperateCompNo = moc.RowID
	LEFT JOIN @CurrMthUsedCredit e ON e.wOperateCompNo = moc.RowID
	LEFT JOIN @CurrMthCredit f ON f.wOperateCompNo = moc.RowID
	LEFT JOIN @CurrDayOnSite g ON g.wOperateCompNo = moc.RowID
	LEFT JOIN @CurrDayParticipate h ON h.wOperateCompNo = moc.RowID
	LEFT JOIN @CurrMthParticipate i ON i.wOperateCompNo = moc.RowID
	WHERE moc.wStatus = 'O'
	And moc.RowID IN (SELECT item FROM dbo.fnSplit(@pCompLst, ','))
	
END


GO
