SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetRollEnq_Grp]
(
	/*
		exec spqGetRollEnq_Grp '1000010180', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '08/31/2012', '09/29/2012', '201209', 0, 3, ''
		exec spqGetRollEnq_Grp '', '10,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,40,50,60,61,62,70,80,85,86,90,95,96', null, null, '201604', 0, 2, ''
		exec spqGetRollEnq_Grp '', '10,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,40,50,60,61,62,70,80,85,86,90,95,96', null, null, '201604', 0, 3, ''
		exec spqGetRollEnq_Grp '', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '01/25/2013', '01/30/2013', '201301', 0, 1, ''
	*/
	@pAgentCodeIn AS 	varchar(14) = '',	
    @pCompNo	  AS	VARCHAR(200) = NULL,    
    @pFromDate	  AS	DATETIME = NULL,
	@pToDate	  AS	DATETIME = NULL,
	@pYearMth 	  AS 	varchar(6),
	@pRollingAmt  AS	NUMERIC(22,4),
	@pShowLevel   as 	varchar(2),	-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
	@pLineGrp 	  AS 	nvarchar(10),
	@pRtnCur	  AS	VARCHAR(3) = 'HKD',
	@pLocationGrp AS 	varchar(15) = 'mac01',
	@pChipCode 	  AS 	varchar(10) = '',
	@pCurrCode	  AS 	varchar(3) = '',
	@pPlayType	  AS	VARCHAR(10) = '',
	@pCustType	  AS	VARCHAR(1) = '',
	@pChipType	  AS	VARCHAR(1) = ''
)
AS
BEGIN
	SET NOCOUNT ON
	/*
	DECLARE @sRollList Table
    (
		wRowID int IDENTITY(1,1) NOT NULL,
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCName nvarchar(30),
		wDnAgentCodeIn varchar(14),
		wDnAgentCode nvarchar(20),
		wDnAgentCName nvarchar(30),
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
        wRecType varchar(2)
    );
		Select r.* from @sRollList r
		--Left Join mAgent m WITH (NOLOCK) on m.wAgentCodeIn = r.wAgentCodeIn
		--Left Join mAgent m1 WITH (NOLOCK) on m1.wAgentCodeIn = r.wDnAgentCodeIn 
		--Where wRecType = 'D' Or (wRecType = 'H' And (@pRollingAmt = 0 or wTotRollAmt >= @pRollingAmt))
		--Order by m.wSort1, m.wSort2, m.wSort3,(CASE WHEN wRecType='H' THEN 0 ELSE 1 END),
		--		 m1.wSort1, m1.wSort2, m1.wSort3
		RETURN
	*/

	CREATE TABLE #sCompList
	(
		wCompNo INT
        
	);
	CREATE CLUSTERED INDEX idx_tmp_sCompList ON #sCompList (wCompNo) 
	Create table #sRollList
    (
		wRowID int IDENTITY(1,1) NOT NULL,
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCName nvarchar(30),
		wDnAgentCodeIn varchar(14),
		wDnAgentCode nvarchar(20),
		wDnAgentCName nvarchar(30),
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
        wRecType varchar(2)
		
    );
	CREATE CLUSTERED INDEX idx_tmp_sRollList ON #sRollList (wAgentCodeIn,wYearMth,wDate,wCurCode) 

    Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	); 
	CREATE CLUSTERED INDEX idx_tmp_sTmpLevelList ON #sTmpLevelList (wAgentCodeIn,wLvlAgentCodeIn) 
    ---------------------------------------------------------------------
    Declare @sYear varchar(4), @sMonth varchar(2)
    Declare @sYearMth varchar(6), @sDefaultMainCompNo int	
	Declare @sLocationGrp varchar(15), @sIsManilaComp varchar(1)
	Set @sYear = left(@pYearMth,4);
    Set @sMonth = substring(@pYearMth,5,2);
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From #sCompList))
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)
	SET @sIsManilaComp = (CASE WHEN (Select count(*) from dbo.fnGetManilaCompNo() Where wCompNo In (Select wCompNo From #sCompList)) >0 THEN 'Y' ELSE 'N' END)
    ---------------------------------------------------------------------
    if (@pYearMth <> '') begin
		Set @sYearMth = @pYearMth;
	end
	else begin
		Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo=@sDefaultMainCompNo And @pToDate between wStartDate And wEndDate
	end
	IF (@pFromDate is null) BEGIN SET @pFromDate = CONVERT(date, '01/01/1900') END
	IF (@pToDate is null) BEGIN SET @pToDate = CONVERT(date, '01/01/2099') END 
	---
    Insert into #sCompList Select item from dbo.fnSplit(@pCompNo, ',');
    Delete from #sCompList Where wCompNo is null
    	
	---SHR MODE
	Insert into #sTmpLevelList
	Select wAgentCodeIn, wLvlAgentCodeIn, wLevel as wLevel
	From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','',@pAgentCodeIn,@pShowLevel,'Y')
	-----------------------------------------

    -- Create Detail Record
    IF @pYearMth <> '' 
    BEGIN
		;WITH cteRoll AS (
			Select m1.wAgentCodeIn , m1.wAgentCode , m1.wCName , m.wAgentCodeIn AS wDnAgentCodeIn, m.wAgentCode AS wDnAgentCode, m.wCName AS wDnCName, m1.wLineGrp,
					@pYearMth AS wYearMth,
					 NULL AS wDate,					 
					(CASE WHEN @pChipCode='' THEN '' ELSE  t.wChipCode END)  as wChipCode,	
					(CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE  t.wCurrCode END)  as wCurrCode,													
					(CASE WHEN @pPlayType='' THEN '' ELSE  isnull(t.wPlayType,'') END)  as wPlayType,
					(CASE WHEN @pCustType='' THEN '' ELSE  isnull(t.wCustType,'N') END)  as wCustType,		
					Sum((CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ) as wTotRollAmt,
					Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wCashRollS,
					Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wCashRollC,
					Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wIOURoll,
					Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wCIOURoll
				From #sCompList c
						inner Join eRollTranDtl rd WITH (NOLOCK) on rd.wCompNo = c.wCompNo And rd.wYear = @sYear And rd.wMonth = @sMonth
						inner Join eRollTran t WITH (NOLOCK) on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo
						inner join #sTmpLevelList v on v.wAgentCodeIn = t.wAgentCodeIn
						inner Join eRollTranDtlRatio rr WITH (NOLOCK) on rr.wReferRID = rd.RowID	
						Left Join mAgent m WITH (NOLOCK) on m.wAgentCodeIn = v.wAgentCodeIn 
						Left Join mAgent m1 WITH (NOLOCK) on m1.wAgentCodeIn = v.wLvlAgentCodeIn
						inner join mCompany mc on rd.wCompNo = mc.wCompNo		               
						--inner join #sCurrList cl on cl.wCurr = rd.wCurrCode 
						--	AND cl.wToCurr = @pRtnCur
						--	AND cl.wYearMth = rd.wYear + rd.wMonth	
				Where rr.wRollRatio !=0
						And (rd.wDate >= @pFromDate) And (rd.wDate <= @pToDate)	  	  
						And (@pLineGrp = '' Or m.wLineGrp = @pLineGrp Or m.wViewGrp = @pLineGrp)
						--AND (@pChipCode = '' Or ISNULL(t.wChipCode,'') = @pChipCode)
						And (@pCurrCode = '' Or ISNULL(t.wCurrCode,'') = @pCurrCode)
						And (@pPlayType = '' Or CASE WHEN ISNULL(t.wPlayType,'') = '' THEN 'LIVE' ELSE ISNULL(t.wPlayType,'') END = @pPlayType)
						And (@pCustType = '' Or ISNULL(t.wCustType,'N') = @pCustType)
						AND (@pChipType = '' OR 
							 (@pChipType = 'A' AND ISNULL(t.wShowType,'') in ('','BX')) OR
							(@pChipType = 'B' AND ISNULL(t.wShowType,'') in ('B')))
				Group by mc.wLocationGrp,m1.wAgentCodeIn, m1.wAgentCode, m1.wCName, m.wAgentCodeIn, m.wAgentCode, m.wCName, m1.wLineGrp
						 ,t.wChipCode,t.wCurrCode,t.wPlayType,t.wCustType	
		)
        Insert into #sRollList
			Select  wAgentCodeIn, wAgentCode, wCName,wDnAgentCodeIn, wDnAgentCode, wDnCName, wLineGrp,
					wYearMth,
					null,
					wChipCode,
					wCurrCode,
					wPlayType,
					wCustType,
					Sum(wTotRollAmt) as wTotRollAmt,
					Sum(wCashRollS) as wCashRollS,
					Sum(wCashRollC) as wCashRollC,
					Sum(wIOURoll) as wIOURoll,
					Sum(wCIOURoll) as wCIOURoll, 'D'	
				From cteRoll t
				Group by wAgentCodeIn, wAgentCode, wCName,wDnAgentCodeIn, wDnAgentCode, wDnCName, wLineGrp,wYearMth
						,wChipCode,wCurrCode,wPlayType,wCustType
    END
    ELSE    
    BEGIN
		;WITH cteRoll AS (
			Select m1.wAgentCodeIn , m1.wAgentCode , m1.wCName , m.wAgentCodeIn AS wDnAgentCodeIn, m.wAgentCode AS wDnAgentCode, m.wCName AS wDNCName, m1.wLineGrp,
					@pYearMth AS wYearMth, 
					null,					
					(CASE WHEN @pChipCode='' THEN '' ELSE  t.wChipCode END)  as wChipCode,
					(CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE  t.wCurrCode END)  as wCurrCode,
					(CASE WHEN @pPlayType='' THEN '' ELSE  isnull(t.wPlayType,'') END)  as wPlayType,
					(CASE WHEN @pCustType='' THEN '' ELSE  isnull(t.wCustType,'N') END)  as wCustType,	
					Sum((CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ) as wTotRollAmt,
					Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wCashRollS,
					Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wCashRollC,
					Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wIOURoll,
					Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wCIOURoll
				From #sCompList c
						--inner join TmpRollTranDtl rd on rd.wCompNo=c.wCompNo
						inner join eRollTranDtl rd WITH (NOLOCK) on rd.wCompNo=c.wCompNo
						inner Join eRollTran t WITH (NOLOCK) on t.wCompNo=c.wCompNo And t.wTranNo=rd.wTranNo									
						inner join #sTmpLevelList v on v.wAgentCodeIn = t.wAgentCodeIn
						inner Join eRollTranDtlRatio rr WITH (NOLOCK) on rr.wReferRID = rd.RowID						
						Left Join mAgent m WITH (NOLOCK) on m.wAgentCodeIn = t.wAgentCodeIn
						Left Join mAgent m1 WITH (NOLOCK) on m1.wAgentCodeIn = v.wLvlAgentCodeIn
						inner join mCompany mc on rd.wCompNo = mc.wCompNo
		               
						--inner join #sCurrList cl on cl.wCurr = rd.wCurrCode 
						--	AND cl.wToCurr = @pRtnCur
						--	AND cl.wYearMth = rd.wYear + rd.wMonth		
				Where rr.wRollRatio !=0 
					  And (rd.wDate >= @pFromDate) And (rd.wDate <= @pToDate)	  	  
					  And (@pLineGrp = '' Or m.wLineGrp = @pLineGrp Or m.wViewGrp = @pLineGrp)
					--  And (@pChipCode = '' Or ISNULL(t.wChipCode,'') = @pChipCode)
					  And (@pCurrCode = '' Or ISNULL(t.wCurrCode,'') = @pCurrCode)
					  And (@pPlayType = '' Or CASE WHEN ISNULL(t.wPlayType,'') = '' THEN 'LIVE' ELSE ISNULL(t.wPlayType,'') END = @pPlayType)
					  And (@pCustType = '' Or ISNULL(t.wCustType,'N') = @pCustType)
					  AND (@pChipType = '' OR 
							 (@pChipType = 'A' AND ISNULL(t.wShowType,'') in ('','BX')) OR
							(@pChipType = 'B' AND ISNULL(t.wShowType,'') in ('B')))
				Group by mc.wLocationGrp,m1.wAgentCodeIn, m1.wAgentCode, m1.wCName, m.wAgentCodeIn, m.wAgentCode, m.wCName, m1.wLineGrp
						,t.wChipCode,t.wCurrCode,t.wPlayType,t.wCustType
		)
		Insert into #sRollList
			Select  wAgentCodeIn, wAgentCode, wCName,wDnAgentCodeIn, wDnAgentCode, wDnCName, wLineGrp,
			wYearMth,
				null,
			wChipCode,
			wCurrCode,
			wPlayType,
			wCustType,
			Sum(wTotRollAmt) as wTotRollAmt,
			Sum(wCashRollS) as wCashRollS,
			Sum(wCashRollC) as wCashRollC,
			Sum(wIOURoll) as wIOURoll,
			Sum(wCIOURoll) as wCIOURoll, 'D'	
		From cteRoll t
		Group by wAgentCodeIn, wAgentCode, wCName,wDnAgentCodeIn, wDnAgentCode, wDnCName, wLineGrp,wYearMth
				,wChipCode,wCurrCode,wPlayType,wCustType
	END

	-- Create Header Record
	Insert into #sRollList
		Select wAgentCodeIn, wAgentCode, wAgentCName, '', '', '',  
				wLineGrp, '', null, wChipCode, wCurCode, wPlayType, wCustType, 
				sum(wTotRollAmt), sum(wCashRollS), sum(wCashRollC),
				sum(wIOURoll), sum(wCIOURoll), 'H' From #sRollList 
		Group by wAgentCodeIn, wAgentCode, wAgentCName, wLineGrp,wChipCode,wCurCode,wPlayType,wCustType
	---------------------------------------------------------------------
	Select r.* from #sRollList r
		Left Join mAgent m WITH (NOLOCK) on m.wAgentCodeIn = r.wAgentCodeIn
		Left Join mAgent m1 WITH (NOLOCK) on m1.wAgentCodeIn = r.wDnAgentCodeIn 
		Where wRecType = 'D' Or (wRecType = 'H' And (@pRollingAmt = 0 or wTotRollAmt >= @pRollingAmt))
		Order by m.wSort1, m.wSort2, m.wSort3,(CASE WHEN wRecType='H' THEN 0 ELSE 1 END),
				 m1.wSort1, m1.wSort2, m1.wSort3
	
spExit:	
	IF OBJECT_ID('tempdb..#sCurrListTemp') IS NOT NULL
		DROP TABLE #sCurrListTemp
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList
	IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
		DROP TABLE #sCompList
	IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
		DROP TABLE #sRollList
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
END



GO
