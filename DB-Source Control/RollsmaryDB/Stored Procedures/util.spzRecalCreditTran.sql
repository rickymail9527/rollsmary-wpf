SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzRecalCreditTran]
(
	/*
		Last Data Check: 2017/01/02 18:36
		2號8點前-當月, 2號8點後就下月
		----------------------------
		declare @sRtnCode int, @sErrMessage nvarchar(2000)
		exec [util].[spzRecalCreditTran] '', 'N', @sRtnCode output, @sErrMessage output
		select @sRtnCode, @sErrMessage

		declare @sRtnCode int, @sErrMessage nvarchar(2000)
		exec [util].[spzRecalCreditTran] '1000020342', 'N', @sRtnCode output, @sErrMessage output
		select @sRtnCode, @sErrMessage
	*/	
	@pAgentCodeIn varchar(14) = '',
	@pIsUpdate nvarchar(1) = 'N', 	
	@pRtnCode int output,
	@pErrMessage nvarchar(2000) output
)
AS
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON
	
	DECLARE @sLoopStart bigint, @sLoopCount bigint
	DECLARE @sPrvCheckKey varchar(50), @sCheckKey varchar(50)	
	DECLARE @sTranSortID bigint, @sTranAgentCodeIn varchar(14), @sTranCurrCode varchar(3), @sTranDateKey varchar(30), @sTranCurDateTime datetime, @sTranRecType varchar(20)
	DECLARE @sCreditAmtBal numeric(18,4), @sCapitalAmtBal numeric(18,4), @sMthInterestAmtBal numeric(18,4), @sCreditCapitalAmtBal numeric(18,4),
			@sMasterCasinoCreditAmtBal numeric(18,4), @sCashLoanAmtBal numeric(18,4), @sCreditAmtYellowBal numeric(18,4), @sCreditAmtForeignBal numeric(18,4), @sForeignCapitalAmtBal numeric(18,4)	
	DECLARE @sPrevCreditAmtBal numeric(18,4), @sPrevCreditCapitalAmtBal numeric(18,4), @sPrevMasterCasinoCreditAmtBal numeric(18,4), @sPrevCashLoanAmtBal numeric(18,4), 
			@sPrevCreditAmtYellowBal numeric(18,4), @sPrevCreditAmtForeignBal numeric(18,4),
			@sPrevCapitalAmtBal numeric(18,4), @sPrevForeignCapitalAmtBal numeric(18,4), @sPrevMthInterestAmtBal numeric(18,4)
	DECLARE @sNextCreditAmtBal numeric(18,4), @sNextCreditCapitalAmtBal numeric(18,4), @sNextMasterCasinoCreditAmtBal numeric(18,4), @sNextCashLoanAmtBal numeric(18,4), 
			@sNextCreditAmtYellowBal numeric(18,4), @sNextCreditAmtForeignBal numeric(18,4),
			@sNextCapitalAmtBal numeric(18,4), @sNextForeignCapitalAmtBal numeric(18,4),  @sNextMthInterestAmtBal numeric(18,4), @sNextSortID bigint
	DECLARE @sTranCreditAmtAdj numeric(18,4), @sTranCapitalAmtAdj numeric(18,4), @sTranMthInterestAmtAdj numeric(18,4), @sTranCreditCapitalAmtAdj numeric(18,4),
			@sTranMasterCasinoCreditAmtAdj numeric(18,4), @sTranCashLoanAmtAdj numeric(18,4), @sTranCreditAmtYellowAdj numeric(18,4), @sTranCreditAmtForeignAdj numeric(18,4), @sTranForeignCapitalAmtAdj numeric(18,4)
	DECLARE @sShareDate date
	DECLARE @sUpdDt datetime = getdate()
	DECLARE @sStartReCalDate date = '2017/01/18' --the Last time recal
	DECLARE @sIsReCal_MthInterest varchar(1) = 'Y' -- recal 月息, @sStartReCalDate must start at 2017/01/18, otherwise set @sIsReCal_MthInterest to 'N' 
	--------------------------------------------------------
	-- Add eCreditTran Init Record 
	;With cteAllCreditTran AS (
	   SELECT
		  ect.RowID, ect.wCompNo, ect.wCageCodeIn, ect.wCurDateTime, ect.wAgentCodeIn, ect.wType, ect.wCreditDay, ect.wCreditAmt, ect.wCapitalAmt,
		  ect.wMthInterestAmt, ect.wPercent, ect.wGuarantorCodeIn, ect.wCreateDate, ect.wRemark, ect.wUpdBy, ect.wUpdDt, ect.wCreditCapitalAmt, ect.wStatus,
		  ect.wURemark, ect.wMasterCasinoCreditAmt, ect.wCashLoanAmt, ect.wCreditAmtYellow, ect.wCreditAmtForeign, ect.wCreditYellow_Type, ect.wCreditForeign_Type,
		  ect.wCreditAmtDiff, ect.wCapitalAmtDiff, ect.wMthInterestAmtDiff, ect.wCreditCapitalAmtDiff, ect.wMasterCasinoCreditAmtDiff, ect.wCashLoanAmtDiff,
		  ect.wCreditAmtYellowDiff, ect.wCreditAmtForeignDiff, ect.wURemarkDiff, ect.wCreditYellow_TypeDiff, ect.wCreditForeign_TypeDiff, ect.wIOUContractNo,
		  ect.wAuthBy, ect.wLocationGrp, ect.wCurrCode, ect.wExpiryDateTime, ect.wForeignCapitalAmt, ect.wForeignCapitalAmtDiff, ect.wFxRate, ect.wShareDate,
		  ect.wCreditExpiryDate, ect.wExtGrpCreditAmt, ect.wExtGrpCreditAmtDiff
	   FROM dbo.eCreditTran AS ect
	   UNION ALL
	   SELECT
		  vct.RowID, vct.wCompNo, vct.wCageCodeIn, vct.wCurDateTime, vct.wAgentCodeIn, vct.wType, vct.wCreditDay, vct.wCreditAmt, vct.wCapitalAmt,
		  vct.wMthInterestAmt, vct.wPercent, vct.wGuarantorCodeIn, vct.wCreateDate, vct.wRemark, vct.wUpdBy, vct.wUpdDt, vct.wCreditCapitalAmt, vct.wStatus,
		  vct.wURemark, vct.wMasterCasinoCreditAmt, vct.wCashLoanAmt, vct.wCreditAmtYellow, vct.wCreditAmtForeign, vct.wCreditYellow_Type, vct.wCreditForeign_Type,
		  vct.wCreditAmtDiff, vct.wCapitalAmtDiff, vct.wMthInterestAmtDiff, vct.wCreditCapitalAmtDiff, vct.wMasterCasinoCreditAmtDiff, vct.wCashLoanAmtDiff,
		  vct.wCreditAmtYellowDiff, vct.wCreditAmtForeignDiff, vct.wURemarkDiff, vct.wCreditYellow_TypeDiff, vct.wCreditForeign_TypeDiff, vct.wIOUContractNo,
		  vct.wAuthBy, vct.wLocationGrp, vct.wCurrCode, vct.wExpiryDateTime, vct.wForeignCapitalAmt, vct.wForeignCapitalAmtDiff, vct.wFxRate, vct.wShareDate,
		  vct.wCreditExpiryDate, vct.wExtGrpCreditAmt, vct.wExtGrpCreditAmtDiff
	   FROM arch.vwCreditTran AS vct
	),
	cteInitCredit as (
		SELECT cp.RowID, cp.wCompNo, cp.wCageCodeIn, cp.wCurDateTime, cp.wAgentCodeIn, cp.wType, cp.wCreditDay, cp.wCreditAmt, cp.wCapitalAmt, cp.wMthInterestAmt, cp.wPercent, cp.wGuarantorCodeIn, cp.wCreateDate, cp.wRemark, cp.wUpdBy, cp.wUpdDt, 
				cp.wCreditCapitalAmt, cp.wStatus, cp.wURemark, cp.wMasterCasinoCreditAmt, cp.wCashLoanAmt, cp.wCreditAmtYellow, cp.wCreditAmtForeign, cp.wCreditYellow_Type, cp.wCreditForeign_Type, cp.wCreditAmtDiff, cp.wCapitalAmtDiff, 
				cp.wMthInterestAmtDiff, cp.wCreditCapitalAmtDiff, cp.wMasterCasinoCreditAmtDiff, cp.wCashLoanAmtDiff, cp.wCreditAmtYellowDiff, cp.wCreditAmtForeignDiff, cp.wURemarkDiff, cp.wCreditYellow_TypeDiff, cp.wCreditForeign_TypeDiff, 
				cp.wIOUContractNo, cp.wAuthBy, cp.wLocationGrp, cp.wCurrCode, cp.wExpiryDateTime, cp.wForeignCapitalAmt, cp.wForeignCapitalAmtDiff, cp.wFxRate, cp.wShareDate, cp.wCreditExpiryDate 
		FROM
			(SELECT *, (ROW_NUMBER() OVER (PARTITION BY cr.wAgentCodeIn, cr.wCurrCode ORDER BY cr.wCurDateTime DESC, cr.RowID DESC)) as wSeqNo  
				--FROM test.eCreditTrantest cr
				FROM cteAllCreditTran cr
				WHERE (@pAgentCodeIn='' OR cr.wAgentCodeIn=@pAgentCodeIn)
					AND CONVERT(DATE, cr.wCurDateTime) <@sStartReCalDate
			) cp
		WHERE cp.wSeqNo = 1
	)
	SELECT *,
		CONVERT(varchar(50), c.wCurDateTime, 121) as wDateKey, CONVERT(bigint, null) as wSortID, null as wCapitalAmtAdj, null as wForeignCapitalAmtAdj, null as wMthInterestAmtAdj, 
		CAST('TEMP_CREDIT_INIT' as varchar(20)) as wRecType, CAST('' as varchar(1)) as wIsAddNew, CAST(null as bigint) as wCreateRID
	INTO #sCreditTranRec
	FROM cteInitCredit c

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sStartReCalDate)
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCreditTran VARCHAR(1);

		SET @sTable = 'eCreditTran';
		SET @sDateTime = @sStartReCalDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCreditTran OUTPUT;	--varchar(1)

	-- Add eCreditTran Record to #sCreditTranRec and set (股本, 月息) diff & bal to zero
	;With cteAllCreditTran AS (
	   SELECT
		  RowID, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wType, wCreditDay, wCreditAmt, wCapitalAmt, wMthInterestAmt, wPercent, wGuarantorCodeIn,
		  wCreateDate, wRemark, wUpdBy, wUpdDt, wCreditCapitalAmt, wStatus, wURemark, wMasterCasinoCreditAmt, wCashLoanAmt, wCreditAmtYellow, wCreditAmtForeign,
		  wCreditYellow_Type, wCreditForeign_Type, wCreditAmtDiff, wCapitalAmtDiff, wMthInterestAmtDiff, wCreditCapitalAmtDiff, wMasterCasinoCreditAmtDiff,
		  wCashLoanAmtDiff, wCreditAmtYellowDiff, wCreditAmtForeignDiff, wURemarkDiff, wCreditYellow_TypeDiff, wCreditForeign_TypeDiff, wIOUContractNo, wAuthBy,
		  wLocationGrp, wCurrCode, wExpiryDateTime, wForeignCapitalAmt, wForeignCapitalAmtDiff, wFxRate, wShareDate, wCreditExpiryDate
	   FROM dbo.eCreditTran AS ect
	   UNION ALL
	   SELECT
		  RowID, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wType, wCreditDay, wCreditAmt, wCapitalAmt, wMthInterestAmt, wPercent, wGuarantorCodeIn,
		  wCreateDate, wRemark, wUpdBy, wUpdDt, wCreditCapitalAmt, wStatus, wURemark, wMasterCasinoCreditAmt, wCashLoanAmt, wCreditAmtYellow, wCreditAmtForeign,
		  wCreditYellow_Type, wCreditForeign_Type, wCreditAmtDiff, wCapitalAmtDiff, wMthInterestAmtDiff, wCreditCapitalAmtDiff, wMasterCasinoCreditAmtDiff,
		  wCashLoanAmtDiff, wCreditAmtYellowDiff, wCreditAmtForeignDiff, wURemarkDiff, wCreditYellow_TypeDiff, wCreditForeign_TypeDiff, wIOUContractNo, wAuthBy,
		  wLocationGrp, wCurrCode, wExpiryDateTime, wForeignCapitalAmt, wForeignCapitalAmtDiff, wFxRate, wShareDate, wCreditExpiryDate
	   FROM arch.vwCreditTran AS vct WHERE @sUseArchCreditTran = 'Y'
	)
	INSERT INTO #sCreditTranRec
	SELECT c.RowID, c.wCompNo, c.wCageCodeIn, c.wCurDateTime, c.wAgentCodeIn, c.wType, c.wCreditDay, c.wCreditAmt, c.wCapitalAmt, c.wMthInterestAmt, c.wPercent, c.wGuarantorCodeIn, c.wCreateDate, c.wRemark, c.wUpdBy, c.wUpdDt, 
			c.wCreditCapitalAmt, c.wStatus, c.wURemark, c.wMasterCasinoCreditAmt, c.wCashLoanAmt, c.wCreditAmtYellow, c.wCreditAmtForeign, c.wCreditYellow_Type, c.wCreditForeign_Type, c.wCreditAmtDiff, c.wCapitalAmtDiff, 
			c.wMthInterestAmtDiff, c.wCreditCapitalAmtDiff, c.wMasterCasinoCreditAmtDiff, c.wCashLoanAmtDiff, c.wCreditAmtYellowDiff, c.wCreditAmtForeignDiff, c.wURemarkDiff, c.wCreditYellow_TypeDiff, c.wCreditForeign_TypeDiff, 
			c.wIOUContractNo, c.wAuthBy, c.wLocationGrp, c.wCurrCode, c.wExpiryDateTime, c.wForeignCapitalAmt, c.wForeignCapitalAmtDiff, c.wFxRate, c.wShareDate, c.wCreditExpiryDate, 
			CONVERT(varchar(50), c.wCurDateTime, 121) as wDateKey, CONVERT(bigint, null) as wSortID, null as wCapitalAmtAdj, null as wForeignCapitalAmtAdj, null as wMthInterestAmtAdj, 
			CAST('TEMP_CREDIT' as varchar(20)) as wRecType, CAST('' as varchar(1)) as wIsAddNew, CAST(null as bigint) as wCreateRID	
	--FROM test.eCreditTrantest c
	FROM cteAllCreditTran c
	WHERE (@pAgentCodeIn='' OR c.wAgentCodeIn=@pAgentCodeIn)
		AND CONVERT(DATE, c.wCurDateTime) >=@sStartReCalDate

	UPDATE c SET c.wCreditAmt =ISNULL(c.wCreditAmt,0), c.wCreditCapitalAmt =ISNULL(c.wCreditCapitalAmt,0), c.wMasterCasinoCreditAmt =ISNULL(c.wMasterCasinoCreditAmt,0),
				c.wCashLoanAmt =ISNULL(c.wCashLoanAmt,0), c.wCreditAmtYellow =ISNULL(c.wCreditAmtYellow,0), c.wCreditAmtForeign =ISNULL(c.wCreditAmtForeign,0),
				c.wCreditAmtDiff =ISNULL(c.wCreditAmtDiff,0), c.wCreditCapitalAmtDiff =ISNULL(c.wCreditCapitalAmtDiff,0), 
				c.wMasterCasinoCreditAmtDiff =ISNULL(c.wMasterCasinoCreditAmtDiff,0), c.wCashLoanAmtDiff =ISNULL(c.wCashLoanAmtDiff,0), c.wCreditAmtYellowDiff =ISNULL(c.wCreditAmtYellowDiff,0), 
				c.wCreditAmtForeignDiff =ISNULL(c.wCreditAmtForeignDiff,0), 
				-- 股本
				c.wCapitalAmt = (CASE WHEN c.wRecType ='TEMP_CREDIT_INIT' THEN ISNULL(c.wCapitalAmt,0) ELSE 0 END), 
				c.wCapitalAmtDiff =0,
				c.wForeignCapitalAmt =(CASE WHEN c.wRecType ='TEMP_CREDIT_INIT' THEN ISNULL(c.wForeignCapitalAmt,0) ELSE 0 END), 
				c.wForeignCapitalAmtDiff =0,
				-- 月息
				c.wMthInterestAmt =(CASE WHEN @sIsReCal_MthInterest ='Y' THEN
										(CASE WHEN c.wRecType ='TEMP_CREDIT_INIT' THEN ISNULL(c.wMthInterestAmt,0) ELSE 0 END)
								  ELSE
										ISNULL(c.wMthInterestAmt,0)
								  END), 
				c.wMthInterestAmtDiff = (CASE WHEN @sIsReCal_MthInterest ='Y' THEN
											0
									   ELSE
											ISNULL(c.wMthInterestAmtDiff,0)
									   END),
				-- 
				c.wStatus = 'C' 
	FROM #sCreditTranRec c
	WHERE c.wRecType In ('TEMP_CREDIT_INIT', 'TEMP_CREDIT')

	--------------------------------------------------------
	-- Add eChipTran 股本, 月息 to #sCapitalTranRec
	-- 月息 need recal start at 20170101, because eCapitalTran missing many 月息單Transaction before
	-- ** Need util.spzUpdateCapitalTranBBalance to Recal MthInterest 單Balance if wGrpTotAmt Not correct
	;With cteAllCapitalTran AS (
	   SELECT wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wUpdBy, wUpdDt, wCurrCode, wType, wTranType, wAmount FROM dbo.eCapitalTran AS ect
	   UNION ALL
	   SELECT wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wUpdBy, wUpdDt, wCurrCode, wType, wTranType, wAmount FROM arch.vwCapitalTran AS vct
	)
	SELECT 
		max(e.wCompNo) as wCompNo, max(e.wCageCodeIn) as wCageCodeIn, 
		max(e.wCurDateTime) as wCurDateTime, e.wAgentCodeIn, max(e.wUpdBy) as wUpdBy, max(e.wUpdDt) as wUpdDt,
		CAST(0 as numeric(18,4)) as wCreditAmt, CAST(0 as numeric(18,4)) as wCapitalAmt, CAST(0 as numeric(18,4)) as wMthInterestAmt,
		CAST(0 as numeric(18,4)) as wCreditCapitalAmt, CAST(0 as numeric(18,4)) as wMasterCasinoCreditAmt, CAST(0 as numeric(18,4)) as wCashLoanAmt,
		CAST(0 as numeric(18,4)) as wCreditAmtYellow, CAST(0 as numeric(18,4)) as wCreditAmtForeign, CAST(0 as numeric(18,4)) as wForeignCapitalAmt,
		CONVERT(varchar(50), max(e.wCurDateTime), 121) as wDateKey, e.wCurrCode as wTranCurr, 	
		--- 股本
		SUM((CASE WHEN e.wType='S' THEN ((CASE WHEN e.wTranType='CS' THEN 1 ELSE -1 END) * e.wAmount) ELSE 0 END)) as wCapitalAmtAdj, 
		SUM((CASE WHEN e.wType='C' THEN ((CASE WHEN e.wTranType='CS' THEN 1 ELSE -1 END) * e.wAmount) ELSE 0 END)) as wForeignCapitalAmtAdj,		
		--- 月息
		SUM((CASE WHEN e.wType='M' THEN ((CASE WHEN e.wTranType='CS' THEN 1 ELSE -1 END) * e.wAmount) ELSE 0 END)) as wMthInterestAmtAdj,	
		---
		CAST(0 as int) as wCreditDay, CAST(0 as numeric(18,4)) as wPercent, CAST('' as varchar(14)) as wGuarantorCodeIn,
		CAST('' as varchar(2)) as wCreditYellow_Type, CAST('' as varchar(2)) as wCreditForeign_Type, CAST('' as nvarchar(50)) as wIOUContractNo,
		CAST(null as date) as wShareDate, CAST(null as date) as wCreditExpiryDate, N'系統修正生成' as wRemark, -- LEFT(MAX(ISNULL(e.wRemark, '')), 500) as wRemark,
		---
		(ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn, e.wCurrCode, max(e.wCurDateTime))) as wTranSortID, 
		'TEMP_CAPITAL' as wRecType
	INTO #sCapitalTranRec
	FROM cteAllCapitalTran e
	WHERE (@pAgentCodeIn='' OR e.wAgentCodeIn=@pAgentCodeIn)
			AND e.wAmount<>0
			AND (e.wType In ('S','C') OR 
					(@sIsReCal_MthInterest ='Y' And e.wType ='M') --And Not (e.wTranType='CS' AND ISNULL(e.wLinkRefNo, '') !=''))
				)
			AND CONVERT(DATE, e.wCurDateTime) >=@sStartReCalDate
	Group by e.wAgentCodeIn, e.wCurrCode, CONVERT(varchar(50), e.wCurDateTime, 121), e.wType

