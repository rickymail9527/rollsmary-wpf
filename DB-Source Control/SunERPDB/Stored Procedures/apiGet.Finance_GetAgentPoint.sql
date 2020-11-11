SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentPoint] ( 
	/*
		Finance App
		2.8 Get Agent Point 戶口概況-戶口積分/消費概況
	*/

	-- exec  [apiGet].[Finance_GetAgentPoint] '4000029818', '201612'
	-- exec  [apiGet].[Finance_GetAgentPoint] '1000010180', '201609'

	@pAgentCodeIn		VARCHAR(14),
	@pYearMth			VARCHAR(6)
)
AS
BEGIN
	SET NOCOUNT ON
	--FOR DBML
	DECLARE @sTotalExp				NUMERIC(18,4) = 0,
			@sTotalSharePoint		NUMERIC(18,4) = 0,
			@sTotalNonSharePoint	NUMERIC(18,4) = 0;

	
	declare  @sRtnLst as TABLE
	(   	
		wTotalExpenseinHKD		 NUMERIC(18,4) default(0),
		wTotalSharePointinHKD	 NUMERIC(18,4) default(0),
		wTotalNonSharePointinHKD NUMERIC(18,4) default(0),
		wCurrCode_TT			VARCHAR(50),						-- wCurrCode Translate type
		wCurrCode				VARCHAR(3),							-- 貨幣					
		wShareNetPoint			numeric(18,4) default(0),
		wSharePoint				numeric(18,4) default(0),
		wSubTotShareExp			NUMERIC(18,4) default(0),
		wShareCurrentExp		numeric(18,4) default(0),
		wShareBFExp				numeric(18,4) default(0),
		wNonShareNetPoint		numeric(18,4) default(0),
		wNonSharePoint			numeric(18,4) default(0),
		wSubTotNonShareExp		NUMERIC(18,4) default(0),
		wNonShareCurrentExp		numeric(18,4) default(0),
		wNonShareBFExp			numeric(18,4) default(0)
    );
	--select * from @sRtnLst; return

	CREATE TABLE #sPointTable (
		wAgentCodeIn	  VARCHAR(14),
		wAgentCode_Display NVARCHAR(30),
		wCName			  NVARCHAR(50),
		wType			  VARCHAR(20),
		wLocationGrp	  VARCHAR(15),
		wCurrCode		  VARCHAR(3),
		wAmount_Share	  DECIMAL(18, 4),
		wAmount_NonShare	  DECIMAL(18, 4)
	);

	CREATE TABLE #sTranList (
		wAgentCodeIn				VARCHAR(14),
		wCurrCode					VARCHAR(3),
		wSharePoint					NUMERIC(18, 4) DEFAULT(0),
		wNonSharePoint				NUMERIC(18, 4) DEFAULT(0),
		wShareBFExp  				NUMERIC(18, 4) DEFAULT(0),
		wNonShareBFExp				NUMERIC(18, 4) DEFAULT(0),
		wShareCurrentExp			NUMERIC(18, 4) DEFAULT(0),
		wNonShareCurrentExp			NUMERIC(18, 4) DEFAULT(0),
		wNonShareNetPoint			NUMERIC(18, 4) DEFAULT(0),
		wShareNetPoint				NUMERIC(18, 4) DEFAULT(0),
		wShareTotalExp_NoCard   	NUMERIC(18, 4) DEFAULT(0),
		wShareTotalExp_Card			NUMERIC(18, 4) DEFAULT(0),
		wNonShareTotalExp_NoCard	NUMERIC(18, 4) DEFAULT(0),
		wNonShareTotalExp_Card		NUMERIC(18, 4) DEFAULT(0),
	)

	--匯率
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)	

	---------------------------------------------------------------------------------------------------------------------

	--匯率
	INSERT INTO #tmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('', 'HKD', NULL, '')

	---------------------------------------------------------------------------------------------------------------------

	INSERT INTO #sPointTable
		   ( wAgentCodeIn,
			wAgentCode_Display,
			wCName,
			wType,
			wLocationGrp,
			wCurrCode,
			wAmount_Share,
			wAmount_NonShare )
	EXEC RollsMary.[spq].[GetAgentPointExp] @pAgentCodeIn, @pYearMth, ''

	UPDATE p SET p.wAmount_Share = p.wAmount_Share * -1, p.wAmount_NonShare = p.wAmount_NonShare * -1
	FROM #sPointTable p
	WHERE p.wType = 'FREE_POINT'

	-- OP#11788 需要ROLLBACK 到之前的版本然後 把卡消費的數字*1.25 再扣  20180323  
	--2018-08-16  FORMULA 是... 先用(積分減消費) * 0.8 - 卡消費
	--UPDATE data 
	--SET data.wAmount_Share = data.wAmount_Share * 1.25, 
	--	data.wAmount_NonShare = data.wAmount_NonShare * 1.25 
	--FROM #sPointTable data  
	--WHERE data.wType IN ('CUR_EXP_CARD','BF_EXP_CARD')

	----------------------------------------------------------------------
	-- Trans List
	----------------------------------------------------------------------
	INSERT INTO #sTranList 
			(wAgentCodeIn, wCurrCode, wSharePoint, wNonSharePoint, wShareBFExp, wNonShareBFExp, wShareCurrentExp, wNonShareCurrentExp, wNonShareNetPoint, wShareNetPoint,wShareTotalExp_NoCard,wShareTotalExp_Card,wNonShareTotalExp_NoCard,wNonShareTotalExp_Card)		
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
		0 AS wShareNetPoint,
		--本月消費(共用)，不包卡消费
		SUM((CASE WHEN spt.wType IN ('CUR_EXP', 'NEGPOINT_EXP', 'FREE_POINT', 'BF_EXP') THEN spt.wAmount_Share ELSE 0 END)) AS wTotalExp_NoCard_Share,
		--本月卡消費(共用)，只包卡消费
		SUM((CASE WHEN spt.wType IN ('CUR_EXP_CARD','BF_EXP_CARD') THEN spt.wAmount_Share ELSE 0 END)) AS wTotalExp_Card_Share,		
		--本月消費(永利) 不包卡消费
		SUM((CASE WHEN spt.wType IN ('CUR_EXP', 'NEGPOINT_EXP', 'FREE_POINT', 'BF_EXP' ) THEN spt.wAmount_NonShare ELSE 0 END) ) AS wTotalExp_NoCard_NonShare,	
		--本月消費(永利) 只包卡消费
		SUM((CASE WHEN spt.wType IN ('CUR_EXP_CARD','BF_EXP_CARD' ) THEN spt.wAmount_NonShare ELSE 0 END) ) AS wTotalExp_Card_NonShare						  				  		
	FROM #sPointTable spt
	WHERE
		spt.wType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT',
									   'BF_EXP', 'BF_EXP_CARD' , 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP', 'FREE_POINT'
									   )
	GROUP BY wCurrCode
	
	
	-- Update Net. Balance
	--2018-08-16  FORMULA 是... 如果（積分-消費）< 0,直接 積分-消費-卡消費，否則用(積分減消費) * 0.8 - 卡消費
	UPDATE s SET
		s.wShareNetPoint =IIF(s.wSharePoint - s.wShareTotalExp_NoCard < 0,s.wSharePoint - s.wShareTotalExp_NoCard - s.wShareTotalExp_Card,(s.wSharePoint - s.wShareTotalExp_NoCard) * 0.8 -s.wShareTotalExp_Card),
		s.wNonShareNetPoint =IIF(s.wNonSharePoint - s.wNonShareTotalExp_NoCard < 0,s.wNonSharePoint - s.wNonShareTotalExp_NoCard - s.wNonShareTotalExp_Card,(s.wNonSharePoint - s.wNonShareTotalExp_NoCard) * 0.8 -s.wNonShareTotalExp_Card)	
	FROM #sTranList s

	-- Total Expense
	SET @sTotalExp = (SELECT SUM((tl.wShareCurrentExp+tl.wShareBFExp+tl.wNonShareCurrentExp+tl.wNonShareBFExp) * wFxRate) 
						FROM #sTranList tl
						LEFT JOIN #tmpCurrRate curr ON tl.wCurrCode = curr.wCurrCode)

	-- Total SharePoint

	SET @sTotalSharePoint = (SELECT SUM(tl.wSharePoint * curr.wFxRate)  
	FROM #sTranList tl 
	LEFT JOIN #tmpCurrRate curr ON tl.wCurrCode = curr.wCurrCode)

	-- Total Non SharePoint
	SET @sTotalNonSharePoint = (SELECT SUM(tl.wNonSharePoint * curr.wFxRate)
								FROM #sTranList tl
									LEFT JOIN #tmpCurrRate curr ON tl.wCurrCode = curr.wCurrCode)



	-- Return
	SELECT 
		@sTotalExp AS wTotalExpenseinHKD,
		@sTotalSharePoint AS wTotalSharePointinHKD,
		@sTotalNonSharePoint AS wTotalNonSharePointinHKD,
		'TT_CURRENCY' AS wCurrCode_TT,
		wCurrCode, 
		wShareNetPoint, 
		wSharePoint,	
		(wShareCurrentExp+wShareBFExp)AS wSubTotShareExp,
		wShareCurrentExp, 
		wShareBFExp,
		wNonShareNetPoint, 
		wNonSharePoint, 
		(wNonShareCurrentExp+wNonShareBFExp) AS wSubTotNonShareExp,
		wNonShareCurrentExp,
		wNonShareBFExp
	FROM 
		#sTranList
	ORDER BY
		wCurrCode


	IF OBJECT_ID('tempdb..#sTranList') IS NOT NULL
		DROP TABLE #sTranList
	IF OBJECT_ID('tempdb..#sPointTable') IS NOT NULL
		DROP TABLE #sPointTable
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate

END
GO
