SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[SUN_GetAgentPoint]
(	
	/*
	Uo Apps 2015, 
	1.10   Get Agent Point Summary (積分概況)
	*/

	-- exec  [apiGet].[SUN_GetAgentPoint] '4000029818', '201612'
	
	@pAgentCodeIn		VARCHAR(14),
	@pYearMth			VARCHAR(6)
)
AS
BEGIN
	SET NOCOUNT ON
	--FOR DBML
	
	declare  @sRtnLst as TABLE
	(   	
		wCurrCode_TT			VARCHAR(50),						-- wCurrCode Translate type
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
	--select * from @sRtnLst; return

	CREATE TABLE #sPointTable (
		wAgentCodeIn	  VARCHAR(14),
	   wAgentCode_Display NVARCHAR(30),
	   wCName			  NVARCHAR(30),
	   wType			  VARCHAR(20),
	   wLocationGrp	  VARCHAR(15),
	   wCurrCode		  VARCHAR(3),
	   wAmount_Share	  DECIMAL(18, 4),
	   wAmount_NonShare	  DECIMAL(18, 4)
	);

	CREATE TABLE #sTranList (
		wAgentCodeIn		VARCHAR(14),
		wCurrCode			VARCHAR(3),
		wSharePoint			NUMERIC(18, 4) DEFAULT(0),
		wNonSharePoint		NUMERIC(18, 4) DEFAULT(0),
		wShareBFExp  		NUMERIC(18, 4) DEFAULT(0),
		wNonShareBFExp		NUMERIC(18, 4) DEFAULT(0),
		wShareCurrentExp	NUMERIC(18, 4) DEFAULT(0),
		wNonShareCurrentExp NUMERIC(18, 4) DEFAULT(0),
		wNonShareNetPoint	NUMERIC(18, 4) DEFAULT(0),
		wShareNetPoint		NUMERIC(18, 4) DEFAULT(0)		
	)

	INSERT INTO #sPointTable
		   ( wAgentCodeIn,
			wAgentCode_Display,
			wCName,
			wType,
			wLocationGrp,
			wCurrCode,
			wAmount_Share,
			wAmount_NonShare )
	EXEC [spq].[GetAgentPointExp] @pAgentCodeIn, @pYearMth, ''

	UPDATE p SET p.wAmount_Share = p.wAmount_Share * -1, p.wAmount_NonShare = p.wAmount_NonShare * -1
	FROM #sPointTable p
	WHERE p.wType = 'FREE_POINT'

	-- OP#11788 需要ROLLBACK 到之前的版本然後 把卡消費的數字*1.25 再扣  20180323  
	UPDATE data 
	SET data.wAmount_Share = data.wAmount_Share * 1.25,
		data.wAmount_NonShare = data.wAmount_NonShare * 1.25
	FROM #sPointTable data  
	WHERE data.wType IN ('CUR_EXP_CARD','BF_EXP_CARD')

	----------------------------------------------------------------------
	-- Trans List
	----------------------------------------------------------------------
	INSERT INTO #sTranList 
			(wAgentCodeIn, wCurrCode, wSharePoint, wNonSharePoint, wShareBFExp, wNonShareBFExp, wShareCurrentExp, wNonShareCurrentExp, wNonShareNetPoint, wShareNetPoint)		
		SELECT @pAgentCodeIn AS wAgentCodeIn, spt.wCurrCode,
		--共用積分(共用) wSharePoint
		SUM((CASE WHEN  spt.wType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT','BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT') THEN spt.wAmount_Share ELSE 0 END)) AS wShare,		
		--永利積分 wNonSharePoint
		SUM((CASE WHEN spt.wType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT','BF_POINT','CURRENT_POINT', 'CUR_TELB_POINT') THEN spt.wAmount_NonShare ELSE 0 END) ) AS wNonShare,				
		--欠前消費(共用)	 wShareBFExp
		SUM((CASE WHEN spt.wType IN ('BF_EXP', 'BF_EXP_CARD' ) THEN spt.wAmount_Share ELSE 0 END)) AS wBFExp_Share,
		--欠前消費(永利) wNonShareBFExp
		SUM((CASE WHEN spt.wType IN ('BF_EXP', 'BF_EXP_CARD' ) THEN spt.wAmount_NonShare ELSE 0 END) ) AS wBFExp_NonShare,
		--本月消費(共用) wShareCurrentExp
		SUM((CASE WHEN spt.wType IN ('CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP', 'FREE_POINT' ) THEN spt.wAmount_Share ELSE 0 END) ) AS wCurExp_Share,
		--本月消費(永利) wNonShareCurrentExp
		SUM((CASE WHEN spt.wType IN ('CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP', 'FREE_POINT' ) THEN spt.wAmount_NonShare ELSE 0 END) ) AS wCurExp_NonShare,
		0 AS wNonShareNetPoint, 
		0 AS wShareNetPoint							  				  		
	FROM #sPointTable spt
	WHERE
		spt.wType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT',
									   'BF_EXP', 'BF_EXP_CARD' , 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP', 'FREE_POINT'
									   )
	GROUP BY wCurrCode
	
	
	-- Update Net. Balance
	UPDATE s SET
		s.wShareNetPoint =s.wSharePoint - s.wShareCurrentExp -s.wShareBFExp,
		s.wNonShareNetPoint =s.wNonSharePoint - s.wNonShareCurrentExp -s.wNonShareBFExp	
	FROM #sTranList s


	-- Return
	SELECT 
		'TT_CURRENCY' AS wCurrCode_TT,
		wCurrCode, wShareNetPoint, wSharePoint,	wShareCurrentExp, wShareBFExp, wNonShareNetPoint, wNonSharePoint, wNonShareCurrentExp, wNonShareBFExp
	FROM 
		#sTranList
	ORDER BY
		wCurrCode

	IF OBJECT_ID('tempdb..#sTranList') IS NOT NULL
		DROP TABLE #sTranList

END
GO
