SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[spqGetRptOperateCapitalByMonthly2]
(
    /*
		exec [test].[spqGetRptOperateCapitalByMonthly2] '', '201312', '2013-11-30', '2013-12-18' 
	*/
    @pAgentCodeIn varchar(20),
	@pYearMth nvarchar(6),	
	@pFromDate datetime = null,
	@pToDate datetime = null
)
AS
BEGIN
	SET NOCOUNT ON
	
	Create Table #sShareHolderLst (	   
	   wSort int,
	   wIntroducerCode_Display nvarchar(30) NOT NULL, 
	   wIntroducerCodeIn varchar(18) NOT NULL, 
	   wIntroducerCName nvarchar(1000) NULL DEFAULT '',
	   wTelSMS nvarchar(1000) NULL DEFAULT '',
	   wRemark nvarchar(1000) NULL DEFAULT '',
	   wShare numeric(18,4)
	)
	Create table #sOperateList
	(	
		wOperateTranRID			bigint,
		wStartDate				datetime,
		wEndDate				datetime,
		wIntroducer				nvarchar(18),
		wExternalAgentCodeName  nvarchar(100),
		wCapitalCurrCode		nvarchar(5),
		wShowFxRate				NUMERIC(18, 4),
		wCapitalFxRate			NUMERIC(18, 4),
		wCapitalFxRateDiv		NUMERIC(18, 4),
		wCustFxRate				NUMERIC(18, 4),
		wCustFxRateDiv			NUMERIC(18, 4),
		wGameSite				nvarchar(30),
		wGameSiteName			nvarchar(30),
        wCapital				numeric(18, 4) default 0,
        wRolling				numeric(18, 4) default 0,
        wWinLoss				numeric(18, 4) default 0,	
		wRatio					numeric(18, 4) default 0,
		wCustCommRate			numeric(18, 4) default 0
	);
    Create table #sWinLossList
    (
		--RowID					bigint,
		wSort					int,
		wRptType				char(1),
		wOperateTranRID			bigint,
		wType					nvarchar(30),
		wRefNo					nvarchar(20),
		wStartDate				datetime,
		wEndDate				datetime,		
		wIntroducerCodeIn			varchar(18),
		wIntroducerCode_Display		nvarchar(30),
		wIntroducerCName			nvarchar(30),
		wShare					numeric(18,4),
		wIntroducerRemark		nvarchar(1000) NULL DEFAULT '',		
		wAgentCodeIn			varchar(18),
		wAgentCode_Display		nvarchar(30),
		wAgentCName				nvarchar(100),
		wCustCName				nvarchar(30),
		wCapitalCurrCode		nvarchar(5),
        wCapitalCurrCName		nvarchar(20),
		wFxRate					NUMERIC(18, 4),
        wRatio					numeric(18, 4) default 0,
        wGameSite				nvarchar(30),
		wGameSiteName			nvarchar(30),
		wCapital				numeric(18, 4) default 0,
        wRolling				numeric(18, 4) default 0,
        wWinLoss				numeric(18, 4) default 0,
		wRealWinLossHKD			numeric(18, 4) default 0,
		wRollingRate			numeric(18, 4) default 0,
		wRealWinLossHKD_Daily	numeric(18, 4) default 0,
		wRollingRate_Daily		numeric(18, 4) default 0,
		wCommRate				numeric(18, 4) default 0		
    );
	----
	SET @pFromDate = convert(date, @pFromDate);
	SET @pToDate = convert(date, @pToDate);
	-----------------------------------------------------------------------------------
	declare @sStartDate datetime;
	declare @sEndDate   datetime;
	declare @rate int;
	declare @shareRate int;
	declare @sMainCompNo int;
	set @rate = 10000;
	set @shareRate = 10000000 * 10;
	-----------------------------------------------------------------------------------
	Select @sMainCompNo = wCompNo From mCompany where wMain =1;
	IF (@pFromDate is not null or @pToDate is not null) BEGIN
		SET @sStartDate = convert(date, @pFromDate);
		SET @sEndDate = convert(date, @pToDate);
	END
	ELSE BEGIN
		Select top 1 @sStartDate = wStartDate, @sEndDate = wEndDate 
			From mSettlePeriod where wCompNo = @sMainCompNo And substring(wPeriodCodeIn,4,6)= @pYearMth
	END	
	-----------------------------------------------------------------------------------
	--- Add Share List
	insert into #sShareHolderLst
		SELECT 1, mg.wAgentCode_Display, e.wAgentCodeIn, mg.wCName, e.wTelSMS, e.wRemark, (wShare * @shareRate) as wShare 
	    FROM mOperateCompDtl e
			INNER JOIN mOperateComp oc on oc.RowID = e.wOperateCompRID And oc.wMain = 1
			LEFT JOIN mAgent mg on mg.wAgentCodeIn = e.wAgentCodeIn
		WHERE isnull(e.wAgentCodeIn,'') <> ''
				And (convert(date,e.wTerminatedDatetime) >= @sStartDate or  e.wTerminatedDatetime IS NULL)
				And (@pAgentCodeIn = '' OR e.wAgentCodeIn = @pAgentCodeIn)
	--- Add Other Introducer Not at ShareList
	insert into #sShareHolderLst
		SELECT 2, mg.wAgentCode_Display, d.wIntroducer, mg.wCName, '', '', 0 as wShare 
	    FROM eOperateTranDtl d 
			INNER JOIN eOperateTranComp tc on tc.wOperateTranRID = d.RowID
			LEFT JOIN mOperateComp c on c.RowID = tc.wOperateCompRID And c.wMain =1
			LEFT JOIN mAgent mg on mg.wAgentCodeIn = d.wIntroducer
		WHERE (@pAgentCodeIn = '' OR d.wIntroducer = @pAgentCodeIn)
			And d.wStatusOperate = '11' And d.wIntroducer Not In (Select s.wIntroducerCodeIn From #sShareHolderLst s)
		Group by mg.wAgentCode_Display, d.wIntroducer, mg.wCName

 --select * from #sShareHolderLst;return;
	-----------------------------------------------------------------------------------
	/* 	OperateTran wStatus: 設定中，未開場, 2: 在場, 3: 離場, 	4: 結算	
		OperateTranDtl wOperateStatus: 1 設定中, 2 要求開場, 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場, 9 已取消, 10 已離場	 */	
	;WITH cteMainCompTran AS (
    	SELECT
        	DISTINCT otc.wOperateTranRID, oc.RowID AS wOperateCompRID
        FROM
        	eOperateTranComp otc
        INNER JOIN
        	mOperateComp oc ON otc.wOperateCompRID = oc.RowID
        WHERE
        	oc.wMain = 1
	)
	, cteOperate as (
		Select p.RowID as wOperateTranRID, p.wStartDate, p.wEndDate, p.wIntroducer, pd.wExternalAgentCodeName, pd.wCapitalCurrCode,
				dbo.fnCalcFxRate(pd.wCapitalFxRate, pd.wCapitalFxRateDiv, pd.wCustFxRate, pd.wCustFxRateDiv) as wShowFxRate,
				pd.wCapitalFxRate, pd.wCapitalFxRateDiv, pd.wCustFxRate, pd.wCustFxRateDiv,
				pd.wGameSite, l.wTitle as wGameSiteName, pde.wCapital, pd.wMutiplyPercentage as wRatio, pd.wCommRate
			From eOperateTran p
				inner join cteMainCompTran mc on mc.wOperateTranRID = p.RowID
				Left Join eOperateTranDtl pd on pd.wOperateTranRID = p.RowID And pd.wSeqNo = 1				-- first Tran
				Left Join eOperateTranDtl pde on pde.wOperateTranRID = p.RowID And pde.wSeqNo = p.wLastSeqNo	-- first Tran
				LEFT JOIN (Select * from  mLookUp l WHERE l.wType = 'OPERATESITE') l ON pd.wGameSite = l.wCode
			Where (@pAgentCodeIn = '' OR p.wIntroducer = @pAgentCodeIn)
				And (p.wStatus = '4' And p.wEndDate BETWEEN @sStartDate AND @sEndDate)
	)
	INSERT INTO #sOperateList
		SELECT t.wOperateTranRID, t.wStartDate, t.wEndDate, t.wIntroducer, max(t.wExternalAgentCodeName), t.wCapitalCurrCode, t.wShowFxRate, 
				t.wCapitalFxRate, t.wCapitalFxRateDiv, t.wCustFxRate, t.wCustFxRateDiv,
				t.wGameSite, t.wGameSiteName, max(isnull(t.wCapital,0)), SUM(td.wRolling), SUM(td.wWinLoss), max(t.wRatio), max(t.wCommRate)
			FROM cteOperate t
				Left Join eOperateTranDtl td on td.wOperateTranRID = t.wOperateTranRID
			Where 
				td.wStatusOperate = '11'  -- 已結算
			GROUP BY t.wOperateTranRID, t.wStartDate, t.wEndDate, t.wIntroducer, t.wCapitalCurrCode, t.wShowFxRate, 
				t.wCapitalFxRate, t.wCapitalFxRateDiv, t.wCustFxRate, t.wCustFxRateDiv, t.wGameSite, t.wGameSiteName
--Select * from #sOperateList;return;
	--------------------------------------------------------------------------------
	-- Customer Win/Loss
	INSERT INTO #sWinLossList
		SELECT
			sh.wSort, 'D', 
			tmp.wOperateTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, isnull(tmp.wEndDate, tmp.wStartDate),
			sh.wIntroducerCodeIn, sh.wIntroducerCode_Display, sh.wIntroducerCName, sh.wShare, sh.wRemark, t.wAgentCodeIn, a1.wAgentCode_Display, 
			(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, mc.wCustCName, 
			tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wShowFxRate, tmp.wRatio, tmp.wGameSite, tmp.wGameSiteName,
			tmp.wCapital, tmp.wRolling, tmp.wWinLoss, 
			isnull((tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD),0) as wRealWinLossHKD, 
			round((tmp.wRolling * (dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
								dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) 
								* tmp.wRatio/100),0) as wRollingRate,
			------
			isnull((CASE WHEN tmp.wEndDate = @sEndDate THEN (tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD) ELSE 0 END),0) as wRealWinLossHKD_Daily, 
			round((CASE WHEN tmp.wEndDate = @sEndDate THEN (tmp.wRolling * (dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
								dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) 
								* tmp.wRatio/100) ELSE 0 END),0) as wRollingRate,  
			------
			tmp.wCustCommRate 
		FROM #sShareHolderLst sh
			Left Join #sOperateList tmp on tmp.wIntroducer = sh.wIntroducerCodeIn
			Left Join eOperateTran t ON t.RowID = tmp.wOperateTranRID 
			Left Join eOperateTranSettle tsc ON tsc.wOperateTranRID = t.RowID And tsc.wType = 'CUST'				
			Left JOIN mAgent a ON a.wAgentCodeIn = t.wIntroducer
			Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
			LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
			Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
-- Select Sum(wRealWinLossHKD) from #sWinLossList
-- Select * from #sWinLossList;return;	
	---------------------------------------------------------------------------------------------------
	Insert into #sWinLossList (wSort, wRptType, wIntroducerCodeIn, wIntroducerCode_Display, wIntroducerCName, wShare)
		select distinct Max(wSort), 'B', m.wIntroducerCodeIn, m.wIntroducerCode_Display, isnull(m.wIntroducerCName,''), max(wShare)
			from #sWinLossList m 
			where wRptType = 'D'			
			GROUP BY wIntroducerCodeIn, wIntroducerCode_Display, wIntroducerCName
	-----------------------------------------------------------------------------------------------------
	INSERT INTO #sWinLossList (wSort, wRptType, wIntroducerCodeIn, wIntroducerCode_Display, wIntroducerCName, wShare, wIntroducerRemark, wRealWinLossHKD, wCapital, 
						wRolling, wWinLoss, wRollingRate, wRealWinLossHKD_Daily, wRollingRate_Daily)
		SELECT Max(wSort), 'S', m.wIntroducerCodeIn, m.wIntroducerCode_Display, isnull(m.wIntroducerCName,''), max(wShare), max(wIntroducerRemark),
				SUM(m.wRealWinLossHKD), SUM(tmp.wCapital), SUM(tmp.wRolling), SUM(tmp.wWinLoss), sum(m.wRollingRate),
				SUM(m.wRealWinLossHKD_Daily), SUM(m.wRollingRate_Daily)
			FROM #sWinLossList m 
			Left JOIN #sOperateList tmp ON m.wOperateTranRID = tmp.wOperateTranRID
			GROUP BY wIntroducerCodeIn, wIntroducerCode_Display, wIntroducerCName
	-----------------------------------------------------------------------------------------------------
	--INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wRealWinLossHKD, wCapital, wRolling, wWinLoss, wRollingRate)
	--	SELECT 'Z', 'Z', SUM(m.wRealWinLossHKD), SUM(m.wCapital), SUM(m.wRolling), SUM(m.wWinLoss), sum(m.wRollingRate)
	--		FROM #sWinLossList m 
	--		Where wRptType ='D'
	
	-------------------------------------------------------------------------------
	SELECT (case WHEN wSort=1 THEN '股東' ELSE '' END), m.wAgentCode, m.wAgentCode_Old,
			wIntroducerCode_Display, wIntroducerCName, wShare/10/10000, wShare/10000, wRollingRate/10000, wRealWinLossHKD /10000,
			wRollingRate_Daily/10000, wRealWinLossHKD_Daily /10000
		From #sWinLossList w
		inner join magent m on m.wAgentCodeIn=w.wIntroducerCodeIn
		Where wRptType='S' 
		ORDER BY wSort, m.wSort1, m.wSort2, m.wSort3, wRptType, wEndDate, wRefNo 
	
