SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptAccountingSummaryValues]
(		
	/*
	   copy from  dbo.spqGetAccountingSummaryValues

		(Current Liabilities 一年要內支付的債務)
		組1: 股本 + 月息 + 賭場Credit + 大薄(戶口) + 大薄(內部) + 存款 =Credit 
		(Current Assets 一年內變現的資產)
		組2: 現金 + 外館碼 + 現金碼 + 泥碼 + 本票 + 掛數 + 貸款 =Debit 
		Credit =Debit
		-----------------------------------------------------
		exec [spq].[GetAccountingSummaryValues] '201305', null
		exec [spq].[GetAccountingSummaryValues] '', '2013/05/30'
		exec [spq].[GetAccountingSummaryValues] '', '2015/04/27'
		exec [spq].[GetRptAccountingSummaryValues] '', '2015/04/27'
	*/
    @pYearMth varchar(6),
	@pCutOffDate date
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sCompShift TABLE
	--CREATE TABLE @sCompShift
    (    	
		wCompNo			int,
		wCageCodeIn		varchar(14),
		wDate			date,
		wShift			varchar(1),
        wStartDateTime	datetime2(7),
		wEndDateTime	datetime2(7)        
	);
	DECLARE @sCounterExcludeLineGrp TABLE
	--CREATE TABLE @sCounterExcludeLineGrp
    (    	
		wCompNo			int,
		wCageCodeIn		varchar(14),
		wLineGrp		nvarchar(10)
	);
	-------------------------------------------------------------------------------------
	DECLARE @vYear VARCHAR(4), @vMonth VARCHAR(2)
	DECLARE	@vSettleDate DATETIME
	DECLARE @wCapitalAmtTotal NUMERIC (18,4), @wMthInterestAmtTotal NUMERIC (18,4), @wMasterCasinoCreditAmtTotal NUMERIC (18,4),
			@wMarkerTotal NUMERIC (18,4), @wChipTranBTotal_Agent NUMERIC (18,4), @wChipTranBTotal_Internal NUMERIC (18,4), @wChipTranTotal NUMERIC (18,4),
			@wCashTotal NUMERIC (18,4), @wCChipTotal NUMERIC (18,4), @wNNChip_CurTotal NUMERIC (18,4),
			@wNNChipForeignAmt NUMERIC (18,4), @wPromissoryNoteAmt NUMERIC (18,4), @wBalToBeSettledAmt NUMERIC (18,4)
	DECLARE @sDefaultMainCompNo int, @sBase int, @sDefaultMainCageCodeIn varchar(14)
	DECLARE @sCapitalCard bigint, @sMasterCasinoCreditCard01 bigint, @sMasterCasinoCreditCard02 bigint
	--DECLARE @sCounterExcludeLineGrp NVARCHAR(MAX)
	----		
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	Select @sDefaultMainCageCodeIn = wCageCodeIn from dbo.mCage Where wCompNo = @sDefaultMainCompNo And wCageCode ='001'
	SET @vYear = LEFT(@pYearMth,4);
	SET @vMonth = SUBSTRING(@pYearMth, 5,2);
	Set @sBase = 1;

	--SELECT	ISNULL(@wCapitalAmtTotal, 0) AS wCapitalAmtTotal, @wMthInterestAmtTotal AS wMthInterestAmtTotal, @wMasterCasinoCreditAmtTotal AS wMasterCasinoCreditAmtTotal,
	--		@wMarkerTotal AS wMarkerTotal, @wChipTranBTotal AS wChipTranBTotal, @wChipTranTotal AS wChipTranTotal, 
	--		@wCashTotal AS wCashTotal, @wCChipTotal AS wCChipTotal, @wNNChip_CurTotal AS wNNChip_CurTotal
	-------------------------------------------------------------------------------------
	-- Get Counter Exclude LineGrp 
	Insert into @sCounterExcludeLineGrp
		Select wCompNo, wCageCodeIn, wLineGrp from dbo.mCompanyLineGrp 
		Where wLineGrp != '' and wHaveCounter = 1 And wEffectYearMth <= @pYearMth And (wExpireYearMth='' or wExpireYearMth>= @pYearMth) 
		Group by wCompNo, wCageCodeIn, wLineGrp

	-- Get Settle End Date
	IF @pCutOffDate is not null BEGIN
		SET @vSettleDate = @pCutOffDate
		SELECT TOP 1 @pYearMth = wYear+wMonth
		FROM dbo.mSettlePeriod 
		WHERE wCompNo=@sDefaultMainCompNo And @vSettleDate between wStartDate and wEndDate
		AND wCageCodeIn = @sDefaultMainCageCodeIn
	END
	ELSE BEGIN
		SELECT TOP 1 @vSettleDate = wEndDate 
			FROM dbo.mSettlePeriod 
			WHERE wCompNo=@sDefaultMainCompNo And wYear = @vYear AND wMonth = @vMonth
			AND wCageCodeIn = @sDefaultMainCageCodeIn
	END
--Select @pYearMth, @vSettleDate; return;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@vSettleDate)

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCounterBalAudit VARCHAR(1),
				@sUseArchCounterBal VARCHAR(1);

		SET @sTable = 'eCounterBalAudit';
		SET @sDateTime = @vSettleDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCounterBalAudit OUTPUT;	--varchar(1)

		SET @sTable = 'eCounterBal';
		SET @sDateTime = @vSettleDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchCounterBal OUTPUT;	--varchar(1)

	-- Get Comp Shift Info
	;WITH cteAllCompShift
	AS (
		SELECT ect.RowID, ect.wCompNo, ect.wCageCodeIn, ect.wDate, ect.wShift, ect.wStartDateTime, ect.wEndDateTime
		FROM dbo.eCompShift AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT vct.RowID, vct.wCompNo, vct.wCageCodeIn, vct.wDate, vct.wShift, vct.wStartDateTime, vct.wEndDateTime
		-- FROM arch.vwCompShift AS vct WITH (nolock) 
	)
	Insert into @sCompShift
		Select cteAllCompShift.wCompNo, cteAllCompShift.wCageCodeIn, cteAllCompShift.wDate, cteAllCompShift.wShift, cteAllCompShift.wStartDateTime, cteAllCompShift.wEndDateTime from cteAllCompShift 
			Where cteAllCompShift.wDate = @vSettleDate and cteAllCompShift.wShift ='3'
				  
		Union

		Select c.wCompNo, cg.wCageCodeIn, @vSettleDate, '3', DateAdd(day, 1, @vSettleDate), DateAdd(SECOND, -1, DateAdd(HOUR, 8, DateAdd(day, 1, @vSettleDate)))  
			From dbo.mCompany c 
			INNER JOIN dbo.mCage cg
			ON cg.wCompNo = c.wCompNo
			Where c.wCompNo Not In (Select cteAllCompShift.wCompNo from cteAllCompShift Where cteAllCompShift.wDate = @vSettleDate and cteAllCompShift.wShift ='3')
