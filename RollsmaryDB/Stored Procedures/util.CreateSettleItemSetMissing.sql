SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[CreateSettleItemSetMissing]
(
	@pIsPreview		CHAR(1) = 'Y' -- Y: select only; N: insert record
)
/*
	EXEC [util].[CreateSettleItemSetMissing] 'Y'
*/

AS
BEGIN

DECLARE @sCurrCCC VARCHAR(30),
		@sCurrCompNo	INT,
		@sCurrChipCode varchar(10),
		@sCurrCurrCode	CHAR(3),
		@sCurrRollTranRid	BIGINT,
		@sCurrAgentCodeIn varchar(14)

DECLARE @sRid_C_Def			BIGINT,
		@sRid_CI_Def		BIGINT,
		@sRid_I_Def			BIGINT,
		@sRid_S_Def			BIGINT,
		@sRidCurr			BIGINT
/*		@sCommRate_C_Def	NUMERIC(14,6) = 0.000000,
		@sCommRate_CI_Def	NUMERIC(14,6) = 0.000000,
		@sCommRate_I_Def	NUMERIC(14,6) = 0.000000,
		@sCommRate_S_Def	NUMERIC(14,6) = 0.000000,
		@sDrinkRate_C_Def	NUMERIC(14,6) = 0.000000,
		@sDrinkRate_CI_Def	NUMERIC(14,6) = 0.000000,
		@sDrinkRate_I_Def	NUMERIC(14,6) = 0.000000,
		@sDrinkRate_S_Def	NUMERIC(14,6) = 0.000000
*/

CREATE TABLE #sTmpChipCurrCodeLst
(
	wChipCurrCode	VARCHAR(30)
)


CREATE TABLE #sTmpMissingLst
(
	wRollTranRid	BIGINT,
	wAgentCodeIn varchar(14),
	wChipCurrCode	VARCHAR(30),
	wCompNo			INT,
	wChipCode varchar(10),
	wCurrCode		CHAR(3)
)

----

;WITH cteAllSettleItemSet AS (
    SELECT wCompNo, wChipCode, wCurrCode, wType FROM dbo.eSettleItemSet AS esis
    UNION ALL
    SELECT wCompNo, wChipCode, wCurrCode, wType FROM arch.vwSettleItemSet AS vsis
)
INSERT INTO #sTmpChipCurrCodeLst
SELECT Distinct (CAST(wCompNo AS VARCHAR(2))+wChipCode+wCurrCode) from cteAllSettleItemSet
WHERE wType = 'I' AND wCompNo IN (33,34,36,37)  -- ONLY 馬尼拉compNo
--SELECT * from #sTmpChipCurrCodeLst

