SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentPoint] ( 
	/*
		Finance App
		2.8 Get Agent Point 戶口概況-戶口積分/消費概況


		exec  [apiGet].[Finance_GetAgentPoint] '4000029818', '201612'
		exec  [apiGet].[Finance_GetAgentPoint] '1000010180', '201609'
		exec  [apiGet].[Finance_GetAgentPoint] '10000000015857', '202008'

		exec  [apiGet].[Finance_GetAgentPoint] '10000000015857', '202008',
		N'[{"wAgentCodeIn":"10000000015857","wAgentCode_Display":"(AB) 062組 771","wCName":"陳大明","wType":"ACT_SHARE_REMAIN","wLocationGrp":"mac01","wCurrCode":"HKD","wAmount_Share":11696.0000,"wAmount_WynnShare":0.0000,"wAmount_NonShare":0.0000},{"wAgentCodeIn":"10000000015857","wAgentCode_Display":"(AB) 062組 771","wCName":"陳大明","wType":"BF_POINT","wLocationGrp":"aust01","wCurrCode":"AUD","wAmount_Share":2200.0000,"wAmount_WynnShare":0.0000,"wAmount_NonShare":0.0000},{"wAgentCodeIn":"10000000015857","wAgentCode_Display":"(AB) 062組 771","wCName":"陳大明","wType":"BF_POINT","wLocationGrp":"philip02","wCurrCode":"HKD","wAmount_Share":2388.0000,"wAmount_WynnShare":0.0000,"wAmount_NonShare":0.0000},{"wAgentCodeIn":"10000000015857","wAgentCode_Display":"(AB) 062組 771","wCName":"陳大明","wType":"BF_POINT","wLocationGrp":"philip02","wCurrCode":"PHP","wAmount_Share":51234.0000,"wAmount_WynnShare":0.0000,"wAmount_NonShare":0.0000},{"wAgentCodeIn":"10000000015857","wAgentCode_Display":"(AB) 062組 771","wCName":"陳大明","wType":"BONUS_POINT","wLocationGrp":"mac01","wCurrCode":"HKD","wAmount_Share":0.0000,"wAmount_WynnShare":0.0000,"wAmount_NonShare":0.0000},{"wAgentCodeIn":"10000000015857","wAgentCode_Display":"(AB) 062組 771","wCName":"陳大明","wType":"CUR_EXP","wLocationGrp":"aust01","wCurrCode":"AUD","wAmount_Share":1500.0000,"wAmount_WynnShare":0.0000,"wAmount_NonShare":0.0000},{"wAgentCodeIn":"10000000015857","wAgentCode_Display":"(AB) 062組 771","wCName":"陳大明","wType":"CUR_EXP","wLocationGrp":"mac01","wCurrCode":"HKD","wAmount_Share":15230.0000,"wAmount_WynnShare":0.0000,"wAmount_NonShare":0.0000},{"wAgentCodeIn":"10000000015857","wAgentCode_Display":"(AB) 062組 771","wCName":"陳大明","wType":"CUR_EXP","wLocationGrp":"philip02","wCurrCode":"PHP","wAmount_Share":5850.0000,"wAmount_WynnShare":0.0000,"wAmount_NonShare":0.0000},{"wAgentCodeIn":"10000000015857","wAgentCode_Display":"(AB) 062組 771","wCName":"陳大明","wType":"CUR_EXP_CARD","wLocationGrp":"mac01","wCurrCode":"HKD","wAmount_Share":0.0000,"wAmount_WynnShare":0.0000,"wAmount_NonShare":0.0000},{"wAgentCodeIn":"10000000015857","wAgentCode_Display":"(AB) 062組 771","wCName":"陳大明","wType":"CUR_SHARE_REMAIN","wLocationGrp":"aust01","wCurrCode":"AUD","wAmount_Share":2200.0000,"wAmount_WynnShare":0.0000,"wAmount_NonShare":0.0000},{"wAgentCodeIn":"10000000015857","wAgentCode_Display":"(AB) 062組 771","wCName":"陳大明","wType":"CUR_SHARE_REMAIN","wLocationGrp":"philip02","wCurrCode":"HKD","wAmount_Share":2388.0000,"wAmount_WynnShare":0.0000,"wAmount_NonShare":0.0000},{"wAgentCodeIn":"10000000015857","wAgentCode_Display":"(AB) 062組 771","wCName":"陳大明","wType":"CUR_SHARE_REMAIN","wLocationGrp":"philip02","wCurrCode":"PHP","wAmount_Share":51234.0000,"wAmount_WynnShare":0.0000,"wAmount_NonShare":0.0000},{"wAgentCodeIn":"10000000015857","wAgentCode_Display":"(AB) 062組 771","wCName":"陳大明","wType":"CURRENT_POINT","wLocationGrp":"mac01","wCurrCode":"HKD","wAmount_Share":11696.0000,"wAmount_WynnShare":0.0000,"wAmount_NonShare":0.0000},{"wAgentCodeIn":"10000000015857","wAgentCode_Display":"(AB) 062組 771","wCName":"陳大明","wType":"SHARE_POINT_REMAIN","wLocationGrp":"aust01","wCurrCode":"AUD","wAmount_Share":2200.0000,"wAmount_WynnShare":0.0000,"wAmount_NonShare":0.0000},{"wAgentCodeIn":"10000000015857","wAgentCode_Display":"(AB) 062組 771","wCName":"陳大明","wType":"SHARE_POINT_REMAIN","wLocationGrp":"mac01","wCurrCode":"HKD","wAmount_Share":11696.0000,"wAmount_WynnShare":0.0000,"wAmount_NonShare":0.0000},{"wAgentCodeIn":"10000000015857","wAgentCode_Display":"(AB) 062組 771","wCName":"陳大明","wType":"SHARE_POINT_REMAIN","wLocationGrp":"philip02","wCurrCode":"HKD","wAmount_Share":2388.0000,"wAmount_WynnShare":0.0000,"wAmount_NonShare":0.0000},{"wAgentCodeIn":"10000000015857","wAgentCode_Display":"(AB) 062組 771","wCName":"陳大明","wType":"SHARE_POINT_REMAIN","wLocationGrp":"philip02","wCurrCode":"PHP","wAmount_Share":51234.0000,"wAmount_WynnShare":0.0000,"wAmount_NonShare":0.0000}]'


	*/

	
	@pAgentCodeIn		VARCHAR(14),
	@pYearMth			VARCHAR(6),
	@pJson				NVARCHAR(MAX) ,
	@pAppType			VARCHAR(20) = 'MACAU'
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
		wAgentCodeIn			VARCHAR(14),
		wAgentCode_Display		NVARCHAR(30),
		wCName					NVARCHAR(50),
		wType					VARCHAR(20),
		wLocationGrp			VARCHAR(15),
		wCurrCode				VARCHAR(3),
		wAmount_Share			DECIMAL(18, 4),
		wAmount_WynnShare		DECIMAL(18,4),
		wAmount_NonShare		DECIMAL(18, 4)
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
	DECLARE @sCurDateTime DATETIME2(7) = dbo.fnUTC8Now()
	IF(@pYearMth IS NULL)
	BEGIN
		SELECT TOP 1 @pYearMth = CONCAT(msp.wYear,msp.wMonth)
		FROM RollsMary.dbo.mSettlePeriod msp
		WHERE msp.wCompNo = 95 AND
				@sCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime
	END 
	
	---------------------------------------------------------------------------------------------------------------------

	--匯率
	INSERT INTO #tmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('', 'HKD', NULL, '')

	---------------------------------------------------------------------------------------------------------------------

	--V1
	--INSERT INTO #sPointTable
	--	   ( wAgentCodeIn,
	--		wAgentCode_Display,
	--		wCName,
	--		wType,
	--		wLocationGrp,
	--		wCurrCode,
	--		wAmount_Share,
	--		wAmount_NonShare )
	--EXEC RollsMary.[spq].[GetAgentPointExp] @pAgentCodeIn, @pYearMth, ''

	-- V2 @20201021

	INSERT INTO #sPointTable 
	(  
		wAgentCodeIn,
		wAgentCode_Display,
		wCName,
		wType,
		wLocationGrp,
		wCurrCode,
		wAmount_Share,
		wAmount_WynnShare,
		wAmount_NonShare
     )
	SELECT wAgentCodeIn,
           wAgentCode_Display,
           wCName,
           wType,
           wLocationGrp,
           wCurrCode,
           wAmount_Share,
           wAmount_WynnShare,
           wAmount_NonShare
	FROM OPENJSON(@pJson) 		
	WITH (
		wAgentCodeIn varchar(14),
		wAgentCode_Display Nvarchar(30),
		wCName Nvarchar(50),
		wType varchar(20),
		wLocationGrp varchar(10),
		wCurrCode varchar(3),
		wAmount_Share decimal(18,4),
		wAmount_WynnShare decimal(18,4),
		wAmount_NonShare decimal(18,4)
	);
	
	-------------------------------------------------------------------------------
	-- Handle MACAU Data to HKD only
	IF (@pAppType = 'MACAU')
	BEGIN
		DELETE stdl
		FROM #sPointTable stdl
		WHERE stdl.wLocationGrp <> 'mac01'
		
		UPDATE stdl
		SET stdl.wCurrCode = 'HKD', 
			stdl.wAmount_Share = stdl.wAmount_Share * tcr.wFxRate, 
			stdl.wAmount_WynnShare = stdl.wAmount_WynnShare * tcr.wFxRate, 
			stdl.wAmount_NonShare = stdl.wAmount_NonShare * tcr.wFxRate
		--SELECT * 
		FROM #sPointTable stdl
		INNER JOIN #tmpCurrRate tcr
			ON tcr.wCurrCode = stdl.wCurrCode
		WHERE stdl.wCurrCode <> 'HKD'
	END
	ELSE IF (@pAppType = 'INTERNATIONAL')
	BEGIN
		DELETE stdl
		FROM #sPointTable stdl
		WHERE stdl.wLocationGrp = 'mac01'
	END
	
	-------------------------------------------------------------------------------
	--SELECT * FROM	  #sPointTable WHERE wType IN ('BF_EXP', 'BF_EXP_CARD' )

	--UPDATE p SET p.wAmount_Share = p.wAmount_Share * -1, p.wAmount_NonShare = p.wAmount_NonShare * -1, p.wAmount_WynnShare = p.wAmount_WynnShare * -1
	--FROM #sPointTable p
	--WHERE p.wType = 'FREE_POINT'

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
		SUM((CASE WHEN  spt.wType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT','BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT') THEN spt.wAmount_Share + spt.wAmount_WynnShare ELSE 0 END)) AS wShare,		
		--永利積分 wNonSharePoint
		SUM((CASE WHEN spt.wType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT','BF_POINT','CURRENT_POINT', 'CUR_TELB_POINT') THEN spt.wAmount_NonShare ELSE 0 END) ) AS wNonShare,				
		--欠前消費(共用)	 wShareBFExp
		SUM((CASE WHEN spt.wType IN ('BF_EXP', 'BF_EXP_CARD' ) THEN spt.wAmount_Share + spt.wAmount_WynnShare ELSE 0 END)) AS wBFExp_Share,
		--欠前消費(永利) wNonShareBFExp
		SUM((CASE WHEN spt.wType IN ('BF_EXP', 'BF_EXP_CARD' ) THEN spt.wAmount_NonShare ELSE 0 END) ) AS wBFExp_NonShare,
		--本月消費(共用) wShareCurrentExp
		SUM((CASE WHEN spt.wType IN ('CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP' ) THEN spt.wAmount_Share + spt.wAmount_WynnShare ELSE 0 END) ) AS wCurExp_Share,
		--本月消費(永利) wNonShareCurrentExp
		SUM((CASE WHEN spt.wType IN ('CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP' ) THEN spt.wAmount_NonShare ELSE 0 END) ) AS wCurExp_NonShare,
		0 AS wNonShareNetPoint, 
		0 AS wShareNetPoint,
		--本月消費(共用)，不包卡消费
		SUM((CASE WHEN spt.wType IN ('CUR_EXP', 'NEGPOINT_EXP', 'BF_EXP') THEN spt.wAmount_Share + spt.wAmount_WynnShare ELSE 0 END)) AS wTotalExp_NoCard_Share,
		--本月卡消費(共用)，只包卡消费
		SUM((CASE WHEN spt.wType IN ('CUR_EXP_CARD','BF_EXP_CARD') THEN spt.wAmount_Share + spt.wAmount_WynnShare ELSE 0 END)) AS wTotalExp_Card_Share,		
		--本月消費(永利) 不包卡消费
		SUM((CASE WHEN spt.wType IN ('CUR_EXP', 'NEGPOINT_EXP', 'BF_EXP' ) THEN spt.wAmount_NonShare ELSE 0 END) ) AS wTotalExp_NoCard_NonShare,	
		--本月消費(永利) 只包卡消费
		SUM((CASE WHEN spt.wType IN ('CUR_EXP_CARD','BF_EXP_CARD' ) THEN spt.wAmount_NonShare ELSE 0 END) ) AS wTotalExp_Card_NonShare						  				  		
	FROM #sPointTable spt
	WHERE
		spt.wType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT',
									   'BF_EXP', 'BF_EXP_CARD' , 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP'
									   )
	GROUP BY wCurrCode
	
	
	-- Update Net. Balance
	--2018-08-16  FORMULA 是... 如果（積分-消費）< 0,直接 積分-消費-卡消費，否則用(積分減消費) * 0.8 - 卡消費

	--UPDATE s SET
	--	s.wShareNetPoint =IIF(s.wSharePoint - s.wShareTotalExp_NoCard < 0,s.wSharePoint - s.wShareTotalExp_NoCard - s.wShareTotalExp_Card,(s.wSharePoint - s.wShareTotalExp_NoCard) * 0.8 -s.wShareTotalExp_Card),
	--	s.wNonShareNetPoint =IIF(s.wNonSharePoint - s.wNonShareTotalExp_NoCard < 0,s.wNonSharePoint - s.wNonShareTotalExp_NoCard - s.wNonShareTotalExp_Card,(s.wNonSharePoint - s.wNonShareTotalExp_NoCard) * 0.8 -s.wNonShareTotalExp_Card)	
	--FROM #sTranList s

	--2020-11-18  積分-消費-(卡消費 /0.8)
	UPDATE s SET
		s.wShareNetPoint = (s.wSharePoint - s.wShareTotalExp_NoCard - (s.wShareTotalExp_Card / 0.8)),
		s.wNonShareNetPoint = (s.wNonSharePoint - s.wNonShareTotalExp_NoCard - (s.wNonShareTotalExp_Card/0.8))
	FROM #sTranList s

	-- Total Expense
	SET @sTotalExp = (SELECT SUM((tl.wShareCurrentExp+tl.wShareBFExp+tl.wNonShareCurrentExp+tl.wNonShareBFExp) * wFxRate) 
						FROM #sTranList tl
						LEFT JOIN #tmpCurrRate curr ON tl.wCurrCode = curr.wCurrCode)

	-- Total SharePoint (總積分 = 共用積分-欠前消費)
	SET @sTotalSharePoint = (SELECT SUM((tl.wSharePoint+tl.wNonSharePoint) * curr.wFxRate)  
	FROM #sTranList tl 
	LEFT JOIN #tmpCurrRate curr ON tl.wCurrCode = curr.wCurrCode) -@sTotalExp 

	-- Total Non SharePoint
	--SET @sTotalNonSharePoint = (SELECT SUM(tl.wNonSharePoint * curr.wFxRate)
	--							FROM #sTranList tl
	--								LEFT JOIN #tmpCurrRate curr ON tl.wCurrCode = curr.wCurrCode)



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
