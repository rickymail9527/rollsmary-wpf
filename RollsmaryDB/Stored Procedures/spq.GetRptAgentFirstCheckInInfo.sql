SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	戶口開場資料查詢報表
*/
CREATE PROCEDURE [spq].[GetRptAgentFirstCheckInInfo]
(
	/*
		每星期可以找到該星期300萬以上開場的客戶,可以看到該客戶本月開場次數和轉碼量,以及上落數
		Parameter : Date Range, 開場金額
		戶口: AA1,  首次開場金額: 500 萬,  最後開場時間 2014/03/10 19:25,  本月開場次數: 3,   累計開場次數: 5 
        戶口: BB1,  首次開場金額: 480 萬,  最後開場時間 2014/03/05 00:10,  本月開場次數: 1,   累計開場次數: 10
	*/
	/*
		exec [dbo].[spqGetAgentFirstCheckInInfo] 3000000, 'AA,XX,ZZ', '', '2013-02-01', '2013-02-28', 'H';
		exec [spq].[GetRptAgentFirstCheckInInfo] 0, '', '1000010180', '2015-02-01', '2017-02-28', 'D',''
		exec [spq].[GetRptAgentFirstCheckInInfo] 3000000, 'AA,XX,ZZ', '', '2013-12-31', '2017-05-18', 'A','q';
	*/
	@pOpenCapitalAmt	DECIMAL,
	@pShareGrp			NVARCHAR(100),
	@pAgentCodeIn 		VARCHAR(14),
	@pFDate				DATETIME,
	@pTDate				DATETIME,
	@pSearchType		VARCHAR(3) ,       --'H' show header by capital amount, 'D' show detail by agent code, 'A' show all (for report)
	@pLineGrp			nvarchar(10)	   ----20170504  R#30577 加上wLineGrp處理
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFDate)

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pFDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	Declare @sTempToDate datetime2
	--- Set Date to  xxxx 23:59:59.999
	set @sTempToDate = dateadd(second, ((23*60*60)+(59*60)+59), @pTDate)
	set @sTempToDate = dateadd(millisecond, 999, @sTempToDate)
	-----------------------------------------------------------------------------------	
    --DECLARE @sAgentLst TABLE
	CREATE TABLE #sAgentLst 
    (
		wAgentCodeIn varchar(14),
		wAgentCode_Display	NVARCHAR(30),
		wAgentCName			NVARCHAR(50),
		wMinInDateTime	datetime2,
		wRollTranNo varchar(14)
	)
	DECLARE @sShareGrp TABLE
    (
        wShareGrp varchar(10)
    );

	DECLARE @sRtnLst TABLE
    (
		wRecType			NVARCHAR(1),
		wTranNo varchar(14),
		wAgentCodeIn varchar(14),
		wAgentCode_Display	NVARCHAR(30),
        wAgentCode			NVARCHAR(30),		
		wAgentCName			NVARCHAR(50),
		wSort1				NVARCHAR(20),
		wSort2				NVARCHAR(20),
		wSort3				NVARCHAR(20),		
		wCapitalAmt			NUMERIC(22,4) DEFAULT 0,
		wInDateTime			DATETIME,
		wYearMth 			varchar(6),
		wMthOpenCnt			INT DEFAULT 0,
		wTotOpenCnt			INT DEFAULT 0,
		wRollRatio_C		NUMERIC(18,4) DEFAULT 0,
		wRollRatio_CI		NUMERIC(18,4) DEFAULT 0,
		wRollRatio_I		NUMERIC(18,4) DEFAULT 0,
		wRollRatio_S		NUMERIC(18,4) DEFAULT 0,
		wWinLoss		NUMERIC(22,4),
		wCreditAmt		NUMERIC(18,4)
	);
	--select * from @sRtnLst;return;
	-----------------------------------------------------------------------------------
	Declare @sYearMth varchar(6), @sPeriodFromDate datetime, @sPeriodToDate datetime, @sDefaultMainCompNo int,
		@sDefaultMainCageCodeIn varchar(14)
	-- Declare @sAgentCodeIn varchar(14)
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, '')
	Select  @sDefaultMainCageCodeIn = wCageCodeIn From mCage Where wCompNo = @sDefaultMainCompNo And wCageCode ='001'
	SET @sYearMth = (select convert(varchar(6), @pFDate, 112));
	SET @sPeriodFromDate = convert(datetime, (select convert(varchar(6), @pFDate, 112)+'01'))
	SET @sPeriodToDate = dateadd(day, -1, dateadd(month, 1, @sPeriodFromDate))
	---
	declare @sCurrDate datetime
	SET @sCurrDate = convert(date, GETDATE())
	if (select count(*) from mSettlePeriod where wCompNo=@sDefaultMainCompNo And wCageCodeIn = @sDefaultMainCageCodeIn
	And @sCurrDate between wStartDate and wEndDate)>0 begin
		Select @sYearMth = wYear+wMonth, @sPeriodFromDate = wStartDate, @sPeriodToDate = wEndDate
			from mSettlePeriod where wCompNo=@sDefaultMainCompNo And wCageCodeIn = @sDefaultMainCageCodeIn
			And @pFDate between wStartDate and wEndDate	
	end
	--- Filter Agent
		--if (@pAgentCode != '') begin
		--	Select @sAgentCodeIn = wAgentCodeIn From mAgent Where wStatus='A' And wType='AGENT' 
		--			And (wAgentCode = @pAgentCode Or wAgentCode_Old = @pAgentCode)
		--end
	--- Filter ShareGrp
	INSERT INTO @sShareGrp
		SELECT item as wShareGrp FROM dbo.fnSplit(@pShareGrp,',') Where item!='';
	--select @sAgentCodeIn; return;
