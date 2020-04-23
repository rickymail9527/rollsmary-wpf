SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleItemSet VARCHAR(1);

		SET @sTable = 'eSettleItemSet';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleItemSet OUTPUT;	--varchar(1)

	CREATE TABLE #sResultList 
	(	
		wYearMth 	VARCHAR(6),	
		wCompNo     INT,
		wSortSeq	INT,
		wCompCName	NVARCHAR(30),
		wCurrCode 	VARCHAR(3),
		wChipCode VARCHAR(10),
		wPlayType VARCHAR(10),
		wC_wCommRate 	NUMERIC(18,4) DEFAULT 0,	--現金佣金
		wC_wDrinkRate	NUMERIC(18,4) DEFAULT 0,	--現金(消費)

		wS_wCommRate 	NUMERIC(18,4) DEFAULT 0,	--股本佣金
		wS_wDrinkRate 	NUMERIC(18,4) DEFAULT 0,	--股本(消費)

		wI_wCommRate 	NUMERIC(18,4) DEFAULT 0,	--IOU佣金
		wI_wDrinkRate 	NUMERIC(18,4) DEFAULT 0,	--IOU(消費)

		wCI_wCommRate 	NUMERIC(18,4) DEFAULT 0,	--公司IOU佣金
		wCI_wDrinkRate 	NUMERIC(18,4) DEFAULT 0,	--公司IOU(消費)

		wMI_wCommRate   NUMERIC(18,4) DEFAULT 0,	--月息佣金
		wMI_wDrinkRate	NUMERIC(18,4) DEFAULT 0		--月息(消費)
	);

	CREATE NONCLUSTERED INDEX IDX_SORTSEQ ON #sResultList (wSortSeq)
	CREATE NONCLUSTERED INDEX IDX_COMP ON #sResultList (wCompNo, wCurrCode)

	CREATE TABLE #sSettleItemSetList 
	(
		wYearMth 	VARCHAR(6),
		wCompNo     INT,
		wCurrCode 	VARCHAR(3),
		wChipCode VARCHAR(10),
		wPlayType VARCHAR(10),
		wRollTypeCode VARCHAR(5),
		wCommRate 	NUMERIC(18,4),	--佣金
		wDrinkRate	NUMERIC(18,4)  --消費
	);
	CREATE NONCLUSTERED INDEX IDX_ITEMCOMP ON #sSettleItemSetList (wCompNo, wCurrCode)
	CREATE NONCLUSTERED INDEX IDX_ROLLTYPE ON #sSettleItemSetList (wRollTypeCode)
	
	;WITH cteAllSettleItemSet AS (
	   SELECT wEffectYearMth, wExpireYearMth, wCompNo, wCurrCode, wRollTypeCode,
	   wAgentCodeIn01,wAgentCodeIn02,wAgentCodeIn03,wAgentCodeIn04,wAgentCodeIn05,
	   wAgentCodeIn06,wAgentCodeIn07,wAgentCodeIn08,wAgentCodeIn09,wAgentCodeIn10,
	   wCommRate01,wCommRate02,wCommRate03,wCommRate04,wCommRate05,wCommRate06,
	   wCommRate07,wCommRate08,wCommRate09,wCommRate10,wStatus,
	   wDrinkRate01,wDrinkRate02,wDrinkRate03,wDrinkRate04,wDrinkRate05,
	   wDrinkRate06,wDrinkRate07,wDrinkRate08,wDrinkRate09,wDrinkRate10,
	   wChipCode, wPlayType, wAgentCodeIn, wLineGrp FROM dbo.eSettleItemSet AS esis
	   UNION ALL
	   SELECT wEffectYearMth, wExpireYearMth, wCompNo, wCurrCode, wRollTypeCode, 
	   wAgentCodeIn01,wAgentCodeIn02,wAgentCodeIn03,wAgentCodeIn04,wAgentCodeIn05,
	   wAgentCodeIn06,wAgentCodeIn07,wAgentCodeIn08,wAgentCodeIn09,wAgentCodeIn10,
	   wCommRate01,wCommRate02,wCommRate03,wCommRate04,wCommRate05,wCommRate06,
	   wCommRate07,wCommRate08,wCommRate09,wCommRate10,wStatus,
	   wDrinkRate01,wDrinkRate02,wDrinkRate03,wDrinkRate04,wDrinkRate05,
	   wDrinkRate06,wDrinkRate07,wDrinkRate08,wDrinkRate09,wDrinkRate10,
	   wChipCode, wPlayType, wAgentCodeIn, wLineGrp FROM arch.vwSettleItemSet AS vsis WHERE @sUseArchSettleItemSet = 'Y'
	)
	INSERT INTO  #sSettleItemSetList(wYearMth, wCompNo, wCurrCode, wRollTypeCode, wCommRate, wDrinkRate,wChipCode, wPlayType)
		SELECT  wYearMth = CASE WHEN ISNULL(wEffectYearMth,'') = '' THEN ISNULL(wExpireYearMth,'') ELSE  wEffectYearMth END , 
			s.wCompNo,
			s.wCurrCode ,
			wRollTypeCode,
			(CASE WHEN s.wAgentCodeIn = s.wAgentCodeIn01 THEN ISNULL(wCommRate01,0)
					WHEN s.wAgentCodeIn = s.wAgentCodeIn02 THEN ISNULL(wCommRate02,0)
					WHEN s.wAgentCodeIn = s.wAgentCodeIn03 THEN ISNULL(wCommRate03,0)
					WHEN s.wAgentCodeIn = s.wAgentCodeIn04 THEN ISNULL(wCommRate04,0)
					WHEN s.wAgentCodeIn = s.wAgentCodeIn05 THEN ISNULL(wCommRate05,0)
					WHEN s.wAgentCodeIn = s.wAgentCodeIn06 THEN ISNULL(wCommRate06,0)
					WHEN s.wAgentCodeIn = s.wAgentCodeIn07 THEN ISNULL(wCommRate07,0)
					WHEN s.wAgentCodeIn = s.wAgentCodeIn08 THEN ISNULL(wCommRate08,0)
					WHEN s.wAgentCodeIn = s.wAgentCodeIn09 THEN ISNULL(wCommRate09,0)
					WHEN s.wAgentCodeIn = s.wAgentCodeIn10 THEN ISNULL(wCommRate10,0) 
					ELSE 0 END) AS wCommRate,
			(CASE WHEN s.wAgentCodeIn = s.wAgentCodeIn01 THEN ISNULL(wDrinkRate01,0)
					WHEN s.wAgentCodeIn = s.wAgentCodeIn02 THEN ISNULL(wDrinkRate02,0)
					WHEN s.wAgentCodeIn = s.wAgentCodeIn03 THEN ISNULL(wDrinkRate03,0)
					WHEN s.wAgentCodeIn = s.wAgentCodeIn04 THEN ISNULL(wDrinkRate04,0)
					WHEN s.wAgentCodeIn = s.wAgentCodeIn05 THEN ISNULL(wDrinkRate05,0)
					WHEN s.wAgentCodeIn = s.wAgentCodeIn06 THEN ISNULL(wDrinkRate06,0)
					WHEN s.wAgentCodeIn = s.wAgentCodeIn07 THEN ISNULL(wDrinkRate07,0)
					WHEN s.wAgentCodeIn = s.wAgentCodeIn08 THEN ISNULL(wDrinkRate08,0)
					WHEN s.wAgentCodeIn = s.wAgentCodeIn09 THEN ISNULL(wDrinkRate09,0)
					WHEN s.wAgentCodeIn = s.wAgentCodeIn10 THEN ISNULL(wDrinkRate10,0) 
					ELSE 0 END) AS wDrinkRate,
			ISNULL(wChipCode,'') AS wChipCode,
			ISNULL(wPlayType,'') AS wPlayType
		FROM cteAllSettleItemSet as s	
		INNER JOIN dbo.mCompany AS c ON s.wCompNo = c.wCompNo	
		WHERE wAgentCodeIn = @pAgentCodeIn  
			AND s.wStatus = 'C' --2018-10-22 月結佣金設定查詢 加上 wStatus='C' Filter
			AND (@pCompNo = 0 OR s.wCompNo = @pCompNo)
			AND  s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth ='' or s.wExpireYearMth >= @pYearMth)  
			AND (  @pLineGrp = '' OR  s.wLineGrp = @pLineGrp ) --20170511 R#30577 加上wLineGrp處理
			--order by wRollTypeCode Desc;
	--select *  from #sSettleItemSetList;

	;WITH  rResult AS(
		SELECT MAX(s.wYearMth) as wYearMth,s.wCurrCode,s.wCompNo, s.wChipCode, s.wPlayType  FROM #sSettleItemSetList AS s
				GROUP BY s.wCurrCode,s.wCompNo, s.wChipCode, s.wPlayType
	)

	INSERT INTO #sResultList(wYearMth, wCurrCode, wCompNo,wSortSeq, wCompCName, wChipCode, wPlayType)
	SELECT r.wYearMth, r.wCurrCode, r.wCompNo,wSortSeq,c.wCName  , r.wChipCode, r.wPlayType
		FROM rResult AS r INNER JOIN
		 dbo.mCompany AS c ON r.wCompNo = c.wCompNo	

		
	
	UPDATE   r
		SET r.wC_wCommRate =s.wCommRate, r.wC_wDrinkRate = s.wDrinkRate
		FROM #sResultList AS r
		INNER JOIN #sSettleItemSetList AS s ON r.wCurrCode = s.wCurrCode AND r.wCompNo = s.wCompNo and r.wChipCode = s.wChipCode and r.wPlayType = s.wPlayType
		WHERE s.wRollTypeCode = 'C';

	UPDATE   r
		SET r.wS_wCommRate = s.wCommRate, r.wS_wDrinkRate = s.wDrinkRate
		FROM #sResultList AS r
		INNER JOIN #sSettleItemSetList AS s ON r.wCurrCode = s.wCurrCode AND r.wCompNo = s.wCompNo and r.wChipCode = s.wChipCode and r.wPlayType = s.wPlayType
		WHERE s.wRollTypeCode = 'S';

	UPDATE   r
		SET r.wI_wCommRate = s.wCommRate, r.wI_wDrinkRate = s.wDrinkRate
		FROM #sResultList AS r
		INNER JOIN #sSettleItemSetList AS s ON r.wCurrCode = s.wCurrCode AND r.wCompNo = s.wCompNo and r.wChipCode = s.wChipCode and r.wPlayType = s.wPlayType
		WHERE s.wRollTypeCode = 'I';

	UPDATE   r
		SET r.wCI_wCommRate = s.wCommRate, r.wCI_wDrinkRate = s.wDrinkRate
		FROM #sResultList AS r
		INNER JOIN #sSettleItemSetList AS s ON r.wCurrCode = s.wCurrCode AND r.wCompNo = s.wCompNo and r.wChipCode = s.wChipCode and r.wPlayType = s.wPlayType
		WHERE s.wRollTypeCode = 'CI';

	UPDATE   r
		SET r.wMI_wCommRate = s.wCommRate, r.wMI_wDrinkRate = s.wDrinkRate
		FROM #sResultList AS r
		INNER JOIN #sSettleItemSetList AS s ON r.wCurrCode = s.wCurrCode AND r.wCompNo = s.wCompNo and r.wChipCode = s.wChipCode and r.wPlayType = s.wPlayType
		WHERE s.wRollTypeCode = 'MI';

	SELECT wYearMth, wCompNo, wCompCName, wCurrCode, wChipCode, wPlayType, wC_wCommRate, wC_wDrinkRate, wS_wCommRate, wS_wDrinkRate, wI_wCommRate, wI_wDrinkRate, wCI_wCommRate, wCI_wDrinkRate ,wMI_wCommRate, wMI_wDrinkRate FROM #sResultList
	  order by wSortSeq;

	IF OBJECT_ID('tempdb..#sResultList') IS NOT NULL
		DROP TABLE #sResultList

	IF OBJECT_ID('tempdb..#sSettleItemSetList') IS NOT NULL
		DROP TABLE #sSettleItemSetList

END
GO
