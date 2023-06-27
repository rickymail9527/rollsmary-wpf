SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


/****68- mTable ****/
CREATE PROCEDURE [util].[FixPenalty_Decimal]
(
    @pAgentCode NVARCHAR(20) ='',
	@pRefNo VARCHAR(20)='',
	@pPreivew VARCHAR(1)='Y'
)
AS
BEGIN
	/*
		select * from eIOUPenalty
		where RowID=1000383064

		select * from eIOUPenaltySettle
		where wPenaltyRID=1000383064

		select * from eIOUPenaltyDtl
		where wStatus='A' AND wPenaltyRID=1000383064 

		select top 100 * from eIOUPenaltyAgentDtlTran
		where wPenaltyRID= 1000383064

		select * from eIOUPenaltyDtlTran
		Where wPenaltyDtlRID in (select rowid from eIOUPenaltyDtl where wPenaltyRID= 1000383064)
	*/

	/*
		InAmt:
		eIOUPenalty (wInAmt, wCurPenalty, wInAmtHKD, wCurPenaltyHKD, wStatus)
		eIOUPenaltyDtl (wCurPenalty, wCurPenaltyHKD)
		eIOUPenaltyAgentDtlTran (wType='' -> wAmount, wAmountHKD)
		------
		Settle:
		eIOUPenalty (In-> wActionType, wTotSettleAmt, wTotSettleAmtHKD, wStatus)					
		eIOUPenaltySettle (wAmount, wAmountHKD)
			eIOUPenalty (Out (base on wSettleRID) -> wActionType, wOutAmt, wOutAmtHKD)
		eIOUPenaltyAgentDtlTran
			(wType != '' -> wAmount, wAmountHKD,
			 wType = ''  -> wTotSettleAmt, wTotSettleAmtHKD)
	*/

	SET NOCOUNT ON;
	----------------------------------------------------
	Declare @sNow Date = GETDATE();

	CREATE TABLE #sIOUPenalty (
		wPenaltyRID BIGINT,
		wRefNo varchar(15),
		wYearMth varchar(6),
		wInAmt numeric(18,4),
		wCurPenalty numeric(18,4),
		wFxRate numeric(18,4),
		wInAmtHKD numeric(18,4),
		wTotSettleAmt numeric(18,4),
		wStatus char(1),
		wSplit varchar(5),
		--wInAmtAdj numeric(18,4),
		--wCurPenaltyAdj numeric(18,4),
		--wInAmtHKDAdj numeric(18,4),
		--wTotSettleAmtAdj numeric(18,4),
		--wTotSettleAmtHKDAdj numeric(18,4),		
		wStatusAdj char(1),
		wAmountAdj numeric(18,4),
		wAdjType varchar(10)
	)

	CREATE TABLE #sIOUPenaltyDtl (
		[wPenaltyRID] [BIGINT] NULL,
		[wYearMth] [VARCHAR](6) NULL,
		[wDate] [DATE] NULL,
		[wIOURid] [BIGINT] NULL,
		[wBFRemain] [NUMERIC](18, 4) NULL,
		[wRtnAmt] [NUMERIC](18, 4) NULL,
		[wRtnDate] [DATE] NULL,
		[wPenaltyDays] [INT] NULL,
		[wPenaltyRate] [NUMERIC](18, 4) NULL,
		[wCurPenalty] [NUMERIC](18, 4) NULL,
		[wRemainAmt] [NUMERIC](18, 4) NULL,
		[wStatus] [VARCHAR](5) NULL,
		[wUpdBy] [BIGINT] NULL,
		[wUpdDt] [DATETIME2](7) NULL,
		[wType] [VARCHAR](5) NULL,
		[wMType] [VARCHAR](10) NULL,
		[wCurrCode] [VARCHAR](3) NULL,
		[wFxRate] [NUMERIC](12, 6) NULL,
		[wBFRemainHKD] [NUMERIC](18, 4) NULL,
		[wRtnAmtHKD] [NUMERIC](18, 4) NULL,
		[wCurPenaltyHKD] [NUMERIC](18, 4) NULL,
		[wRemainAmtHKD] [NUMERIC](18, 4) NULL,
		[wCurPenaltyRtn] [NUMERIC](18, 4) NULL,
		wAdjType varchar(10)
	)

	CREATE TABLE #sIOUPenaltySettle (
		[RowID] [BIGINT] NOT NULL,
		[wPenaltyRID] [bigint] NULL,
		[wSettleRID] [bigint] NULL,
		[wCurrCode] [varchar](3) NULL,
		[wFxRate] [numeric](12, 6) NULL,
		[wAmount] [numeric](18, 4) NULL,
		[wAmountHKD] [numeric](18, 4) NULL,
		[wType] [varchar](3) NULL,
		[wUpdBy] [bigint] NULL,
		[wUpdDt] [datetime2](7) NULL,
		[wSettleInstantTranNo] [varchar](20) NULL,
		[wMType] [varchar](10) NULL,
		[wAmountOrg] [numeric](18, 4) NOT NULL,
		[wAmountAdj] [numeric](18, 4),
		wAdjType varchar(10)
	)

	CREATE TABLE #sIOUPenaltyAgentDtlTran (
		[RowID] [BIGINT] NOT NULL,
		[wPenaltyRID] [BIGINT] NOT NULL,
		[wPenaltyDtlRID] [BIGINT] NOT NULL,
		[wPenaltySettleRID] [BIGINT] NULL,
		[wAgentCodeIn] [VARCHAR](14) NOT NULL,
		[wCurDateTime] [DATETIME2](7) NOT NULL,
		[wFreezeRate] [NUMERIC](12, 6) NOT NULL,
		[wCurrCode] [VARCHAR](3) NOT NULL,
		[wFxRate] [NUMERIC](12, 6) NOT NULL,
		[wAmount] [NUMERIC](18, 4) NOT NULL,
		[wAmountHKD] [NUMERIC](18, 4) NOT NULL,
		[wType] [VARCHAR](3) NOT NULL,
		[wStatus] [CHAR](1) NOT NULL,
		[wTotSettleAmt] [NUMERIC](18, 4) NOT NULL,
		[wTotSettleAmtHKD] [NUMERIC](18, 4) NOT NULL,
		[wUpdBy] [BIGINT] NOT NULL,
		[wUpdDt] [DATETIME2](7) NOT NULL,
		[wFreezeDtlRID] [BIGINT] NULL,
		[wAmountAdj] [NUMERIC](18, 4) NOT NULL,
		wAdjType varchar(10)
	)
	
	----------------------------------------------------
	;With ctePenaltyFix as (
		select p.RowID as wPenaltyRID, a.wAgentCode_Old, a.wAgentCode, p.wAgentCodeIn, p.wRefNo, p.wYearMth, p.wInAmt, p.wTotSettleAmt, 
			(CASE WHEN　p.wInAmt - round(p.wInAmt, 0,1) > 0 THEN  p.wInAmt - round(p.wInAmt, 0,1) ELSE 0 END) as wInDiff,
			(CASE WHEN　p.wTotSettleAmt - round(p.wTotSettleAmt, 0,1) > 0 THEN  p.wTotSettleAmt - round(p.wTotSettleAmt, 0,1) ELSE 0 END) as wSettleDiff,
			(CASE WHEN　ABS((p.wInAmt - p.wTotSettleAmt) - round((p.wInAmt - p.wTotSettleAmt), 0,1)) > 0 THEN (p.wInAmt - p.wTotSettleAmt) - round((p.wInAmt - p.wTotSettleAmt), 0,1) ELSE 0 END) as wBalDiff,
			p.wStatus, 
			(CASE WHEN (CASE WHEN　p.wInAmt - round(p.wInAmt, 0,1) > 0 THEN  p.wInAmt - round(p.wInAmt, 0,1) ELSE 0 END) > 0 THEN 'Y' ELSE '' END) as wIsInDiff,
			(CASE WHEN (CASE WHEN　p.wTotSettleAmt - round(p.wTotSettleAmt, 0,1) > 0 THEN  p.wTotSettleAmt - round(p.wTotSettleAmt, 0,1) ELSE 0 END) > 0 THEN 'Y' ELSE '' END) as wIsSettleDiff
		from dbo.eIOUPenalty p with (nolock)
		left join mAgent a on a.wAgentCodeIn=p.wAgentCodeIn
		where p.wStatus='O' and p.wActionType=''
			And ((p.wInAmt - round(p.wInAmt, 0,1)) <>0 Or (p.wTotSettleAmt - round(p.wTotSettleAmt, 0,1)) <> 0)
			And (@pAgentCode='' Or a.wAgentCode = @pAgentCode Or a.wAgentCode_Old = @pAgentCode Or a.wAgentCode_Src = @pAgentCode)
			And (@pRefNo='' Or p.wRefNo = @pRefNo)
	)
	Select * 
	into #sPenaltyFixList
	from ctePenaltyFix

	-------------------------------------------------------
	/* For Checking
		-- Show Result (wInDiff > 0)
		select '#sPenaltyFixList', * 
		from #sPenaltyFixList
		Where wInDiff > 0
		Order by wPenaltyRID

		select 'eIOUPenalty', pf.wPenaltyRID, pf.wRefNo, pf.wYearMth, p.wInAmt, p.wCurPenalty, p.wFxRate, p.wInAmtHKD, p.wFxRate, p.wStatus
		from eIOUPenalty p 
		inner join #sPenaltyFixList pf on pf.wPenaltyRID = p.RowID AND pf.wInDiff > 0
		Order by pf.wPenaltyRID

		--/*
		select 'eIOUPenaltyDtl', pf.wPenaltyRID, pf.wRefNo, pf.wYearMth, p.*
		from eIOUPenaltyDtl p 
		inner join #sPenaltyFixList pf on pf.wPenaltyRID = p.wPenaltyRID AND pf.wInDiff > 0
		Where p.wStatus = 'A'
		Order by pf.wPenaltyRID, pf.wRefNo, pf.wYearMth
		--*/

		--/*
		select 'eIOUPenaltyDtl', pf.wPenaltyRID, pf.wRefNo, pf.wYearMth, COUNT(*) as wRecordCount, MAX(p.RowID) as wPenaltyDtlRID, p.wIOURid, SUM(p.wCurPenalty) as wTotCurPenalty, p.wFxRate, SUM(p.wCurPenaltyHKD) as wTotCurPenaltyHKD
		from eIOUPenaltyDtl p 
		inner join #sPenaltyFixList pf on pf.wPenaltyRID = p.wPenaltyRID AND pf.wInDiff > 0
		Where p.wStatus = 'A'
		Group by pf.wPenaltyRID, pf.wRefNo, pf.wYearMth, p.wIOURid, p.wFxRate
		--*/

		--/*
		select 'eIOUPenaltyAgentDtlTran', pf.wPenaltyRID, pf.wRefNo, pf.wYearMth, p.*
		from eIOUPenaltyAgentDtlTran p 
		inner join #sPenaltyFixList pf on pf.wPenaltyRID = p.wPenaltyRID AND pf.wInDiff > 0
		Order by pf.wPenaltyRID, pf.wRefNo, pf.wYearMth
		--*/

		--/*
		select 'eIOUPenaltyAgentDtlTran', pf.wPenaltyRID, pf.wRefNo, pf.wYearMth, COUNT(*) as wRecordCount, MAX(p.wPenaltyDtlRID) as wPenaltyDtlRID, MAX(p.wPenaltySettleRID) as wPenaltySettleRID, 
				SUM(wAmount) as wAmount, p.wFxRate, SUM(wAmountHKD) as wAmountHKD
		from eIOUPenaltyAgentDtlTran p 
		inner join #sPenaltyFixList pf on pf.wPenaltyRID = p.wPenaltyRID AND pf.wInDiff > 0
		Where p.wType =''
		Group by pf.wPenaltyRID, pf.wRefNo, pf.wYearMth, p.wFxRate
		--*/
	*/

	-------------------------------------------------------
	-- Gen Correct Tran
	Declare @vPenaltyRID bigint, @vInDiff numeric(18,4), @vSettleDiff numeric(18,4), @vAmountDecRemain numeric(18,4), @vAdjType varchar(10)
	Declare @vTranRID bigint
	Declare @sInDiffRemain numeric(18,4), @sInDiffDeduct numeric(18,4)
	Declare @sSettleDiffRemain numeric(18,4), @sSettleDiffDeduct numeric(18,4)

	DECLARE curPen CURSOR FOR
		SELECT --a.wPenaltyRID, a.wAgentCode_Old, a.wAgentCode, a.wAgentCodeIn, a.wRefNo, a.wYearMth, a.wInAmt, a.wTotSettleAmt, a.wInDiff, a.wSettleDiff, a.wStatus
			a.wPenaltyRID, a.wInDiff, a.wSettleDiff, (CASE WHEN a.wIsInDiff = 'Y' THEN 'IN' WHEN a.wIsSettleDiff = 'Y' THEN 'SETTLE' ELSE '' END) as wAdjType
		FROM #sPenaltyFixList a
		Where wBalDiff <> 0
				--And wInDiff > 0
				--And wSettleDiff > 0
		Order by wPenaltyRID			
	OPEN curPen
	FETCH NEXT FROM curPen INTO @vPenaltyRID, @vInDiff, @vSettleDiff, @vAdjType
	WHILE @@FETCH_STATUS = 0
	BEGIN