-- select @sYearMth, @sPeriodFromDate, @sPeriodToDate;return;
	-----------------------------------------------------------------------------------
	-- All RollTranDtl	
	;WITH cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wInDateTime, wShowType, wCustWinLoss, wDate
		from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wInDateTime, wShowType, wCustWinLoss, wDate
		from dbo.eRollTran WITH (nolock)
	)
	SELECT rt.* INTO #sAllRollTran
	FROM cteAllRollTran rt WITH (nolock)
	Where rt.wInDateTime between @pFDate and @sTempToDate
	AND (@pAgentCodeIn = '' Or rt.wAgentCodeIn = @pAgentCodeIn)

	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wRolling, wSetType
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wRolling, wSetType
		from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT DISTINCT rtd.* INTO #sAllRollTranDtl
	FROM #sAllRollTran rt WITH (nolock)
	INNER JOIN cteAllRollTranDtl rtd ON rt.wTranNo = rtd.wTranNo
	-- --------------------------------------------------------------------------------
	--select wRecType, wTranNo, wAgentCodeIn, wAgentCode, wCapitalAmt, wInDateTime, wYearMth, wMthOpenCnt, wTotOpenCnt, wRollRatio_C, wRollRatio_CI, wRollRatio_I, wRollRatio_S from @sRtnLst order by wTranNo, wRecType DESC;	return;
	IF (@pSearchType = 'H' OR @pSearchType = 'A')
	BEGIN 
		--- Get First Check In Agent List
		;With cteFirstOpenAgentLst as (
			Select wAgentCodeIn, min(wInDateTime) as wInDateTime
			From #sAllRollTran r WITH (nolock)
			Where wInDateTime between @pFDate and @sTempToDate
				AND ISNULL(wShowType,'') in ('','BX','E')
				-- And wAgentCodeIn Not In (Select distinct wAgentCodeIn From eRollTran Where wInDateTime < @pFDate)

			Group by wAgentCodeIn
		)
		Insert into #sAgentLst
			Select rt.wAgentCodeIn, a.wAgentCode_Display, a.wCName, rt.wInDateTime, min(rt.wTranNo)
			From #sAllRollTran rt WITH (nolock)
				inner Join cteFirstOpenAgentLst cte on cte.wAgentCodeIn = rt.wAgentCodeIn And rt.wInDateTime = cte.wInDateTime
				Left Join mAgent a on a.wAgentCodeIn =  cte.wAgentCodeIn
				Left Join @sShareGrp sg on sg.wShareGrp = a.wShareGrp
			where rt.wInDateTime between @pFDate and @sTempToDate
				  And (@pShareGrp = '' Or sg.wShareGrp is not null)
				  And (@pAgentCodeIn = '' Or rt.wAgentCodeIn = @pAgentCodeIn)
				  AND ISNULL(rt.wShowType,'') in ('','BX', 'E')
				  AND (@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp) --20170504  R#30577 加上wLineGrp處理
			Group by rt.wAgentCodeIn, a.wAgentCode_Display, a.wCName, rt.wInDateTime
 -- Select * from @sAgentLst order by wAgentCodeIn ;return;

		--- Get First Check Infomation
		;With cteAgentFilterCapital as (
			Select a.wAgentCodeIn, a.wAgentCode_Display, a.wAgentCName, a.wMinInDateTime, a.wRollTranNo, sum(rd.wRolling) as wFirstCapitalAmt 
			from #sAllRollTranDtl rd
				inner join #sAgentLst a on a.wAgentCodeIn = rd.wAgentCodeIn and a.wRollTranNo = rd.wTranNo
			Where rd.wSetType = 'KEY'
			Group by a.wAgentCodeIn, a.wAgentCode_Display, a.wAgentCName, a.wMinInDateTime, a.wRollTranNo Having sum(rd.wRolling) >= @pOpenCapitalAmt
		)
		, cteAgentCapitalInfo as (
			Select t.wAgentCodeIn, t.wAgentCode_Display, t.wAgentCName, t.wMinInDateTime, t.wRollTranNo, t.wFirstCapitalAmt,
				sum((CASE WHEN wDate between @sPeriodFromDate And @sPeriodToDate THEN 1 ELSE 0 END)) as wCurrentMthCheckInCount,
				count(*) as wTotalCheckInCount
				From #sAllRollTran rt WITH (nolock)
				inner join cteAgentFilterCapital t on t.wAgentCodeIn=rt.wAgentCodeIn
			Group by t.wAgentCodeIn, t.wAgentCode_Display, t.wAgentCName, t.wMinInDateTime, t.wRollTranNo, t.wFirstCapitalAmt 				
		)
		, cteAllCreditTran AS (
			SELECT RowID, wStatus, wCreditAmt, wCreditCapitalAmt, wAgentCodeIn FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wStatus, wCreditAmt, wCreditCapitalAmt, wAgentCodeIn FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		, cteAgentWinLossInfo as (
			select rt.wAgentCodeIn, 				
				SUM(ISNULL(rt.wCustWinLoss, 0)) as wWinLoss, 
				MAX(CASE WHEN ct.wStatus = 'O' THEN (ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wCreditCapitalAmt, 0)) ELSE 0 END) as wCreditAmt
			from #sAllRollTran rt WITH (nolock)
				inner join cteAllCreditTran ct on rt.wAgentCodeIn = ct.wAgentCodeIn
			group by rt.wAgentCodeIn
		)		
