SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompRateByLineGrp]
	--2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field
	@pLineGrp		NVARCHAR(10),
	@pLocationGrp	VARCHAR(15),
	@pYearMth		VARCHAR(6)
AS
BEGIN
	SET NOCOUNT ON;

	/* dbml
	DECLARE @rtn TABLE (
		RowID				BIGINT,
		wLocationGrp		VARCHAR(15),
		wLineGrp			NVARCHAR(10),
		wDrinkGrp			INT,
		wCompCName			NVARCHAR(30),
		wCompShortName		NVARCHAR(10),
		CageCName			NVARCHAR(30),
		wCageShortName		NVARCHAR(10),
		wEffectYearMth		VARCHAR(6),
		wExpireYearMth		VARCHAR(6),
		wDisplayType		NVARCHAR(50),
		--wChipCode			VARCHAR(10),
		wCurrCode			VARCHAR(3),
		--wPlayType			VARCHAR(10),
		wCommRate			NUMERIC(9,6),
		wDrinkRate			NUMERIC(9,6),
		wRewardsCommRate	NUMERIC(9,6),
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wSortSeq			INT
	)
	SELECT * FROM @rtn r RETURN
	--*/

	SET @pLineGrp = ISNULL(@pLineGrp,'');
	SET @pLocationGrp = ISNULL(@pLocationGrp,'');
	SET @pYearMth = ISNULL(@pYearMth,'');

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),			
			@sUseArcheSettleItemSet VARCHAR(1);
			

	SET @sTable = 'eSettleItemSetV2';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleItemSet OUTPUT;


	;WITH cteAllSettleItemSet AS (
	   SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wCurrCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
				wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
				wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
				wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
				wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
				wCommRate08, wCommRate09, wCommRate10, 
				wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
				wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
				wDrinkRate08, wDrinkRate09, wDrinkRate10, 
				wIntroDrinkRate01, wIntroDrinkRate02,
				wRewardsCommRate01,
				wLineGrp, wEffectYearMth, wExpireYearMth, wCageCodeIn
	   FROM dbo.eSettleItemSetV2 AS esis
	   UNION ALL
	   SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wCurrCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
				wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
				wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
				wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
				wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
				wCommRate08, wCommRate09, wCommRate10, 
				wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
				wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
				wDrinkRate08, wDrinkRate09, wDrinkRate10, 
				wIntroDrinkRate01, wIntroDrinkRate02,
				wRewardsCommRate01,
				wLineGrp, wEffectYearMth, wExpireYearMth, wCageCodeIn
	   FROM arch.vwSettleItemSetV2 AS vsis WHERE @sUseArcheSettleItemSet = 'Y'
     ),
	vwTemp
		AS(
		SELECT s.RowID,  c.wLocationGrp, s.wLineGrp, c.wDrinkGrp, c.wCName as wCompCName, c.wShortName as wCompShortName, 
			cg.wCName As CageCName, cg.wShortName AS wCageShortName, s.wEffectYearMth, s.wExpireYearMth,
			--(CASE WHEN ISNULL(s.wChipCode,'') != '' THEN s.wChipCode ELSE '' END + 
			--	CASE WHEN ISNULL(s.wCurrCode,'')!='' THEN ',' +  s.wCurrCode ELSE '' END + 
			--	CASE WHEN ISNULL(s.wPlayType,'') != '' THEN ',' + ml.wTitle ELSE ''END) AS wDisplayType,
			(CASE WHEN ISNULL(s.wCurrCode,'')!='' THEN s.wCurrCode ELSE '' END) AS wDisplayType,
				--s.wChipCode,
				s.wCurrCode,
				--s.wPlayType,
            (isnull(s.wCommRate01,0) + isnull(s.wCommRate02,0) + isnull(s.wCommRate03,0) + isnull(s.wCommRate04,0) + isnull(s.wCommRate05,0) + 
				isnull(s.wCommRate06,0) + isnull(s.wCommRate07,0) + isnull(s.wCommRate08,0) + isnull(s.wCommRate09,0) + isnull(s.wCommRate10,0) + 
				isnull(s.wIntroCommRate01,0) + isnull(s.wIntroCommRate02,0)) AS wCommRate, 
				(isnull(s.wDrinkRate01,0) + isnull(s.wDrinkRate02,0) + isnull(s.wDrinkRate03,0) + isnull(s.wDrinkRate04,0) + isnull(s.wDrinkRate05,0) + 
				isnull(s.wDrinkRate06,0) + isnull(s.wDrinkRate07,0) + isnull(s.wDrinkRate08,0) + isnull(s.wDrinkRate09,0) + isnull(s.wDrinkRate10,0) + 
				isnull(s.wIntroDrinkRate01,0) + isnull(s.wIntroDrinkRate02,0)) AS wDrinkRate, 
			s.wRewardsCommRate01 AS wRewardsCommRate,
			c.wCompNo, cg.wCageCodeIn, c.wSortSeq
		FROM cteAllSettleItemSet AS s 
			INNER JOIN dbo.mCompany AS c ON C.wCompNo = S.wCompNo
			INNER JOIN dbo.mCage AS cg ON cg.wCageCodeIn = s.wCageCodeIn
			--LEFT JOIN mLookup AS ml ON ml.wCode  = s.wPlayType AND ml.wType = 'PLAYTYPE'
		WHERE  s.wType = 'D' AND s.wRollTypeCode = 'C'
		)
	SELECT v.RowID, v.wLocationGrp, v.wLineGrp, v.wDrinkGrp, v.wCompCName, v.wCompShortName, v.CageCName, v.wCageShortName,
			v.wEffectYearMth, v.wExpireYearMth, v.wDisplayType, v.wCurrCode, v.wCommRate,
			v.wDrinkRate, v.wRewardsCommRate, v.wCompNo, v.wCageCodeIn, v.wSortSeq
	FROM vwTemp v 
	WHERE (wLineGrp = @pLineGrp) AND
		  (@pLocationGrp = '' OR
		   wLocationGrp = @pLocationGrp OR
		  (@pLocationGrp = 'philip02' AND 
		  (wLocationGrp = 'philip02' OR wLocationGrp = 'philip01'))) AND
		  ((wEffectYearMth <= @pYearMth) AND
		  (wExpireYearMth = '' OR wExpireYearMth >= @pYearMth ))
END
GO
