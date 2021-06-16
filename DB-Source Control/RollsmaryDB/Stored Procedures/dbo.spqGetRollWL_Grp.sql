SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetRollWL_Grp]
(
	-- exec spqGetRollWL_Grp '', '10,40,50,90,16,19,21,22,60,70,18,15,23,25,26', '08/31/2012', '09/29/2012', '201209', 0, 3, 'R'
	-- exec spqGetRollWL_Grp '', '10,40,50,90,16,19,21,22,60,70,18,15,23,25,26', '08/31/2012', '09/29/2012', '201209', 0, 3, 'WL'
	@pAgentCodeIn varchar(14),	
    @pCompNo	  AS	VARCHAR(200) = NULL,    
    @pFromDate	  AS	DATETIME = NULL,
	@pToDate	  AS	DATETIME = NULL,
	@pYearMth varchar(6),
	@pRollingAmt  AS	NUMERIC(22,4),
	@pShowLevel as varchar(2),	-- 層 : 0 = 全部 (不包括下線), 1 = 大股東, 2 = 股東組, 3 = 股東 (vwLevelSet)
	@pShowType as varchar(2)	-- 'R' Rolling, 'WL' -WinLoss
)
AS
BEGIN
	SET NOCOUNT ON
	CREATE TABLE #sCompList
	(
		wCompNo Int
	);
	CREATE TABLE #sRollList 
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
        wTotRollAmt NUMERIC(22,4) default 0,
		wCashRollS NUMERIC(22,4) default 0,
		wCashRollC NUMERIC(22,4) default 0,
		wIOURoll NUMERIC(22,4) default 0,
		wCIOURoll NUMERIC(22,4) default 0,
        wRecType varchar(2),  	
    );	
    Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);
    ---------------------------------------------------------------------
    Insert into #sCompList Select item from dbo.fnSplit(@pCompNo, ',');
    Delete from #sCompList Where wCompNo is null
	---------------------------------------------------------------------
	Declare @sYear varchar(4), @sMonth varchar(2), @sBase NUMERIC(18,0)
    declare @sDefaultMainCompNo int	
    Declare @sLocationGrp varchar(15)
	Set @sYear = left(@pYearMth,4);
    Set @sMonth = substring(@pYearMth,5,2);
    Set @sBase = 10000;	
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From #sCompList))
    SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @sLocationGrp)	
    ---------------------------------------------------------------------
	if @pYearMth <> '' begin
		Insert #sTmpLevelList 
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, vs.wLevel From dbo.fnGetLevelList(null, @pYearMth, 'N', 'Y') vs			 
			Where (@pShowLevel =0 And vs.wAgentCodeIn=vs.wLvlAgentCodeIn) Or (@pShowLevel !=0 and vs.wLevel = @pShowLevel)
	end
	else begin
		Select @sYear=wYear, @sMonth=wMonth from mSettlePeriod Where wCompNo=@sDefaultMainCompNo And @pToDate between wStartDate And wEndDate 
		SET @pYearMth = @sYear + @sMonth
		Insert #sTmpLevelList 
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, vs.wLevel From dbo.fnGetLevelList(@pToDate, '', 'N', 'Y') vs
			Where (@pShowLevel =0 And vs.wAgentCodeIn=vs.wLvlAgentCodeIn) Or (@pShowLevel !=0 and vs.wLevel = @pShowLevel)
	end
	
    -- Create Detail Record
    IF @pYearMth <> '' 
    BEGIN					    
		IF (@pShowType = 'R')
		BEGIN
			Insert into #sRollList 
				Select m1.wAgentCodeIn, m1.wAgentCode, m1.wCName, m.wAgentCodeIn, m.wAgentCode, m.wCName, m1.wLineGrp,
						@pYearMth, null,
						Sum(rr.wRollRatio)/@sBase as wTotRollAmt,
						Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN rr.wRollRatio ELSE 0 END))/@sBase as wCashRollS,
						Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN rr.wRollRatio ELSE 0 END))/@sBase as wCashRollC,
						Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN rr.wRollRatio ELSE 0 END))/@sBase as wIOURoll,
						Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN rr.wRollRatio ELSE 0 END))/@sBase as wCIOURoll, 'D'	
					From #sCompList c
						inner Join eRollTranDtl rd on rd.wCompNo = c.wCompNo And rd.wYear = @sYear And rd.wMonth = @sMonth
						inner Join eRollTran t on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo
						inner join #sTmpLevelList v on v.wAgentCodeIn = t.wAgentCodeIn
						inner Join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID	
						Left Join mAgent m on m.wAgentCodeIn = v.wAgentCodeIn 
						Left Join mAgent m1 on m1.wAgentCodeIn = v.wLvlAgentCodeIn	
					Where rr.wRollRatio !=0						  	
						  And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
						  AND ISNULL(t.wShowType,'') in ('','BX','E')
						  --And rd.wPeriodCodeIn is not null And t.wAgentCodeIn is not null And rr.wReferRID is not null
						  --And ((@pShowLevel = 0 And v.wAgentCodeIn=v.wLvlAgentCodeIn) 
								--Or (@pShowLevel <=3 And v.wAgentLevel = @pShowLevel))						  
					Group by m1.wAgentCodeIn, m1.wAgentCode, m1.wCName, m.wAgentCodeIn, m.wAgentCode, m.wCName, m1.wLineGrp
				----
				--select wDnAgentCode, sum(wTotRollAmt) from #sRollList r
				--Left Join mAgent m on m.wAgentCodeIn = r.wDnAgentCode
				--Group by r.wDnAgentCode,  m.wSort1,  m.wSort2,  m.wSort3
				--Order by m.wSort1,  m.wSort2,  m.wSort3
				--return
		END	
		ELSE IF (@pShowType = 'WL')
		BEGIN
			Insert into #sRollList 
				Select m1.wAgentCodeIn, m1.wAgentCode, m1.wCName, m.wAgentCodeIn, m.wAgentCode, m.wCName, m1.wLineGrp,
						@pYearMth, null,
						Sum(w.wWinLoss)/@sBase as wTotWLAmt,
						0 as wCashRollS,
						0 as wCashRollC,
						0 as wIOURoll,
						0 as wCIOURoll, 'D'	
					From mSettlePeriod s
						inner Join #sCompList c on c.wCompNo = s.wCompNo
						inner Join eCustWinLossTran w on w.wCompNo = c.wCompNo And w.wDate between s.wStartDate And s.wEndDate
						inner Join eRollTran t on t.wCompNo=w.wCompNo And t.wTranNo=w.wRollTranNo
						inner join #sTmpLevelList v on v.wAgentCodeIn = t.wAgentCodeIn
						Left Join mAgent m on m.wAgentCodeIn = t.wAgentCodeIn
						Left Join mAgent m1 on m1.wAgentCodeIn = v.wLvlAgentCodeIn	
					Where s.wYear + s.wMonth = @pYearMth 
							And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
							AND ISNULL(t.wShowType,'') in ('','BX','E')
						  --And w.wDate between @pFromDate and @pToDate 
						  --And t.wAgentCodeIn is not null 						  
						  --And ((@pShowLevel = 0 And v.wAgentCodeIn=v.wLvlAgentCodeIn) 
								--Or (@pShowLevel <=3 And v.wAgentLevel = @pShowLevel))
						  --And (v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth))		  
				Group by m1.wAgentCodeIn, m1.wAgentCode, m1.wCName, m.wAgentCodeIn, m.wAgentCode, m.wCName, m1.wLineGrp							
		END				
    END
    ELSE    
    BEGIN
		IF (@pShowType = 'R')
		BEGIN
			Insert into #sRollList 
				Select m1.wAgentCodeIn, m1.wAgentCode, m1.wCName, m.wAgentCodeIn, m.wAgentCode, m.wCName, m1.wLineGrp,
						@pYearMth, null,
						Sum(rr.wRollRatio) as wTotRollAmt,
						Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN rr.wRollRatio ELSE 0 END))/@sBase as wCashRollS,
						Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN rr.wRollRatio ELSE 0 END))/@sBase as wCashRollC,
						Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN rr.wRollRatio ELSE 0 END))/@sBase as wIOURoll,
						Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN rr.wRollRatio ELSE 0 END))/@sBase as wCIOURoll, 'D'	
					From #sCompList c
						inner Join eRollTranDtl rd on rd.wCompNo = c.wCompNo
						inner Join eRollTran t on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo
						inner join #sTmpLevelList v on v.wAgentCodeIn = t.wAgentCodeIn
						inner Join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID
						Left Join mAgent m on m.wAgentCodeIn = t.wAgentCodeIn
						Left Join mAgent m1 on m1.wAgentCodeIn = v.wLvlAgentCodeIn	
					Where rr.wRollRatio !=0
						  And (@pFromDate is null or rd.wDate >= @pFromDate) 
						  And (@pToDate is null or rd.wDate <= @pToDate) 
						  And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
						  AND ISNULL(t.wShowType,'') in ('','BX','E')
						  --And t.wAgentCodeIn is not null And rr.wReferRID is not null	
						  --And ((@pShowLevel = 0 And v.wAgentCodeIn=v.wLvlAgentCodeIn) 
								--Or (@pShowLevel <=3 And v.wAgentLevel = @pShowLevel))
						  --And (v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth))		  
					Group by m1.wAgentCodeIn, m1.wAgentCode, m1.wCName, m.wAgentCodeIn, m.wAgentCode, m.wCName, m1.wLineGrp	
		END		
	END
	-- Create Header Record
	Insert into #sRollList 
		Select wAgentCodeIn, wAgentCode, wAgentCName, '', '', '',  
				wLineGrp, '', null, sum(wTotRollAmt), sum(wCashRollS), sum(wCashRollC),
				sum(wIOURoll), sum(wCIOURoll), 'H' From #sRollList  
		Group by wAgentCodeIn, wAgentCode, wAgentCName, wLineGrp
	---------------------------------------------------------------------
	Select r.wAgentCode, r.wAgentCName, r.wTotRollAmt, r.* from #sRollList  r
		Left Join mAgent m on m.wAgentCodeIn = r.wAgentCodeIn
		--Where wRecType = 'D' Or (wRecType = 'H' And (@pRollingAmt = 0 or wTotRollAmt >= @pRollingAmt))
		Where (wRecType = 'H' And (@pRollingAmt = 0 or wTotRollAmt >= @pRollingAmt))
			And wTotRollAmt <>0
		Order by wRecType, m.wSort1, m.wSort2, m.wSort3

	IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
		DROP TABLE #sCompList
	IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
		DROP TABLE #sRollList
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

END






GO