/* FOR edmx */
/*
	Declare @sAfterRtnList Table
	(
		wRptType				char(1),
		wOperateTranRID			bigint,
		wType					nvarchar(30),
		wRefNo					nvarchar(20),
		wStartDate				datetime,
		wEndDate				datetime,		
		wIntroducerCodeIn			varchar(18),
		wIntroducerCode_Display		nvarchar(30),
		wIntroducerCName			nvarchar(30),
		wShare					numeric(18,4),
		wIntroducerRemark		nvarchar(1000) NULL DEFAULT '',		
		wAgentCodeIn			varchar(18),
		wAgentCode_Display		nvarchar(30),
		wAgentCName				nvarchar(100),
		wCustCName				nvarchar(30),
		wCapitalCurrCode		nvarchar(5),
        wCapitalCurrCName		nvarchar(20),
		wFxRate					NUMERIC(18, 4),
        wRatio					numeric(18, 4) default 0,
        wGameSite				nvarchar(30),
		wGameSiteName			nvarchar(30),
		wCapital				numeric(18, 4) default 0,
        wRolling				numeric(18, 4) default 0,
        wWinLoss				numeric(18, 4) default 0,
		wRealWinLossHKD			numeric(18, 4) default 0,
		wRollingRate			numeric(18, 4) default 0,
		wCommRate				numeric(18, 4) default 0		
);
SELECT * from @sAfterRtnList;
*/
	
	IF OBJECT_ID('tempdb..#sShareHolderLst') IS NOT NULL
		DROP TABLE #sShareHolderLst
	IF OBJECT_ID('tempdb..#sOperateList') IS NOT NULL
		DROP TABLE #sOperateList
	IF OBJECT_ID('tempdb..#sWinLossList') IS NOT NULL
		DROP TABLE #sWinLossList
END



GO
