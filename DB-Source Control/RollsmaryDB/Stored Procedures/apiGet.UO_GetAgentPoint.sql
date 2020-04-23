SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[UO_GetAgentPoint]
(	
	/*
	Uo Apps 2015, 
	1.10   Get Agent Point Summary (積分概況)
	*/

	-- exec  [apiGet].[UO_GetAgentPoint] '1000010180', '201510'
	
	@pAgentCodeIn		VARCHAR(14),
	@pYearMth			VARCHAR(6)
)
AS
BEGIN
	SET NOCOUNT ON
	--FOR DBML
	
	--declare  @sRtnLst as TABLE
	--(   	
	--	wCurrCode_TT			VARCHAR(50),						-- wCurrCode Translate type
	--	wCurrCode				VARCHAR(3),							-- 貨幣					
	--	wShareNetPoint			numeric(18,4) default(0),
	--	wSharePoint				numeric(18,4) default(0),
	--	wShareCurrentExp		numeric(18,4) default(0),
	--	wShareBFExp				numeric(18,4) default(0),
	--	wNonShareNetPoint		numeric(18,4) default(0),
	--	wNonSharePoint			numeric(18,4) default(0),
	--	wNonShareCurrentExp		numeric(18,4) default(0),
	--	wNonShareBFExp			numeric(18,4) default(0)
 --   );
	--select * from @sRtnLst
	--return
	
	create table #sCurMthLst
	(
    	wCompNo_TT				VARCHAR(50),
		wCompNo					INT,
		wCompCName				nvarchar(30),	
		wAgentCodeIn			varchar(14),
		wAgentCode				nvarchar(20),
		wAgentCName				nvarchar(50),			
		wCurrCode_TT			VARCHAR(50),
		wCurrCode				VARCHAR(3),							-- 貨幣
		wDrinkAmt				numeric(18,4),
		wRollAmt				numeric(18,4),
		wExpAmt					numeric(18,4),
		wDrinkGrp				int null
    );
	
	create table  #sBFTranLst 
	(
    	wAgentCodeIn   VARCHAR(14), -- 戶口
		wCompNo_TT     VARCHAR(50), -- wCompNo translate type
		wCompNo        INT,
		wCompCName     NVARCHAR(30),
		wCageCodeIn_TT VARCHAR(50), -- wCageCodeIn translate type
		wCageCodeIn    VARCHAR(14),
		wCageCName     NVARCHAR(30),
		wYearMth       VARCHAR(6),
		wCurrCode_TT   VARCHAR(50), -- wCurrCode translate type
		wCurrCode      VARCHAR(3),  -- 貨幣
		wBal           NUMERIC(18, 4),
		wExpirePeriod  VARCHAR(6),
		wItemType      VARCHAR(10),
		wDrinkGrp      INT,
		wExpireType    VARCHAR(1),
		wExpType	   VARCHAR(10)	-- [apiGet].[UO_GetAgentBFSummary] 返回wExpType 20180313 API(OP#11788) 積分消費分拆卡消費和加入八折邏輯顯示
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


	insert into #sCurMthLst	( wCompNo_TT, wCompNo, wCompCName, wAgentCodeIn, wAgentCode, wAgentCName, wCurrCode_TT, wCurrCode, wDrinkAmt, wRollAmt, wExpAmt, wDrinkGrp )		
	   exec apiGet.UO_GetAgentPointDtlByMth @pAgentCodeIn, @pYearMth,  '', 0	

	insert into #sCurMthLst ( wCompNo_TT, wCompNo, wCompCName, wAgentCodeIn, wAgentCode, wAgentCName, wCurrCode_TT, wCurrCode, wDrinkAmt, wRollAmt, wExpAmt, wDrinkGrp )		
	   exec apiGet.UO_GetAgentPointDtlByMth @pAgentCodeIn, @pYearMth,  '', 1	
	
	insert into #sBFTranLst	( wAgentCodeIn, wCompNo_TT, wCompNo, wCompCName, wCageCodeIn_TT, wCageCodeIn, wCageCName, wYearMth, wCurrCode_TT, wCurrCode, wBal, wExpirePeriod, wItemType, wDrinkGrp, wExpireType, wExpType )
	   exec apiGet.UO_GetAgentBFSummary @pAgentCodeIn, 'DRINK', '', 0, 'C', @pYearMth
	
	insert into #sBFTranLst ( wAgentCodeIn, wCompNo_TT, wCompNo, wCompCName, wCageCodeIn_TT, wCageCodeIn, wCageCName, wYearMth, wCurrCode_TT, wCurrCode, wBal, wExpirePeriod, wItemType, wDrinkGrp, wExpireType, wExpType )
	   exec apiGet.UO_GetAgentBFSummary @pAgentCodeIn, 'DRINK', '', 0, 'N', @pYearMth

	insert into #sBFTranLst ( wAgentCodeIn, wCompNo_TT, wCompNo, wCompCName, wCageCodeIn_TT, wCageCodeIn, wCageCName, wYearMth, wCurrCode_TT, wCurrCode, wBal, wExpirePeriod, wItemType, wDrinkGrp, wExpireType, wExpType )
	   exec apiGet.UO_GetAgentBFSummary @pAgentCodeIn, 'DRINK', '', 1, 'C', @pYearMth
	
	insert into #sBFTranLst ( wAgentCodeIn, wCompNo_TT, wCompNo, wCompCName, wCageCodeIn_TT, wCageCodeIn, wCageCName, wYearMth, wCurrCode_TT, wCurrCode, wBal, wExpirePeriod, wItemType, wDrinkGrp, wExpireType, wExpType)
	   exec apiGet.UO_GetAgentBFSummary @pAgentCodeIn, 'DRINK', '', 1, 'N', @pYearMth

	insert into #sBFTranLst ( wAgentCodeIn, wCompNo_TT, wCompNo, wCompCName, wCageCodeIn_TT, wCageCodeIn, wCageCName, wYearMth, wCurrCode_TT, wCurrCode, wBal, wExpirePeriod, wItemType, wDrinkGrp, wExpireType, wExpType )
	   exec apiGet.UO_GetAgentBFSummary @pAgentCodeIn, 'BFEXP', '', 0, '', @pYearMth	  

	insert into #sBFTranLst ( wAgentCodeIn, wCompNo_TT, wCompNo, wCompCName, wCageCodeIn_TT, wCageCodeIn, wCageCName, wYearMth, wCurrCode_TT, wCurrCode, wBal, wExpirePeriod, wItemType, wDrinkGrp, wExpireType, wExpType)
	   exec apiGet.UO_GetAgentBFSummary @pAgentCodeIn, 'BFEXP', '', 1, '', @pYearMth	  
	
	;WITH 
	 cteCurMth AS (
		SELECT 
			wCurrCode, 
			SUM(CASE WHEN wDrinkGrp=0 THEN wDrinkAmt ELSE 0 END) AS wShareDrink,
			SUM(CASE WHEN wDrinkGrp=1 THEN wDrinkAmt ELSE 0 END) AS wNonShareDrink,
			SUM(CASE WHEN wDrinkGrp=0 THEN wExpAmt ELSE 0 END) AS wShareExp,
			SUM(CASE WHEN wDrinkGrp=1 THEN wExpAmt ELSE 0 END) AS wNonShareExp
		FROM 
			#sCurMthLst 
		WHERE wCurrCode  IN (SELECT wCurrCode FROM #sTranLst)
		GROUP BY 
			wCurrCode
	),
   cteBFDrink AS (
		SELECT 
			wCurrCode, 
			SUM(CASE WHEN wDrinkGrp=0 THEN wBal ELSE 0 END) AS wShareDrink,
			SUM(CASE WHEN wDrinkGrp=1 THEN wBal ELSE 0 END) AS wNonShareDrink
		FROM 
			#sBFTranLst
		WHERE 
			wItemType='DRINK'
			AND wCurrCode  IN (SELECT wCurrCode FROM #sTranLst)
		GROUP BY 
			wCurrCode  
	),
	cteBFExp AS (
		SELECT 
			wCurrCode, 
			SUM(CASE WHEN wDrinkGrp=0 THEN wBal ELSE 0 END) AS wShareExp,
			SUM(CASE WHEN wDrinkGrp=1 THEN wBal ELSE 0 END) AS wNonShareExp
		FROM 
			#sBFTranLst
		WHERE 
			wItemType='BFEXP'
			AND wCurrCode  IN (SELECT wCurrCode FROM #sTranLst)
		GROUP BY 
			wCurrCode  
	)		
	UPDATE s SET s.wSharePoint =ISNULL(cm.wShareDrink,0)+ISNULL(bfdrink.wShareDrink,0),
				 s.wNonSharePoint =ISNULL(cm.wNonShareDrink,0)+ISNULL(bfdrink.wNonShareDrink,0),
				 s.wShareCurrentExp =ISNULL(cm.wShareExp,0),
				 s.wNonShareCurrentExp =ISNULL(cm.wNonShareExp,0),
				 s.wShareBFExp =ISNULL(bfexp.wShareExp,0),
				 s.wNonShareBFExp =ISNULL(bfexp.wNonShareExp,0)
	FROM #sTranLst s
	LEFT JOIN cteCurMth cm ON cm.wCurrCode =s.wCurrCode 
	LEFT JOIN cteBFDrink bfdrink ON bfdrink.wCurrCode =s.wCurrCode 
	LEFT JOIN cteBFExp bfexp ON bfexp.wCurrCode =s.wCurrCode 

	UPDATE s SET
		s.wShareNetPoint =s.wSharePoint - s.wShareCurrentExp -s.wShareBFExp,
		s.wNonShareNetPoint =s.wNonSharePoint - s.wNonShareCurrentExp -s.wNonShareBFExp	
	FROM #sTranLst s
	-- Return
	--Select * from #sCurMthLst 
	--Select * from #sBFTranLst 
	
	SELECT 'TT_CURRENCY' AS wCurrCode_TT,* 
	FROM #sTranLst 
	WHERE 
		wShareNetPoint		<>0 OR
		wSharePoint			<>0 OR
		wShareCurrentExp	<>0 OR
		wShareBFExp			<>0 OR
		wNonShareNetPoint	<>0 OR
		wNonSharePoint		<>0 OR
		wNonShareCurrentExp	<>0 OR
		wNonShareBFExp		<>0 

	IF OBJECT_ID('tempdb..#sCurMthLst') IS NOT NULL
		DROP TABLE #sCurMthLst
	IF OBJECT_ID('tempdb..#sBFTranLst') IS NOT NULL
		DROP TABLE #sBFTranLst
	IF OBJECT_ID('tempdb..#sTranLst') IS NOT NULL
		DROP TABLE #sTranLst
		
END

GO
GRANT EXECUTE ON  [apiGet].[UO_GetAgentPoint] TO [ITUserSU]
GO