--select @vInDiff

		IF (@vInDiff > 0) BEGIN
print 'InDiff'
			-- eIOUPenalty
			Insert into #sIOUPenalty
				(wPenaltyRID, wRefNo, wYearMth, wInAmt, wCurPenalty, wFxRate, wInAmtHKD, wTotSettleAmt, wStatus, wSplit, wStatusAdj, wAmountAdj, wAdjType)
			Select p.RowID as wPenaltyRID, p.wRefNo, p.wYearMth, p.wInAmt, p.wCurPenalty, p.wFxRate, p.wInAmtHKD, p.wTotSettleAmt, p.wStatus, '||' as wSplit, 					
					(CASE WHEN (p.wInAmt- @vInDiff) = wTotSettleAmt THEN 'C' ELSE 'O' END) as wStatusAdj, @vInDiff, @vAdjType
			from dbo.eIOUPenalty p
			Where p.RowID = @vPenaltyRID
print @vPenaltyRID

			-- eIOUPenaltyDtl
			Insert into #sIOUPenaltyDtl
					(wPenaltyRID, wYearMth, wDate, wIOURid, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wStatus, wUpdBy, wUpdDt, wType, wMType, wCurrCode, wFxRate, 
						wBFRemainHKD, wRtnAmtHKD, wCurPenaltyHKD, wRemainAmtHKD, wCurPenaltyRtn, wAdjType)
			SELECT top 1
				wPenaltyRID, wYearMth, @sNow as wDate, wIOURid, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, wPenaltyRate, (@vInDiff * -1) as wCurPenalty, wRemainAmt,
				wStatus, 1000000000 as wUpdBy, GETDATE() as wUpdDt, wType, wMType, wCurrCode, wFxRate, wBFRemainHKD, wRtnAmtHKD,(@vInDiff * -1 * wFxRate) as wCurPenaltyHKD, wRemainAmtHKD, wCurPenaltyRtn, @vAdjType
			FROM dbo.eIOUPenaltyDtl p
			Where p.wStatus = 'A' And p.wPenaltyRID = @vPenaltyRID
			Order by p.wDate desc

			-- eIOUPenaltyAgentDtlTran
			Insert into #sIOUPenaltyAgentDtlTran
					(RowID, wPenaltyRID, wPenaltyDtlRID, wPenaltySettleRID, wAgentCodeIn, wCurDateTime, wFreezeRate, wCurrCode, wFxRate, wAmount, wAmountHKD, wType, wStatus, wTotSettleAmt, wTotSettleAmtHKD, wUpdBy, 
						wUpdDt, wFreezeDtlRID, wAmountAdj, wAdjType)
			Select top 1 
				RowID, wPenaltyRID, wPenaltyDtlRID, wPenaltySettleRID, wAgentCodeIn, wCurDateTime, wFreezeRate, wCurrCode, wFxRate, wAmount, wAmountHKD, wType, wStatus, wTotSettleAmt, wTotSettleAmtHKD, wUpdBy, 
				wUpdDt, wFreezeDtlRID, @vInDiff, @vAdjType
			from dbo.eIOUPenaltyAgentDtlTran p 
			Where p.wPenaltyRID = @vPenaltyRID AND wStatus='O' And p.wType='' And (p.wAmount - p.wTotSettleAmt) - round((p.wAmount - p.wTotSettleAmt), 0,1) >= @vInDiff
			Order by p.wPenaltyRID desc					

			--
			IF (select COUNT(*) from #sIOUPenaltyAgentDtlTran Where wPenaltyRID = @vPenaltyRID) = 0 BEGIN
print '#sIOUPenaltyAgentDtlTran ' + CAST(@vPenaltyRID as varchar(20))
				SET @sInDiffRemain = @vInDiff
				DECLARE curPenAgentDtl CURSOR FOR
					SELECT p.RowID as wTranRID, (p.wAmount - p.wTotSettleAmt) - round((p.wAmount - p.wTotSettleAmt), 0,1) as wAmountDecRemain
					FROM dbo.eIOUPenaltyAgentDtlTran p
					Where p.wPenaltyRID = @vPenaltyRID AND p.wStatus='O' And p.wType ='' And (p.wAmount - p.wTotSettleAmt) - round((p.wAmount - p.wTotSettleAmt), 0,1) > 0
					Order by p.RowID Desc

				OPEN curPenAgentDtl
				FETCH NEXT FROM curPenAgentDtl INTO @vTranRID, @vAmountDecRemain
				WHILE @@FETCH_STATUS = 0
				BEGIN
					SET @sInDiffDeduct = (CASE WHEN @vAmountDecRemain >= @sInDiffRemain THEN @sInDiffRemain ELSE @vAmountDecRemain END)
print @sInDiffDeduct
print @sInDiffRemain
					IF (@sInDiffRemain > 0) BEGIN
						Insert into #sIOUPenaltyAgentDtlTran
								(RowID, wPenaltyRID, wPenaltyDtlRID, wPenaltySettleRID, wAgentCodeIn, wCurDateTime, wFreezeRate, wCurrCode, wFxRate, wAmount, wAmountHKD, wType, wStatus, wTotSettleAmt, wTotSettleAmtHKD, wUpdBy, 
									wUpdDt, wFreezeDtlRID, wAmountAdj, wAdjType)
						Select  
							RowID, wPenaltyRID, wPenaltyDtlRID, wPenaltySettleRID, wAgentCodeIn, wCurDateTime, wFreezeRate, wCurrCode, wFxRate, wAmount, wAmountHKD, wType, wStatus, wTotSettleAmt, wTotSettleAmtHKD, wUpdBy, 
							wUpdDt, wFreezeDtlRID, @sInDiffDeduct, @vAdjType
						from dbo.eIOUPenaltyAgentDtlTran 
						Where RowID=@vTranRID
						
						SET @sInDiffRemain = @sInDiffRemain - @sInDiffDeduct;				
					END
					ELSE BEGIN
						goto loopIOUPenaltyAgentDtlTranExit
					END
					FETCH NEXT FROM curPenAgentDtl INTO @vTranRID, @vAmountDecRemain					
				END
loopIOUPenaltyAgentDtlTranExit:
				CLOSE curPenAgentDtl;
				DEALLOCATE curPenAgentDtl;
			END
		END
		ELSE IF (@vSettleDiff > 0) BEGIN
print 'SettleDiff'
			-- eIOUPenalty
			Insert into #sIOUPenalty
					(wPenaltyRID, wRefNo, wYearMth, wInAmt, wCurPenalty, wFxRate, wInAmtHKD, wTotSettleAmt, wStatus, wSplit, wStatusAdj, wAmountAdj, wAdjType)
			Select p.RowID as wPenaltyRID, p.wRefNo, p.wYearMth, p.wInAmt, p.wCurPenalty, p.wFxRate, p.wInAmtHKD, p.wTotSettleAmt, p.wStatus, '||' as wSplit, 
					(CASE WHEN (p.wTotSettleAmt - @vSettleDiff) = p.wInAmt THEN 'C' ELSE 'O' END) as wStatusAdj, @vSettleDiff, @vAdjType
			from dbo.eIOUPenalty p
			Where p.RowID = @vPenaltyRID

			-- eIOUPenaltySettle
			Insert into #sIOUPenaltySettle
				(RowID, wPenaltyRID, wSettleRID, wCurrCode, wFxRate, wAmount, wAmountHKD, wType, wUpdBy, wUpdDt, wSettleInstantTranNo, wMType, wAmountOrg, wAmountAdj, wAdjType)
			SELECT
				RowID, wPenaltyRID, wSettleRID, wCurrCode, wFxRate, wAmount, wAmountHKD, wType, wUpdBy, wUpdDt, wSettleInstantTranNo, wMType, wAmountOrg, @vSettleDiff, @vAdjType
			FROM dbo.eIOUPenaltySettle p
			Where p.wPenaltyRID = @vPenaltyRID AND wType != '' And (p.wAmount - round(p.wAmount, 0,1)) = @vSettleDiff
print @vPenaltyRID
			--
			IF (select COUNT(*) from #sIOUPenaltySettle Where wPenaltyRID = @vPenaltyRID) = 0 BEGIN
print 'loop' + CAST(@vPenaltyRID as varchar(20))
				SET @sSettleDiffRemain = @vSettleDiff
				DECLARE curPenAgentDtl CURSOR FOR
					SELECT p.RowID as wTranRID, (p.wAmount - round(p.wAmount, 0,1)) as wAmountDecRemain
					FROM dbo.eIOUPenaltySettle p
					Where p.wPenaltyRID = @vPenaltyRID AND wType !='' AND (p.wAmount - round(p.wAmount, 0,1)) > 0
					Order by p.wUpdDt Desc

				OPEN curPenAgentDtl
				FETCH NEXT FROM curPenAgentDtl INTO @vTranRID, @vAmountDecRemain
				WHILE @@FETCH_STATUS = 0
				BEGIN
					SET @sSettleDiffDeduct = (CASE WHEN @vAmountDecRemain >= @sSettleDiffRemain THEN @sSettleDiffRemain ELSE @vAmountDecRemain END)
--print @vAmountDecRemain
--print @sSettleDiffRemain
					IF (@sSettleDiffRemain > 0) BEGIN
						Insert into #sIOUPenaltySettle
							(RowID, wPenaltyRID, wSettleRID, wCurrCode, wFxRate, wAmount, wAmountHKD, wType, wUpdBy, wUpdDt, wSettleInstantTranNo, wMType, wAmountOrg, wAmountAdj, wAdjType)
						Select  
							RowID, wPenaltyRID, wSettleRID, wCurrCode, wFxRate, wAmount, wAmountHKD, wType, wUpdBy, wUpdDt, wSettleInstantTranNo, wMType, wAmountOrg, @sSettleDiffDeduct * -1, @vAdjType
						from dbo.eIOUPenaltySettle
						Where RowID=@vTranRID
						
						SET @sSettleDiffRemain = @sSettleDiffRemain - @sSettleDiffDeduct;				
					END
					ELSE BEGIN
						goto loopIOUPenaltySettleExit
					END
					FETCH NEXT FROM curPenAgentDtl INTO @vTranRID, @vAmountDecRemain
				END
loopIOUPenaltySettleExit:
				CLOSE curPenAgentDtl;
				DEALLOCATE curPenAgentDtl;
			END			

			-- eIOUPenaltyAgentDtlTran
			Insert into #sIOUPenaltyAgentDtlTran
					(RowID, wPenaltyRID, wPenaltyDtlRID, wPenaltySettleRID, wAgentCodeIn, wCurDateTime, wFreezeRate, wCurrCode, wFxRate, wAmount, wAmountHKD, wType, wStatus, wTotSettleAmt, wTotSettleAmtHKD, wUpdBy, 
						wUpdDt, wFreezeDtlRID, wAmountAdj, wAdjType)
			Select top 1 
				p.RowID, p.wPenaltyRID, p.wPenaltyDtlRID, p.wPenaltySettleRID, p.wAgentCodeIn, p.wCurDateTime, p.wFreezeRate,p.wCurrCode, p.wFxRate, p.wAmount, p.wAmountHKD, p.wType, p.wStatus, p.wTotSettleAmt, p.wTotSettleAmtHKD, p.wUpdBy, 
				p.wUpdDt, p.wFreezeDtlRID, @vSettleDiff, @vAdjType
			from dbo.eIOUPenaltyAgentDtlTran p 
			inner join #sIOUPenaltySettle ps on ps.wPenaltyRID = p.wPenaltyRID And ps.wSettleRID = p.wPenaltySettleRID
			Where p.wPenaltyRID = @vPenaltyRID AND p.wType != '' And (p.wAmount - round(p.wAmount, 0,1)) = @vSettleDiff
			Order by p.wPenaltyRID desc

			--
			IF (select COUNT(*) from #sIOUPenaltyAgentDtlTran Where wPenaltyRID = @vPenaltyRID) = 0 BEGIN
				SET @sSettleDiffRemain = @vSettleDiff
				DECLARE curPenAgentDtl CURSOR FOR
					SELECT p.RowID as wTranRID, (p.wAmount - round(p.wAmount, 0,1)) as wAmountDecRemain
					FROM dbo.eIOUPenaltyAgentDtlTran p
					inner join #sIOUPenaltySettle ps on ps.wPenaltyRID = p.wPenaltyRID And ps.wSettleRID = p.wPenaltySettleRID
					Where p.wPenaltyRID = @vPenaltyRID AND p.wType != '' And (p.wAmount - round(p.wAmount, 0,1)) > 0
					Order by p.RowID Desc

				OPEN curPenAgentDtl
				FETCH NEXT FROM curPenAgentDtl INTO @vTranRID, @vAmountDecRemain
				WHILE @@FETCH_STATUS = 0
				BEGIN

					SET @sSettleDiffDeduct = (CASE WHEN @vAmountDecRemain >= @sSettleDiffRemain THEN @sSettleDiffRemain ELSE @vAmountDecRemain END)
					IF (@sSettleDiffRemain > 0) BEGIN
						Insert into #sIOUPenaltyAgentDtlTran
								(RowID, wPenaltyRID, wPenaltyDtlRID, wPenaltySettleRID, wAgentCodeIn, wCurDateTime, wFreezeRate, wCurrCode, wFxRate, wAmount, wAmountHKD, wType, wStatus, wTotSettleAmt, wTotSettleAmtHKD, wUpdBy, 
									wUpdDt, wFreezeDtlRID, wAmountAdj, wAdjType)
						Select  
							RowID, wPenaltyRID, wPenaltyDtlRID, wPenaltySettleRID, wAgentCodeIn, wCurDateTime, wFreezeRate, wCurrCode, wFxRate, wAmount, wAmountHKD, wType, wStatus, wTotSettleAmt, wTotSettleAmtHKD, wUpdBy, 
							wUpdDt, wFreezeDtlRID, @sSettleDiffDeduct, @vAdjType
						from dbo.eIOUPenaltyAgentDtlTran 
						Where RowID = @vTranRID
						
						SET @sSettleDiffRemain = @sSettleDiffRemain - @sSettleDiffDeduct;				
					END
					ELSE BEGIN
						goto loopIOUPenaltyAgentDtlTranSettleExit
					END
					FETCH NEXT FROM curPenAgentDtl INTO @vTranRID, @vAmountDecRemain					
				END
loopIOUPenaltyAgentDtlTranSettleExit:
				CLOSE curPenAgentDtl;
				DEALLOCATE curPenAgentDtl;
			END

		END

		FETCH NEXT FROM curPen INTO  @vPenaltyRID, @vInDiff, @vSettleDiff, @vAdjType
	END
	CLOSE curPen;
	DEALLOCATE curPen;

	--- Process	
	IF @pPreivew='Y' BEGIN
		-- (wInDiff > 0)
		Select '#sPenaltyFixList', * From #sPenaltyFixList Where wBalDiff <> 0 And wInDiff > 0 Order by wPenaltyRID
		Select '#sIOUPenalty', * From #sIOUPenalty Where wAdjType='IN' Order by wPenaltyRID
		Select '#sIOUPenaltyDtl', * From #sIOUPenaltyDtl Where wAdjType='IN' Order by wPenaltyRID
		Select '#sIOUPenaltyAgentDtlTran', * From #sIOUPenaltyAgentDtlTran Where wAdjType='IN' Order by wPenaltyRID

		-- (wSettleDiff > 0)
		Select '#sPenaltyFixList(SD)', * From #sPenaltyFixList Where wBalDiff <> 0 And wSettleDiff > 0 Order by wPenaltyRID
		Select '#sIOUPenalty(SD)', * From #sIOUPenalty Where wAdjType='SETTLE' Order by wPenaltyRID
		Select '#sIOUPenaltySettle(SD)', * From #sIOUPenaltySettle Where wAdjType='SETTLE' Order by wPenaltyRID
		Select '#sIOUPenaltyAgentDtlTran(SD)', * From #sIOUPenaltyAgentDtlTran Where wAdjType='SETTLE' Order by wPenaltyRID
	END
	ELSE BEGIN
		-- Insert into Temp Table
		INSERT INTO test.zFix_IOUPenalty (wPenaltyRID, wRefNo, wYearMth, wInAmt, wCurPenalty, wFxRate, wInAmtHKD, wTotSettleAmt, wStatus, wSplit, wStatusAdj, wAmountAdj, wAdjType)
			Select wPenaltyRID, wRefNo, wYearMth, wInAmt, wCurPenalty, wFxRate, wInAmtHKD, wTotSettleAmt, wStatus, wSplit, wStatusAdj, wAmountAdj, wAdjType
			From #sIOUPenalty tp 

		INSERT INTO test.zFix_IOUPenaltyDtl (wPenaltyRID, wYearMth, wDate, wIOURid, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wStatus, wUpdBy, wUpdDt, wType, wMType, wCurrCode, wFxRate,
                          wBFRemainHKD, wRtnAmtHKD, wCurPenaltyHKD, wRemainAmtHKD, wCurPenaltyRtn, wAdjType)
			Select wPenaltyRID, wYearMth, wDate, wIOURid, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wStatus, wUpdBy, wUpdDt, wType, wMType, wCurrCode, wFxRate,
                          wBFRemainHKD, wRtnAmtHKD, wCurPenaltyHKD, wRemainAmtHKD, wCurPenaltyRtn, wAdjType
			From #sIOUPenaltyDtl tp 

		INSERT INTO test.zFix_IOUPenaltySettle (RowID, wPenaltyRID, wSettleRID, wCurrCode, wFxRate, wAmount, wAmountHKD, wType, wUpdBy, wUpdDt, wSettleInstantTranNo, wMType, wAmountOrg, wAmountAdj, wAdjType)
			Select RowID, wPenaltyRID, wSettleRID, wCurrCode, wFxRate, wAmount, wAmountHKD, wType, wUpdBy, wUpdDt, wSettleInstantTranNo, wMType, wAmountOrg, wAmountAdj, wAdjType
			From #sIOUPenaltySettle tp 

		INSERT INTO test.zFix_IOUPenaltyAgentDtlTran ( RowID, wPenaltyRID, wPenaltyDtlRID, wPenaltySettleRID, wAgentCodeIn, wCurDateTime, wFreezeRate, wCurrCode, wFxRate, wAmount, wAmountHKD, wType, wStatus, wTotSettleAmt, 
                         wTotSettleAmtHKD, wUpdBy, wUpdDt, wFreezeDtlRID, wAmountAdj, wAdjType)
			Select  RowID, wPenaltyRID, wPenaltyDtlRID, wPenaltySettleRID, wAgentCodeIn, wCurDateTime, wFreezeRate, wCurrCode, wFxRate, wAmount, wAmountHKD, wType, wStatus, wTotSettleAmt, 
                         wTotSettleAmtHKD, wUpdBy, wUpdDt, wFreezeDtlRID, wAmountAdj, wAdjType
			From #sIOUPenaltyAgentDtlTran tp 

		-- Preview Check 
		--------------------
		Select 'IN-#sIOUPenalty', tp.wPenaltyRID, p.wInAmt, p.wCurPenalty, p.wFxRate, p.wInAmtHKD, p.wCurPenaltyHKD, p.wStatus, tp.wAmountAdj,
					(p.wInAmt - tp.wAmountAdj) as wInAmtAdj, (p.wInAmt - tp.wAmountAdj) * p.wFxRate as wInAmtHKDAdj,
					(p.wCurPenalty - tp.wAmountAdj) as wCurPenaltyAdj, (p.wCurPenalty - tp.wAmountAdj) * p.wFxRate as wCurPenaltyHKDAdj, 
					tp.wStatusAdj, tp.wAdjType	
			From #sIOUPenalty tp 
				INNER JOIN eIOUPenalty p ON tp.wPenaltyRID = p.RowID			
			Where tp.wAdjType='IN'
			Order by wAdjType, tp.wPenaltyRID

		Select 'IN-#sIOUPenaltyDtl', tp.wPenaltyRID, tp.wYearMth, tp.wDate, tp.wIOURid, tp.wBFRemain, tp.wRtnAmt, tp.wRtnDate, tp.wPenaltyDays, tp.wPenaltyRate, tp.wCurPenalty, tp.wRemainAmt, tp.wStatus, tp.wUpdBy, tp.wUpdDt, 
						tp.wType, tp.wMType, tp.wCurrCode, tp.wFxRate, tp.wBFRemainHKD, tp.wRtnAmtHKD, tp.wCurPenaltyHKD, tp.wRemainAmtHKD, tp.wCurPenaltyRtn, tp.wAdjType
			From #sIOUPenaltyDtl tp
			Where tp.wAdjType='IN'
			Order by wPenaltyRID

		Select 'IN-#sIOUPenaltyAgentDtlTran', p.RowID as wAgentDtlTranRID, p.wPenaltyRID, p.wType, p.wAmount, p.wFxRate, p.wAmountHKD, tp.wAmountAdj as wAmtAdj,
					(p.wAmount - tp.wAmountAdj) as wAmountAdj, (p.wAmount - tp.wAmountAdj) * p.wFxRate as wAmountHKDAdj
			From #sIOUPenaltyAgentDtlTran tp
				INNER JOIN eIOUPenaltyAgentDtlTran p ON tp.RowID = p.RowID
			Where tp.wAdjType='IN'
			Order by wPenaltyRID

		--------------------
		Select 'SETTLE-#sIOUPenalty-IN', tp.wPenaltyRID, p.wTotSettleAmt, p.wFxRate, p.wTotSettleAmtHKD, p.wStatus, tp.wAmountAdj,
					(p.wTotSettleAmt - tp.wAmountAdj) as wTotSettleAmtAdj, (p.wTotSettleAmt - tp.wAmountAdj) * p.wFxRate as wTotSettleAmtHKDAdj, 
					tp.wStatusAdj, tp.wAdjType
			From #sIOUPenalty tp
				INNER JOIN eIOUPenalty p ON tp.wPenaltyRID = p.RowID	
			Where tp.wAdjType='SETTLE'
			Order by wAdjType, tp.wPenaltyRID

		Select 'SETTLE-#sIOUPenaltySettle', tp.RowID as wPenaltySettleRID, p.wPenaltyRID, p.wAmount, p.wFxRate, p.wAmountHKD, tp.wAmountAdj,
					(p.wAmount - tp.wAmountAdj) as wAmountAdj, (p.wAmount - tp.wAmountAdj) * p.wFxRate as wAmountHKDAdj
			From #sIOUPenaltySettle tp 
				INNER JOIN eIOUPenaltySettle p ON tp.RowID = p.RowID		
			Where tp.wAdjType='SETTLE'	
			Order by wAdjType, tp.wPenaltyRID

		Select 'SETTLE-#sIOUPenalty', p.RowID as wSettleRID, tp.wPenaltyRID, p.wOutAmt, p.wFxRate, p.wOutAmtHKD, tp.wAmountAdj,
					(p.wOutAmt - tp.wAmountAdj) as wOutAmtAdj, (p.wOutAmt - tp.wAmountAdj) * p.wFxRate as wOutAmtHKDAdj
			From #sIOUPenaltySettle tp 
				INNER JOIN eIOUPenalty p ON tp.wSettleRID = p.RowID
			Where tp.wAdjType='SETTLE'
			Order by wAdjType, tp.wPenaltyRID

		Select 'SETTLE-#sIOUPenaltyAgentDtlTran', p.RowID as wAgentDtlTranRID, p.wPenaltyRID, p.wAmount, p.wFxRate, p.wAmountHKD, tp.wAmountAdj as wAmtAdj,
					(p.wAmount - tp.wAmountAdj) as wAmountAdj, (p.wAmount - tp.wAmountAdj) * p.wFxRate as wAmountHKDAdj
			From #sIOUPenaltyAgentDtlTran tp
				INNER JOIN eIOUPenaltyAgentDtlTran p ON tp.RowID = p.RowID
			Where tp.wAdjType='SETTLE'
			Order by wPenaltyRID

		Select 'SETTLE-#sIOUPenaltyAgentDtlTran_IN', p.RowID as wAgentDtlTranRID, p.wPenaltyRID, p.wType, p.wTotSettleAmt, p.wFxRate, p.wTotSettleAmtHKD, tp.wAmountAdj,
					(p.wTotSettleAmt - tp.wAmountAdj) as wTotSettleAmtAdj, (p.wTotSettleAmt - tp.wAmountAdj) * p.wFxRate as wTotSettleAmtHKDAdj
			From #sIOUPenaltyAgentDtlTran tp
				INNER JOIN eIOUPenaltyAgentDtlTran p ON p.wType='' AND tp.wPenaltyRID=p.wPenaltyRID AND tp.wPenaltyDtlRID=p.wPenaltyDtlRID
			Where tp.wAdjType='SETTLE'
			Order by wPenaltyRID

		-- Update
		--------------------		
		BEGIN TRY
			BEGIN TRAN
			---
			Update p Set	wInAmt=(p.wInAmt - tp.wAmountAdj), 
							wCurPenalty=(p.wCurPenalty - tp.wAmountAdj), 
							wInAmtHKD=(p.wInAmt - tp.wAmountAdj) * p.wFxRate, 
							wCurPenaltyHKD=(p.wCurPenalty - tp.wAmountAdj) * p.wFxRate,	
							wStatus=tp.wStatusAdj
				From #sIOUPenalty tp 
					INNER JOIN eIOUPenalty p ON tp.wPenaltyRID = p.RowID			
				Where tp.wAdjType='IN'

			---
			INSERT INTO eIOUPenaltyDtl (wPenaltyRID, wYearMth, wDate, wIOURid, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wStatus, wUpdBy, wUpdDt, wType, wMType, wCurrCode, 
							 wFxRate, wBFRemainHKD, wRtnAmtHKD, wCurPenaltyHKD, wRemainAmtHKD, wCurPenaltyRtn)			
			Select tp.wPenaltyRID, tp.wYearMth, tp.wDate, tp.wIOURid, tp.wBFRemain, tp.wRtnAmt, tp.wRtnDate, tp.wPenaltyDays, tp.wPenaltyRate, tp.wCurPenalty, tp.wRemainAmt, tp.wStatus, tp.wUpdBy, tp.wUpdDt, 
							tp.wType, tp.wMType, tp.wCurrCode, tp.wFxRate, tp.wBFRemainHKD, tp.wRtnAmtHKD, tp.wCurPenaltyHKD, tp.wRemainAmtHKD, tp.wCurPenaltyRtn
				From #sIOUPenaltyDtl tp
				Where tp.wAdjType='IN'
				Order by wPenaltyRID

			---
			update p SET	wAmount=(p.wAmount - tp.wAmountAdj), 
							wAmountHKD=(p.wAmount - tp.wAmountAdj) * p.wFxRate
				From #sIOUPenaltyAgentDtlTran tp
					INNER JOIN eIOUPenaltyAgentDtlTran p ON tp.RowID = p.RowID
				Where tp.wAdjType='IN'

			--------------------
			Update p Set	wTotSettleAmt=(p.wTotSettleAmt - tp.wAmountAdj), 
							wTotSettleAmtHKD=(p.wTotSettleAmt - tp.wAmountAdj) * p.wFxRate,
							wStatus=tp.wStatusAdj
				From #sIOUPenalty tp
					INNER JOIN eIOUPenalty p ON tp.wPenaltyRID = p.RowID	
				Where tp.wAdjType='SETTLE'
			
			---
			update p set	wAmount=(p.wAmount - tp.wAmountAdj),
							wAmountHKD=(p.wAmount - tp.wAmountAdj) * p.wFxRate
				From #sIOUPenaltySettle tp 
					INNER JOIN eIOUPenaltySettle p ON tp.RowID = p.RowID		
				Where tp.wAdjType='SETTLE'	

			---
			update p set	wOutAmt=(p.wOutAmt - tp.wAmountAdj),
							wOutAmtHKD=(p.wOutAmt - tp.wAmountAdj) * p.wFxRate
				From #sIOUPenaltySettle tp 
					INNER JOIN eIOUPenalty p ON tp.wSettleRID = p.RowID
				Where tp.wAdjType='SETTLE'

			---
			update p set	wAmount=(p.wAmount - tp.wAmountAdj),
							wAmountHKD=(p.wAmount - tp.wAmountAdj) * p.wFxRate
				From #sIOUPenaltyAgentDtlTran tp
					INNER JOIN eIOUPenaltyAgentDtlTran p ON tp.RowID = p.RowID
				Where tp.wAdjType='SETTLE'

			---
			update p set	wTotSettleAmt=(p.wTotSettleAmt - tp.wAmountAdj),
							wTotSettleAmtHKD=(p.wTotSettleAmt - tp.wAmountAdj) * p.wFxRate
				From #sIOUPenaltyAgentDtlTran tp
					INNER JOIN eIOUPenaltyAgentDtlTran p ON p.wType='' AND tp.wPenaltyRID=p.wPenaltyRID AND tp.wPenaltyDtlRID=p.wPenaltyDtlRID
				Where tp.wAdjType='SETTLE'
		
			---
	        COMMIT
		END TRY
		BEGIN CATCH			
			DECLARE @sErrorNum INT,
				@sCatchErrorMessage NVARCHAR(4000),
				@xstate INT,
				@sProcedureName VARCHAR(100),
				@sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000)

			SELECT @sErrorNum = ERROR_NUMBER(),
				@sCatchErrorMessage = ERROR_MESSAGE(),
				@xstate = XACT_STATE(),
				@sProcedureName = OBJECT_NAME(@@PROCID)

			ROLLBACK;
		END CATCH

	END

	----
spReturn:

	IF OBJECT_ID('tempdb..#sPenaltyFixList') IS NOT NULL
		DROP TABLE #sPenaltyFixList
	IF OBJECT_ID('tempdb..#sIOUPenalty') IS NOT NULL
		DROP TABLE #sIOUPenalty
	IF OBJECT_ID('tempdb..#sIOUPenaltyDtl') IS NOT NULL
		DROP TABLE #sIOUPenaltyDtl
	IF OBJECT_ID('tempdb..#sIOUPenaltySettle') IS NOT NULL
		DROP TABLE #sIOUPenaltySettle		
	IF OBJECT_ID('tempdb..#sIOUPenaltyAgentDtlTran') IS NOT NULL
		DROP TABLE #sIOUPenaltyAgentDtlTran
			
END

/* reverse

		Update p Set	wInAmt=(p.wInAmt + tp.wAmountAdj), 
						wCurPenalty=(p.wCurPenalty + tp.wAmountAdj), 
						wInAmtHKD=(p.wInAmt + tp.wAmountAdj) * p.wFxRate, 
						wCurPenaltyHKD=(p.wCurPenalty + tp.wAmountAdj) * p.wFxRate,	
						wStatus=tp.wStatusAdj
			From test.zFix_IOUPenalty tp 
				INNER JOIN eIOUPenalty p ON tp.wPenaltyRID = p.RowID			
			Where tp.wAdjType='IN'


		Update p Set	wStatus=(CASE WHEN wInAmt<>wTotSettleAmt THEN 'O' ELSE 'Y' END)
			From test.zFix_IOUPenalty tp 
				INNER JOIN eIOUPenalty p ON tp.wPenaltyRID = p.RowID			
			Where tp.wAdjType='IN'

		---					
		Delete pd 
			From test.zFix_IOUPenaltyDtl tp
			inner join eIOUPenaltyDtl pd on pd.wPenaltyRID=tp.wPenaltyRID And pd.wCurPenalty=tp.wCurPenalty
			Where tp.wAdjType='IN'

		---
		update p SET	wAmount=(p.wAmount + tp.wAmountAdj), 
						wAmountHKD=(p.wAmount + tp.wAmountAdj) * p.wFxRate
			From test.zFix_IOUPenaltyAgentDtlTran tp
				INNER JOIN eIOUPenaltyAgentDtlTran p ON tp.RowID = p.RowID
			Where tp.wAdjType='IN'

		--------------------
		Update p Set	wTotSettleAmt=(p.wTotSettleAmt + tp.wAmountAdj), 
						wTotSettleAmtHKD=(p.wTotSettleAmt + tp.wAmountAdj) * p.wFxRate,
						wStatus=tp.wStatusAdj
			From test.zFix_IOUPenalty tp
				INNER JOIN eIOUPenalty p ON tp.wPenaltyRID = p.RowID	
			Where tp.wAdjType='SETTLE'
			
		---
		update p set	wAmount=(p.wAmount + tp.wAmountAdj),
						wAmountHKD=(p.wAmount + tp.wAmountAdj) * p.wFxRate
			From test.zFix_IOUPenaltySettle tp 
				INNER JOIN eIOUPenaltySettle p ON tp.RowID = p.RowID		
			Where tp.wAdjType='SETTLE'	

		---
		update p set	wOutAmt=(p.wOutAmt + tp.wAmountAdj),
						wOutAmtHKD=(p.wOutAmt + tp.wAmountAdj) * p.wFxRate
			From test.zFix_IOUPenaltySettle tp 
				INNER JOIN eIOUPenalty p ON tp.wSettleRID = p.RowID
			Where tp.wAdjType='SETTLE'

		---
		update p set	wAmount=(p.wAmount + tp.wAmountAdj),
						wAmountHKD=(p.wAmount + tp.wAmountAdj) * p.wFxRate
			From test.zFix_IOUPenaltyAgentDtlTran tp
				INNER JOIN eIOUPenaltyAgentDtlTran p ON tp.RowID = p.RowID
			Where tp.wAdjType='SETTLE'

		---
		update p set	wTotSettleAmt=(p.wTotSettleAmt + tp.wAmountAdj),
						wTotSettleAmtHKD=(p.wTotSettleAmt + tp.wAmountAdj) * p.wFxRate
			From test.zFix_IOUPenaltyAgentDtlTran tp
				INNER JOIN eIOUPenaltyAgentDtlTran p ON p.wType='' AND tp.wPenaltyRID=p.wPenaltyRID AND tp.wPenaltyDtlRID=p.wPenaltyDtlRID
			Where tp.wAdjType='SETTLE'

*/
GO