--select * from #sCapitalTranRec where wAgentCodeIn+'_'+wTranCurr+'_'+wDateKey In 
--	(Select wAgentCodeIn+'_'+wTranCurr+'_'+wDateKey from #sCapitalTranRec Group by wAgentCodeIn, wTranCurr, wDateKey having count(*)>1)
--	Order by wAgentCodeIn, wTranCurr, wDateKey
--select * from #sCapitalTranRec 
--Order by wAgentCodeIn, wTranCurr, wDateKey
--goto spreturn;

	--------------------------------------------------------
	-- Add Index to temp table
	CREATE NONCLUSTERED INDEX IDX_Credit01 ON #sCreditTranRec (wDateKey)
	CREATE NONCLUSTERED INDEX IDX_Credit02 ON #sCreditTranRec (wAgentCodeIn, wCurrCode, wDateKey)
	CREATE NONCLUSTERED INDEX IDX_Credit03 ON #sCreditTranRec (wSortID)
	CREATE NONCLUSTERED INDEX IDX_Capital01 ON #sCapitalTranRec (wDateKey)
	CREATE NONCLUSTERED INDEX IDX_Capital02 ON #sCapitalTranRec (wTranSortID)
	CREATE NONCLUSTERED INDEX IDX_Capital03 ON #sCapitalTranRec (wAgentCodeIn, wTranCurr, wDateKey)

	--------------------------------------------------------
	-- Update #sCapitalTranRec (set Credit Amount [base on date] And 股本, 月息 different amount field)
	SET @sTranCapitalAmtAdj =0;
	SET @sTranForeignCapitalAmtAdj =0;
	SET @sTranMthInterestAmtAdj =0;
	SET @sPrvCheckKey = '';
	SET @sLoopStart = 1;
	SELECT @sLoopCount = COUNT(*) FROM #sCapitalTranRec c 
print 'A'
--print @sLoopCount
	WHILE @sLoopStart <= @sLoopCount
	BEGIN
--print @sLoopStart
		SELECT  @sTranSortID = c.wTranSortID,
				@sTranAgentCodeIn = c.wAgentCodeIn,
				@sTranCurrCode = c.wTranCurr,
				@sTranDateKey = c.wDateKey,
				@sTranCapitalAmtAdj = c.wCapitalAmtAdj,
				@sTranForeignCapitalAmtAdj = c.wForeignCapitalAmtAdj,
				@sTranMthInterestAmtAdj = c.wMthInterestAmtAdj,
				@sCheckKey = c.wAgentCodeIn + c.wTranCurr
			FROM #sCapitalTranRec c
			WHERE c.wTranSortID = @sLoopStart
		---
		IF (@sPrvCheckKey <> @sCheckKey) BEGIN
			SET @sPrvCheckKey = @sCheckKey;
		END
		---
		UPDATE cap SET	cap.wCreditAmt = IsNULL(cp1.wCreditAmt,0),
						cap.wCreditCapitalAmt = IsNULL(cp1.wCreditCapitalAmt,0),
						cap.wMasterCasinoCreditAmt = IsNULL(cp1.wMasterCasinoCreditAmt,0),
						cap.wCashLoanAmt = IsNULL(cp1.wCashLoanAmt,0),
						cap.wCreditAmtYellow = IsNULL(cp1.wCreditAmtYellow,0),
						cap.wCreditAmtForeign = IsNULL(cp1.wCreditAmtForeign,0),
						---
						cap.wMthInterestAmt = (CASE WHEN @sIsReCal_MthInterest ='Y' THEN cap.wMthInterestAmt ELSE cp1.wMthInterestAmt END),
						---
						cap.wCreditDay = IsNULL(cp1.wCreditDay,0), 
						cap.wPercent = IsNULL(cp1.wPercent,0), 
						cap.wGuarantorCodeIn = IsNULL(cp1.wGuarantorCodeIn, ''), 
						cap.wCreditYellow_Type = IsNULL(cp1.wCreditYellow_Type, ''),  
						cap.wCreditForeign_Type = IsNULL(cp1.wCreditForeign_Type, ''),  
						cap.wIOUContractNo = IsNULL(cp1.wIOUContractNo, ''),   
						cap.wShareDate = cp1.wShareDate, 
						cap.wCreditExpiryDate = cp1.wCreditExpiryDate
						--- If DateKey already exist, current record's DateKey Add 1 millsecond
						--wCurDateTime = (CASE WHEN cap.wDateKey=cp1.wDateKey THEN DATEADD(millisecond, 1, cap.wCurDateTime) ELSE cap.wCurDateTime END),
						--wDateKey = (CASE WHEN cap.wDateKey=cp1.wDateKey THEN CONVERT(varchar(50), DATEADD(millisecond, 1, cap.wCurDateTime), 121) ELSE cap.wDateKey END)
		FROM #sCapitalTranRec cap
		LEFT JOIN
			(SELECT * 
			 FROM
				(SELECT cr.*, (ROW_NUMBER() OVER (ORDER BY cr.wDateKey DESC, cr.RowID DESC)) as wSeqNo  
				 FROM #sCreditTranRec cr
				 WHERE cr.wAgentCodeIn = @sTranAgentCodeIn AND cr.wCurrCode= @sTranCurrCode AND cr.wDateKey <= @sTranDateKey AND cr.wRecType IN ('TEMP_CREDIT_INIT', 'TEMP_CREDIT')
				) cp
			 WHERE cp.wSeqNo = 1
			) cp1 on 1=1
		WHERE cap.wTranSortID = @sLoopStart
		---
		SET @sLoopStart = @sLoopStart + 1;
	END

/*
	SELECT 'CHECK', c.wAgentCodeIn, c.wCurrCode, c.wCapitalAmt, c.wCapitalAmtDiff, c.wForeignCapitalAmt, c.wForeignCapitalAmtDiff, c.wCapitalAmtAdj, 
		c.wForeignCapitalAmtAdj, c.wRecType, c.wDateKey, c.* 
	FROM #sCreditTranRec c 
	WHERE wAgentCodeIn Not In (SELECT wAgentCodeIn FROM #sCapitalTranRec) 
		AND (ISNULL(c.wCapitalAmt, 0)<>0 or ISNULL(c.wCapitalAmtDiff, 0)<>0 or ISNULL(c.wForeignCapitalAmt, 0)<>0 or ISNULL(c.wForeignCapitalAmtDiff, 0)<>0); 
	GOTO spReturn;	
	select wCapSortID, * from #sCapitalTranRec; goto spReturn;
*/

	--------------------------------------------------------
	-- merge #sCapitalTranRec to #sCreditTranRec, then #sCreditTranRec include all credit, 股本, 月息 record
	-- Update 股本record with DateKey Add Create 股本record without RowID	

--select * from #sCapitalTranRec where wAgentCodeIn='1000010180' order by wCurDateTime
--select 1,* from #sCreditTranRec where wAgentCodeIn='1000010180' order by wCurDateTime
--select '1a', s.wAgentCodeIn, s.wTranCurr, s.wDateKey, s.wCapitalAmt, s.wCapitalAmtAdj,
--		c.wAgentCodeIn, c.wCurrCode, c.wDateKey, c.wCapitalAmt, c.wCapitalAmtAdj 
--	FROM #sCreditTranRec c
--	INNER JOIN #sCapitalTranRec s on s.wAgentCodeIn=c.wAgentCodeIn And s.wTranCurr=c.wCurrCode AND s.wDateKey=c.wDateKey
--	where c.wAgentCodeIn='1000010180'
--	order by c.wCurDateTime

	UPDATE c SET c.wCapitalAmt = s.wCapitalAmt, c.wForeignCapitalAmt = s.wForeignCapitalAmt, 
					c.wMthInterestAmt = (CASE WHEN @sIsReCal_MthInterest ='Y' THEN s.wMthInterestAmt ELSE c.wMthInterestAmt END),
					c.wCapitalAmtAdj = s.wCapitalAmtAdj, c.wForeignCapitalAmtAdj = s.wForeignCapitalAmtAdj, 
					c.wMthInterestAmtAdj = (CASE WHEN @sIsReCal_MthInterest ='Y' THEN s.wMthInterestAmtAdj ELSE c.wMthInterestAmtAdj END)
	FROM #sCreditTranRec c
	INNER JOIN #sCapitalTranRec s on s.wAgentCodeIn=c.wAgentCodeIn And s.wTranCurr=c.wCurrCode AND s.wDateKey=c.wDateKey

--select '1b', s.wAgentCodeIn, s.wTranCurr, s.wDateKey, s.wCapitalAmt, s.wCapitalAmtAdj,
--		c.wAgentCodeIn, c.wCurrCode, c.wDateKey, c.wCapitalAmt, c.wCapitalAmtAdj 
--	FROM #sCreditTranRec c
--	INNER JOIN #sCapitalTranRec s on s.wAgentCodeIn=c.wAgentCodeIn And s.wTranCurr=c.wCurrCode AND s.wDateKey=c.wDateKey
--	where c.wAgentCodeIn='1000010180'
--	order by c.wCurDateTime

	-- Create 股本, 月息 record with RowID 0
	INSERT INTO #sCreditTranRec 	
	SELECT 
		0 as RowID, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, 'LONGTERM' as wType, wCreditDay, wCreditAmt, wCapitalAmt, wMthInterestAmt,
		wPercent, wGuarantorCodeIn, CONVERT(date, wCurDateTime) as wCreateDate, wRemark as wRemark, 1000000000 as wUpdBy, @sUpdDt as wUpdDt, wCreditCapitalAmt, 'C' as wStatus, 
		'' as wURemark, wMasterCasinoCreditAmt, wCashLoanAmt, wCreditAmtYellow, wCreditAmtForeign, wCreditYellow_Type, wCreditForeign_Type, 
		0 as wCreditAmtDiff, 0 as wCapitalAmtDiff, 0 as wMthInterestAmtDiff, 0 as wCreditCapitalAmtDiff, 
		0 as wMasterCasinoCreditAmtDiff, 0 as wCashLoanAmtDiff, 0 as wCreditAmtYellowDiff, 0 as wCreditAmtForeignDiff, '' as wURemarkDiff, 
		'' as wCreditYellow_TypeDiff, '' as wCreditForeign_TypeDiff, wIOUContractNo, 1000000000 as wAuthBy, 'mac01' as wLocationGrp, 
		wTranCurr as wCurrCode, null as wExpiryDateTime, wForeignCapitalAmt, 0 as wForeignCapitalAmtDiff, null as wFxRate, wShareDate, wCreditExpiryDate,
		wDateKey, null as wSortID, wCapitalAmtAdj, wForeignCapitalAmtAdj, wMthInterestAmtAdj, wRecType, '' as wIsAddNew, null as wCreateRID
	FROM #sCapitalTranRec
	WHERE wAgentCodeIn+'-'+wTranCurr+'-'+wDateKey Not In (Select wAgentCodeIn+'-'+wCurrCode+'-'+wDateKey FROM #sCreditTranRec)

--select 2,* from #sCreditTranRec where wAgentCodeIn='1000010180'
--select * from #sCapitalTranRec where wAgentCodeIn='1000010180' Order by wAgentCodeIn, wTranCurr, wCurDateTime		 

	--------------------------------------------------------
	-- Update SortID
	;WITH cteCreditRec AS (
		SELECT wAgentCodeIn, wCurrCode, wDateKey, RowID, (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn, wCurrCode, wDateKey, RowID)) as wSortID
		FROM #sCreditTranRec
	)
	UPDATE c SET c.wSortID=cr.wSortID
	FROM #sCreditTranRec c
	INNER JOIN cteCreditRec cr on cr.wAgentCodeIn=c.wAgentCodeIn AND cr.wCurrCode=c.wCurrCode AND cr.wDateKey=c.wDateKey AND cr.RowID=c.RowID

	--------------------------------------------------------
	-- merge new TEMP_CAPITAL record to current record if next record's time within 60 sec
	SELECT @sCreditAmtBal =0, @sCreditCapitalAmtBal =0, @sMasterCasinoCreditAmtBal =0, @sCashLoanAmtBal =0, @sCreditAmtYellowBal =0, @sCreditAmtForeignBal =0
	SELECT @sNextCreditAmtBal =0, @sNextCreditCapitalAmtBal =0, @sNextMasterCasinoCreditAmtBal =0, @sNextCashLoanAmtBal =0, @sNextCreditAmtYellowBal =0, @sNextCreditAmtForeignBal =0,
		   @sNextCapitalAmtBal =0, @sNextForeignCapitalAmtBal =0, @sNextMthInterestAmtBal =0, @sNextSortID= NULL
	
	SET @sLoopStart = 1;
	SELECT @sLoopCount = COUNT(*) FROM #sCreditTranRec c
	WHILE @sLoopStart <= @sLoopCount
	BEGIN		
		SELECT  @sTranRecType = c.wRecType,
				@sTranSortID = c.wSortID,
				@sTranAgentCodeIn = c.wAgentCodeIn,
				@sTranCurrCode = c.wCurrCode,
				@sTranDateKey = CONVERT(varchar(50), DATEADD(second, 60, c.wCurDateTime), 121),
				---
				@sTranCapitalAmtAdj = ISNULL(c.wCapitalAmtAdj, 0),
				@sTranForeignCapitalAmtAdj = ISNULL(c.wForeignCapitalAmtAdj, 0),
				@sTranMthInterestAmtAdj = ISNULL(c.wMthInterestAmtAdj, 0),
				@sCapitalAmtBal = ISNULL(c.wCapitalAmt, 0),
				@sForeignCapitalAmtBal = ISNULL(c.wForeignCapitalAmt, 0),
				@sMthInterestAmtBal = ISNULL(c.wMthInterestAmt, 0),
				---
				@sCreditAmtBal = ISNULL(c.wCreditAmt, 0),			
				@sCreditCapitalAmtBal = ISNULL(c.wCreditCapitalAmt, 0),
				@sMasterCasinoCreditAmtBal = ISNULL(c.wMasterCasinoCreditAmt, 0),
				@sCashLoanAmtBal = ISNULL(c.wCashLoanAmt, 0),
				@sCreditAmtYellowBal = ISNULL(c.wCreditAmtYellow, 0),
				@sCreditAmtForeignBal = ISNULL(c.wCreditAmtForeign, 0)
			FROM #sCreditTranRec c
			WHERE c.wSortID = @sLoopStart
--print 	@sTranSortID		
			IF (@sTranRecType !='TEMP_CAPITAL') BEGIN
				goto nextMergeRecord
			END

			--- Get Next Record, if next record is not TEMP_CREDIT record, then skip
			SELECT @sNextCreditAmtBal =0, @sNextCreditCapitalAmtBal =0, @sNextMasterCasinoCreditAmtBal =0, @sNextCashLoanAmtBal =0, @sNextCreditAmtYellowBal =0, @sNextCreditAmtForeignBal =0,
				   @sNextCapitalAmtBal =0, @sNextForeignCapitalAmtBal =0, @sNextMthInterestAmtBal =0, @sNextSortID= NULL
			SELECT TOP 1
					@sNextSortID = cr.wSortID,
					@sNextCreditAmtBal = ISNULL(cr.wCreditAmt, 0),			
					@sNextCreditCapitalAmtBal = ISNULL(cr.wCreditCapitalAmt, 0),
					@sNextMasterCasinoCreditAmtBal = ISNULL(cr.wMasterCasinoCreditAmt, 0),
					@sNextCashLoanAmtBal = ISNULL(cr.wCashLoanAmt, 0),
					@sNextCreditAmtYellowBal = ISNULL(cr.wCreditAmtYellow, 0),
					@sNextCreditAmtForeignBal = ISNULL(cr.wCreditAmtForeign, 0),
					@sNextMthInterestAmtBal = ISNULL(cr.wMthInterestAmt, 0)
				FROM #sCreditTranRec cr
				WHERE cr.wAgentCodeIn = @sTranAgentCodeIn AND cr.wCurrCode= @sTranCurrCode AND cr.wDateKey <= @sTranDateKey AND cr.wSortID=(@sTranSortID +1) AND cr.wRecType = 'TEMP_CREDIT' ORDER bY cr.wDateKey DESC
--print @sTranDateKey
--print 	@sNextSortID	
			IF @sNextSortID IS NOT NULL AND
				(@sCreditAmtBal = @sNextCreditAmtBal AND @sCreditCapitalAmtBal = @sNextCreditCapitalAmtBal AND @sMasterCasinoCreditAmtBal = @sNextMasterCasinoCreditAmtBal AND
				  @sCashLoanAmtBal = @sNextCashLoanAmtBal AND @sCreditAmtYellowBal = @sNextCreditAmtYellowBal AND @sCreditAmtForeignBal = @sNextCreditAmtForeignBal AND
				  (@sIsReCal_MthInterest ='Y' Or (@sIsReCal_MthInterest ='N' AND @sMthInterestAmtBal = @sNextMthInterestAmtBal))
				 ) BEGIN
--print 	'Update'				
				-- Mark Delete Current Record And Update Next Record
				UPDATE c SET c.wRecType = 'TEMP_CAPITAL_DEL'
				FROM #sCreditTranRec c
				WHERE c.wSortID = @sTranSortID

				UPDATE c SET c.wCapitalAmt = @sCapitalAmtBal, c.wForeignCapitalAmt = @sForeignCapitalAmtBal, 
					c.wMthInterestAmt = (CASE WHEN @sIsReCal_MthInterest ='Y' THEN @sMthInterestAmtBal ELSE c.wMthInterestAmt END),
					c.wCapitalAmtAdj = @sTranCapitalAmtAdj, c.wForeignCapitalAmtAdj = @sTranForeignCapitalAmtAdj, 
					c.wMthInterestAmtAdj = (CASE WHEN @sIsReCal_MthInterest ='Y' THEN @sTranMthInterestAmtAdj ELSE c.wMthInterestAmtAdj END)
				FROM #sCreditTranRec c
				WHERE c.wSortID = @sNextSortID
			END
		---
nextMergeRecord:
		SET @sLoopStart = @sLoopStart + 1;
	END
	
	--------------------------------------------------------
	-- Delete TEMP_CAPITAL_DEL Record
	DELETE FROM #sCreditTranRec WHERE wRecType='TEMP_CAPITAL_DEL'
	
	-- Update SortID
	;WITH cteCreditRec AS (
		SELECT wAgentCodeIn, wCurrCode, wDateKey, RowID, (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn, wCurrCode, wDateKey, RowID)) as wSortID
		FROM #sCreditTranRec
	)
	UPDATE c SET c.wSortID=cr.wSortID
	FROM #sCreditTranRec c
	INNER JOIN cteCreditRec cr on cr.wAgentCodeIn=c.wAgentCodeIn AND cr.wCurrCode=c.wCurrCode AND cr.wDateKey=c.wDateKey AND cr.RowID=c.RowID

	-- find last record and update status to 'O'	
	UPDATE c SET c.wStatus='O'
	FROM #sCreditTranRec c
	INNER JOIN
		(SELECT * 
			 FROM
				(SELECT cr.wAgentCodeIn, cr.wCurrCode, cr.wDateKey, cr.RowID, (ROW_NUMBER() OVER (PARTITION BY cr.wAgentCodeIn, cr.wCurrCode ORDER BY cr.wDateKey DESC, cr.RowID DESC)) as wSeqNo  
				 FROM #sCreditTranRec cr				 
				) cp
			 WHERE cp.wSeqNo = 1
		) cp1 on c.wAgentCodeIn = cp1.wAgentCodeIn AND c.wCurrCode = cp1.wCurrCode AND c.wDateKey = cp1.wDateKey AND c.RowID = cp1.RowID