;WITH cteAllRollTran AS (
    SELECT RowID, wAgentCodeIn, wCompNo, wChipCode, wCurrCode FROM dbo.eRollTran AS ert WITH (NOLOCK)
    UNION ALL
    SELECT RowID, wAgentCodeIn, wCompNo, wChipCode, wCurrCode FROM arch.vwRollTran AS vrt WITH (NOLOCK)
)
INSERT INTO #sTmpMissingLst
SELECT RowID, wAgentCodeIn,
wChipCurrCode = (CAST(wCompNo AS VARCHAR(2))+wChipCode+wCurrCode),
wCompNo, wChipCode, wCurrCode
FROM cteAllRollTran
WHERE (CAST(wCompNo AS VARCHAR(2))+wChipCode+wCurrCode)
	NOT IN (SELECT wChipCurrCode FROM #sTmpChipCurrCodeLst)
	AND wCompNo IN (33,34,36,37)  -- ONLY 馬尼拉compNo
GROUP BY RowID, wAgentCodeIn, wCompNo, wChipCode, wCurrCode
ORDER BY wChipCurrCode
SELECT * from #sTmpMissingLst

--------------------
--------------------

IF @pIsPreview = 'N'
BEGIN
	BEGIN TRY
		SELECT @sCurrCCC = min(wChipCurrCode) from #sTmpMissingLst
		WHILE @sCurrCCC is not null
		BEGIN
		
			SELECT @sCurrChipcode = wChipCode,
					@sCurrCompNo = wCompNo,
					@sCurrCurrCode = wCurrCode,
					@sCurrRollTranRid = wRollTranRid,
					@sCurrAgentCodeIn = wAgentCodeIn
				FROM #sTmpMissingLst WHERE wChipCurrCode = @sCurrCCC
		
			-- Get Default ItemSet
			;WITH cteAllSettleItemSet AS (
				SELECT RowID, wCompNo, wChipCode, wCurrCode, wType, wRollTypeCode FROM dbo.eSettleItemSet AS esis
				UNION ALL
				SELECT RowID, wCompNo, wChipCode, wCurrCode, wType, wRollTypeCode FROM arch.vwSettleItemSet AS vsis
			)
			SELECT @sRid_C_Def = RowID FROM cteAllSettleItemSet
			WHERE wCompNo = @sCurrCompNo AND wCurrCode = @sCurrCurrCode AND wChipCode = @sCurrChipcode AND wRollTypeCode = 'C' AND wType = 'D'

			;WITH cteAllSettleItemSet AS (
				SELECT RowID, wCompNo, wChipCode, wCurrCode, wType, wRollTypeCode FROM dbo.eSettleItemSet AS esis
				UNION ALL
				SELECT RowID, wCompNo, wChipCode, wCurrCode, wType, wRollTypeCode FROM arch.vwSettleItemSet AS vsis
			)
			SELECT @sRid_CI_Def = RowID FROM cteAllSettleItemSet
			WHERE wCompNo = @sCurrCompNo AND wCurrCode = @sCurrCurrCode AND wChipCode = @sCurrChipcode AND wRollTypeCode = 'CI' AND wType = 'D'

			;WITH cteAllSettleItemSet AS (
				SELECT RowID, wCompNo, wChipCode, wCurrCode, wType, wRollTypeCode FROM dbo.eSettleItemSet AS esis
				UNION ALL
				SELECT RowID, wCompNo, wChipCode, wCurrCode, wType, wRollTypeCode FROM arch.vwSettleItemSet AS vsis
			)
			SELECT @sRid_I_Def = RowID FROM cteAllSettleItemSet
			WHERE wCompNo = @sCurrCompNo AND wCurrCode = @sCurrCurrCode AND wChipCode = @sCurrChipcode AND wRollTypeCode = 'I' AND wType = 'D'

			;WITH cteAllSettleItemSet AS (
				SELECT RowID, wCompNo, wChipCode, wCurrCode, wType, wRollTypeCode FROM dbo.eSettleItemSet AS esis
				UNION ALL
				SELECT RowID, wCompNo, wChipCode, wCurrCode, wType, wRollTypeCode FROM arch.vwSettleItemSet AS vsis
			)
			SELECT @sRid_S_Def = RowID FROM cteAllSettleItemSet
			WHERE wCompNo = @sCurrCompNo AND wCurrCode = @sCurrCurrCode AND wChipCode = @sCurrChipcode AND wRollTypeCode = 'S' AND wType = 'D'

			IF @sRid_C_Def is not null AND @sRid_CI_Def is not null AND @sRid_I_Def is not null AND @sRid_S_Def is not null
			BEGIN
				BEGIN TRAN

				exec dbo.spaGetRowID @sCurrCompNo, 'eSettleItemSet', 4, @sRidCurr output
				set @sRidCurr -= 3

				;WITH cteAllSettleItemSet AS (
				    SELECT
					   RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03,
					   wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02,
					   wRollTypeCode, wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09,
					   wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06,
					   wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod,
					   wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03,
					   wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate, wSettleCurrCode, wRemark,
					   wPlayType
				    FROM dbo.eSettleItemSet AS esis
				    UNION ALL
				    SELECT
					   RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03,
					   wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02,
					   wRollTypeCode, wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09,
					   wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06,
					   wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod,
					   wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03,
					   wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate, wSettleCurrCode, wRemark,
					   wPlayType
				    FROM arch.vwSettleItemSet AS vsis
			     )
				INSERT INTO dbo.eSettleItemSet ([RowID],[wItemSetCodeIn],[wCompNo],[wPeriodCodeIn],[wChipCode],[wSettleType],[wType],[wAgentCodeIn],[wCompCodeIn]
				   ,[wAgentCodeIn01],[wAgentCodeIn02],[wAgentCodeIn03],[wAgentCodeIn04],[wAgentCodeIn05],[wAgentCodeIn06],[wAgentCodeIn07],[wAgentCodeIn08],[wAgentCodeIn09],[wAgentCodeIn10]
				   ,[wIntroducerCodeIn01],[wIntroducerCodeIn02],[wRollTypeCode],[wCompCommRate]
				   ,[wCommRate01],[wCommRate02],[wCommRate03],[wCommRate04],[wCommRate05],[wCommRate06],[wCommRate07],[wCommRate08],[wCommRate09],[wCommRate10]
				   ,[wIntroCommRate01],[wIntroCommRate02],[wCompDrinkRate]
				   ,[wDrinkRate01],[wDrinkRate02],[wDrinkRate03],[wDrinkRate04],[wDrinkRate05],[wDrinkRate06],[wDrinkRate07],[wDrinkRate08],[wDrinkRate09],[wDrinkRate10]
				   ,[wIntroDrinkRate01],[wIntroDrinkRate02],[wStatus],[wUpdBy],[wUpdDt]
				   ,[wDrinkToCashRate],[wDrinkPeriod],[wDrinkStatus],[wUpdBy_Drink],[wUpdDt_Drink],[wEffectYearMth],[wExpireYearMth],[wDrinkToCashRate_Share],[wLineGrp]
				   ,[wAgentLevel01],[wAgentLevel02],[wAgentLevel03],[wAgentLevel04],[wAgentLevel05],[wAgentLevel06],[wAgentLevel07],[wAgentLevel08],[wAgentLevel09],[wAgentLevel10]
				   ,[wCurrCode],[wFxRate],[wSettleCurrCode],[wRemark],[wPlayType]
				)
				SELECT @sRidCurr,CAST(@sRidCurr AS VARCHAR(14)),s.wCompNo,s.wPeriodCodeIn,@sCurrChipcode,s.wSettleType,'I',@sCurrAgentCodeIn,s.wCompCodeIn
				   ,s.wAgentCodeIn01,s.wAgentCodeIn02,s.wAgentCodeIn03,s.wAgentCodeIn04,s.wAgentCodeIn05,s.wAgentCodeIn06,s.wAgentCodeIn07,s.wAgentCodeIn08,s.wAgentCodeIn09,s.wAgentCodeIn10
				   ,s.wIntroducerCodeIn01,s.wIntroducerCodeIn02,s.wRollTypeCode,s.wCompCommRate
				   ,s.wCommRate01,s.wCommRate02,s.wCommRate03,s.wCommRate04,s.wCommRate05,s.wCommRate06,s.wCommRate07,s.wCommRate08,s.wCommRate09,s.wCommRate10
				   ,s.wIntroCommRate01,s.wIntroCommRate02,s.wCompDrinkRate
				   ,s.wDrinkRate01,s.wDrinkRate02,s.wDrinkRate03,s.wDrinkRate04,s.wDrinkRate05,s.wDrinkRate06,s.wDrinkRate07,s.wDrinkRate08,s.wDrinkRate09,s.wDrinkRate10
				   ,s.wIntroDrinkRate01,s.wIntroDrinkRate02,s.wStatus,'1000000001',GETDATE()
				   ,s.wDrinkToCashRate,s.wDrinkPeriod,s.wDrinkStatus,'1000000001',GETDATE(),s.wEffectYearMth,s.wExpireYearMth,s.wDrinkToCashRate_Share,s.wLineGrp
				   ,s.wAgentLevel01,s.wAgentLevel02,s.wAgentLevel03,s.wAgentLevel04,s.wAgentLevel05,s.wAgentLevel06,s.wAgentLevel07,s.wAgentLevel08,s.wAgentLevel09,s.wAgentLevel10
				   ,@sCurrCurrCode,s.wFxRate,s.wSettleCurrCode,s.wRemark,s.wPlayType
				FROM cteAllSettleItemSet s
				WHERE s.RowID = @sRid_C_Def
				UNION ALL
				SELECT @sRidCurr+1,CAST(@sRidCurr+1 AS VARCHAR(14)),s.wCompNo,s.wPeriodCodeIn,@sCurrChipcode,s.wSettleType,'I',@sCurrAgentCodeIn,s.wCompCodeIn
				   ,s.wAgentCodeIn01,s.wAgentCodeIn02,s.wAgentCodeIn03,s.wAgentCodeIn04,s.wAgentCodeIn05,s.wAgentCodeIn06,s.wAgentCodeIn07,s.wAgentCodeIn08,s.wAgentCodeIn09,s.wAgentCodeIn10
				   ,s.wIntroducerCodeIn01,s.wIntroducerCodeIn02,s.wRollTypeCode,s.wCompCommRate
				   ,s.wCommRate01,s.wCommRate02,s.wCommRate03,s.wCommRate04,s.wCommRate05,s.wCommRate06,s.wCommRate07,s.wCommRate08,s.wCommRate09,s.wCommRate10
				   ,s.wIntroCommRate01,s.wIntroCommRate02,s.wCompDrinkRate
				   ,s.wDrinkRate01,s.wDrinkRate02,s.wDrinkRate03,s.wDrinkRate04,s.wDrinkRate05,s.wDrinkRate06,s.wDrinkRate07,s.wDrinkRate08,s.wDrinkRate09,s.wDrinkRate10
				   ,s.wIntroDrinkRate01,s.wIntroDrinkRate02,s.wStatus,'1000000001',GETDATE()
				   ,s.wDrinkToCashRate,s.wDrinkPeriod,s.wDrinkStatus,'1000000001',GETDATE(),s.wEffectYearMth,s.wExpireYearMth,s.wDrinkToCashRate_Share,s.wLineGrp
				   ,s.wAgentLevel01,s.wAgentLevel02,s.wAgentLevel03,s.wAgentLevel04,s.wAgentLevel05,s.wAgentLevel06,s.wAgentLevel07,s.wAgentLevel08,s.wAgentLevel09,s.wAgentLevel10
				   ,@sCurrCurrCode,s.wFxRate,s.wSettleCurrCode,s.wRemark,s.wPlayType
				FROM cteAllSettleItemSet s
				WHERE s.RowID = @sRid_CI_Def
				UNION ALL
				SELECT @sRidCurr+2,CAST(@sRidCurr+2 AS VARCHAR(14)),s.wCompNo,s.wPeriodCodeIn,@sCurrChipcode,s.wSettleType,'I',@sCurrAgentCodeIn,s.wCompCodeIn
				   ,s.wAgentCodeIn01,s.wAgentCodeIn02,s.wAgentCodeIn03,s.wAgentCodeIn04,s.wAgentCodeIn05,s.wAgentCodeIn06,s.wAgentCodeIn07,s.wAgentCodeIn08,s.wAgentCodeIn09,s.wAgentCodeIn10
				   ,s.wIntroducerCodeIn01,s.wIntroducerCodeIn02,s.wRollTypeCode,s.wCompCommRate
				   ,s.wCommRate01,s.wCommRate02,s.wCommRate03,s.wCommRate04,s.wCommRate05,s.wCommRate06,s.wCommRate07,s.wCommRate08,s.wCommRate09,s.wCommRate10
				   ,s.wIntroCommRate01,s.wIntroCommRate02,s.wCompDrinkRate
				   ,s.wDrinkRate01,s.wDrinkRate02,s.wDrinkRate03,s.wDrinkRate04,s.wDrinkRate05,s.wDrinkRate06,s.wDrinkRate07,s.wDrinkRate08,s.wDrinkRate09,s.wDrinkRate10
				   ,s.wIntroDrinkRate01,s.wIntroDrinkRate02,s.wStatus,'1000000001',GETDATE()
				   ,s.wDrinkToCashRate,s.wDrinkPeriod,s.wDrinkStatus,'1000000001',GETDATE(),s.wEffectYearMth,s.wExpireYearMth,s.wDrinkToCashRate_Share,s.wLineGrp
				   ,s.wAgentLevel01,s.wAgentLevel02,s.wAgentLevel03,s.wAgentLevel04,s.wAgentLevel05,s.wAgentLevel06,s.wAgentLevel07,s.wAgentLevel08,s.wAgentLevel09,s.wAgentLevel10
				   ,@sCurrCurrCode,s.wFxRate,s.wSettleCurrCode,s.wRemark,s.wPlayType
				FROM cteAllSettleItemSet s
				WHERE s.RowID = @sRid_I_Def
				UNION ALL
				SELECT @sRidCurr+3,CAST(@sRidCurr+3 AS VARCHAR(14)),s.wCompNo,s.wPeriodCodeIn,@sCurrChipcode,s.wSettleType,'I',@sCurrAgentCodeIn,s.wCompCodeIn
				   ,s.wAgentCodeIn01,s.wAgentCodeIn02,s.wAgentCodeIn03,s.wAgentCodeIn04,s.wAgentCodeIn05,s.wAgentCodeIn06,s.wAgentCodeIn07,s.wAgentCodeIn08,s.wAgentCodeIn09,s.wAgentCodeIn10
				   ,s.wIntroducerCodeIn01,s.wIntroducerCodeIn02,s.wRollTypeCode,s.wCompCommRate
				   ,s.wCommRate01,s.wCommRate02,s.wCommRate03,s.wCommRate04,s.wCommRate05,s.wCommRate06,s.wCommRate07,s.wCommRate08,s.wCommRate09,s.wCommRate10
				   ,s.wIntroCommRate01,s.wIntroCommRate02,s.wCompDrinkRate
				   ,s.wDrinkRate01,s.wDrinkRate02,s.wDrinkRate03,s.wDrinkRate04,s.wDrinkRate05,s.wDrinkRate06,s.wDrinkRate07,s.wDrinkRate08,s.wDrinkRate09,s.wDrinkRate10
				   ,s.wIntroDrinkRate01,s.wIntroDrinkRate02,s.wStatus,'1000000001',GETDATE()
				   ,s.wDrinkToCashRate,s.wDrinkPeriod,s.wDrinkStatus,'1000000001',GETDATE(),s.wEffectYearMth,s.wExpireYearMth,s.wDrinkToCashRate_Share,s.wLineGrp
				   ,s.wAgentLevel01,s.wAgentLevel02,s.wAgentLevel03,s.wAgentLevel04,s.wAgentLevel05,s.wAgentLevel06,s.wAgentLevel07,s.wAgentLevel08,s.wAgentLevel09,s.wAgentLevel10
				   ,@sCurrCurrCode,s.wFxRate,s.wSettleCurrCode,s.wRemark,s.wPlayType
				FROM cteAllSettleItemSet s
				WHERE s.RowID = @sRid_S_Def

				COMMIT
			END
			ELSE
			BEGIN
				SELECT 'Insert Fail. Missing Default Setting, wCompNo=' + CAST(@sCurrCompNo AS VARCHAR(4)) + ', wChipCode=' + @sCurrChipcode + ', wCurrCode=' + @sCurrCurrCode
			END

				--SELECT @sDrinkRate_C_Def = (wCompDrinkRate+ wDrinkRate01+ wDrinkRate02+ wDrinkRate03+ wDrinkRate04+ wDrinkRate05 + wDrinkRate06+ isnull(wDrinkRate07, 0)+ 
				--		isnull(wDrinkRate08, 0)+ isnull(wDrinkRate09, 0)+ isnull(wDrinkRate10, 0)+ wIntroDrinkRate01+ wIntroDrinkRate02)
				--	   @sCommRate_C_Def = 
				--FROM eSettleItemSet 
				--WHERE wCompNo = @sCurrCompNo AND wCurrCode = @sCurrCurrCode AND wChipCode = @sCurrChipcode AND wRollTypeCode = 'C'

				--EXEC util.CreateDefaultSettleItemSet @sCurrCompNo, @sCurrChipcode, @sCurrCurrCode, 'LIVE', 0,0,0,0,0,0,0,0, ''
				--EXEC util.CreateDefaultSettleItemSet @sCurrCompNo, @sCurrChipcode, @sCurrCurrCode, 'TEL', 0,0,0,0,0,0,0,0, ''


			select @sCurrCCC = min(wChipCurrCode) from #sTmpMissingLst where wChipCurrCode > @sCurrCCC
		END
		RETURN 0
	END TRY
	BEGIN CATCH
			SELECT error_message()
		RETURN - 1
	END CATCH
END

DROP TABLE #sTmpChipCurrCodeLst
DROP TABLE #sTmpMissingLst

END



GO
