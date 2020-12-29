----------------------------------------------------------------------------------------------------------------
/* 
	1. 轉碼查詢 -> 列印 (wRecType == "H")
	2.  轉碼查詢 -> 列印轉碼細數表 (wRecType == "D")
*/

CREATE PROCEDURE [spq].[GetRollEnq]
(
	/*轉碼查詢*/
	/*
		exec spqGetRollEnq '', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '04/01/2014', '04/30/2014', '', 0, '', '', 'mac01', ''
		exec spqGetRollEnq '', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '', '', '201404', 0, '', '', 'mac01', ''
	*/
	@pAgentCodeIn AS 	varchar(14) = '',	
    @pCompNo	  AS	VARCHAR(200) = NULL,    
    @pFromDate	  AS	DATETIME = NULL,
	@pToDate	  AS	DATETIME = NULL,
	@pYearMth 	  AS 	varchar(6),
	@pRollingAmt  AS	NUMERIC(22,4) = 0,
	@pLineGrp 	  AS 	nvarchar(10) = '',
	@pRtnCur	  AS	VARCHAR(3) = 'HKD',
	@pLocationGrp AS 	varchar(15) = 'mac01',
	@pChipCode 	  AS 	varchar(10) = '',
	@pCurrCode 	  AS 	varchar(3) = '',
	@pPlayType	  AS	VARCHAR(10) = '',
	@pCustType	  AS	VARCHAR(1) = '',
	@pChipType	  AS	VARCHAR(1) = ''
)
AS
BEGIN
	SET NOCOUNT ON
	--SET TRANSACTION ISOLATION LEVEL Read uncommitted  	

	DECLARE @sCompList TABLE
	(
		wCompNo Int
	);

		DECLARE @sRollList table
    (
		wRowID int IDENTITY(1,1) NOT NULL,
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCName nvarchar(30),
		wLineGrp nvarchar(10),
		wYearMth varchar(6),
		wDate datetime,		
		wChipCode varchar(10),
		wCurCode varchar(3),
		wPlayType varchar(10),
		wCustType varchar(1),
        wTotRollAmt NUMERIC(22,4) default 0,
		wCashRollS NUMERIC(22,4) default 0,
		wCashRollC NUMERIC(22,4) default 0,
		wIOURoll NUMERIC(22,4) default 0,
		wCIOURoll NUMERIC(22,4) default 0,
		wMIOURoll NUMERIC(22,4) DEFAULT 0,
        wRecType varchar(2)
    );
		
		----dbml
		--Select r.wRowID, r.wAgentCodeIn, m.wAgentCode, m.wCName as wAgentCName, m.wLineGrp, r.wYearMth,
		--r.wDate, r.wCurCode,r.wTotRollAmt, r.wCashRollS, r.wCashRollC, r.wIOURoll, r.wCIOURoll,r.wMIOURoll, wRecType, m.wAgentCode_Display
		--from @sRollList r
		--Left Join mAgent m  WITH (NOLOCK) on m.wAgentCodeIn = r.wAgentCodeIn
		--Where wRecType = 'D' Or (wRecType = 'H' And (@pRollingAmt = 0 or wTotRollAmt >= @pRollingAmt))
		--Order by m.wCurAgentCode, Cast(m.wCurAgentCodeIn as int), m.wAgentCode
		--RETURN
		
    --DECLARE @sRollListTwo TABLE  
	--@sRollList已经存在，所以用@sRollListTwo
	Create table #sRollList
    (
		wRowID int IDENTITY(1,1) NOT NULL,
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCName nvarchar(30),
		wLineGrp nvarchar(10),
		wYearMth varchar(6),
		wDate datetime,		
		wChipCode varchar(10),
		wCurCode varchar(3),
		wPlayType varchar(10),
		wCustType varchar(1),
        wTotRollAmt NUMERIC(22,4) default 0,
		wCashRollS NUMERIC(22,4) default 0,
		wCashRollC NUMERIC(22,4) default 0,
		wIOURoll NUMERIC(22,4) default 0,
		wCIOURoll NUMERIC(22,4) default 0,
		wMIOURoll NUMERIC(22,4) default 0,
        wRecType varchar(2)
    );

    ---------------------------------------------------------------------
    Declare @sYear varchar(4), @sMonth varchar(2)
    Set @sYear = left(@pYearMth,4);
    Set @sMonth = substring(@pYearMth,5,2);
    ---------------------------------------------------------------------
    Insert into @sCompList Select item from dbo.fnSplit(@pCompNo, ',');
    Delete from @sCompList Where wCompNo is null
    -- Create Detail Record
	if @pYearMth <> '' begin 
		;with RollSum as (
			Select rt.wAgentCodeIn, rd.wCompNo, rd.wDate, rd.wYear, rd.wMonth, 
				(CASE WHEN @pChipCode='' THEN '' ELSE  rt.wChipCode END)  as wChipCode,	
				(CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE  rt.wCurrCode END)  as wCurrCode,													
				(CASE WHEN @pPlayType='' THEN '' ELSE  isnull(rt.wPlayType,'') END)  as wPlayType,
				(CASE WHEN @pCustType='' THEN '' ELSE  isnull(rt.wCustType,'N') END)  as wCustType,
				Sum((CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ) as wTotRollAmt,
				Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wCashRollS,
				Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END)  ELSE 0 END)) as wCashRollC,
				Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END)  ELSE 0 END)) as wIOURoll,
				Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END)  ELSE 0 END)) as wCIOURoll,
				Sum((CASE WHEN rr.wRollTypeCode In ('MI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END)  ELSE 0 END)) as wMIOURoll
			From eRollTranDtl rd  WITH (NOLOCK)
				inner Join eRollTranDtlRatio rr  WITH (NOLOCK) on rd.RowID = rr.wReferRid
				inner Join eRollTran rt  WITH (NOLOCK) on rt.wTranNo = rd.wTranNo
				inner join mAgent a WITH (NOLOCK) on a.wAgentCodeIn = rd.wAgentCodeIn
				inner Join (Select * From mCompany Where wCompNo In (Select wCompNo From @sCompList)) AS mc on mc.wCompNo = rd.wCompNo

			Where
				(@pLineGrp = '' Or a.wLineGrp = @pLineGrp Or a.wViewGrp = @pLineGrp)
				AND (@pChipType = '' OR 
							 (@pChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX')) OR
							(@pChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BG')))
				AND mc.wCompNo is not null 
				AND rd.wYear = @sYear And rd.wMonth = @sMonth
				AND (@pAgentCodeIn = '' or rt.wAgentCodeIn = @pAgentCodeIn)
				And (@pChipCode = '' Or ISNULL(rt.wChipCode,'') = @pChipCode)
				And (@pCurrCode = '' Or ISNULL(rt.wCurrCode,'') = @pCurrCode)
				And (@pPlayType = '' Or CASE WHEN ISNULL(rt.wPlayType,'') = '' THEN 'LIVE' ELSE ISNULL(rt.wPlayType,'') END = @pPlayType)
				And (@pCustType = '' Or ISNULL(rt.wCustType,'N') = @pCustType)
			Group by rt.wAgentCodeIn, rd.wCompNo, rd.wDate , rd.wYear, rd.wMonth,rt.wCurrCode,mc.wLocationGrp
					,rt.wChipCode,rt.wCurrCode,rt.wPlayType,rt.wCustType
		 )
		Insert into #sRollList
			Select rs.wAgentCodeIn, '' as wAgentCode, '' as wCName, '' as wLineGrp, @pYearMth, rs.wDate,
				rs.wChipCode,
				rs.wCurrCode,
				rs.wPlayType,
				rs.wCustType,
				Sum(wTotRollAmt),
				Sum(wCashRollS),
				Sum(wCashRollC),
				Sum(wIOURoll),
				Sum(wCIOURoll),
				SUM(wMIOURoll), 'D'	
			From RollSum rs
			--	inner Join @sCompList c on c.wCompNo = rs.wCompNo		
			--Where c.wCompNo is not null and rs.wYear = @sYear And rs.wMonth = @sMonth and
			--  (@pAgentCodeIn = '' or rs.wAgentCodeIn = @pAgentCodeIn)
			Group by rs.wAgentCodeIn, rs.wDate,rs.wCurrCode,rs.wChipCode,rs.wCurrCode,rs.wPlayType,rs.wCustType
	end
	else begin
		;with RollSum as (
			Select rt.wAgentCodeIn, rd.wCompNo, rd.wDate,
				(CASE WHEN @pChipCode='' THEN '' ELSE  rt.wChipCode END)  as wChipCode,
				(CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE  rt.wCurrCode END)  as wCurrCode,
				(CASE WHEN @pPlayType='' THEN '' ELSE  isnull(rt.wPlayType,'') END)  as wPlayType,
				(CASE WHEN @pCustType='' THEN '' ELSE  isnull(rt.wCustType,'N') END)  as wCustType,	
				Sum((CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ) as wTotRollAmt,
				Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wCashRollS,
				Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END)  ELSE 0 END)) as wCashRollC,
				Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END)  ELSE 0 END)) as wIOURoll,
				Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END)  ELSE 0 END)) as wCIOURoll,
				Sum((CASE WHEN rr.wRollTypeCode In ('MI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END)  ELSE 0 END)) as wMIOURoll
			From eRollTranDtl rd WITH (NOLOCK)
				inner Join eRollTranDtlRatio rr  WITH (NOLOCK) on rd.RowID = rr.wReferRid
				inner Join eRollTran rt  WITH (NOLOCK) on rt.wTranNo = rd.wTranNo
				inner join mAgent a WITH (NOLOCK) on a.wAgentCodeIn = rd.wAgentCodeIn
				inner Join (Select * From mCompany Where wCompNo In (Select wCompNo From @sCompList)) AS mc on mc.wCompNo = rd.wCompNo

			Where
				(@pLineGrp = '' Or a.wLineGrp = @pLineGrp Or a.wViewGrp = @pLineGrp)
				AND (@pChipType = '' OR 
							 (@pChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX')) OR
							(@pChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B')))
				AND (@pFromDate is null or rd.wDate >= @pFromDate) 
				And (@pToDate is null or rd.wDate <= @pToDate) 
				And (@pAgentCodeIn = '' or rt.wAgentCodeIn = @pAgentCodeIn)
				And (@pChipCode = '' Or ISNULL(rt.wChipCode,'') = @pChipCode)
				And (@pCurrCode = '' Or ISNULL(rt.wCurrCode,'') = @pCurrCode)
				And (@pPlayType = '' Or CASE WHEN ISNULL(rt.wPlayType,'') = '' THEN 'LIVE' ELSE ISNULL(rt.wPlayType,'') END = @pPlayType)
				And (@pCustType = '' Or ISNULL(rt.wCustType,'N') = @pCustType)
			Group by rt.wAgentCodeIn, rd.wCompNo, rd.wDate,rt.wCurrCode,mc.wLocationGrp
					,rt.wChipCode,rt.wCurrCode,rt.wPlayType,rt.wCustType
		 )
		Insert into #sRollList
			Select rs.wAgentCodeIn, '' as wAgentCode, '' as wCName, '' as wLineGrp, @pYearMth, rs.wDate,
				rs.wChipCode,
				rs.wCurrCode,
				rs.wPlayType,
				rs.wCustType,
				Sum(wTotRollAmt),
				Sum(wCashRollS),
				Sum(wCashRollC),
				Sum(wIOURoll),
				Sum(wCIOURoll),
				SUM(wMIOURoll), 'D'	
			From RollSum rs 
			--	inner Join @sCompList c on c.wCompNo = rs.wCompNo		
			--Where (@pFromDate is null or rs.wDate >= @pFromDate) And
			--	(@pToDate is null or rs.wDate <= @pToDate) And
			--	(@pAgentCodeIn = '' or rs.wAgentCodeIn = @pAgentCodeIn)
			Group by rs.wAgentCodeIn, rs.wDate,rs.wCurrCode,rs.wChipCode,rs.wCurrCode,rs.wPlayType,rs.wCustType
	end
	-- Create Header Record
	Insert into #sRollList
		Select wAgentCodeIn, '' as wAgentCode, '' as wAgentCName,  '' as wLineGrp, '', null, 
			   wChipCode, wCurCode, wPlayType, wCustType, 
			   sum(wTotRollAmt), sum(wCashRollS), sum(wCashRollC),
			   sum(wIOURoll), sum(wCIOURoll),SUM(wMIOURoll), 'H'
		From #sRollList 
		Group by wAgentCodeIn,wCurCode,wChipCode,wCurCode,wPlayType,wCustType

	---------------------------------------------------------------------
	Select r.wRowID, r.wAgentCodeIn, m.wAgentCode, m.wCName as wAgentCName, m.wLineGrp, r.wYearMth,
			r.wDate, r.wCurCode,r.wTotRollAmt, r.wCashRollS, r.wCashRollC, r.wIOURoll, r.wCIOURoll,r.wMIOURoll, wRecType ,wAgentCode_Display
		from #sRollList r
		Left Join mAgent m  WITH (NOLOCK) on m.wAgentCodeIn = r.wAgentCodeIn
		Where wRecType = 'D' Or (wRecType = 'H' And (@pRollingAmt = 0 or wTotRollAmt >= @pRollingAmt))
		Order by m.wCurAgentCode, Cast(m.wCurAgentCodeIn as int), m.wAgentCode

	--drop table #sRollList 

	IF OBJECT_ID('tempdb..#sCurrListTemp') IS NOT NULL
		DROP TABLE #sCurrListTemp
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList
	IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
		DROP TABLE #sCompList
	IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
		DROP TABLE #sRollList
	IF OBJECT_ID('tempdb..#tmpLocation') IS NOT NULL
		DROP TABLE #tmpLocation


END