--select * from cteAgentCapitalInfo;Return;
		Insert into @sRtnLst
			select
				'H', rt.wRollTranNo, rt.wAgentCodeIn, a.wAgentCode_Display, a.wAgentCode, rt.wAgentCName, a.wSort1, a.wSort2, a.wSort3,
				wFirstCapitalAmt, wMinInDateTime, @sYearMth, wCurrentMthCheckInCount,wTotalCheckInCount,
				0 as wRollRatio_C,0,0,0, wl.wWinLoss, wl.wCreditAmt
			from cteAgentCapitalInfo rt
				INNER JOIN mAgent a on rt.wAgentCodeIn = a.wAgentCodeIn
				INNER JOIN cteAgentWinLossInfo wl on rt.wAgentCodeIn = wl.wAgentCodeIn
			
		/*
			Insert into @sRtnLst
				select 'T', '', rt.wAgentCodeIn,
				'', 0, getDate(), '', 
				SUM(CASE WHEN DATEADD(MONTH, DATEDIFF(MONTH, 0, rt.wInDateTime), 0) = DATEADD(MONTH, DATEDIFF(MONTH, 0, @pFDate), 0) THEN 1 ELSE 0 END) as wMthOpenCnt,
				--0 as wMthOpenCnt,
				(select count(*) from eRollTranDtl where wAgentCodeIn = rt.wAgentCodeIn and wSetType = 'KEY') as wTotOpenCnt,
				--0 as wTotOpenCnt
				0,0,0,0
				from eRollTran rt
				where rt.wInDateTime between @pFDate and @sTempToDate
				group by rt.wAgentCodeIn
				order by rt.wAgentCodeIn

				--select * from @sRtnLst; return;

				/* got toasted by the wMthCnt.... do it later */
			--update @tmpCnt
			--	set wMthCnt = (select d.wAgentCodeIn, count(*) from eRollTranDtl d
			--				--inner join @tmpCnt t on t.wAgentCodeIn = d.wAgentCodeIn 
			--				inner join eRollTran r on r.wTranNo = d.wTranNo
			--				inner join mSettlePeriod p on d.wPeriodCodeIn = p.wPeriodCodEIn
			--				where wSetType = 'KEY'
			--					and r.wInDateTime BETWEEN p.wStartDateTime and p.wEndDateTime
			--					--and r.wInDateTime BETWEEN '2013-02-01' and '2013-02-28'
			--				group by d.wAgentCodeIn
			--				order by d.wAgentCodeIn)

			Insert into @sRtnLst
			select
				'H', a.wAgentCode, rt.wAgentCodeIn, rt.wTranNo,
				SUM(rtd.wRolling) as wCapitalAmt,
				MAX(rt.wInDateTime), 
				MIN(rtd.wYear + rtd.wMonth) as wYearMth,
				MIN(tmp.wMthOpenCnt) as wMthOpenCnt, MIN(tmp.wTotOpenCnt) as wTotOpenCnt,
				0,0,0,0
			from eRollTran rt 
				LEFT JOIN eRollTranDtl rtd on rt.wTranNo = rtd.wTranNo
				INNER JOIN mAgent a on rt.wAgentCodeIn = a.wAgentCodeIn
				INNER JOIN @sRtnLst tmp on rt.wAgentCodeIn = tmp.wAgentCodeIn
			where
				rt.wInDateTime BETWEEN @pFDate AND @sTempToDate
			group by rt.wTranNo, a.wAgentCode, rt.wAgentCodeIn

			-- DELETE TEMP
			DELETE FROM @sRtnLst where wRecType = 'T' OR wCapitalAmt < @pOpenCapitalAmt;
		*/		
	END

	IF (@pSearchType = 'D')
	BEGIN
		Insert into #sAgentLst
			Select rt.wAgentCodeIn, '', '', rt.wInDateTime, min(rt.wTranNo)
			From #sAllRollTran rt WITH (nolock)
			where rt.wInDateTime between @pFDate and @sTempToDate
					AND rt.wAgentCodeIn = @pAgentCodeIn
					AND ISNULL(rt.wShowType,'') in ('','BX', 'E')
			Group by rt.wAgentCodeIn, rt.wInDateTime
		;With cteAgentFilterCapital as (
			Select a.wAgentCodeIn, a.wMinInDateTime, a.wRollTranNo, sum(rd.wRolling) as wCapitalAmt from #sAllRollTranDtl rd
				inner join #sAgentLst a on a.wAgentCodeIn = rd.wAgentCodeIn and a.wRollTranNo = rd.wTranNo And wSetType = 'KEY'
			Group by a.wAgentCodeIn, a.wMinInDateTime, a.wRollTranNo
		),
		cteAllRollTranDtlRatio AS (
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
		    UNION ALL
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
	     )
		Insert into @sRtnLst
		select
			'D', rt.wRollTranNo, MIN(rt.wAgentCodeIn), MIN(a.wAgentCode_Display), MIN(a.wAgentCode), '' as wAgentCName, MIN(a.wSort1), MIN(a.wSort2), MIN(a.wSort3), 
			MIN(cte.wCapitalAmt) as wCapitalAmt, rt.wMinInDateTime, '' as wYearMth, 0 as wMthOpenCnt, 0 as wTotOpenCnt,
			SUM(CASE WHEN rtdr.wRollTypeCode = 'C' THEN rtdr.wRollRatio ELSE 0 END) as wRollRatio_C,
			SUM(CASE WHEN rtdr.wRollTypeCode = 'CI' THEN rtdr.wRollRatio ELSE 0 END) as wRollRatio_CI,
			SUM(CASE WHEN rtdr.wRollTypeCode = 'I' THEN rtdr.wRollRatio ELSE 0 END) as wRollRatio_I,
			SUM(CASE WHEN rtdr.wRollTypeCode = 'S' THEN rtdr.wRollRatio ELSE 0 END) as wRollRatio_S,
			0 as wWinLoass,0 as wCreditAmt
		from #sAllRollTranDtl rtd
			--LEFT JOIN eRollTran rt on rt.RowID = rtd.wTranNo
			LEFT JOIN #sAgentLst rt on rt.wRollTranNo = rtd.wTranNo
			LEFT JOIN cteAgentFilterCapital cte on rtd.wTranNo = cte.wRollTranNo
			INNER JOIN mAgent a on rt.wAgentCodeIn = a.wAgentCodeIn
			INNER JOIN cteAllRollTranDtlRatio rtdr on rtdr.wReferRID = rtd.RowID
		WHERE --a.wAgentCode_Old = @pAgentCode --and rtd.wSetType ='KEY'
			rt.wMinInDateTime BETWEEN @pFDate AND @sTempToDate
			AND (@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp) --20170504  R#30577 加上wLineGrp處理
		group by rt.wRollTranNo, rt.wMinInDateTime
		--select * from @sRtnLst; return;
	END
	ELSE IF (@pSearchType = 'A')
	BEGIN
	--select * from @sAgentLst; return;

		;With cteTran as (
			Select r.wAgentCodeIn, r.wInDateTime, r.wTranNo from #sAllRollTran r WITH (nolock)
			inner join @sRtnLst h on h.wAgentCodeIn = r.wAgentCodeIn
			WHERE ISNULL(r.wShowType,'') in ('','BX', 'E')
		)
		Insert into @sRtnLst
		select
			'D', MIN(rtd.wTranNo), MIN(rtd.wAgentCodeIn), MIN(rtd.wAgentCode_Display), MIN(rtd.wAgentCode), '' as wAgentCName, MIN(rtd.wSort1), MIN(rtd.wSort2), MIN(rtd.wSort3), 
			SUM(CASE WHEN rtd.wSetType = 'KEY' THEN rtd.wRolling ELSE 0 END) as wCapitalAmt,
			MIN(rtn.wInDateTime), '' as wYearMth, 
			0 as wMthOpenCnt, 0 as wTotOpenCnt,
			SUM(rtd.wCashRatioAmt) as wRollRatio_C,
			SUM(rtd.wCIOURatioAmt) as wRollRatio_CI,
			SUM(rtd.wIOURatioAmt) as wRollRatio_I,
			SUM(rtd.wCapitalRatioAmt) as wRollRatio_S,
			0 as wWinLoss,0 as wCreditAmt
		from vwRollTranDtl rtd
			--Inner join @sAgentLst a on rtd.wTranNo = a.wRollTranNo
			Inner join cteTran rtn on rtn.wTranNo = rtd.wTranNo
		where
			rtn.wInDateTime BETWEEN @pFDate AND @sTempToDate
		group by rtd.wTranNo

		--Insert into @sRtnLst
		--select
		--	'D', MIN(a.wAgentCode), MIN(rt.wAgentCodeIn), MIN(rt.wTranNo),
		--	null,
		--	null, '', rtd.wRolling as wCapitalAmt, 0,
		--	SUM(CASE WHEN rtdr.wRollTypeCode = 'C' THEN rtdr.wRollRatio ELSE 0 END) as wRollRatio_C,
		--	SUM(CASE WHEN rtdr.wRollTypeCode = 'CI' THEN rtdr.wRollRatio ELSE 0 END) as wRollRatio_CI,
		--	SUM(CASE WHEN rtdr.wRollTypeCode = 'I' THEN rtdr.wRollRatio ELSE 0 END) as wRollRatio_I,
		--	SUM(CASE WHEN rtdr.wRollTypeCode = 'S' THEN rtdr.wRollRatio ELSE 0 END) as wRollRatio_S
		--from eRollTranDtl rtd
		--	LEFT JOIN @sRtnLst rt on rt.wTranNo = rtd.wTranNo
		--	INNER JOIN mAgent a on rt.wAgentCodeIn = a.wAgentCodeIn
		--	INNER JOIN eRollTranDtlRatio rtdr on rtdr.wReferRID = rtd.RowID
		--	and wRecType = 'H'
		--group by rtd.wTranNo, rtd.wSeqNo

		--UPDATE @sRtnLst 
		--	set wAgentCode = tmp.wAgentCode, wAgentCodeIn = tmp.wAgentCodeIn
		--		from @sRtnLst tmp where wRectype='D' and wTranNo = tmp.wTranNo
	--	select * from @sRtnLst;
	END

	-- RETURN RESULT
	IF (@pSearchType = 'H')
	BEGIN
		;WITH cteF AS
		(
		   SELECT *,
				 ROW_NUMBER() OVER (PARTITION BY wAgentCode ORDER BY wInDateTime) AS rn
		   FROM @sRtnLst
		),
		cteL AS
		(
		   SELECT *,
				 ROW_NUMBER() OVER (PARTITION BY wAgentCode ORDER BY wInDateTime DESC) AS rn2
		   FROM @sRtnLst
		)
		SELECT cteF.wRecType, cteF.wTranNo, cteF.wAgentCodeIn, cteF.wAgentCode_Display, cteF.wAgentCode, cteF.wAgentCName, cteF.wSort1, cteF.wSort2, cteF.wSort3,
			cteF.wCapitalAmt, cteL.wInDateTime as wInDateTime, cteF.wYearMth,
			cteF.wMthOpenCnt, cteF.wTotOpenCnt, CONVERT(NUMERIC(18,4), 0) as wRollRatio_C, CONVERT(NUMERIC(18,4), 0) as wRollRatio_CI, CONVERT(NUMERIC(18,4), 0) as wRollRatio_I, 
			CONVERT(NUMERIC(18,4), 0) as wRollRatio_S, cteF.wWinLoss as wWinLoss, cteF.wCreditAmt as wCreditAmt
		FROM cteF 
			inner join cteL on cteF.wAgentCodeIn = cteL.wAgentCodeIn
		WHERE rn = 1 and rn2 = 1 and cteF.wCapitalAmt >= @pOpenCapitalAmt
			and cteL.wRecType = 'H'
		Order by cteF.wSort1, cteF.wSort2, cteF.wSort3
	END
	ELSE IF (@pSearchType = 'D')
	BEGIN
		select wRecType, wTranNo, wAgentCodeIn, wAgentCode_Display, wAgentCode, wAgentCName, wSort1, wSort2, wSort3, wCapitalAmt, wInDateTime, wYearMth, wMthOpenCnt, wTotOpenCnt, 
		wRollRatio_C as wRollRatio_C, wRollRatio_CI as wRollRatio_CI, 
		wRollRatio_I as wRollRatio_I, wRollRatio_S as wRollRatio_S, 
		wWinLoss as wWinLoss, wCreditAmt as wCreditAmt 
		from @sRtnLst where wRecType='D'
		Order by wSort1, wSort2, wSort3, wInDateTime;
	END
	ELSE IF (@pSearchType = 'A')
	BEGIN
		select wRecType, wTranNo, wAgentCodeIn, wAgentCode_Display, wAgentCode, wAgentCName, wSort1, wSort2, wSort3, wCapitalAmt, wInDateTime, wYearMth, wMthOpenCnt, wTotOpenCnt, 
		wRollRatio_C as wRollRatio_C, wRollRatio_CI as wRollRatio_CI, 
		wRollRatio_I as wRollRatio_I, wRollRatio_S as wRollRatio_S, 
		wWinLoss as wWinLoss, wCreditAmt as wCreditAmt 
		from @sRtnLst 
		Order by wSort1, wSort2, wSort3, wRecType DESC, wInDateTime;
	END

	IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL 
		DROP TABLE #sAgentLst
	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran
	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl
END


GO
