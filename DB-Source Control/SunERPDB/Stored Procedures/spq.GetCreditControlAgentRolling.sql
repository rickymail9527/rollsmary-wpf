SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAgentRolling]
    (
	/*
	版面: 信貸 - 業績紀錄 - 轉碼
	2020-06-28 OP#29498, eSettleItemSet 改為用 eSettleItemSetV2， 去掉wPlayType & join

	EXEC spq.GetCreditControlAgentRolling '1000031235','201510','Y', 1, 20
	EXEC spq.GetCreditControlAgentRolling '1000031235','201510','N', 1, 20
	*/
      @pAgentCodeIn VARCHAR(14) ,
      @pYearMth VARCHAR(6) ,
      @pIncludeDownLine CHAR(1), -- 顯示全線轉碼狀況 filter
	  @pPageNum INT,
	  @pPageSize INT 
    )
AS
    BEGIN
        SET NOCOUNT ON;

	DECLARE 
	@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
    @sYearMth VARCHAR(6) = @pYearMth,
    @sIncludeDownLine CHAR(1) = @pIncludeDownLine,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) <= 0 THEN 10 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;

	

			/*
	DECLARE @sRtnLst TABLE
	(
    	SeqNo						INT,
		Title						NVARCHAR(50)
		CurrCode					VARCHAR(3), -- 貨幣
		Rolling						NUMERIC (22, 4), -- 轉碼數(萬)
		TotBasicRateAmount			NUMERIC (18, 4), -- 實出佣金 (萬)
		TotIOURateDiffAmount		NUMERIC (18, 4), -- Ｍ特批佣金差額
		RecordCount					INT
       
        
	);
	SELECT * FROM @sRtnLst return
	--*/

		DECLARE @sYear VARCHAR(4)
		DECLARE @sMonth NVARCHAR(2);

		DECLARE @sTotIOURateDiffAmount NUMERIC(18,4) = 0, --2018-08-29  OP#21412  UI上要加上佣差金額 (1.只有8月31 第1更 之後開的marker 單才需要算.2.如果Marker 單過期了 佣差直接show 0 就可以了)
	    @sShiftStartDateTime DATETIME2(7),--8月31 第1更 開始時間
		@sBase INT = 10000,
	    @sIsDisableCheckStartDate VARCHAR(1), --  dbo.mSysTable 'IS_DISABLE_IOURATEDIFF_CHECK_START_DATE' 為了方便UAT, 加上此設置, Y:取消Check日期 N或沒有值: Check
		@sCutOffDate DATETIME --用于計算Marker 單是否過期

		SELECT @sYear = LEFT(@sYearMth, 4)
		SELECT @sMonth = RIGHT(@sYearMth, 2)

		--2018-08-29  OP#21412  UI上要加上佣差金額
		SET @sCutOffDate = CONVERT(date, GETDATE());
		SELECT @sIsDisableCheckStartDate = wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'IS_DISABLE_IOURATEDIFF_CHECK_START_DATE'; --為了方便UAT, 加上此設置, Y:取消Check日期 N或沒有值: Check
		SET @sIsDisableCheckStartDate = ISNULL(@sIsDisableCheckStartDate,'');
		SELECT @sShiftStartDateTime = MIN(cs.wStartDateTime)  FROM RollsMary.dbo.eCompShift AS cs WHERE cs.wDate = '2018-08-31' AND cs.wShift = '1';

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(@sYearMth + '01')
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @sYearMth + '01' ;
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheRollTran OUTPUT;

	    --2018-10-04 @sEndDateStr用于Check Agent 是否是股東的時間Filter(dbo.eCreditTran wCurDateTime<=@sEndDateStr), 算M特批佣金差額
		DECLARE @sEndDateStr VARCHAR(8), @sDefaultMainCompNo INT = 95, @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001'

		SELECT @sEndDateStr= Convert(varchar(8), wEndDate, 112) 
			FROM RollsMary.dbo.mSettlePeriod 
			 WHERE wCompNo=@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And wYear + wMonth = @sYearMth

        IF ( @sIncludeDownLine != 'Y' ) BEGIN --不包括下線
		;WITH cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM RollsMary.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y' 
			UNION ALL
			Select RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM RollsMary.dbo.eRollTranDtl WITH (nolock)
		),
		cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode,wCageCodeIn, wPlayType from RollsMary.arch.vwRollTran WITH (nolock) WHERE wAgentCodeIn = @sAgentCodeIn AND @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode,wCageCodeIn, wPlayType from RollsMary.dbo.eRollTran WITH (nolock) WHERE wAgentCodeIn = @sAgentCodeIn 
		),
		cteRollingFilterList AS ( 
			SELECT  erd.RowID,
					erd.wTranNo,
					er.wCurrCode ,
                    erd.wRolling ,
					erd.wFxRateChip,
					erd.wFxRate,
					er.wCompNo,
				   er.wCageCodeIn
			FROM cteAllRollTranDtl erd WITH (nolock)
				INNER JOIN cteAllRollTran er WITH (nolock) ON erd.wTranNo = er.wTranNo
			WHERE    er.wAgentCodeIn = @sAgentCodeIn
					AND erd.wYear = @sYear
					AND erd.wMonth = @sMonth

			)
			SELECT *  INTO #RollingFilterListN FROM cteRollingFilterList ; --turn 速度


		;WITH cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM RollsMary.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM RollsMary.dbo.eRollTranDtl WITH (nolock)
		),
		cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode,wCageCodeIn, wPlayType from RollsMary.arch.vwRollTran WITH (nolock) WHERE wAgentCodeIn = @sAgentCodeIn AND @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode,wCageCodeIn, wPlayType from RollsMary.dbo.eRollTran WITH (nolock) WHERE wAgentCodeIn = @sAgentCodeIn
		), cteRolling AS ( 
			SELECT  ml.wTitle ,
					erd.wCurrCode ,
					SUM(erd.wRolling) AS wRolling ,
                    SUM(erd.wRolling * wFxRateChip * erd.wFxRate) AS wRollingHKD,
					mc.wLocation 
			FROM #RollingFilterListN erd
                INNER JOIN RollsMary.dbo.mCompany mc ON erd.wCompNo = mc.wCompNo
                INNER JOIN RollsMary.dbo.mLookUp ml ON mc.wLocation = ml.wCode AND ml.wType = 'COUNTRY'	
			GROUP BY ml.wTitle ,erd.wCurrCode, mc.wLocation 
		),
		cteAllIOUTran AS (
			SELECT wAgentCodeIn, wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType, wCurDateTime,wCreditDay,wRollSource FROM RollsMary.dbo.eIOUTran AS eit
			UNION ALL
			SELECT wAgentCodeIn,wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType,wCurDateTime,wCreditDay,wRollSource FROM RollsMary.arch.vwIOUTran AS vit
		),	
		cteRollTranDtlIOURatio AS(
			SELECT rtdi.wRollTypeCode,rt.wPlayType,rtdi.wRatio,rtdi.wAmount,rtdi.wIOURefNo,iou.wCurDateTime,
			roll.wCompNo, roll.wCurrCode,roll.wCageCodeIn,iou.wAgentCodeIn,
			    wIsIOUOverdue = CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) < @sCutOffDate  THEN 'Y' ELSE 'N' END		  
			FROM RollsMary.dbo.eRollTranDtlIOURatio rtdi  INNER JOIN
				 cteAllRollTranDtl AS rtd ON rtd.RowID = rtdi.wReferRID INNER JOIN
				 cteAllRollTran AS rt ON rtd.wTranNo = rt.wTranNo INNER JOIN
				#RollingFilterListN  roll ON rtdi.wReferRID = roll.RowID  
				INNER JOIN cteAllIOUTran iou ON iou.wRefNo = rtdi.wIOURefNo AND iou.wTranType IN ('SO', 'IO', 'CIO')
		   WHERE iou.wAgentCodeIn = @sAgentCodeIn
				AND 
					iou.wRollSource IN('CREDIT','CIO','IOU') -- 2018-09-30 1.只看 IOU 單 借貸來源 IN(批額, IOU, 公U) iou.wRollSource IN('CREDIT','CIO','IOU') 2.還有只COMPARE ROLLTYPRCODE IN ('I','CI') wRollTypeCode IN ('I','CI')	 
				AND 
					rtdi.wRollTypeCode IN ('I','CI')
			--INNER JOIN  RollsMary.dbo.eRollTranDtl rtd ON rtdi.wReferRID = rtd.RowID
		),		
		cteHasCapital AS( --2018-10-04 用于Check 股東, 算M特批佣金差額
			 SELECT e.wAgentCodeIn AS wAgentCodeInCapital
			   FROM RollsMary.dbo.eCreditTran e
			   INNER JOIN (
					  SELECT wAgentCodeIn,
							 e.wCurrCode,
							 max(wCurDateTime) AS wInputDateTime
					  FROM RollsMary.dbo.eCreditTran e
					  WHERE convert(VARCHAR(8), wCurDateTime, 112) <= @sEndDateStr
					  GROUP BY wAgentCodeIn,
							 e.wCurrCode
					  ) c
					  ON e.wAgentCodeIn = c.wAgentCodeIn
							 AND e.wCurrCode = c.wCurrCode
							 AND e.wCurDateTime = c.wInputDateTime
			   WHERE (
							 e.wCapitalAmt > 0
							 OR e.wForeignCapitalAmt > 0
							 )
					  AND Convert(VARCHAR(8), e.wCurDateTime, 112) <= @sEndDateStr
			   GROUP BY e.wAgentCodeIn
		),	
		cteSettleItemSet
		AS (
			SELECT 
				esis.wCompNo,
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
				esis.wCommRate02+esis.wCommRate10 AS wShareCommRate,
				esis.wCommRate10
			FROM RollsMary.dbo.eSettleItemSetV2 esis
			WHERE esis.wType = 'D'
				AND esis.wExpireYearMth = ''
				AND esis.wLineGrp = ''
				AND esis.wRollTypeCode <> 'C'
			GROUP BY esis.wCompNo, --2018-09-06 IOURateDiff加上Group by , 因為有重復
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				esis.wCommRate02+esis.wCommRate10,
				esis.wCommRate10
			),
			cteAllIOURateDiff AS(
				   SELECT 
					esis.wCompNo,
					esis.wCageCodeIn,
					esis.wCurrCode,
					esis.wRollTypeCode,
					--esis.wPlayType,
					esis.wAgentCodeIn,
					--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
					-- RollsMary.dbo.fnGetSettleItemSetBasicRate(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wBasicRate,
					-- RollsMary.dbo.fnGetSettleItemSetIOURateDiff(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wIOURateDiff
					
					--2018-10-02 如果AGENTCODEIN = AGENTCODEIN03 , 需要當做股東看, 所以對扣時LOGIC 都要看公司DEFAULT 的股東欄  并且要Agent自己的佣金要取wCommRate03
					--2018-10-04 Logic 修改 1.不論任何AGENT, 果個AGENT只要有股本係我地公司,我地就用佢的佣金SETTING 同 公司DEFAULT (股東+代理)佣金設定 黎COMPARE,2.其他CASE 就用佢的佣金SETTING 同 公司DEFAULT (代理)佣金設定 黎COMPARE
				    RollsMary.dbo.fnGetSettleItemSetBasicRateV2(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn03,esis.wAgentCodeIn10,hcpt.wAgentCodeInCapital,esis.wCommRate02,esis.wCommRate03,esis.wCommRate10,ISNULL(csis.wShareCommRate,0),ISNULL(csis.wCommRate10,0)) AS wBasicRate,
					RollsMary.dbo.fnGetSettleItemSetIOURateDiffV2(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn03,esis.wAgentCodeIn10,hcpt.wAgentCodeInCapital,esis.wCommRate02,esis.wCommRate03,esis.wCommRate10,ISNULL(csis.wShareCommRate,0),ISNULL(csis.wCommRate10,0)) AS wIOURateDiff
				FROM cteSettleItemSet csis
				INNER JOIN RollsMary.dbo.eSettleItemSetV2 esis
					ON esis.wCompNo = csis.wCompNo
						AND esis.wCageCodeIn = csis.wCageCodeIn
						AND esis.wRollTypeCode = csis.wRollTypeCode
						AND esis.wCurrCode = csis.wCurrCode
				LEFT JOIN  cteHasCapital AS hcpt --2018-10-04 用于Check 股東, 算M特批佣金差額
					 ON esis.wAgentCodeIn = hcpt.wAgentCodeInCapital
				WHERE 
					-- esis.wExpireYearMth = ''
					--2018-10-04 參照[spq].[GetCommRate_Settlement] 月結數據不一致,所以eSettleItemSet加上 wEffectYearMth Filter
                      esis.wEffectYearMth <= @sYearMth And (esis.wExpireYearMth='' or esis.wExpireYearMth>= @sYearMth)
					AND esis.wRollTypeCode <> 'C'
					AND esis.wType = 'I'
					AND esis.wStatus = 'C'
				),
			cteAllIOURateDiffGroup AS(  --2018-09-06 IOURateDiff加上Group by , 因為有重復
				  SELECT  aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode,MAX(aird.wBasicRate) AS wBasicRate,MAX(aird.wIOURateDiff) AS wIOURateDiff
					FROM cteAllIOURateDiff aird
					GROUP BY aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode--,aird.wPlayType				
			),
			cteIOURateDiffList AS(
			SELECT 
				esis.wCompNo,
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				esis.wBasicRate,
			    esis.wIOURateDiff,
				rtdir.wAmount,
				rtdir.wIOURefNo,
				rtdir.wRatio,
				rtdir.wCurDateTime,
				rtdir.wIsIOUOverdue
			FROM cteAllIOURateDiffGroup esis
			INNER JOIN cteRollTranDtlIOURatio rtdir
				ON esis.wCompNo = rtdir.wCompNo 
					AND esis.wCageCodeIn = rtdir.wCageCodeIn
					AND esis.wCurrCode = rtdir.wCurrCode
					AND esis.wRollTypeCode = rtdir.wRollTypeCode
					AND esis.wAgentCodeIn = rtdir.wAgentCodeIn
					--AND esis.wPlayType = rtdir.wPlayType	
			),
		  cteIOURateDiffAmt AS(
			SELECT wTotBasicRateAmount = SUM(CASE WHEN  ird.wIsIOUOverdue = 'N' AND (@sIsDisableCheckStartDate = 'Y' OR ird.wCurDateTime >= @sShiftStartDateTime) THEN  IIF(ird.wIOURateDiff < 0, ird.wBasicRate - ird.wIOURateDiff,ird.wBasicRate) * ird.wAmount ELSE 0 END),
				   wTotIOURateDiffAmount  = SUM(CASE WHEN  ird.wIsIOUOverdue = 'N' AND (@sIsDisableCheckStartDate = 'Y' OR ird.wCurDateTime >= @sShiftStartDateTime) THEN IIF(ird.wIOURateDiff < 0, 0,ird.wIOURateDiff) * ird.wAmount ELSE 0 END),
				   ird.wCurrCode
				FROM cteIOURateDiffList ird
				GROUP BY 	ird.wCurrCode	
		 ),
		 cteRolling2 AS(
			SELECT r.wTitle, r.wCurrCode, r.wRolling, r.wRollingHKD,ISNULL(i.wTotBasicRateAmount,0) AS wTotBasicRateAmount, ISNULL(i.wTotIOURateDiffAmount,0) AS wTotIOURateDiffAmount, r.wLocation
			  FROM cteRolling AS r LEFT JOIN 
			     cteIOURateDiffAmt i ON r.wCurrCode = i.wCurrCode
		 )
		/*cteRolling AS ( 
			SELECT  ml.wTitle ,
					er.wCurrCode ,
					SUM(erd.wRolling) AS wRolling ,
                    SUM(erd.wRolling * wFxRateChip * erd.wFxRate) AS wRollingHKD
			FROM cteAllRollTranDtl erd WITH (nolock)
				INNER JOIN cteAllRollTran er WITH (nolock) ON erd.wTranNo = er.wTranNo
                INNER JOIN RollsMary.dbo.mCompany mc ON er.wCompNo = mc.wCompNo
                INNER JOIN RollsMary.dbo.mLookUp ml ON mc.wLocation = ml.wCode AND ml.wType = 'COUNTRY'
			WHERE    er.wAgentCodeIn = @sAgentCodeIn
					AND erd.wYear = @sYear
					AND erd.wMonth = @sMonth
			GROUP BY ml.wTitle ,er.wCurrCode
			)*/
            , tResult AS (
				SELECT  0 AS SeqNo ,
						wTitle AS Title,
						wCurrCode AS CurrCode,
						wRolling AS Rolling,
						wTotBasicRateAmount AS TotBasicRateAmount,
						wTotIOURateDiffAmount AS TotIOURateDiffAmount
				FROM    cteRolling2
				UNION ALL
				SELECT  
						1 AS SeqNo ,
						N'轉碼總數' AS Title,
						'HKD'  AS CurrCode,
						ISNULL(SUM(wRollingHKD), 0) AS Rolling,
						0 AS TotBasicRateAmount,
						0 AS TotIOURateDiffAmount		
				FROM    cteRolling
				-- GROUP BY wLocation
			), 
			tCount AS (
				SELECT COUNT(*) AS RecordCount FROM tResult
			)
			SELECT
			tr.SeqNo,
            tr.Title,
            tr.CurrCode,
            tr.Rolling,
            tr.TotBasicRateAmount,
            tr.TotIOURateDiffAmount,
            tcnt.RecordCount 
			FROM tResult tr, tCount tcnt
			ORDER BY tr.Title, tr.CurrCode
			OFFSET @sPageSize * (@sPageNum - 1) ROWS

			FETCH NEXT @sPageSize ROWS ONLY
			--ORDER BY wTitle,wCurrCode
		END
        ELSE BEGIN  ---包括下線

		;WITH cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM RollsMary.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM RollsMary.dbo.eRollTranDtl WITH (nolock)
		),
		cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode, wCageCodeIn, wPlayType from RollsMary.arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode,wCageCodeIn, wPlayType from RollsMary.dbo.eRollTran WITH (nolock)
		),
		cteRollingFilterList AS ( 
		SELECT   erd.RowID,
					erd.wTranNo,
					er.wCurrCode ,
                    erd.wRolling ,
					erd.wFxRateChip,
					erd.wFxRate,
					er.wCompNo,
				   er.wCageCodeIn
		FROM cteAllRollTranDtl erd WITH (nolock)
			INNER JOIN cteAllRollTran er WITH (nolock) ON erd.wTranNo = er.wTranNo
            --INNER JOIN RollsMary.dbo.mCompany mc ON er.wCompNo = mc.wCompNo
            --INNER JOIN RollsMary.dbo.mLookUp ml ON mc.wLocation = ml.wCode
            --AND ml.wType = 'COUNTRY'
            INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn = er.wAgentCodeIn
		WHERE    mal.wLvlAgentCodeIn = @sAgentCodeIn
				AND wYear = @sYear
				AND wMonth = @sMonth
                AND ( wEffectYearMth <= @sYearMth
                AND ( wExpireYearMth = '' OR wExpireYearMth >= @sYearMth))
			--GROUP BY ml.wTitle ,er.wCurrCode
		)
		SELECT * INTO #RollingFilterList FROM cteRollingFilterList; --turn 速度

		;WITH cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM RollsMary.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM RollsMary.dbo.eRollTranDtl WITH (nolock)
		),
		cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode, wCageCodeIn, wPlayType from RollsMary.arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode,wCageCodeIn, wPlayType from RollsMary.dbo.eRollTran WITH (nolock)
		),cteRolling AS ( 
	     SELECT  ml.wTitle ,
					erd.wCurrCode ,
					SUM(erd.wRolling) AS wRolling ,
                    SUM(erd.wRolling * wFxRateChip * erd.wFxRate) AS wRollingHKD,
					mc.wLocation
			FROM #RollingFilterList erd
                INNER JOIN RollsMary.dbo.mCompany mc ON erd.wCompNo = mc.wCompNo
                INNER JOIN RollsMary.dbo.mLookUp ml ON mc.wLocation = ml.wCode AND ml.wType = 'COUNTRY'	
			GROUP BY ml.wTitle ,erd.wCurrCode, mc.wLocation
		),
		cteAllIOUTran AS (
			SELECT wAgentCodeIn, wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType, wCurDateTime,wCreditDay,wRollSource FROM RollsMary.dbo.eIOUTran AS eit WHERE eit.wAgentCodeIn = @sAgentCodeIn
			UNION ALL
			SELECT wAgentCodeIn,wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType,wCurDateTime,wCreditDay,wRollSource FROM RollsMary.arch.vwIOUTran AS vit WHERE vit.wAgentCodeIn = @sAgentCodeIn
		),	
		cteRollTranDtlIOURatio AS(
			SELECT rtdi.wRollTypeCode,rt.wPlayType, rtdi.wRatio,rtdi.wAmount,rtdi.wIOURefNo,iou.wCurDateTime,
			roll.wCompNo, roll.wCurrCode,roll.wCageCodeIn,iou.wAgentCodeIn,
			    wIsIOUOverdue = CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) < @sCutOffDate  THEN 'Y' ELSE 'N' END		  
			FROM RollsMary.dbo.eRollTranDtlIOURatio rtdi  INNER JOIN
				 cteAllRollTranDtl AS rtd ON rtd.RowID = rtdi.wReferRID INNER JOIN
				 cteAllRollTran AS rt ON rtd.wTranNo = rt.wTranNo INNER JOIN
				#RollingFilterList  roll ON rtdi.wReferRID = roll.RowID  
				INNER JOIN cteAllIOUTran iou ON iou.wRefNo = rtdi.wIOURefNo AND iou.wTranType IN ('SO', 'IO', 'CIO')
		 WHERE iou.wAgentCodeIn = @sAgentCodeIn
		  AND  
			   iou.wRollSource IN('CREDIT','CIO','IOU') -- 2018-09-30 1.只看 IOU 單 借貸來源 IN(批額, IOU, 公U) iou.wRollSource IN('CREDIT','CIO','IOU') 2.還有只COMPARE ROLLTYPRCODE IN ('I','CI') wRollTypeCode IN ('I','CI')	 
		  AND 
			   rtdi.wRollTypeCode IN ('I','CI')
			--INNER JOIN  RollsMary.dbo.eRollTranDtl rtd ON rtdi.wReferRID = rtd.RowID
		),	
		cteHasCapital AS( --2018-10-04 用于Check 股東, 算M特批佣金差額
			 SELECT e.wAgentCodeIn AS wAgentCodeInCapital
			   FROM RollsMary.dbo.eCreditTran e
			   INNER JOIN (
					  SELECT wAgentCodeIn,
							 e.wCurrCode,
							 max(wCurDateTime) AS wInputDateTime
					  FROM RollsMary.dbo.eCreditTran e
					  WHERE convert(VARCHAR(8), wCurDateTime, 112) <= @sEndDateStr
					  GROUP BY wAgentCodeIn,
							 e.wCurrCode
					  ) c
					  ON e.wAgentCodeIn = c.wAgentCodeIn
							 AND e.wCurrCode = c.wCurrCode
							 AND e.wCurDateTime = c.wInputDateTime
			   WHERE (
							 e.wCapitalAmt > 0
							 OR e.wForeignCapitalAmt > 0
							 )
					  AND Convert(VARCHAR(8), e.wCurDateTime, 112) <= @sEndDateStr
			   GROUP BY e.wAgentCodeIn
			),		
		cteSettleItemSet
		AS (
			SELECT 
				esis.wCompNo,
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
				esis.wCommRate02+esis.wCommRate10 AS wShareCommRate,
				esis.wCommRate10
			FROM RollsMary.dbo.eSettleItemSetV2 esis
			WHERE esis.wType = 'D'
				AND esis.wExpireYearMth = ''
				AND esis.wLineGrp = ''
				AND esis.wRollTypeCode <> 'C'
			GROUP BY esis.wCompNo, --2018-09-06 IOURateDiff加上Group by , 因為有重復
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				esis.wCommRate02+esis.wCommRate10,
				esis.wCommRate10
			),
			cteAllIOURateDiff AS(
				   SELECT 
					esis.wCompNo,
					esis.wCageCodeIn,
					esis.wCurrCode,
					esis.wRollTypeCode,
					--esis.wPlayType,
					esis.wAgentCodeIn,
					--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
					-- dbo.fnGetSettleItemSetBasicRate(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wBasicRate,
					-- dbo.fnGetSettleItemSetIOURateDiff(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wIOURateDiff
					
					--2018-10-02 如果AGENTCODEIN = AGENTCODEIN03 , 需要當做股東看, 所以對扣時LOGIC 都要看公司DEFAULT 的股東欄  并且要Agent自己的佣金要取wCommRate03
					--2018-10-04 Logic 修改 1.不論任何AGENT, 果個AGENT只要有股本係我地公司,我地就用佢的佣金SETTING 同 公司DEFAULT (股東+代理)佣金設定 黎COMPARE,2.其他CASE 就用佢的佣金SETTING 同 公司DEFAULT (代理)佣金設定 黎COMPARE
				    RollsMary.dbo.fnGetSettleItemSetBasicRateV2(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn03,esis.wAgentCodeIn10,hcpt.wAgentCodeInCapital,esis.wCommRate02,esis.wCommRate03,esis.wCommRate10,ISNULL(csis.wShareCommRate,0),ISNULL(csis.wCommRate10,0)) AS wBasicRate,
					RollsMary.dbo.fnGetSettleItemSetIOURateDiffV2(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn03,esis.wAgentCodeIn10,hcpt.wAgentCodeInCapital,esis.wCommRate02,esis.wCommRate03,esis.wCommRate10,ISNULL(csis.wShareCommRate,0),ISNULL(csis.wCommRate10,0)) AS wIOURateDiff
				FROM cteSettleItemSet csis
				INNER JOIN RollsMary.dbo.eSettleItemSetV2 esis
					ON esis.wCompNo = csis.wCompNo
						AND esis.wCageCodeIn = csis.wCageCodeIn
						AND esis.wRollTypeCode = csis.wRollTypeCode
						AND esis.wCurrCode = csis.wCurrCode
				LEFT JOIN  cteHasCapital AS hcpt --2018-10-04 用于Check 股東, 算M特批佣金差額
					 ON esis.wAgentCodeIn = hcpt.wAgentCodeInCapital
				WHERE 
					-- esis.wExpireYearMth = ''
					 --2018-10-04 參照[spq].[GetCommRate_Settlement] 月結數據不一致,所以eSettleItemSet加上 wEffectYearMth Filter
                      esis.wEffectYearMth <= @sYearMth And (esis.wExpireYearMth='' or esis.wExpireYearMth>= @sYearMth)
					AND esis.wRollTypeCode <> 'C'
					AND esis.wType = 'I'
					AND esis.wStatus = 'C'
				),
			cteAllIOURateDiffGroup AS(  --2018-09-06 IOURateDiff加上Group by , 因為有重復
				  SELECT  aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode,MAX(aird.wBasicRate) AS wBasicRate,MAX(aird.wIOURateDiff) AS wIOURateDiff
					FROM cteAllIOURateDiff aird
					GROUP BY aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode--,aird.wPlayType				
			),
			cteIOURateDiffList AS(
			SELECT 
				esis.wCompNo,
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				esis.wBasicRate,
			    esis.wIOURateDiff,
				rtdir.wAmount,
				rtdir.wIOURefNo,
				rtdir.wRatio,
				rtdir.wCurDateTime,
				rtdir.wIsIOUOverdue
			FROM cteAllIOURateDiffGroup esis
			INNER JOIN cteRollTranDtlIOURatio rtdir
				ON esis.wCompNo = rtdir.wCompNo 
					AND esis.wCageCodeIn = rtdir.wCageCodeIn
					AND esis.wCurrCode = rtdir.wCurrCode
					AND esis.wRollTypeCode = rtdir.wRollTypeCode
					AND esis.wAgentCodeIn = rtdir.wAgentCodeIn
					--AND esis.wPlayType = rtdir.wPlayType  --2020-06-28 OP#29498, eSettleItemSet 改為用 eSettleItemSetV2， 去掉wPlayType
			),
		  cteIOURateDiffAmt AS(
			SELECT wTotBasicRateAmount = SUM(CASE WHEN  ird.wIsIOUOverdue = 'N' AND (@sIsDisableCheckStartDate = 'Y' OR ird.wCurDateTime >= @sShiftStartDateTime) THEN  IIF(ird.wIOURateDiff < 0, ird.wBasicRate - ird.wIOURateDiff,ird.wBasicRate) * ird.wAmount ELSE 0 END),
				   wTotIOURateDiffAmount  = SUM(CASE WHEN  ird.wIsIOUOverdue = 'N' AND (@sIsDisableCheckStartDate = 'Y' OR ird.wCurDateTime >= @sShiftStartDateTime) THEN  IIF(ird.wIOURateDiff < 0, 0,ird.wIOURateDiff) * ird.wAmount ELSE 0 END),
				   ird.wCurrCode
				FROM cteIOURateDiffList ird
				GROUP BY 	ird.wCurrCode	
		 ),
		 cteRolling2 AS(
			SELECT r.wTitle, r.wCurrCode, r.wRolling, r.wRollingHKD,ISNULL(i.wTotBasicRateAmount,0) AS wTotBasicRateAmount, ISNULL(i.wTotIOURateDiffAmount,0) AS wTotIOURateDiffAmount, r.wLocation
			  FROM cteRolling AS r LEFT JOIN 
			     cteIOURateDiffAmt i ON r.wCurrCode = i.wCurrCode
		 )
		/*
		cteRolling AS ( 
		SELECT   ml.wTitle ,
                 er.wCurrCode ,
                 SUM(erd.wRolling) AS wRolling ,
                 SUM(erd.wRolling * wFxRateChip * erd.wFxRate) AS wRollingHKD
		FROM cteAllRollTranDtl erd WITH (nolock)
			INNER JOIN cteAllRollTran er WITH (nolock) ON erd.wTranNo = er.wTranNo
            INNER JOIN dbo.mCompany mc ON er.wCompNo = mc.wCompNo
            INNER JOIN dbo.mLookUp ml ON mc.wLocation = ml.wCode
            AND ml.wType = 'COUNTRY'
            INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = er.wAgentCodeIn
		WHERE    mal.wLvlAgentCodeIn = @sAgentCodeIn
				AND wYear = @sYear
				AND wMonth = @sMonth
                AND ( wEffectYearMth <= @sYearMth
                AND ( wExpireYearMth = '' OR wExpireYearMth >= @sYearMth))
			GROUP BY ml.wTitle ,er.wCurrCode
		)
		*/, tResult2 AS (
		SELECT  0 AS SeqNo ,
				wTitle AS Title ,
				wCurrCode  AS CurrCode ,
                wRolling AS Rolling ,
				wTotBasicRateAmount AS TotBasicRateAmount ,
				wTotIOURateDiffAmount AS TotIOURateDiffAmount 
		FROM    cteRolling2 

        UNION ALL
        SELECT  1 AS SeqNo ,
				N'轉碼總數' AS Title ,
				'HKD' AS CurrCode ,
                ISNULL(SUM(wRollingHKD), 0) AS Rolling,
				0 AS TotBasicRateAmount,
				0 AS TotIOURateDiffAmount
		FROM    cteRolling
		-- GROUP BY wLocation
		)
		, 
			tCount2 AS (
				SELECT COUNT(*) AS RecordCount FROM tResult2
			)
			SELECT
			tr.SeqNo,
            tr.Title,
            tr.CurrCode,
            tr.Rolling,
            tr.TotBasicRateAmount,
            tr.TotIOURateDiffAmount,
            tcnt.RecordCount 
			FROM tResult2 tr, tCount2 tcnt
			ORDER BY tr.Title, tr.CurrCode
			OFFSET @sPageSize * (@sPageNum - 1) ROWS

			FETCH NEXT @sPageSize ROWS ONLY
		--ORDER BY SeqNo,Title,CurrCode
	  END 


	IF OBJECT_ID('tempdb..#RollingFilterList') IS NOT NULL
		DROP TABLE #RollingFilterList
	IF OBJECT_ID('TEMPDB..#RollingFilterListN') IS NOT NULL
		DROP TABLE #RollingFilterListN;

    END

GO