--select * FROM #sCreditTranRec c WHERE c.wRecType In ('TEMP_CREDIT_INIT','TEMP_CREDIT','TEMP_CAPITAL') and c.wAgentCodeIn='1000020342'

	--------------------------------------------------------
	-- Loop to calculate Capital/MthInterest Amount (wCapitalAmt, wMthInterestAmt, wForeignCapitalAmt) And recalulate all diff field (eg wCapitalAmtDiff....)
	DECLARE @sInit_CapitalAmtBal numeric(18,4), @sInit_ForeignCapitalAmtBal numeric(18,4), @sInit_MthInterestAmtBal numeric(18,4), @sInit_ShareDate date
	SELECT @sCapitalAmtBal =0, @sForeignCapitalAmtBal =0, @sMthInterestAmtBal =0
	SELECT @sCreditAmtBal =0, @sCreditCapitalAmtBal =0, @sMasterCasinoCreditAmtBal =0, @sCashLoanAmtBal =0, @sCreditAmtYellowBal =0, @sCreditAmtForeignBal =0, @sMthInterestAmtBal =0
	SELECT @sPrevCreditAmtBal =0, @sPrevCreditCapitalAmtBal =0, @sPrevMasterCasinoCreditAmtBal =0, @sPrevCashLoanAmtBal =0, @sPrevCreditAmtYellowBal =0, @sPrevCreditAmtForeignBal =0,
		   @sPrevCapitalAmtBal =0, @sPrevForeignCapitalAmtBal =0, @sPrevMthInterestAmtBal =0	
	SELECT @sTranCapitalAmtAdj =0, @sTranForeignCapitalAmtAdj =0, @sTranMthInterestAmtAdj =0 
	SELECT @sTranCreditAmtAdj =0, @sTranCreditCapitalAmtAdj =0, @sTranMasterCasinoCreditAmtAdj =0, @sTranCashLoanAmtAdj =0, @sTranCreditAmtYellowAdj =0, @sTranCreditAmtForeignAdj =0
	SET @sShareDate = null

	SET @sPrvCheckKey = '';
	SET @sLoopStart = 1;
	SELECT @sLoopCount = COUNT(*) FROM #sCreditTranRec c WHERE c.wRecType In ('TEMP_CREDIT_INIT','TEMP_CREDIT','TEMP_CAPITAL')
