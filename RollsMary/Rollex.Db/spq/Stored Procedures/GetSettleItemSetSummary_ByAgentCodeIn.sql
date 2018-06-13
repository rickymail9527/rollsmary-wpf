CREATE PROCEDURE [spq].[GetSettleItemSetSummary_ByAgentCodeIn]	
(
	/*
		版面:	月結佣金設定查詢
		Remark:賬房需要回答客人之佣金問題，為讓賬房可以查詢各戶口月結佣金，現要求增加[月結佣金設定查詢]
		EXEC  [spq].[GetSettleItemSetSummary_ByAgentCodeIn] '1000048723','201611'
	*/
	@pAgentCodeIn		NVARCHAR(20) ,
	@pYearMth			VARCHAR(6),
	@pCompNo			INT = 0,
	@pLineGrp NVARCHAR(10) = ''  
)
AS
BEGIN
	SET NOCOUNT ON;

	CREATE TABLE #sResultList 
	(	
		wYearMth 	VARCHAR(6),	
		wCompNo     INT,
		wSortSeq	INT,
		wCompCName	NVARCHAR(30),
		wCurrCode 	VARCHAR(3),
		wC_wCommRate 	NUMERIC(18,4) DEFAULT 0,	--現金佣金
		wC_wDrinkRate	NUMERIC(18,4) DEFAULT 0,	--現金(消費)

		wS_wCommRate 	NUMERIC(18,4) DEFAULT 0,	--股本佣金
		wS_wDrinkRate 	NUMERIC(18,4) DEFAULT 0,	--股本(消費)

		wI_wCommRate 	NUMERIC(18,4) DEFAULT 0,	--IOU佣金
		wI_wDrinkRate 	NUMERIC(18,4) DEFAULT 0,	--IOU(消費)

		wCI_wCommRate 	NUMERIC(18,4) DEFAULT 0,	--公司IOU佣金
		wCI_wDrinkRate 	NUMERIC(18,4) DEFAULT 0		--公司IOU(消費)
	);
	CREATE NONCLUSTERED INDEX IDX_SORTSEQ ON #sResultList (wSortSeq)
	CREATE NONCLUSTERED INDEX IDX_COMP ON #sResultList (wCompNo, wCurrCode)

	CREATE TABLE #sSettleItemSetList 
	(
		wYearMth 	VARCHAR(6),
		wCompNo     INT,
		wCurrCode 	VARCHAR(3),
		wRollTypeCode VARCHAR(5),
		wCommRate 	NUMERIC(18,4),	--佣金
		wDrinkRate	NUMERIC(18,4)  --消費
	);
	CREATE NONCLUSTERED INDEX IDX_ITEMCOMP ON #sSettleItemSetList (wCompNo, wCurrCode)
	CREATE NONCLUSTERED INDEX IDX_ROLLTYPE ON #sSettleItemSetList (wRollTypeCode)
	
	INSERT INTO  #sSettleItemSetList(wYearMth, wCompNo, wCurrCode, wRollTypeCode, wCommRate, wDrinkRate)
		SELECT  wYearMth = CASE WHEN ISNULL(wEffectYearMth,'') = '' THEN ISNULL(wExpireYearMth,'') ELSE  wEffectYearMth END , 
			s.wCompNo,
			s.wCurrCode ,
			wRollTypeCode,
			ISNULL(wCommRate10,0) AS wCommRate,
			ISNULL(wDrinkRate10,0) AS wDrinkRate
		FROM dbo.eSettleItemSet  as s	
		INNER JOIN dbo.mCompany AS c ON s.wCompNo = c.wCompNo	
		WHERE wAgentCodeIn = @pAgentCodeIn  
			AND (@pCompNo = 0 OR s.wCompNo = @pCompNo)
			AND  s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth ='' or s.wExpireYearMth >= @pYearMth)  
			AND s.wLineGrp = @pLineGrp  --20170511 R#30577 加上wLineGrp處理
			--order by wRollTypeCode Desc;
	--select *  from #sSettleItemSetList;

	;WITH  rResult AS(
		SELECT MAX(s.wYearMth) as wYearMth,s.wCurrCode,s.wCompNo  FROM #sSettleItemSetList AS s
				GROUP BY s.wCurrCode,s.wCompNo
	)

	INSERT INTO #sResultList(wYearMth, wCurrCode, wCompNo,wSortSeq, wCompCName)
	SELECT r.wYearMth, r.wCurrCode, r.wCompNo,wSortSeq,c.wCName  
		FROM rResult AS r INNER JOIN
		 dbo.mCompany AS c ON r.wCompNo = c.wCompNo	

		
	
	UPDATE   r
		SET r.wC_wCommRate =s.wCommRate, r.wC_wDrinkRate = s.wDrinkRate
		FROM #sResultList AS r
		INNER JOIN #sSettleItemSetList AS s ON r.wCurrCode = s.wCurrCode AND r.wCompNo = s.wCompNo
		WHERE s.wRollTypeCode = 'C';

	UPDATE   r
		SET r.wS_wCommRate = s.wCommRate, r.wS_wDrinkRate = s.wDrinkRate
		FROM #sResultList AS r
		INNER JOIN #sSettleItemSetList AS s ON r.wCurrCode = s.wCurrCode AND r.wCompNo = s.wCompNo
		WHERE s.wRollTypeCode = 'S';

	UPDATE   r
		SET r.wI_wCommRate = s.wCommRate, r.wI_wDrinkRate = s.wDrinkRate
		FROM #sResultList AS r
		INNER JOIN #sSettleItemSetList AS s ON r.wCurrCode = s.wCurrCode AND r.wCompNo = s.wCompNo
		WHERE s.wRollTypeCode = 'I';

	UPDATE   r
		SET r.wCI_wCommRate = s.wCommRate, r.wCI_wDrinkRate = s.wDrinkRate
		FROM #sResultList AS r
		INNER JOIN #sSettleItemSetList AS s ON r.wCurrCode = s.wCurrCode AND r.wCompNo = s.wCompNo
		WHERE s.wRollTypeCode = 'CI';

	SELECT wYearMth, wCompNo, wCompCName, wCurrCode, wC_wCommRate, wC_wDrinkRate, wS_wCommRate, wS_wDrinkRate, wI_wCommRate, wI_wDrinkRate, wCI_wCommRate, wCI_wDrinkRate  FROM #sResultList
	  order by wSortSeq;

	IF OBJECT_ID('tempdb..#sResultList') IS NOT NULL
		DROP TABLE #sResultList

	IF OBJECT_ID('tempdb..#sSettleItemSetList') IS NOT NULL
		DROP TABLE #sSettleItemSetList

END