--Select * from @sCompShift; return;
	-------------------------------------------------------------------------------------
	SELECT @sCapitalCard = wAgentCodeIn From dbo.mAgent Where wAgentCode_Old = N'公司'	-- 股本(存卡), 月息(存單)
	SELECT @sMasterCasinoCreditCard01 = wAgentCodeIn From dbo.mAgent Where wAgentCode_Old = N'公1'	-- 賭場CREDIT卡1
	SELECT @sMasterCasinoCreditCard02 = wAgentCodeIn From dbo.mAgent Where wAgentCode_Old = N'AA1C'	-- 賭場CREDIT卡2

	-------------------------------------------------------------------------------------
	---- 股本, 月息, 賭場CREDIT, 存卡(戶口), 存卡(內部), 存單
	;WITH cteAllChipTran AS (
		SELECT ect.RowID, ect.wType, ect.wAgentCodeIn, ect.wCashChip, ect.wNNChip, ect.wTranType, ect.wCompNo, ect.wCageCodeIn, ect.wDate 
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT vct.RowID, vct.wType, vct.wAgentCodeIn, vct.wCashChip, vct.wNNChip, vct.wTranType, vct.wCompNo, vct.wCageCodeIn, vct.wDate  
		FROM arch.vwChipTran AS vct WITH (nolock) 
	)
	SELECT
		@wCapitalAmtTotal = SUM((CASE WHEN ct.wType = 'B' And ct.wAgentCodeIn = @sCapitalCard 
								  THEN (ct.wCashChip + ct.wNNChip) ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END))/@sBase,
		@wMthInterestAmtTotal = SUM((CASE WHEN ct.wType = 'I' And ct.wAgentCodeIn = @sCapitalCard
									  THEN (ct.wCashChip + ct.wNNChip) ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END))/@sBase,
		@wMasterCasinoCreditAmtTotal = SUM((CASE WHEN ct.wType = 'B' And ct.wAgentCodeIn In (@sMasterCasinoCreditCard01, @sMasterCasinoCreditCard02)
											 THEN (ct.wCashChip + ct.wNNChip) ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END))/@sBase,
		@wChipTranBTotal_Agent = SUM((CASE WHEN ct.wType = 'B' And m.wType = 'AGENT' 
											And m.wAgentCodeIn Not In (@sCapitalCard, @sMasterCasinoCreditCard01, @sMasterCasinoCreditCard02)
										THEN (ct.wCashChip + ct.wNNChip) ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END))/@sBase,
		@wChipTranBTotal_Internal = SUM((CASE WHEN ct.wType = 'B' And m.wType != 'AGENT' 
											And m.wAgentCodeIn Not In (@sCapitalCard, @sMasterCasinoCreditCard01, @sMasterCasinoCreditCard02)
										  THEN (ct.wCashChip + ct.wNNChip) ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END))/@sBase,
		@wChipTranTotal = SUM((CASE WHEN ct.wType = 'I' And m.wAgentCodeIn Not In (@sCapitalCard)
								THEN (ct.wCashChip + ct.wNNChip) ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END))/@sBase
	FROM cteAllChipTran ct
		Left Join dbo.mAgent m on m.wAgentCodeIn = ct.wAgentCodeIn
		Left Join @sCounterExcludeLineGrp g on g.wCompNo = ct.wCompNo 
					AND g.wCageCodeIn = ct.wCageCodeIn And g.wLineGrp = m.wLineGrp
	WHERE ct.wDate <= @vSettleDate
		  And (g.wCompNo is null or g.wCageCodeIn is null)
		  
	-- 總貸款
	;WITH cteAllIOUTran AS (
		  SELECT wAmount, wTranType, wAgentCodeIn, wCompNo, wCageCodeIn, wDate FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAmount, wTranType, wAgentCodeIn, wCompNo, wCageCodeIn, wDate FROM arch.vwIOUTran AS vit
	)
	SELECT
		@wMarkerTotal = SUM(iou.wAmount * (CASE WHEN iou.wTranType IN ('SO','IO','CIO','PO') THEN 1 ELSE -1 END))/@sBase
	FROM cteAllIOUTran iou
		Left Join dbo.mAgent m on m.wAgentCodeIn = iou.wAgentCodeIn
		Left Join @sCounterExcludeLineGrp g on g.wCompNo = iou.wCompNo And g.wLineGrp = m.wLineGrp
		And g.wCageCodeIn = iou.wCageCodeIn
	WHERE iou.wDate <= @vSettleDate
		  And (g.wCompNo is null or g.wCageCodeIn is null)

	--Cash and chips (現金 + 現金碼 + 泥碼 + 外館碼 + 本票 + 掛數 	 
	IF (@pYearMth >= '201305') BEGIN
		;WITH cteAllCounterBalAudit AS (
			SELECT ecba.RowID, ecba.wCashAmt, ecba.wCashChipAmt, ecba.wNNChipAmt, ecba.wNNChipForeignAmt, ecba.wPromissoryNoteAmt, ecba.wBalToBeSettledAmt, ecba.wDate, ecba.wShift, ecba.wLineGrp
			FROM dbo.eCounterBalAudit AS ecba WITH (nolock)
			UNION ALL
			SELECT vcba.RowID, vcba.wCashAmt, vcba.wCashChipAmt, vcba.wNNChipAmt, vcba.wNNChipForeignAmt, vcba.wPromissoryNoteAmt, vcba.wBalToBeSettledAmt, vcba.wDate, vcba.wShift, vcba.wLineGrp 
			FROM arch.vwCounterBalAudit AS vcba WITH (nolock) WHERE @sUseArchCounterBalAudit = 'Y'
		)
		SELECT @wCashTotal = SUM(isnull(cteAllCounterBalAudit.wCashAmt,0)) /@sBase, 
			   @wCChipTotal = SUM(isnull(cteAllCounterBalAudit.wCashChipAmt,0)) /@sBase, 
			   @wNNChip_CurTotal = SUM(isnull(cteAllCounterBalAudit.wNNChipAmt,0))/@sBase,
			   @wNNChipForeignAmt = SUM(isnull(cteAllCounterBalAudit.wNNChipForeignAmt,0))/@sBase,
			   @wPromissoryNoteAmt = SUM(isnull(cteAllCounterBalAudit.wPromissoryNoteAmt,0))/@sBase,
			   @wBalToBeSettledAmt = SUM(isnull(cteAllCounterBalAudit.wBalToBeSettledAmt,0))/@sBase
			FROM cteAllCounterBalAudit 
			WHERE cteAllCounterBalAudit.wDate = @vSettleDate and cteAllCounterBalAudit.wShift = 3 and cteAllCounterBalAudit.wLineGrp =''
	END 
	ELSE BEGIN
		;WITH cteAllCounterBal AS (
			SELECT ecb.RowID, ecb.wCash, ecb.wCChip_Cur, ecb.wNNChip_Cur, ecb.wDate, ecb.wShift, ecb.wLineGrp
			FROM dbo.eCounterBal AS ecb WITH (nolock)
			UNION ALL
			SELECT vcb.RowID, vcb.wCash, vcb.wCChip_Cur, vcb.wNNChip_Cur, vcb.wDate, vcb.wShift, vcb.wLineGrp
			FROM arch.vwCounterBal AS vcb WITH (nolock) WHERE @sUseArchCounterBal = 'Y'
		)
		SELECT @wCashTotal = SUM(isnull(cteAllCounterBal.wCash,0)) /@sBase, 
			   @wCChipTotal = SUM(isnull(cteAllCounterBal.wCChip_Cur,0)) /@sBase, 
			   @wNNChip_CurTotal = SUM(isnull(cteAllCounterBal.wNNChip_Cur,0))/@sBase,
			   @wNNChipForeignAmt = 0,
			   @wPromissoryNoteAmt = 0,
			   @wBalToBeSettledAmt = 0
			FROM cteAllCounterBal 
			WHERE cteAllCounterBal.wDate = @vSettleDate and cteAllCounterBal.wShift = 3 and cteAllCounterBal.wLineGrp =''
	END

	--- Show Result
	SELECT	isnull(@pYearMth,'') as wYearMth, 
		-- 股本, 月息, 賭場CREDIT, 大薄(戶口), 大薄(內部), 存款
		isnull(@wCapitalAmtTotal, 0) AS wCapitalAmtTotal, isnull(@wMthInterestAmtTotal, 0) AS wMthInterestAmtTotal, 
		isnull(@wMasterCasinoCreditAmtTotal,0) AS wMasterCasinoCreditAmtTotal, 
		isnull(@wChipTranBTotal_Agent,0) AS wChipTranBTotal_Agent, isnull(@wChipTranBTotal_Internal,0) AS wChipTranBTotal_Internal,
		isnull(@wChipTranTotal,0) AS wChipTranTotal, 
		-- 現金, 現金碼, 泥碼, 外館碼, 本票, 掛數, 貸款
		isnull(@wCashTotal, 0) AS wCashTotal, isnull(@wCChipTotal, 0) AS wCChipTotal, isnull(@wNNChip_CurTotal, 0) AS wNNChip_CurTotal,
		isnull(@wNNChipForeignAmt,0) as wNNChipForeignAmt, isnull(@wPromissoryNoteAmt,0) as wPromissoryNoteAmt,
		isnull(@wBalToBeSettledAmt, 0) as wBalToBeSettledAmt, isnull(@wMarkerTotal,0) AS wMarkerTotal

	/*    	
		-- 股本, 月息, 賭場CREDIT
		Select @wCapitalAmtTotal = SUM(isnull(wCapitalAmt,0)) /@sBase, 
			   @wMthInterestAmtTotal = SUM(isnull(wMthInterestAmt,0)) /@sBase, 
			   @wMasterCasinoCreditAmtTotal = SUM(isnull(wMasterCasinoCreditAmt,0)) /@sBase
			From eCreditTran e
			inner join
				(Select c.wAgentCodeIn, MAX(c.wCurDateTime) as wInputDateTime 
					From eCreditTran c 
					inner Join @sCompShift cs on cs.wCompNo=c.wCompNo
					Where c.wCurDateTime <= cs.wEndDateTime								
					Group by c.wAgentCodeIn) as c
			on e.wAgentCodeIn=c.wAgentCodeIn And e.wCurDateTime=c.wInputDateTime		

		--MARKER
		SELECT @wMarkerTotal = SUM(wAmount*(case when wTranType like N'%R%' then -1 else 1 end)) /@sBase
			FROM eIOUTran 
			WHERE wAgentCodeIn+'-'+wRefNo in (select distinct wAgentCodeIn+'-'+wRefNo 
											from eIOUTran 
											where wTranType  In ('IO','SO','CIO') 
											And (wStatus = N'O' or (wStatus = N'C' and  wLastSettleDate > DateAdd(day, 1, @vSettleDate))))
			AND CONVERT(date, wDate) <= @vSettleDate

		--存卡　(Agent)
		SELECT @wChipTranBTotal_Agent = SUM(c.wCashChip * (case when c.wTranType like N'%R%' then -1 else 1 end)) /@sBase
			FROM eChipTran c Left Join mAgent m on m.wAgentCodeIn=c.wAgentCodeIn	  
			WHERE c.wType = N'B'
				  AND c.wDate <= @vSettleDate
				  AND isnull(m.wType,'') = 'AGENT'

		--存卡 (內部)
		SELECT @wChipTranBTotal_Internal = SUM(c.wCashChip * (case when c.wTranType like N'%R%' then -1 else 1 end)) /@sBase
			FROM eChipTran c Left Join mAgent m on m.wAgentCodeIn=c.wAgentCodeIn	  
			WHERE c.wType = N'B'
			      AND c.wDate <= @vSettleDate
				  AND isnull(m.wType,'') != 'AGENT'

		--存單
		SELECT @wChipTranTotal = sum(wCashChip * (case when wTranType like N'%R%' then -1 else 1 end)) /@sBase
		FROM eChipTran e
		WHERE wType = N'I'
			  And wAgentCodeIn+'-'+wRefNo in (select distinct wAgentCodeIn+'-'+wRefNo 
												from eChipTran 
												where wType = N'I' And wTranType = 'CS' 
												And (wStatus = N'O' or (wStatus = N'C' and  wLastSettleDate >  @vSettleDate)))
		AND CONVERT(date, wDate) <= @vSettleDate
	*/
	------------------------------------------------------------------------------------------------------------
	--- Counter Balance Audit Calculation Result
	/*
		Declare @sYearMth varchar(6), @cuCompNo int, @cuCounterExcludeLineGrp nvarchar(20), @pDate datetime
		SET @sYearMth='201305';
		SET @pDate = '2013/05/30';
		---------
		CREATE TABLE #sExcludeAgentCodeIn (
			wCompNo int,
			wAgentCodeIn VARCHAR(20)
		)
		---------
		DECLARE gp_cursor CURSOR FOR
			SELECT wCompNo, isnull(wCounterExcludeLineGrp, '')
				FROM mCompanyLineGrp WHERE wLineGrp = '' AND (wEffectYearMth <= @sYearMth AND (wExpireYearMth='' OR wExpireYearMth>= @sYearMth))
		OPEN gp_cursor;
		FETCH NEXT FROM gp_cursor INTO @cuCompNo, @cuCounterExcludeLineGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF (ISNULL(@cuCounterExcludeLineGrp, '') != '') Begin
				INSERT INTO #sExcludeAgentCodeIn
					SELECT @cuCompNo, wAgentCodeIn FROM mAgent WHERE wLineGrp IN (SELECT item FROM dbo.fnSplit(@cuCounterExcludeLineGrp,','))
			END
			------
			FETCH NEXT FROM gp_cursor INTO @cuCompNo, @cuCounterExcludeLineGrp
		END;
		CLOSE gp_cursor;
		DEALLOCATE gp_cursor;
		--- select * from #sExcludeAgentCodeIn;

		-- Store
		------
		SELECT
				SUM((CASE WHEN wType = 'B' THEN (wCashChip + wNNChip) ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END))/10000,
				SUM((CASE WHEN wType = 'I' THEN (wCashChip + wNNChip) ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END))/10000
			FROM 
				eChipTran ct
				Left Join #sExcludeAgentCodeIn e on e.wCompNo = ct.wCompNo And e.wAgentCodeIn = ct.wAgentCodeIn
			WHERE
				e.wCompNo is null
			AND
				wDate<=@pDate

		-- Marker
		-------
		SELECT
				SUM(wAmount * (CASE WHEN wTranType IN ('SO','IO','CIO') THEN 1 ELSE -1 END))/10000
			FROM 
				eIOUTran iou
				Left Join #sExcludeAgentCodeIn e on e.wCompNo = iou.wCompNo And e.wAgentCodeIn = iou.wAgentCodeIn
			WHERE
				e.wCompNo is null
			AND
				wDate<=@pDate

		-----
		Drop Table #sExcludeAgentCodeIn
	*/

	--IF OBJECT_ID('tempdb..@sCompShift') IS NOT NULL 
	--	DROP TABLE @sCompShift
	--IF OBJECT_ID('tempdb..@sCounterExcludeLineGrp') IS NOT NULL 
	--	DROP TABLE @sCounterExcludeLineGrp

END

GO