print 'B'
--print @sLoopCount
	WHILE @sLoopStart <= @sLoopCount
	BEGIN
--print @sLoopStart
		SELECT  @sTranSortID = c.wSortID,
				@sTranAgentCodeIn = c.wAgentCodeIn,
				@sTranCurrCode = c.wCurrCode,
				@sTranCurDateTime = c.wCurDateTime,
				@sTranDateKey = c.wDateKey,
				@sTranRecType = c.wRecType,
				-- For Init Record
				@sInit_CapitalAmtBal = (CASE WHEN c.wRecType ='TEMP_CREDIT_INIT' THEN ISNULL(c.wCapitalAmt, 0) ELSE 0 END),
				@sInit_ForeignCapitalAmtBal = (CASE WHEN c.wRecType ='TEMP_CREDIT_INIT' THEN ISNULL(c.wForeignCapitalAmt, 0) ELSE 0 END),
				@sInit_MthInterestAmtBal = (CASE WHEN c.wRecType ='TEMP_CREDIT_INIT' THEN ISNULL(c.wMthInterestAmt, 0) ELSE 0 END),
				@sInit_ShareDate = (CASE WHEN c.wRecType ='TEMP_CREDIT_INIT' THEN c.wShareDate ELSE null END),
				-- 股本 use adj field to find balance amount
				@sTranCapitalAmtAdj = ISNULL(c.wCapitalAmtAdj, 0),
				@sTranForeignCapitalAmtAdj = ISNULL(c.wForeignCapitalAmtAdj, 0),
				-- 月息 use adj field to find balance amount				
				@sTranMthInterestAmtAdj = (CASE WHEN @sIsReCal_MthInterest ='Y' THEN ISNULL(c.wMthInterestAmtAdj, 0) ELSE 0 END),				
				@sMthInterestAmtBal = (CASE WHEN @sIsReCal_MthInterest ='Y' THEN 0 ELSE  ISNULL(c.wMthInterestAmt, 0) END),		
				-- Credit use balance amount field to find adjust amount
				@sCreditAmtBal = ISNULL(c.wCreditAmt, 0),			
				@sCreditCapitalAmtBal = ISNULL(c.wCreditCapitalAmt, 0),
				@sMasterCasinoCreditAmtBal = ISNULL(c.wMasterCasinoCreditAmt, 0),
				@sCashLoanAmtBal = ISNULL(c.wCashLoanAmt, 0),
				@sCreditAmtYellowBal = ISNULL(c.wCreditAmtYellow, 0),
				@sCreditAmtForeignBal = ISNULL(c.wCreditAmtForeign, 0),
				--
				@sCheckKey = c.wAgentCodeIn + c.wCurrCode				
			FROM #sCreditTranRec c
			WHERE c.wSortID = @sLoopStart
		---
		IF (@sPrvCheckKey <> @sCheckKey) BEGIN
			SET @sPrvCheckKey = @sCheckKey;
			SET @sShareDate = null
			-- 股本
			SELECT @sCapitalAmtBal =0, @sForeignCapitalAmtBal =0
			-- 月息
			SELECT @sMthInterestAmtBal = (CASE WHEN @sIsReCal_MthInterest ='Y' THEN 0 ELSE @sMthInterestAmtBal END)
			-- Credit
			SELECT @sPrevCreditAmtBal =0, @sPrevCreditCapitalAmtBal =0, @sPrevMasterCasinoCreditAmtBal =0, @sPrevCashLoanAmtBal =0, @sPrevCreditAmtYellowBal =0, @sPrevCreditAmtForeignBal =0,
				   @sPrevCapitalAmtBal =0, @sPrevForeignCapitalAmtBal =0, @sPrevMthInterestAmtBal =0,
				   @sPrevMthInterestAmtBal = (CASE WHEN @sIsReCal_MthInterest ='Y' THEN	@sPrevMthInterestAmtBal ELSE 0 END)	
			SELECT @sTranCreditAmtAdj =0, @sTranCreditCapitalAmtAdj =0, @sTranMasterCasinoCreditAmtAdj =0, @sTranCashLoanAmtAdj =0, @sTranCreditAmtYellowAdj =0, @sTranCreditAmtForeignAdj =0,
				   @sTranMthInterestAmtAdj = (CASE WHEN @sIsReCal_MthInterest ='Y' THEN	@sTranMthInterestAmtAdj ELSE 0 END)	
		END
		---
		IF (@sTranRecType !='TEMP_CREDIT_INIT') BEGIN
			-- Set ShareDate
			IF ((@sPrevCapitalAmtBal=0 AND @sTranCapitalAmtAdj<>0) Or (@sPrevForeignCapitalAmtBal=0 AND @sTranForeignCapitalAmtAdj<>0)) BEGIN
				-- 新入股, or 退股後重新入股
				SET @sShareDate = 
					CONVERT(DATE,
						(CASE WHEN  DATEPART(DAY, @sTranCurDateTime) <=1 Or (DATEPART(DAY, @sTranCurDateTime) =2 And CONVERT(TIME, @sTranCurDateTime) <= convert(time, '08:00')) THEN 
							CAST(YEAR(@sTranCurDateTime) AS VARCHAR(4)) + CAST(right('0'+ CAST(MONTH(@sTranCurDateTime) AS VARCHAR(2)),2) AS VARCHAR(2)) + '01'
						ELSE 
							CAST(YEAR(DATEADD(MONTH, 1, @sTranCurDateTime)) AS VARCHAR(4)) + CAST(right('0'+ CAST(MONTH(DATEADD(MONTH, 1, @sTranCurDateTime)) AS VARCHAR(2)),2)AS VARCHAR(2)) + '01'  
						END)
					)
			END			
			ELSE IF (((@sPrevCapitalAmtBal<>0 Or @sTranCapitalAmtAdj<>0) And @sPrevCapitalAmtBal + @sTranCapitalAmtAdj=0)
						Or ((@sPrevForeignCapitalAmtBal<>0 Or @sTranForeignCapitalAmtAdj<>0) And @sPrevForeignCapitalAmtBal + @sTranForeignCapitalAmtAdj=0)
					) BEGIN
				-- 退股
				SET @sShareDate = null;
			END
