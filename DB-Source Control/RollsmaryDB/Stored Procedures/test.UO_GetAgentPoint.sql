SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [test].[UO_GetAgentPoint]
(	
	/*
	Uo Apps 2015, 
	1.10   Get Agent Point Summary (積分概況)
	*/

	-- exec  [test].[UO_GetAgentPoint] '1000010180', '201608'
	
	@pAgentCodeIn		varchar(14),
	@pYearMth			varchar(6)
)
AS
BEGIN
	SET NOCOUNT ON
	--FOR DBML
	/*
	declare  @sRtnLst as TABLE
	(   	
		wCurrCode				VARCHAR(3),							-- 貨幣					
		wShareNetPoint			numeric(18,4) default(0),
		wSharePoint				numeric(18,4) default(0),
		wShareCurrentExp		numeric(18,4) default(0),
		wShareBFExp				numeric(18,4) default(0),
		wNonShareNetPoint		numeric(18,4) default(0),
		wNonSharePoint			numeric(18,4) default(0),
		wNonShareCurrentExp		numeric(18,4) default(0),
		wNonShareBFExp			numeric(18,4) default(0)
    );
	select * from @sRtnLst
	return
	*/
	create table #sCurMthLst
	(
    	
		wCompNo					INT,
		wCompCName				nvarchar(30),	
		wAgentCodeIn			varchar(14),
		wAgentCode				nvarchar(20),
		wAgentCName				nvarchar(30),			
		wCurrCode				VARCHAR(3),							-- 貨幣
		wDrinkAmt				numeric(18,4),
		wRollAmt				numeric(18,4),
		wExpAmt					numeric(18,4),
		wDrinkGrp				int null
    );
	
	create table  #sBFTranLst 
	(
    	wAgentCodeIn			VARCHAR(14),						-- 戶口
		wCompNo					INT,
		wCompCName				nvarchar(30),
		wYearMth				varchar(6),				
		wCurrCode				VARCHAR(3),							-- 貨幣		
		wBal					numeric(18,4),
		wExpirePeriod			varchar(6),
		wItemType				varchar(10),
		wDrinkGrp				INT,
		wExpireType				varchar(10)
    );

	create table  #sTranLst 
	(    	
		wCurrCode				VARCHAR(3),							-- 貨幣					
		wShareNetPoint			numeric(18,4) default(0),
		wSharePoint				numeric(18,4) default(0),
		wShareCurrentExp		numeric(18,4) default(0),
		wShareBFExp				numeric(18,4) default(0),
		wNonShareNetPoint		numeric(18,4) default(0),
		wNonSharePoint			numeric(18,4) default(0),
		wNonShareCurrentExp		numeric(18,4) default(0),
		wNonShareBFExp			numeric(18,4) default(0)
    );
	
	
	INSERT INTO #sTranLst (wCurrCode) VALUES ('HKD'), ('CNY'), ('PHP'), ('AUD'), ('KRW')


	insert into #sCurMthLst (wCompNo, wCompCName, wAgentCodeIn, wAgentCode, wAgentCName, wCurrCode , wDrinkAmt , wRollAmt, wExpAmt, wDrinkGrp) 
	   exec apiGet.UO_GetAgentPointDtlByMth @pAgentCodeIn, @pYearMth,  '', 0	

	insert into #sCurMthLst (wCompNo, wCompCName, wAgentCodeIn, wAgentCode, wAgentCName, wCurrCode , wDrinkAmt , wRollAmt, wExpAmt, wDrinkGrp) 
	   exec apiGet.UO_GetAgentPointDtlByMth @pAgentCodeIn, @pYearMth,  '', 1	
	
	insert into #sBFTranLst (wAgentCodeIn,	wCompNo, wCompCName, wYearMth, wCurrCode, wBal, wExpirePeriod, wItemType, wDrinkGrp,	wExpireType)
	   exec apiGet.UO_GetAgentBFSummary @pAgentCodeIn, 'DRINK', '', 0, 'C'
	
	insert into #sBFTranLst (wAgentCodeIn,	wCompNo, wCompCName, wYearMth, wCurrCode, wBal, wExpirePeriod, wItemType, wDrinkGrp,	wExpireType)
	   exec apiGet.UO_GetAgentBFSummary @pAgentCodeIn, 'DRINK', '', 0, 'N'

	insert into #sBFTranLst (wAgentCodeIn,	wCompNo, wCompCName, wYearMth, wCurrCode, wBal, wExpirePeriod, wItemType, wDrinkGrp,	wExpireType)
	   exec apiGet.UO_GetAgentBFSummary @pAgentCodeIn, 'DRINK', '', 1, 'C'
	
	insert into #sBFTranLst (wAgentCodeIn,	wCompNo, wCompCName, wYearMth, wCurrCode, wBal, wExpirePeriod, wItemType, wDrinkGrp,	wExpireType)
	   exec apiGet.UO_GetAgentBFSummary @pAgentCodeIn, 'DRINK', '', 1, 'N'

	insert into #sBFTranLst (wAgentCodeIn,	wCompNo, wCompCName, wYearMth, wCurrCode, wBal, wExpirePeriod, wItemType, wDrinkGrp,	wExpireType)
	   exec apiGet.UO_GetAgentBFSummary @pAgentCodeIn, 'BFEXP', '', 0, ''	  

	insert into #sBFTranLst (wAgentCodeIn,	wCompNo, wCompCName, wYearMth, wCurrCode, wBal, wExpirePeriod, wItemType, wDrinkGrp,	wExpireType)
	   exec apiGet.UO_GetAgentBFSummary @pAgentCodeIn, 'BFEXP', '', 1, ''	  
	
	select * from #sBFTranLst
	
	;with cteCompany as (
		Select 
			wCompNo, 
			(case when wLocation='manila' then 'philippines' else wLocation end) as wLocation
		from mCompany 
	)
	select wLocation, wItemType , b.wCurrCode, sum(wBal) as wBal
	from  
		#sBFTranLst b 	
	inner join 
		cteCompany m on m.wCompNo =b.wCompNo 
	where (isnull(wExpirePeriod, '')='' or wExpirePeriod>=@pYearMth)
	group by 
		wLocation, wItemType , b.wCurrCode

	;with 
	 cteCurMth as (
		Select 
			wCurrCode, 
			sum(case when wDrinkGrp=0 then wDrinkAmt else 0 end) as wShareDrink,
			sum(case when wDrinkGrp=1 then wDrinkAmt else 0 end) as wNonShareDrink,
			sum(case when wDrinkGrp=0 then wExpAmt else 0 end) as wShareExp,
			sum(case when wDrinkGrp=1 then wExpAmt else 0 end) as wNonShareExp
		from 
			#sCurMthLst 
		where wCurrCode  in (Select wCurrCode from #sTranLst)
		group by 
			wCurrCode
	),
   cteBFDrink as (
		select 
			wCurrCode, 
			sum(case when wDrinkGrp=0 then wBal else 0 end) as wShareDrink,
			sum(case when wDrinkGrp=1 then wBal else 0 end) as wNonShareDrink
		from 
			#sBFTranLst
		where 
			wItemType='DRINK'
			and wCurrCode  in (Select wCurrCode from #sTranLst)
		group by 
			wCurrCode  
	),
	cteBFExp as (
		select 
			wCurrCode, 
			sum(case when wDrinkGrp=0 then wBal else 0 end) as wShareExp,
			sum(case when wDrinkGrp=1 then wBal else 0 end) as wNonShareExp
		from 
			#sBFTranLst
		where 
			wItemType='BFEXP'
			and wCurrCode  in (Select wCurrCode from #sTranLst)
		group by 
			wCurrCode  
	)		
	update s set s.wSharePoint =isnull(cm.wShareDrink,0)+isnull(bfdrink.wShareDrink,0),
				 s.wNonSharePoint =isnull(cm.wNonShareDrink,0)+isnull(bfdrink.wNonShareDrink,0),
				 s.wShareCurrentExp =isnull(cm.wShareExp,0),
				 s.wNonShareCurrentExp =isnull(cm.wNonShareExp,0),
				 s.wShareBFExp =isnull(bfexp.wShareExp,0),
				 s.wNonShareBFExp =isnull(bfexp.wNonShareExp,0)
	from #sTranLst s
	left join cteCurMth cm on cm.wCurrCode =s.wCurrCode 
	left join cteBFDrink bfdrink on bfdrink.wCurrCode =s.wCurrCode 
	left join cteBFExp bfexp on bfexp.wCurrCode =s.wCurrCode 

	update s set
		s.wShareNetPoint =s.wSharePoint - s.wShareCurrentExp -s.wShareBFExp,
		s.wNonShareNetPoint =s.wNonSharePoint - s.wNonShareCurrentExp -s.wNonShareBFExp	
	from #sTranLst s
	-- Return
	--Select * from #sCurMthLst 
	--Select * from #sBFTranLst 
	
	Select * 
	from #sTranLst 
	where 
		wShareNetPoint		<>0 or
		wSharePoint			<>0 or
		wShareCurrentExp	<>0 or
		wShareBFExp			<>0 or
		wNonShareNetPoint	<>0 or
		wNonSharePoint		<>0 or
		wNonShareCurrentExp	<>0 or
		wNonShareBFExp		<>0 

	IF OBJECT_ID('tempdb..#sCurMthLst') IS NOT NULL
		DROP TABLE #sCurMthLst
	IF OBJECT_ID('tempdb..#sBFTranLst') IS NOT NULL
		DROP TABLE #sBFTranLst
	IF OBJECT_ID('tempdb..#sTranLst') IS NOT NULL
		DROP TABLE #sTranLst
		
end
GO
