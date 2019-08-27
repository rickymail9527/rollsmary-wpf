SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[CreateManilaSettleItemSetMissing]
(
	@pYearMth varchar(6),
	@pIsPreview		CHAR(1) = 'Y' -- Y: select only; N: insert record
)
/*
	EXEC [util].[CreateManilaSettleItemSetMissing] '201504', 'Y'
	----------------------------------------------------------------------
	-- Check Manila duplicate Setting
	select wcompno, wPeriodCodeIn, wRollTypeCode, wChipCode, wCurrCode, wPlayType, wAgentCodeIn, count(*) 
		from eSettleItemSet where wcompno In (select wCompNo from dbo.fnGetCompRollMode() WHERE wAllSelectMode='1')
		And wExpireYearMth ='' and wtype ='I'
		Group by wcompno, wPeriodCodeIn, wRollTypeCode, wChipCode, wCurrCode, wPlayType, wAgentCodeIn
			having count(*)>1
	---
	select * from eSettleItemSet where wcompno=34 and wAgentCodeIn='1000010317' and wPlayType='LIVE' and wCurrCode='cny' and wChipCode='phpb' and wRollTypeCode='C'
	---
	select wRollTypeCode, wChipCode, wCurrCode, wPlayType, wAgentCodeIn, * from eSettleItemSet s where wAgentCodeIn ='1000010317'
		and wcompno In (select wCompNo from dbo.fnGetCompRollMode() WHERE wAllSelectMode='1')
		and wExpireYearMth=''
		Order by s.wRollTypeCode, s.wChipCode, s.wCurrCode, s.wPlayType, s.wAgentCodeIn, RowID
*/
AS
BEGIN
	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)

	SELECT @sYear = LEFT(@pYearMth ,4)
	SELECT @sMonth = RIGHT(@pYearMth, 2)

	DECLARE @sCurrCCC VARCHAR(30),
			@sCurrCompNo	INT,
			@sCurrCageCodeIn VARCHAR(14),
			@sCurrCageCode NVARCHAR(50),
			@sCurrPlayType	VARCHAR(10),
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
		wAgentCodeIn varchar(14),
		--wChipCurrCode	VARCHAR(30)
		wCompNo			INT,
		wCageCodeIn		VARCHAR(14),
		wChipCode		VARCHAR(10),
		wCurrCode		CHAR(3),
		wPlayType		VARCHAR(10),
	)


	CREATE TABLE #sTmpMissingLst
	(
		--wRollTranRid	BIGINT,
		wAgentCodeIn	VARCHAR(14),
		wChipCurrCode	VARCHAR(30),
		wCompNo			INT,
		wCageCodeIn		VARCHAR(14),
		wChipCode		VARCHAR(10),
		wCurrCode		CHAR(3),
		wPlayType		VARCHAR(10),
	)

	----

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;WITH cteAllRollTranDtl AS (
			  SELECT ertd.wAgentCodeIn, ertd.wCompNo, ertd.wYear, ertd.wMonth FROM dbo.eRollTranDtl AS ertd WITH (NOLOCK)
			  UNION ALL
			  SELECT vrtd.wAgentCodeIn, vrtd.wCompNo, vrtd.wYear, vrtd.wMonth FROM arch.vwRollTranDtl AS vrtd WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			),
		   cteAllSettleItemSet AS (
			  SELECT wAgentCodeIn, wCageCodeIn, wCompNo, wChipCode, wCurrCode, wPlayType, wType, wEffectYearMth, wExpireYearMth FROM dbo.eSettleItemSet AS esis
			  UNION ALL
			  SELECT wAgentCodeIn, wCageCodeIn, wCompNo, wChipCode, wCurrCode, wPlayType, wType, wEffectYearMth, wExpireYearMth FROM arch.vwBPlaySettleItemSet AS vbpsis
		   )
	INSERT INTO #sTmpChipCurrCodeLst ( wAgentCodeIn, wCompNo, wCageCodeIn, wChipCode, wCurrCode, wPlayType )
		SELECT Distinct s.wAgentCodeIn, s.wCompNo, s.wCageCodeIn, isnull(s.wChipCode,''), isnull(s.wCurrCode,''), isnull(s.wPlayType,'') 
			--(CAST(s.wCompNo AS VARCHAR(2))+s.wChipCode+s.wCurrCode+isnull(s.wPlayType,'')) 
			from cteAllSettleItemSet	s
		WHERE 
			s.wType = 'I' AND s.wCompNo IN (Select wCompno FROM  dbo.fnGetCompRollMode() WHERE wAllSelectMode='1')  -- ONLY 馬尼拉compNo																		
			AND s.wEffectYearMth <= @pYearMth AND (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)
			AND s.wAgentCodeIn In (Select rd.wAgentCodeIn From cteAllRollTranDtl rd
					Where rd.wCompNo IN (Select wCompno FROM  dbo.fnGetCompRollMode() WHERE wAllSelectMode='1') 
						  AND rd.wYear+rd.wMonth = @pYearMth)
	--SELECT * from #sTmpChipCurrCodeLst;return;

	;WITH cteAllRollTran AS (
			  SELECT ert.wAgentCodeIn, ert.wCompNo, ert.wChipCode, ert.wCurrCode, ert.wPlayType, ert.wTranNo, ert.wShowType FROM dbo.eRollTran AS ert WITH (NOLOCK)
			  UNION ALL
			  SELECT vrt.wAgentCodeIn, vrt.wCompNo, vrt.wChipCode, vrt.wCurrCode, vrt.wPlayType, vrt.wTranNo, vrt.wShowType FROM arch.vwRollTran AS vrt WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			),
			cteAllRollTranDtl AS (
			  SELECT ertd.wCageCodeIn, ertd.wTranNo, ertd.wYear, ertd.wMonth FROM dbo.eRollTranDtl AS ertd WITH (NOLOCK)
			  UNION ALL
			  SELECT vrtd.wCageCodeIn, vrtd.wTranNo, vrtd.wYear, vrtd.wMonth FROM arch.vwRollTranDtl AS vrtd WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			)
	INSERT INTO #sTmpMissingLst	( wAgentCodeIn, wChipCurrCode, wCompNo, wCageCodeIn, wChipCode, wCurrCode, wPlayType )
		SELECT r.wAgentCodeIn,
		wChipCurrCode = (CAST(r.wCompNo AS VARCHAR(2))+r.wChipCode+r.wCurrCode+isnull(r.wPlayType,'')),
		r.wCompNo, rd.wCageCodeIn, r.wChipCode, r.wCurrCode, isnull(r.wPlayType,'') as wPlayType
		FROM cteAllRollTranDtl rd WITH (NOLOCK)
			Inner Join cteAllRollTran r WITH (NOLOCK) on r.wTranNo=rd.wTranNo
			LEFT JOIN dbo.mCompany mc ON r.wCompNo = mc.wCompNo 
			Left Join dbo.vwManilaRollCombo mr on mr.wLocationGrp = mc.wLocationGrp AND  mr.wPlayType=isnull(r.wPlayType,'') And mr.wChipCode=r.wChipCode And
				mr.wCurrCode=r.wCurrCode And  isnull(mr.wShowType,'') = isnull(r.wShowType,'')
			Left join #sTmpChipCurrCodeLst tt on tt.wAgentCodeIn=r.wAgentCodeIn And 
				tt.wCompNo=r.wCompNo And tt.wChipCode=isnull(r.wChipCode,'') And tt.wCurrCode=isnull(r.wCurrCode,'') And tt.wPlayType=isnull(r.wPlayType,'')
				--tt.wChipCurrCode =(CAST(r.wCompNo AS VARCHAR(2))+r.wChipCode+r.wCurrCode+isnull(r.wPlayType,'')) 
		WHERE 
			--(CAST(r.wCompNo AS VARCHAR(2))+r.wChipCode+r.wCurrCode+isnull(r.wPlayType,''))
			--NOT IN (SELECT wChipCurrCode FROM #sTmpChipCurrCodeLst)
			tt.wAgentCodeIn is null
			AND r.wCompNo IN (Select wCompno FROM  dbo.fnGetCompRollMode() WHERE wAllSelectMode='1')  -- ONLY 馬尼拉compNo
			AND rd.wYear+rd.wMonth = @pYearMth
			And isnull(r.wShowType,'') In ('','BX','B','BG','E','BE')
			AND mr.wChipCode is not null		
		GROUP BY r.wAgentCodeIn, r.wCompNo, rd.wCageCodeIn, r.wChipCode, r.wCurrCode, isnull(r.wPlayType,'')
		ORDER BY wChipCurrCode
	SELECT * from #sTmpMissingLst;

	--------------------
	IF @pIsPreview = 'N'
	BEGIN
		BEGIN TRY
			Declare @sPeriodCodeIn varchar(14)
			Declare @sFxRate NUMERIC(12,6)	
			Declare @sUpdBy bigint
			Declare @sUpdDt datetime
			SET @sUpdBy = 1000000001
			SET @sUpdDt = GETDATE()		
			---------------
			DECLARE g_cursor CURSOR FOR
				SELECT wChipCode, wCompNo, wCageCodeIn, isnull(wPlayType,''), wCurrCode, wAgentCodeIn from #sTmpMissingLst
			OPEN g_cursor;
			FETCH NEXT FROM g_cursor INTO @sCurrChipcode, @sCurrCompNo, @sCurrCageCodeIn, @sCurrPlayType, @sCurrCurrCode, @sCurrAgentCodeIn
			WHILE @@FETCH_STATUS = 0
			BEGIN
				--SELECT @sCurrChipcode = wChipCode,
				--		@sCurrCompNo = wCompNo,
				--		@sCurrPlayType = isnull(wPlayType,''),
				--		@sCurrCurrCode = wCurrCode,
				--		--@sCurrRollTranRid = wRollTranRid,
				--		@sCurrAgentCodeIn = wAgentCodeIn
				--	FROM #sTmpMissingLst WHERE wChipCurrCode = @sCurrCCC
				SET @sCurrCageCode = (SELECT TOP 1 mc.wCageCode FROM dbo.mCage mc WHERE mc.wCompNo = @sCurrCompNo AND mc.wCageCodeIn = mc.wCageCodeIn)
		
				SET @sPeriodCodeIn = convert(varchar(10), @sCurrCompNo) + '_' + @pYearMth + '_' + @sCurrCageCode
				SET @sFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList(@sCurrCurrCode, 'HKD', @pYearMth, '', '')), 0)
				--select @sCurrChipcode, @sCurrCompNo, @sCurrPlayType, @sCurrCurrCode, @sCurrAgentCodeIn
				--EXEC dbo.spaManilaSettleItemSet @sCurrCompNo,@sCurrAgentCodeIn,@sPeriodCodeIn,@sCurrCurrCode,@sFxRate,@sCurrChipcode,@sCurrPlayType,@pYearMth,@sUpdBy,@sUpdDt
				EXEC spa.SetManilaSettleItemSet @sCurrCompNo,@sCurrAgentCodeIn,@sPeriodCodeIn,@sCurrCurrCode,@sFxRate,@sCurrChipcode,@sCurrPlayType,@pYearMth,@sUpdBy,@sUpdDt
			
				/*
				-- Get Default ItemSet
				SELECT @sRid_C_Def = RowID FROM eSettleItemSet 
				WHERE wCompNo = @sCurrCompNo AND wCurrCode = @sCurrCurrCode AND wChipCode = @sCurrChipcode AND isnull(wPlayType,'') = @sCurrPlayType AND wRollTypeCode = 'C' AND wType = 'D'

				SELECT @sRid_CI_Def = RowID FROM eSettleItemSet 
				WHERE wCompNo = @sCurrCompNo AND wCurrCode = @sCurrCurrCode AND wChipCode = @sCurrChipcode AND isnull(wPlayType,'') = @sCurrPlayType AND wRollTypeCode = 'CI' AND wType = 'D'

				SELECT @sRid_I_Def = RowID FROM eSettleItemSet 
				WHERE wCompNo = @sCurrCompNo AND wCurrCode = @sCurrCurrCode AND wChipCode = @sCurrChipcode AND isnull(wPlayType,'') = @sCurrPlayType AND wRollTypeCode = 'I' AND wType = 'D'

				SELECT @sRid_S_Def = RowID FROM eSettleItemSet 
				WHERE wCompNo = @sCurrCompNo AND wCurrCode = @sCurrCurrCode AND wChipCode = @sCurrChipcode AND isnull(wPlayType,'') = @sCurrPlayType AND wRollTypeCode = 'S' AND wType = 'D'

				IF @sRid_C_Def is not null AND @sRid_CI_Def is not null AND @sRid_I_Def is not null AND @sRid_S_Def is not null
				BEGIN
				
					BEGIN TRAN

					exec dbo.spaGetRowID @sCurrCompNo, 'eSettleItemSet', 4, @sRidCurr output
					set @sRidCurr -= 3

					INSERT INTO eSettleItemSet ([RowID],[wItemSetCodeIn],[wCompNo],[wPeriodCodeIn],[wChipCode],[wSettleType],[wType],[wAgentCodeIn],[wCompCodeIn]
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
					SELECT @sRidCurr,CAST(@sRidCurr AS VARCHAR(20)),s.[wCompNo],s.[wPeriodCodeIn],@sCurrChipcode,s.[wSettleType],'I',@sCurrAgentCodeIn,[wCompCodeIn]
					   ,[wAgentCodeIn01],[wAgentCodeIn02],[wAgentCodeIn03],[wAgentCodeIn04],[wAgentCodeIn05],[wAgentCodeIn06],[wAgentCodeIn07],[wAgentCodeIn08],[wAgentCodeIn09],[wAgentCodeIn10]
					   ,[wIntroducerCodeIn01],[wIntroducerCodeIn02],[wRollTypeCode],[wCompCommRate]
					   ,[wCommRate01],[wCommRate02],[wCommRate03],[wCommRate04],[wCommRate05],[wCommRate06],[wCommRate07],[wCommRate08],[wCommRate09],[wCommRate10]
					   ,[wIntroCommRate01],[wIntroCommRate02],[wCompDrinkRate]
					   ,[wDrinkRate01],[wDrinkRate02],[wDrinkRate03],[wDrinkRate04],[wDrinkRate05],[wDrinkRate06],[wDrinkRate07],[wDrinkRate08],[wDrinkRate09],[wDrinkRate10]
					   ,[wIntroDrinkRate01],[wIntroDrinkRate02],s.[wStatus],'1000000001',GETDATE()
					   ,[wDrinkToCashRate],[wDrinkPeriod],[wDrinkStatus],'1000000001',GETDATE(),[wEffectYearMth],[wExpireYearMth],[wDrinkToCashRate_Share],[wLineGrp]
					   ,[wAgentLevel01],[wAgentLevel02],[wAgentLevel03],[wAgentLevel04],[wAgentLevel05],[wAgentLevel06],[wAgentLevel07],[wAgentLevel08],[wAgentLevel09],[wAgentLevel10]
					   ,@sCurrCurrCode,[wFxRate],[wSettleCurrCode],[wRemark],[wPlayType]
					FROM eSettleItemSet s
					WHERE s.RowID = @sRid_C_Def
					UNION ALL
					SELECT @sRidCurr+1,CAST(@sRidCurr+1 AS VARCHAR(20)),s.[wCompNo],s.[wPeriodCodeIn],@sCurrChipcode,s.[wSettleType],'I',@sCurrAgentCodeIn,[wCompCodeIn]
					   ,[wAgentCodeIn01],[wAgentCodeIn02],[wAgentCodeIn03],[wAgentCodeIn04],[wAgentCodeIn05],[wAgentCodeIn06],[wAgentCodeIn07],[wAgentCodeIn08],[wAgentCodeIn09],[wAgentCodeIn10]
					   ,[wIntroducerCodeIn01],[wIntroducerCodeIn02],[wRollTypeCode],[wCompCommRate]
					   ,[wCommRate01],[wCommRate02],[wCommRate03],[wCommRate04],[wCommRate05],[wCommRate06],[wCommRate07],[wCommRate08],[wCommRate09],[wCommRate10]
					   ,[wIntroCommRate01],[wIntroCommRate02],[wCompDrinkRate]
					   ,[wDrinkRate01],[wDrinkRate02],[wDrinkRate03],[wDrinkRate04],[wDrinkRate05],[wDrinkRate06],[wDrinkRate07],[wDrinkRate08],[wDrinkRate09],[wDrinkRate10]
					   ,[wIntroDrinkRate01],[wIntroDrinkRate02],s.[wStatus],'1000000001',GETDATE()
					   ,[wDrinkToCashRate],[wDrinkPeriod],[wDrinkStatus],'1000000001',GETDATE(),[wEffectYearMth],[wExpireYearMth],[wDrinkToCashRate_Share],[wLineGrp]
					   ,[wAgentLevel01],[wAgentLevel02],[wAgentLevel03],[wAgentLevel04],[wAgentLevel05],[wAgentLevel06],[wAgentLevel07],[wAgentLevel08],[wAgentLevel09],[wAgentLevel10]
					   ,@sCurrCurrCode,[wFxRate],[wSettleCurrCode],[wRemark],[wPlayType]
					FROM eSettleItemSet s
					WHERE s.RowID = @sRid_CI_Def
					UNION ALL
					SELECT @sRidCurr+2,CAST(@sRidCurr+2 AS VARCHAR(20)),s.[wCompNo],s.[wPeriodCodeIn],@sCurrChipcode,s.[wSettleType],'I',@sCurrAgentCodeIn,[wCompCodeIn]
					   ,[wAgentCodeIn01],[wAgentCodeIn02],[wAgentCodeIn03],[wAgentCodeIn04],[wAgentCodeIn05],[wAgentCodeIn06],[wAgentCodeIn07],[wAgentCodeIn08],[wAgentCodeIn09],[wAgentCodeIn10]
					   ,[wIntroducerCodeIn01],[wIntroducerCodeIn02],[wRollTypeCode],[wCompCommRate]
					   ,[wCommRate01],[wCommRate02],[wCommRate03],[wCommRate04],[wCommRate05],[wCommRate06],[wCommRate07],[wCommRate08],[wCommRate09],[wCommRate10]
					   ,[wIntroCommRate01],[wIntroCommRate02],[wCompDrinkRate]
					   ,[wDrinkRate01],[wDrinkRate02],[wDrinkRate03],[wDrinkRate04],[wDrinkRate05],[wDrinkRate06],[wDrinkRate07],[wDrinkRate08],[wDrinkRate09],[wDrinkRate10]
					   ,[wIntroDrinkRate01],[wIntroDrinkRate02],s.[wStatus],'1000000001',GETDATE()
					   ,[wDrinkToCashRate],[wDrinkPeriod],[wDrinkStatus],'1000000001',GETDATE(),[wEffectYearMth],[wExpireYearMth],[wDrinkToCashRate_Share],[wLineGrp]
					   ,[wAgentLevel01],[wAgentLevel02],[wAgentLevel03],[wAgentLevel04],[wAgentLevel05],[wAgentLevel06],[wAgentLevel07],[wAgentLevel08],[wAgentLevel09],[wAgentLevel10]
					   ,@sCurrCurrCode,[wFxRate],[wSettleCurrCode],[wRemark],[wPlayType]
					FROM eSettleItemSet s
					WHERE s.RowID = @sRid_I_Def
					UNION ALL
					SELECT @sRidCurr+3,CAST(@sRidCurr+3 AS VARCHAR(20)),s.[wCompNo],s.[wPeriodCodeIn],@sCurrChipcode,s.[wSettleType],'I',@sCurrAgentCodeIn,[wCompCodeIn]
					   ,[wAgentCodeIn01],[wAgentCodeIn02],[wAgentCodeIn03],[wAgentCodeIn04],[wAgentCodeIn05],[wAgentCodeIn06],[wAgentCodeIn07],[wAgentCodeIn08],[wAgentCodeIn09],[wAgentCodeIn10]
					   ,[wIntroducerCodeIn01],[wIntroducerCodeIn02],[wRollTypeCode],[wCompCommRate]
					   ,[wCommRate01],[wCommRate02],[wCommRate03],[wCommRate04],[wCommRate05],[wCommRate06],[wCommRate07],[wCommRate08],[wCommRate09],[wCommRate10]
					   ,[wIntroCommRate01],[wIntroCommRate02],[wCompDrinkRate]
					   ,[wDrinkRate01],[wDrinkRate02],[wDrinkRate03],[wDrinkRate04],[wDrinkRate05],[wDrinkRate06],[wDrinkRate07],[wDrinkRate08],[wDrinkRate09],[wDrinkRate10]
					   ,[wIntroDrinkRate01],[wIntroDrinkRate02],s.[wStatus],'1000000001',GETDATE()
					   ,[wDrinkToCashRate],[wDrinkPeriod],[wDrinkStatus],'1000000001',GETDATE(),[wEffectYearMth],[wExpireYearMth],[wDrinkToCashRate_Share],[wLineGrp]
					   ,[wAgentLevel01],[wAgentLevel02],[wAgentLevel03],[wAgentLevel04],[wAgentLevel05],[wAgentLevel06],[wAgentLevel07],[wAgentLevel08],[wAgentLevel09],[wAgentLevel10]
					   ,@sCurrCurrCode,[wFxRate],[wSettleCurrCode],[wRemark],[wPlayType]
					FROM eSettleItemSet s
					WHERE s.RowID = @sRid_S_Def

					COMMIT
			
				END
				ELSE
				BEGIN
					SELECT 'Insert Fail. Missing Default Setting, wCompNo=' + CAST(@sCurrCompNo AS VARCHAR(4)) + ', wChipCode=' + @sCurrChipcode + ', wCurrCode=' + @sCurrCurrCode
				END
				*/

					--SELECT @sDrinkRate_C_Def = (wCompDrinkRate+ wDrinkRate01+ wDrinkRate02+ wDrinkRate03+ wDrinkRate04+ wDrinkRate05 + wDrinkRate06+ isnull(wDrinkRate07, 0)+ 
					--		isnull(wDrinkRate08, 0)+ isnull(wDrinkRate09, 0)+ isnull(wDrinkRate10, 0)+ wIntroDrinkRate01+ wIntroDrinkRate02)
					--	   @sCommRate_C_Def = 
					--FROM eSettleItemSet 
					--WHERE wCompNo = @sCurrCompNo AND wCurrCode = @sCurrCurrCode AND wChipCode = @sCurrChipcode AND wRollTypeCode = 'C'

					--EXEC util.CreateDefaultSettleItemSet @sCurrCompNo, @sCurrChipcode, @sCurrCurrCode, 'LIVE', 0,0,0,0,0,0,0,0, ''
					--EXEC util.CreateDefaultSettleItemSet @sCurrCompNo, @sCurrChipcode, @sCurrCurrCode, 'TEL', 0,0,0,0,0,0,0,0, ''

				--select @sCurrCCC = min(wChipCurrCode) from #sTmpMissingLst where wChipCurrCode > @sCurrCCC
				------
				FETCH NEXT FROM g_cursor INTO @sCurrChipcode, @sCurrCompNo, @sCurrCageCodeIn, @sCurrPlayType, @sCurrCurrCode, @sCurrAgentCodeIn
			END
			CLOSE g_cursor;
			DEALLOCATE g_cursor;
	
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