--select @sTranRecType
--select @sPrevMthInterestAmtBal
--select @sTranMthInterestAmtAdj		
			-- Set 股本 Bal
			SET @sCapitalAmtBal = @sPrevCapitalAmtBal + @sTranCapitalAmtAdj;
			SET @sForeignCapitalAmtBal = @sPrevForeignCapitalAmtBal + @sTranForeignCapitalAmtAdj;
			-- Set 月息 Adj
			SET @sMthInterestAmtBal = (CASE WHEN @sIsReCal_MthInterest ='Y' THEN @sPrevMthInterestAmtBal + @sTranMthInterestAmtAdj ELSE @sMthInterestAmtBal END);
			SET @sTranMthInterestAmtAdj = (CASE WHEN @sIsReCal_MthInterest ='Y' THEN @sTranMthInterestAmtAdj ELSE @sMthInterestAmtBal - @sPrevMthInterestAmtBal END);
			-- Set Credit Adj
			SET @sTranCreditAmtAdj = @sCreditAmtBal - @sPrevCreditAmtBal;
			SET @sTranCreditCapitalAmtAdj = @sCreditCapitalAmtBal- @sPrevCreditCapitalAmtBal;
			SET @sTranMasterCasinoCreditAmtAdj = @sMasterCasinoCreditAmtBal- @sPrevMasterCasinoCreditAmtBal;
			SET @sTranCashLoanAmtAdj = @sCashLoanAmtBal- @sPrevCashLoanAmtBal;
			SET @sTranCreditAmtYellowAdj = @sCreditAmtYellowBal- @sPrevCreditAmtYellowBal;
			SET @sTranCreditAmtForeignAdj = @sCreditAmtForeignBal- @sPrevCreditAmtForeignBal;
			---
			UPDATE cap SET	cap.wCapitalAmt = @sCapitalAmtBal,						
							cap.wForeignCapitalAmt = @sForeignCapitalAmtBal,
							cap.wMthInterestAmt = (CASE WHEN @sIsReCal_MthInterest = 'Y' THEN @sMthInterestAmtBal ELSE cap.wMthInterestAmt END),						
							cap.wCapitalAmtDiff = @sTranCapitalAmtAdj,						
							cap.wForeignCapitalAmtDiff = @sTranForeignCapitalAmtAdj,
							cap.wMthInterestAmtDiff = @sTranMthInterestAmtAdj,
							---
							cap.wCreditAmtDiff = @sTranCreditAmtAdj,
							cap.wCreditCapitalAmtDiff = @sTranCreditCapitalAmtAdj,
							cap.wMasterCasinoCreditAmtDiff = @sTranMasterCasinoCreditAmtAdj,
							cap.wCashLoanAmtDiff = @sTranCashLoanAmtAdj,
							cap.wCreditAmtYellowDiff = @sTranCreditAmtYellowAdj,
							cap.wCreditAmtForeignDiff = @sTranCreditAmtForeignAdj,
							---
							cap.wShareDate = @sShareDate
			FROM #sCreditTranRec cap
			WHERE cap.wSortID = @sLoopStart		
		END 
		
		-- Set Previous Credit Bal		
		SET @sShareDate = (CASE WHEN @sTranRecType ='TEMP_CREDIT_INIT' THEN @sInit_ShareDate ELSE @sShareDate END);
		SET @sPrevCapitalAmtBal = (CASE WHEN @sTranRecType ='TEMP_CREDIT_INIT' THEN ISNULL(@sInit_CapitalAmtBal, 0) ELSE @sCapitalAmtBal END);
		SET @sPrevForeignCapitalAmtBal = (CASE WHEN @sTranRecType ='TEMP_CREDIT_INIT' THEN ISNULL(@sInit_ForeignCapitalAmtBal, 0) ELSE @sForeignCapitalAmtBal END);
		SET @sPrevMthInterestAmtBal = (CASE WHEN @sIsReCal_MthInterest = 'Y' THEN		
											(CASE WHEN @sTranRecType ='TEMP_CREDIT_INIT' THEN ISNULL(@sInit_MthInterestAmtBal, 0) ELSE @sMthInterestAmtBal END)
									   ELSE
											@sMthInterestAmtBal
									   END);
		SET @sPrevCreditAmtBal = @sCreditAmtBal;
		SET @sPrevCreditCapitalAmtBal = @sCreditCapitalAmtBal;
		SET @sPrevMasterCasinoCreditAmtBal = @sMasterCasinoCreditAmtBal;
		SET @sPrevCashLoanAmtBal = @sCashLoanAmtBal;
		SET @sPrevCreditAmtYellowBal = @sCreditAmtYellowBal;
		SET @sPrevCreditAmtForeignBal = @sCreditAmtForeignBal;	
--select @sLoopStart, @sCheckKey, @CapCapitalAmtAdj, @CapForeignCapitalAmtAdj, @sTranMthInterestAmtAdj, @sCapitalAmtBal, @sForeignCapitalAmtBal, @sMthInterestAmtBal		
		---
		SET @sLoopStart = @sLoopStart + 1;
	END

	IF @pIsUpdate = 'N' BEGIN
		SELECT --*,c.RowID
				'#sCreditTranRec',
				c.wSortID, c.RowID, c.wAgentCodeIn, c.wCurrCode, c.wStatus, c.wShareDate, c.wRecType, c.wCurDateTime,
				c.wCapitalAmt, c.wForeignCapitalAmt, c.wMthInterestAmt, c.wCapitalAmtDiff, c.wForeignCapitalAmtDiff, c.wMthInterestAmtDiff,
				c.wCreditAmt, c.wCreditCapitalAmt, c.wMasterCasinoCreditAmt, c.wCreditAmtDiff, c.wCreditCapitalAmtDiff, c.wMasterCasinoCreditAmtDiff,
				c.wCashLoanAmt, c.wCreditAmtYellow, c.wCreditAmtForeign, c.wCashLoanAmtDiff, c.wCreditAmtYellowDiff, c.wCreditAmtForeignDiff,
				c.wDateKey 				
		FROM #sCreditTranRec c
		WHERE c.wRecType In ('TEMP_CAPITAL','TEMP_CREDIT')
				--AND c.wAgentCodeIn='1000031352'
				AND (@pAgentCodeIn='' OR c.wAgentCodeIn=@pAgentCodeIn)
		ORDER BY c.wAgentCodeIn, c.wCurrCode, c.wSortID

		;With cteAllCreditTran AS (
		  SELECT
			 RowID, wCapitalAmt, wCreditCapitalAmt, wMthInterestAmt, wCreditAmt, wCashLoanAmt, wCreditAmtYellow, wMasterCasinoCreditAmt, wCreditAmtForeign,
			 wCapitalAmtDiff, wForeignCapitalAmtDiff, wMthInterestAmtDiff, wCreditAmtDiff, wCreditCapitalAmtDiff, wCashLoanAmtDiff, wCreditAmtYellowDiff,
			 wMasterCasinoCreditAmtDiff, wCreditAmtForeignDiff, wStatus, wShareDate, wForeignCapitalAmt, wAgentCodeIn
		  FROM dbo.eCreditTran AS ect
		  UNION ALL
		  SELECT
			 RowID, wCapitalAmt, wCreditCapitalAmt, wMthInterestAmt, wCreditAmt, wCashLoanAmt, wCreditAmtYellow, wMasterCasinoCreditAmt, wCreditAmtForeign,
			 wCapitalAmtDiff, wForeignCapitalAmtDiff, wMthInterestAmtDiff, wCreditAmtDiff, wCreditCapitalAmtDiff, wCashLoanAmtDiff, wCreditAmtYellowDiff,
			 wMasterCasinoCreditAmtDiff, wCreditAmtForeignDiff, wStatus, wShareDate, wForeignCapitalAmt, wAgentCodeIn
		  FROM arch.vwCreditTran AS vct WHERE @sUseArchCreditTran = 'Y'
		)
		SELECT 'FINAL', c.RowID, c.wAgentCodeIn, c.wCurrCode, c.wCurDateTime,
				---
				(CASE WHEN ISNULL(ct.RowID,0) = 0 THEN '||NEW'
					  WHEN (ISNULL(c.wCapitalAmt,0) <> ISNULL(ct.wCapitalAmt,0) Or ISNULL(c.wForeignCapitalAmt,0) <> ISNULL(ct.wCapitalAmt,0) Or ISNULL(c.wMthInterestAmt,0) <> ISNULL(ct.wMthInterestAmt,0) Or
							ISNULL(c.wCreditAmt,0) <> ISNULL(ct.wCreditAmt,0) Or ISNULL(c.wCreditCapitalAmt,0) <> ISNULL(ct.wCreditCapitalAmt,0) Or ISNULL(c.wMasterCasinoCreditAmt,0) <> ISNULL(ct.wMasterCasinoCreditAmt,0) Or
							ISNULL(c.wCashLoanAmt,0) <> ISNULL(ct.wCashLoanAmt,0) Or ISNULL(c.wCreditAmtYellow,0) <> ISNULL(ct.wCreditAmtYellow,0) Or ISNULL(c.wCreditAmtForeign,0) <> ISNULL(ct.wCreditAmtForeign,0) Or 	
							ISNULL(c.wCapitalAmtDiff,0) <> ISNULL(ct.wCapitalAmtDiff,0) Or ISNULL(c.wForeignCapitalAmtDiff,0) <> ISNULL(ct.wForeignCapitalAmtDiff,0) Or ISNULL(c.wMthInterestAmtDiff,0) <> ISNULL(ct.wMthInterestAmtDiff,0) Or
							ISNULL(c.wCreditAmtDiff,0) <> ISNULL(ct.wCreditAmtDiff,0) Or ISNULL(c.wCreditCapitalAmtDiff,0) <> ISNULL(ct.wCreditCapitalAmtDiff,0) Or ISNULL(c.wMasterCasinoCreditAmtDiff,0) <> ISNULL(ct.wMasterCasinoCreditAmtDiff,0) Or
							ISNULL(c.wCashLoanAmtDiff,0) <> ISNULL(ct.wCashLoanAmtDiff,0) Or ISNULL(c.wCreditAmtYellowDiff,0) <> ISNULL(ct.wCreditAmtYellowDiff,0) Or ISNULL(c.wCreditAmtForeignDiff,0) <> ISNULL(ct.wCreditAmtForeignDiff,0) Or
							ISNULL(c.wStatus,'') <> ISNULL(ct.wStatus, '') Or ISNULL(c.wShareDate, CAST('1900/01/01' as DATE)) <> ISNULL(ct.wShareDate, CAST('1900/01/01' as DATE))
							) THEN '||UPDATE'
						ELSE '||'
						END
				) as wSep,
				---
				ct.wCapitalAmt, ct.wForeignCapitalAmt, ct.wMthInterestAmt, ct.wCapitalAmtDiff, ct.wForeignCapitalAmtDiff, ct.wMthInterestAmtDiff,
				ct.wCreditAmt, ct.wCreditCapitalAmt, ct.wMasterCasinoCreditAmt, ct.wCreditAmtDiff, ct.wCreditCapitalAmtDiff, ct.wMasterCasinoCreditAmtDiff,
				ct.wCashLoanAmt, ct.wCreditAmtYellow, ct.wCreditAmtForeign, ct.wCashLoanAmtDiff, ct.wCreditAmtYellowDiff, ct.wCreditAmtForeignDiff,
				ct.wStatus, ct.wShareDate, '||' as wSep2,
				---
				c.wCapitalAmt, c.wForeignCapitalAmt, c.wMthInterestAmt, c.wCapitalAmtDiff, c.wForeignCapitalAmtDiff, c.wMthInterestAmtDiff,
				c.wCreditAmt, c.wCreditCapitalAmt, c.wMasterCasinoCreditAmt, c.wCreditAmtDiff, c.wCreditCapitalAmtDiff, c.wMasterCasinoCreditAmtDiff,
				c.wCashLoanAmt, c.wCreditAmtYellow, c.wCreditAmtForeign, c.wCashLoanAmtDiff, c.wCreditAmtYellowDiff, c.wCreditAmtForeignDiff,
				c.wStatus, c.wShareDate
		FROM #sCreditTranRec c
		LEFT JOIN cteAllCreditTran ct on ct.RowID = c.RowID
		--LEFT JOIN test.eCreditTrantest ct on ct.RowID = c.RowID
		WHERE (@pAgentCodeIn='' OR ct.wAgentCodeIn=@pAgentCodeIn)
				--c.wAgentCodeIn='1000031352'
			 AND
				(c.RowID = 0 Or
				(ISNULL(c.wCapitalAmt,0) <> ISNULL(ct.wCapitalAmt,0) Or ISNULL(c.wForeignCapitalAmt,0) <> ISNULL(ct.wForeignCapitalAmt,0) Or ISNULL(c.wMthInterestAmt,0) <> ISNULL(ct.wMthInterestAmt,0) Or
						ISNULL(c.wCreditAmt,0) <> ISNULL(ct.wCreditAmt,0) Or ISNULL(c.wCreditCapitalAmt,0) <> ISNULL(ct.wCreditCapitalAmt,0) Or ISNULL(c.wMasterCasinoCreditAmt,0) <> ISNULL(ct.wMasterCasinoCreditAmt,0) Or
						ISNULL(c.wCashLoanAmt,0) <> ISNULL(ct.wCashLoanAmt,0) Or ISNULL(c.wCreditAmtYellow,0) <> ISNULL(ct.wCreditAmtYellow,0) Or ISNULL(c.wCreditAmtForeign,0) <> ISNULL(ct.wCreditAmtForeign,0) Or 	
						ISNULL(c.wCapitalAmtDiff,0) <> ISNULL(ct.wCapitalAmtDiff,0) Or ISNULL(c.wForeignCapitalAmtDiff,0) <> ISNULL(ct.wForeignCapitalAmtDiff,0) Or ISNULL(c.wMthInterestAmtDiff,0) <> ISNULL(ct.wMthInterestAmtDiff,0) Or
						ISNULL(c.wCreditAmtDiff,0) <> ISNULL(ct.wCreditAmtDiff,0) Or ISNULL(c.wCreditCapitalAmtDiff,0) <> ISNULL(ct.wCreditCapitalAmtDiff,0) Or ISNULL(c.wMasterCasinoCreditAmtDiff,0) <> ISNULL(ct.wMasterCasinoCreditAmtDiff,0) Or
						ISNULL(c.wCashLoanAmtDiff,0) <> ISNULL(ct.wCashLoanAmtDiff,0) Or ISNULL(c.wCreditAmtYellowDiff,0) <> ISNULL(ct.wCreditAmtYellowDiff,0) Or ISNULL(c.wCreditAmtForeignDiff,0) <> ISNULL(ct.wCreditAmtForeignDiff,0) Or
						ISNULL(c.wStatus,'') <> ISNULL(ct.wStatus, '') Or ISNULL(c.wShareDate, CAST('1900/01/01' as DATE)) <> ISNULL(ct.wShareDate, CAST('1900/01/01' as DATE))
				))
			AND CONVERT(DATE, c.wCurDateTime) >=@sStartReCalDate
		ORDER BY c.wAgentCodeIn, wCurrCode, wCurDateTime

	END
	ELSE IF @pIsUpdate = 'Y' BEGIN
		-- Keep the Last Trancount
		DECLARE @sRecCount INT, @sRID BIGINT, @sStartRID BIGINT
		DECLARE @sBeginTranCount INT
		SET @sBeginTranCount = @@trancount
		BEGIN TRY
			IF @sBeginTranCount = 0
    			BEGIN transaction credithis;
			ELSE
    			SAVE TRANSACTION credithis;

			-- Update Current Record
			UPDATE c SET					  
					  c.wCreditAmt = ct.wCreditAmt
					  ,c.wCapitalAmt = ct.wCapitalAmt
					  ,c.wMthInterestAmt = ct.wMthInterestAmt
					  ,c.wCreditCapitalAmt = ct.wCreditCapitalAmt
					  ,c.wStatus = ct.wStatus
					  ,c.wMasterCasinoCreditAmt = ct.wMasterCasinoCreditAmt
					  ,c.wCashLoanAmt = ct.wCashLoanAmt
					  ,c.wCreditAmtYellow = ct.wCreditAmtYellow
					  ,c.wCreditAmtForeign = ct.wCreditAmtForeign
					  ,c.wCreditAmtDiff = ct.wCreditAmtDiff
					  ,c.wCapitalAmtDiff = ct.wCapitalAmtDiff
					  ,c.wMthInterestAmtDiff = ct.wMthInterestAmtDiff
					  ,c.wCreditCapitalAmtDiff = ct.wCreditCapitalAmtDiff
					  ,c.wMasterCasinoCreditAmtDiff = ct.wMasterCasinoCreditAmtDiff
					  ,c.wCashLoanAmtDiff = ct.wCashLoanAmtDiff
					  ,c.wCreditAmtYellowDiff = ct.wCreditAmtYellowDiff
					  ,c.wCreditAmtForeignDiff = ct.wCreditAmtForeignDiff
					  ,c.wForeignCapitalAmt = ct.wForeignCapitalAmt
					  ,c.wForeignCapitalAmtDiff = ct.wForeignCapitalAmtDiff
					  ,c.wShareDate = ct.wShareDate
					  --,[wUpdateMode] = 'UPDATE'
					  ----------------------
  					  -- [RowID] = ct.RowID
					  --,[wCompNo] = ct.wCompNo
					  --,[wCageCodeIn] = ct.wCageCodeIn
					  --,[wCurDateTime] = ct.wCurDateTime
					  --,[wAgentCodeIn] = ct.wAgentCodeIn
					  --,[wType] = ct.wType
					  --,[wCreditDay] = ct.wCreditDay
					  --,[wPercent] = ct.wPercent
					  --,[wGuarantorCodeIn] = ct.wGuarantorCodeIn
					  --,[wCreateDate] = ct.wCreateDate
					  --,[wRemark] = ct.wRemark
					  --,[wUpdBy] = ct.wUpdBy
					  --,[wUpdDt] = ct.wUpdDt					  
					  --,[wURemark] = ct.wURemark
					  --,[wCreditYellow_Type] = ct.wCreditYellow_Type
					  --,[wCreditForeign_Type] = ct.wCreditForeign_Type
					  --,[wURemarkDiff] = ct.wURemarkDiff
					  --,[wCreditYellow_TypeDiff] = ct.wCreditYellow_TypeDiff
					  --,[wCreditForeign_TypeDiff] = ct.wCreditForeign_TypeDiff
					  --,[wIOUContractNo] = ct.wIOUContractNo
					  --,[wAuthBy] = ct.wAuthBy
					  --,[wLocationGrp] = ct.wLocationGrp
					  --,[wCurrCode] = ct.wCurrCode
					  --,[wExpiryDateTime] = ct.wExpiryDateTime
					  --,[wFxRate] = ct.wFxRate
					  --,[wCreditExpiryDate] = ct.wCreditExpiryDate
					  --,[wUpdDt] = @sUpdDt
			--FROM [test].[eCreditTrantest] c
			FROM dbo.eCreditTran c
			INNER JOIN #sCreditTranRec ct on ct.RowID = c.RowID
			WHERE ct.RowID != 0 
				AND
					(ISNULL(c.wCapitalAmt,0) <> ISNULL(ct.wCapitalAmt,0) Or ISNULL(c.wForeignCapitalAmt,0) <> ISNULL(ct.wForeignCapitalAmt,0) Or ISNULL(c.wMthInterestAmt,0) <> ISNULL(ct.wMthInterestAmt,0) Or
						ISNULL(c.wCreditAmt,0) <> ISNULL(ct.wCreditAmt,0) Or ISNULL(c.wCreditCapitalAmt,0) <> ISNULL(ct.wCreditCapitalAmt,0) Or ISNULL(c.wMasterCasinoCreditAmt,0) <> ISNULL(ct.wMasterCasinoCreditAmt,0) Or
						ISNULL(c.wCashLoanAmt,0) <> ISNULL(ct.wCashLoanAmt,0) Or ISNULL(c.wCreditAmtYellow,0) <> ISNULL(ct.wCreditAmtYellow,0) Or ISNULL(c.wCreditAmtForeign,0) <> ISNULL(ct.wCreditAmtForeign,0) Or 	
						ISNULL(c.wCapitalAmtDiff,0) <> ISNULL(ct.wCapitalAmtDiff,0) Or ISNULL(c.wForeignCapitalAmtDiff,0) <> ISNULL(ct.wForeignCapitalAmtDiff,0) Or ISNULL(c.wMthInterestAmtDiff,0) <> ISNULL(ct.wMthInterestAmtDiff,0) Or
						ISNULL(c.wCreditAmtDiff,0) <> ISNULL(ct.wCreditAmtDiff,0) Or ISNULL(c.wCreditCapitalAmtDiff,0) <> ISNULL(ct.wCreditCapitalAmtDiff,0) Or ISNULL(c.wMasterCasinoCreditAmtDiff,0) <> ISNULL(ct.wMasterCasinoCreditAmtDiff,0) Or
						ISNULL(c.wCashLoanAmtDiff,0) <> ISNULL(ct.wCashLoanAmtDiff,0) Or ISNULL(c.wCreditAmtYellowDiff,0) <> ISNULL(ct.wCreditAmtYellowDiff,0) Or ISNULL(c.wCreditAmtForeignDiff,0) <> ISNULL(ct.wCreditAmtForeignDiff,0) Or
						ISNULL(c.wStatus,'') <> ISNULL(ct.wStatus, '') Or ISNULL(c.wShareDate, CAST('1900/01/01' as DATE)) <> ISNULL(ct.wShareDate, CAST('1900/01/01' as DATE))
					)
				AND ct.wRecType In ('TEMP_CREDIT','TEMP_CAPITAL');

			-- Create New Record
			SELECT @sRecCount = count(*)
					FROM #sCreditTranRec ct
					Where ct.RowID = 0 And ct.wRecType In ('TEMP_CREDIT','TEMP_CAPITAL');
print @sRecCount
			EXEC spa.GetRowID_Mut 10, 'eCreditTran',@sRecCount, @pReturnRID = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount)
print @sRID
print @sStartRID
			INSERT  INTO dbo.eCreditTran
			--INSERT  INTO [test].[eCreditTrantest] 
											 ( [RowID], [wCompNo], [wCageCodeIn],
											   [wCurDateTime], [wAgentCodeIn], [wType],
											   [wCreditDay], [wCreditAmt], [wCapitalAmt],
											   [wMthInterestAmt], [wPercent],
											   [wGuarantorCodeIn], [wCreateDate],
											   [wRemark], [wUpdBy], [wUpdDt],
											   [wCreditCapitalAmt], [wStatus], [wURemark],
											   [wMasterCasinoCreditAmt], [wCashLoanAmt],
											   [wCreditAmtYellow], [wCreditAmtForeign],
											   [wCreditYellow_Type], [wCreditForeign_Type],
											   [wCreditAmtDiff], [wCapitalAmtDiff],
											   [wMthInterestAmtDiff],
											   [wCreditCapitalAmtDiff],
											   [wMasterCasinoCreditAmtDiff],
											   [wCashLoanAmtDiff], [wCreditAmtYellowDiff],
											   [wCreditAmtForeignDiff], [wURemarkDiff],
											   [wCreditYellow_TypeDiff],
											   [wCreditForeign_TypeDiff], [wIOUContractNo],
											   [wAuthBy], [wLocationGrp], [wCurrCode],
											   [wExpiryDateTime], [wForeignCapitalAmt],
											   [wForeignCapitalAmtDiff], [wFxRate],
											   [wShareDate], [wCreditExpiryDate] 
											   --,[wUpdateMode] 											   
											   )
					SELECT  @sStartRID + (ROW_NUMBER() OVER (ORDER BY ct.wCurDateTime)) as RowID, 
							ct.wCompNo, ct.wCageCodeIn, ct.wCurDateTime,
							ct.wAgentCodeIn, ct.wType, ct.wCreditDay, ct.wCreditAmt,
							ct.wCapitalAmt, ct.wMthInterestAmt, ct.wPercent,
							ct.wGuarantorCodeIn, ct.wCreateDate, ct.wRemark, ct.wUpdBy,
							ct.wUpdDt, ct.wCreditCapitalAmt, ct.wStatus, ct.wURemark,
							ct.wMasterCasinoCreditAmt, ct.wCashLoanAmt, ct.wCreditAmtYellow,
							ct.wCreditAmtForeign, ct.wCreditYellow_Type,
							ct.wCreditForeign_Type, ct.wCreditAmtDiff, ct.wCapitalAmtDiff,
							ct.wMthInterestAmtDiff, ct.wCreditCapitalAmtDiff,
							ct.wMasterCasinoCreditAmtDiff, ct.wCashLoanAmtDiff,
							ct.wCreditAmtYellowDiff, ct.wCreditAmtForeignDiff,
							ct.wURemarkDiff, ct.wCreditYellow_TypeDiff,
							ct.wCreditForeign_TypeDiff, ct.wIOUContractNo, ct.wAuthBy,
							ct.wLocationGrp, ct.wCurrCode, ct.wExpiryDateTime,
							ct.wForeignCapitalAmt, ct.wForeignCapitalAmtDiff, ct.wFxRate,
							ct.wShareDate, ct.wCreditExpiryDate
							--, 'NEW'
					FROM #sCreditTranRec ct
					WHERE ct.RowID = 0 And ct.wRecType In ('TEMP_CREDIT','TEMP_CAPITAL');

			-------------------------------------------------
			-- Skip all trigger when update
			--declare @sContext_info varbinary(128)
			--set @sContext_info = cast('skipTableLog' as varbinary(128))
			--set Context_info @sContext_info	

			IF (@sBeginTranCount = 0) 
				COMMIT;
				--ROLLBACK;
			--------------------
			SET @pRtnCode = 0;
			SET @pErrMessage = 'OK' 
			--GOTO spReturn;
		END TRY
		BEGIN CATCH
			DECLARE @sError int, @sErrMessage nvarchar(4000), @sXState int;
			SET @sError = ERROR_NUMBER();
			SET @sErrMessage = ERROR_MESSAGE();
			SET @sXState = XACT_STATE();
		
			IF @sXState = -1 BEGIN
				IF @sBeginTranCount = 0
					ROLLBACK;
				ELSE
					RAISERROR (@sErrMessage, 11, 1)
			END
			set @pRtnCode = -1
			set @pErrMessage = 'Error:' + @sErrMessage
			raiserror (@pErrMessage, 11, 1)
			--GOTO spReturn;
		
		END CATCH 
	END 


	spReturn:
	IF OBJECT_ID('tempdb..#sCreditTranRec') IS NOT NULL 
		DROP TABLE #sCreditTranRec
	IF OBJECT_ID('tempdb..#sCapitalTranRec') IS NOT NULL 
		DROP TABLE #sCapitalTranRec

END


/* 
	Recaculate 股本, 海外股本 start at 1000/01/01

	Step 1:
	------------------
	-- set [util].[spzRecalCreditTran] variable
		- SET @sStartReCalDate to '1000/01/01'
		- SET @sIsReCal_MthInterest to 'N'
		- SET Table From eCreditTran to test.eCreditTranTest



	Step 2:
	------------------
	-- Insert eCreditTran record to test.eCreditTranTest
		truncate table test.eCreditTranTest
		INSERT INTO [test].[eCreditTranTest]
           ([RowID]
           ,[wCompNo]
           ,[wCageCodeIn]
           ,[wCurDateTime]
           ,[wAgentCodeIn]
           ,[wType]
           ,[wCreditDay]
           ,[wCreditAmt]
           ,[wCapitalAmt]
           ,[wMthInterestAmt]
           ,[wPercent]
           ,[wGuarantorCodeIn]
           ,[wCreateDate]
           ,[wRemark]
           ,[wUpdBy]
           ,[wUpdDt]
           ,[wCreditCapitalAmt]
           ,[wStatus]
           ,[wURemark]
           ,[wMasterCasinoCreditAmt]
           ,[wCashLoanAmt]
           ,[wCreditAmtYellow]
           ,[wCreditAmtForeign]
           ,[wCreditYellow_Type]
           ,[wCreditForeign_Type]
           ,[wCreditAmtDiff]
           ,[wCapitalAmtDiff]
           ,[wMthInterestAmtDiff]
           ,[wCreditCapitalAmtDiff]
           ,[wMasterCasinoCreditAmtDiff]
           ,[wCashLoanAmtDiff]
           ,[wCreditAmtYellowDiff]
           ,[wCreditAmtForeignDiff]
           ,[wURemarkDiff]
           ,[wCreditYellow_TypeDiff]
           ,[wCreditForeign_TypeDiff]
           ,[wIOUContractNo]
           ,[wAuthBy]
           ,[wLocationGrp]
           ,[wCurrCode]
           ,[wExpiryDateTime]
           ,[wForeignCapitalAmt]
           ,[wForeignCapitalAmtDiff]
           ,[wFxRate]
           ,[wShareDate]
           ,[wCreditExpiryDate]
		   ,[wUpdateMode])
		Select [RowID]
           ,[wCompNo]
           ,[wCageCodeIn]
           ,[wCurDateTime]
           ,[wAgentCodeIn]
           ,[wType]
           ,[wCreditDay]
           ,[wCreditAmt]
           ,[wCapitalAmt]
           ,[wMthInterestAmt] 
           ,[wPercent]
           ,[wGuarantorCodeIn]
           ,[wCreateDate]
           ,[wRemark]
           ,[wUpdBy]
           ,[wUpdDt]
           ,[wCreditCapitalAmt]
           ,[wStatus]
           ,[wURemark]
           ,[wMasterCasinoCreditAmt]
           ,[wCashLoanAmt]
           ,[wCreditAmtYellow]
           ,[wCreditAmtForeign]
           ,[wCreditYellow_Type]
           ,[wCreditForeign_Type]
           ,[wCreditAmtDiff]
           ,[wCapitalAmtDiff]
           ,[wMthInterestAmtDiff]
           ,[wCreditCapitalAmtDiff]
           ,[wMasterCasinoCreditAmtDiff]
           ,[wCashLoanAmtDiff]
           ,[wCreditAmtYellowDiff]
           ,[wCreditAmtForeignDiff]
           ,[wURemarkDiff]
           ,[wCreditYellow_TypeDiff]
           ,[wCreditForeign_TypeDiff]
           ,[wIOUContractNo]
           ,[wAuthBy]
           ,[wLocationGrp]
           ,[wCurrCode]
           ,[wExpiryDateTime]
           ,[wForeignCapitalAmt]
           ,[wForeignCapitalAmtDiff]
           ,[wFxRate]
           ,[wShareDate]
           ,[wCreditExpiryDate]
		   ,''
		From eCreditTran

	Step 3:
	------------------
	-- Count eCreditTran, test.eCreditTrantest
		select count(*) from eCreditTran
		select count(*) from test.eCreditTrantest

	Step 4:
	------------------
	-- Run spzRecalCreditTran
		declare @sRtnCode int, @sErrMessage nvarchar(2000)
		exec [util].[spzRecalCreditTran] '', 'N', @sRtnCode output, @sErrMessage output
		select @sRtnCode, @sErrMessage

	
	Step 5:
	------------------
	-- Check Last RowID and New Record RowID
		select * from eCreditTran with (nolock) where left(cast(rowid as varchar(20)),2) ='10' order by rowid desc
		select * from test.eCreditTranTest where wUpdateMode='new' order by RowID desc
		----
		ALTER SEQUENCE dbo.seqeCreditTran1000 RESTART WITH 10425 ;  
		SELECT NEXT VALUE FOR dbo.seqeCreditTran1000 AS SecondUse; 

	Step 6:
	------------------
	-- check 股本,海外股本,月息 Balance of test.ecredittrantest match with eCapitalTran
		;with cteCreditTran as (
			select c.wAgentCodeIn, c.wCurrCode, max(c.wCurDateTime) as wCurDateTime, 
				sum(isnull(c.wMthInterestAmt,0)) as wMthInterestAmt, sum(isnull(c.wCapitalAmt,0)) as wCapitalAmt, sum(isnull(c.wForeignCapitalAmt,0)) as wForeignCapitalAmt
			from test.ecredittrantest c
			Where wStatus='O'
			Group by c.wAgentCodeIn, c.wCurrCode
		)
		, cteCapitalTran as (
			select c.wAgentCodeIn, c.wCurrCode, max(c.wCurDateTime) as wCurDateTime, 
					sum((CASE WHEN wTranType='CS' THEN 1 ELSE -1 END) * (CASE WHEN wType='M' THEN wAmount ELSE 0 END)) as wMthInterestAmt,
					sum((CASE WHEN wTranType='CS' THEN 1 ELSE -1 END) * (CASE WHEN wType='S' THEN wAmount ELSE 0 END)) as wCapitalAmt,
					sum((CASE WHEN wTranType='CS' THEN 1 ELSE -1 END) * (CASE WHEN wType='C' THEN wAmount ELSE 0 END)) as wForeignCapitalAmt
			from eCapitalTran c where wType In ('M','S','C')
			Group by c.wAgentCodeIn, c.wCurrCode
		)
		Select * from cteCreditTran c
		Left join cteCapitalTran p on p.wAgentCodeIn=c.wAgentCodeIn and p.wCurrCode=c.wCurrCode
		Where isnull(p.wMthInterestAmt,0) <> isnull(c.wMthInterestAmt,0) Or
				isnull(p.wCapitalAmt,0) <> isnull(c.wCapitalAmt,0) Or
				isnull(p.wForeignCapitalAmt,0) <> isnull(c.wForeignCapitalAmt,0)
		Order by c.wCurDateTime

	-- use below script check if something not match (**)
		declare @sAgent varchar(20)='1000031352'
		select wcurrcode, wGrpTotAmt , (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END) * wAmount, * from eCapitalTran c
		where wtype='M' and wAgentCodeIn=@sAgent --and wCurDateTime >='11/01/2016 19:00'
		Order by c.wCurrCode, c.wCurDateTime

		select wCurrCode, wMthInterestAmt, wMthInterestAmtDiff, wStatus, * from ecredittran c
		where wAgentCodeIn=@sAgent --and wCurDateTime>='11/21/2016 19:00'
		order by c.wCurrCode, c.wCurDateTime, c.RowID

		select wCurrCode, wMthInterestAmt, wMthInterestAmtDiff, wStatus, * from test.ecredittrantest c
		where wAgentCodeIn=@sAgent
		order by c.wCurrCode, c.wCurDateTime, c.RowID 

	-- Check wCapitalAmt, wForeignCapitalAmt, wMthInterestAmt, wCreditAmt, wCreditCapitalAmt, wMasterCasinoCreditAmt, wCashLoanAmt, wCreditAmtYellow, wCreditAmtForeign have not change
		select ct.rowId, ct.wAgentCodeIn, ct.wCurrCode, c.rowId, c.wAgentCodeIn, c.wCurrCode
			from test.eCreditTranTest ct
			left join eCreditTran c on c.RowID=ct.RowID
		where c.RowID is not null
		and (c.wCapitalAmt <> ct.wCapitalAmt)

	Step 7:
	------------------
	-- Compare test.eCreditTranTest With eCreditTran And Update Data (wUpdateMode In ('update', 'new'))
*/


GO
