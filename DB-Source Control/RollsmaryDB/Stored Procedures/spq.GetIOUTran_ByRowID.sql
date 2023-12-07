SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUTran_ByRowID]
/*貸款管理--記錄--byRowID
  EXEC [spq].[GetIOUTran_ByRowID] 1000000001, ''
   EXEC [spq].[GetIOUTran_ByRowID] 0, 'J140555'  
*/
	@pRowID	 BIGINT,
	@pRefNo	 VARCHAR(15) = ''
AS
BEGIN
	SET @pRowID = ISNULL(@pRowID,0);
	SET @pRefNo = ISNULL(@pRefNo,'');

	DECLARE @HasIOUBonus char(1) = 'N' -- Y = 月結M凍結 | N = NO | A = 贖 
	,@HoldStoreAmount NUMERIC(18,4) = 0 -- HOLD 卡出M
	,@HoldStoreCurrCode VARCHAR(3) = ''
	,@sTotIOURateDiffAmount NUMERIC(18,4) = 0 --2018-08-29  OP#21412  UI上要加上佣差金額 (1.只有8月31 第1更 之後開的marker 單才需要算.2.如果Marker 單過期了 佣差直接show 0 就可以了)
	,@sIOUCurDateTime  DATETIME2(7) --Marker開單日期
	,@sShiftStartDateTime DATETIME2(7)--8月31 第1更 開始時間
	,@sBase INT = 10000
	,@sIsDisableCheckStartDate VARCHAR(1)--  dbo.mSysTable 'IS_DISABLE_IOURATEDIFF_CHECK_START_DATE' 為了方便UAT, 加上此設置, Y:取消Check日期 N或沒有值: Check
	,@sCutOffDate DATETIME --用于計算Marker 單是否過期
	,@sIsIOUOverdue CHAR(1) --Y/N 過期的佣差直接show 0
	,@sRefNo VARCHAR(15) --為了算佣差金額效率, 先取RefNo 出來;
	,@sCurDate DATE = CONVERT(date, GETDATE()) --2018-09-05 加上Rolling過濾,只顯示本月的

	;With cteAllRollTran AS
	(
		Select RowID, wTranNo, wShowType from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wIOURefNo from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wIOURefNo from dbo.eRollTranDtl WITH (nolock)
	), cteAllIOUBonus AS (
	     SELECT
		    eib.RowID, eib.wRollTranNo, eib.wDiffAmt, eib.wHoldAgentCodeIn, eib.wHoldDatetime, eib.wCompleteDatetime, eib.wCompleteYear, eib.wCompleteMonth,
		    eib.wStatus, eib.wPartialPercentage, eib.wShareRolling, eib.wIOURolling, eib.wCIOURolling, eib.wUpdBy, eib.wUpdDt, eib.wCurrCode, eib.wFxRate,
		    eib.wMIOURolling
	     FROM dbo.eIOUBonus AS eib
	     UNION ALL
	     SELECT
		    vib.RowID, vib.wRollTranNo, vib.wDiffAmt, vib.wHoldAgentCodeIn, vib.wHoldDatetime, vib.wCompleteDatetime, vib.wCompleteYear, vib.wCompleteMonth,
		    vib.wStatus, vib.wPartialPercentage, vib.wShareRolling, vib.wIOURolling, vib.wCIOURolling, vib.wUpdBy, vib.wUpdDt, vib.wCurrCode, vib.wFxRate,
		    vib.wMIOURolling
	     FROM arch.vwIOUBonus AS vib
	), cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wRefNo, RowID, wTranType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wRefNo, RowID, wTranType FROM arch.vwIOUTran AS vit
	), cteIOUBonus AS (
		SELECT iouB.* , iou.wAgentCodeIn 
		FROM cteAllIOUTran AS iou 
		INNER JOIN
    		cteAllRollTranDtl rtd WITH (NOLOCK) ON iou.wRefNo = rtd.wIOURefNo
		INNER JOIN
    		cteAllIOUBonus iouB ON rtd.wTranNo = ioub.wRollTranNo
		INNER JOIN
			cteAllRollTran rt ON rt.wTranNo = rtd.wTranNo
		WHERE 
		((iou.RowID = @pRowID  AND @pRefNo = '') OR (@pRowID = 0 AND iou.wRefNo = @pRefNo AND @pRefNo <> ''))
		AND iou.wTranType IN ('SO', 'IO', 'CIO')
		AND iouB.wStatus IN ('H','I','C')
		AND ISNULL(rt.wShowType,'') in ('','BX','E')
	)

	SELECT @HasIOUBonus = 
	CASE WHEN COUNT(*) > 0 AND (SELECT COUNT(*) FROM cteIOUBonus WHERE cteIOUBonus.wHoldAgentCodeIn = cteIOUBonus.wAgentCodeIn) > 0 THEN 'A' 
	WHEN COUNT(*) > 0 THEN 'Y' 
	ELSE 'N' END FROM cteIOUBonus

	;WITH cteAllCapitalTran AS (
		SELECT RowID,wAmount,wCurrCode,wIOURid,wIOURefNo FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID,wAmount,wCurrCode,wIOURid,wIOURefNo FROM arch.vwCapitalTran AS vct WITH (nolock)
	),
	cteAllIOUTran AS (
		  SELECT wRefNo, wTranType, RowID FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wRefNo, wTranType, RowID FROM arch.vwIOUTran AS vit
	)
	SELECT @HoldStoreAmount = cap.wAmount 
	,@HoldStoreCurrCode = cap.wCurrCode
	FROM cteAllIOUTran iou
	INNER JOIN cteAllIOUTran iouCS
	ON iou.wRefNo = iouCS.wRefNo
	AND iouCS.wTranType IN ('SO', 'IO', 'CIO')
	INNER JOIN cteAllCapitalTran cap
	ON cap.wIOURid = iouCS.RowID
	AND cap.wIOURefNo = iouCS.wRefNo
	WHERE (iou.RowID = @pRowID  AND @pRefNo = '') OR (@pRowID = 0 AND iou.wRefNo = @pRefNo AND @pRefNo <> '' AND iou.wTranType IN ('SO', 'IO', 'CIO'));

	/*2018-08-29 OP#21412 以下Code為算佣差金額*/
	SET @sCutOffDate = CONVERT(date, GETDATE());
	SELECT @sIsDisableCheckStartDate = wValue FROM dbo.mSysTable WHERE wItemCode = 'IS_DISABLE_IOURATEDIFF_CHECK_START_DATE'; --為了方便UAT, 加上此設置, Y:取消Check日期 N或沒有值: Check
	;WITH cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wRefNo, RowID, wTranType, wCurDateTime,wCreditDay FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wRefNo, RowID, wTranType,wCurDateTime,wCreditDay FROM arch.vwIOUTran AS vit
	)
	SELECT @sRefNo = iou.wRefNo,
		   @sIOUCurDateTime = iou.wCurDateTime,
		   @sIsIOUOverdue = CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) < @sCutOffDate  THEN 'Y' ELSE 'N' END		  
		FROM cteAllIOUTran iou
		WHERE (iou.RowID = @pRowID  AND @pRefNo = '') OR (@pRowID = 0 AND iou.wRefNo = @pRefNo AND @pRefNo <> '' AND iou.wTranType IN ('SO', 'IO', 'CIO'));

	IF(@sRefNo <> '')
	BEGIN
		--1.只有8月31 第1更 之後開的marker 單才需要算.
		--2.如果Marker 單過期了 佣差直接show 0 就可以了
		SET @sIsDisableCheckStartDate = ISNULL(@sIsDisableCheckStartDate,'');
		IF @sIsDisableCheckStartDate <> 'Y'
		BEGIN
			SELECT @sShiftStartDateTime = MIN(cs.wStartDateTime)  FROM dbo.eCompShift AS cs WHERE cs.wDate = '2018-08-31' AND cs.wShift = '1';
        END

		--2018-10-04 @sEndDateStr用于Check Agent 是否是股東的時間Filter(dbo.eCreditTran wCurDateTime<=@sEndDateStr), 算M特批佣金差額
		DECLARE @sEndDateStr VARCHAR(8), @sDefaultMainCompNo INT = 95, @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001'

		SELECT @sEndDateStr= Convert(varchar(8), wEndDate, 112) 
			FROM dbo.mSettlePeriod 
				WHERE wCompNo=@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And --wYear + wMonth = @pYearMth
				@sCurDate BETWEEN wStartDate AND wEndDate --2018-10-04 原本月結的Logic用的是@pYearMth的, 現時是某張單的用了時間作Check, 參考了下面的cteCurYearMonth Rolling過濾


		IF(@sIsDisableCheckStartDate = 'Y' OR @sIOUCurDateTime >= @sShiftStartDateTime) AND --UAT 測試(IS_DISABLE_IOURATEDIFF_CHECK_START_DATE='Y')或開單日期在8月31 第1更 之後
			(@sIsIOUOverdue = 'N') --并且沒有過期 
		BEGIN 
		  ;WITH cteAllIOUTran AS (
			  SELECT wAgentCodeIn, wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType, wCurDateTime,wCreditDay,wRollSource FROM dbo.eIOUTran WITH(NOLOCK) 
			  UNION ALL
			  SELECT wAgentCodeIn,wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType,wCurDateTime,wCreditDay,wRollSource FROM arch.vwIOUTran WITH(NOLOCK) 
			),
			cteIOUTran AS(
					SELECT  wAgentCodeIn, wCompNo,wCageCodeIn,wCurrCode, iou.wRefNo,
						 iou.wCurDateTime,
						 wRollSource,
					   wIsIOUOverdue = CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) < @sCutOffDate  THEN 'Y' ELSE 'N' END		  
					FROM cteAllIOUTran iou
					WHERE (iou.RowID = @pRowID  AND @pRefNo = '') OR (@pRowID = 0 AND iou.wRefNo = @pRefNo AND @pRefNo <> '' AND iou.wTranType IN ('SO', 'IO', 'CIO'))
			),
			cteCurYearMonth AS( --2018-09-05 加上Rolling過濾,只顯示本月的
				SELECT wPeriodCodeIn,wStartDateTime,wEndDateTime,wCompNo,wCageCodeIn,wYear + wMonth AS wYearMth
					FROM dbo.mSettlePeriod WHERE @sCurDate BETWEEN wStartDate AND wEndDate
			),
			cteAllRollTranDtl AS(
				SELECT RowID, wCompNo, wCageCodeIn,wTranNo, wYear + wMonth AS wYearMth, wPeriodCodeIn FROM dbo.eRollTranDtl WITH(NOLOCK) 
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn,wTranNo, wYear + wMonth AS wYearMth, wPeriodCodeIn  FROM arch.vwRollTranDtl WITH(NOLOCK) 
			),
			cteAllRollTran AS(
				SELECT RowID, wTranNo, wPlayType FROM dbo.eRollTran WITH(NOLOCK) 
				UNION ALL
				SELECT RowID, wTranNo, wPlayType FROM arch.vwRollTran WITH(NOLOCK) 
			),
			cteRollTranDtlIOURatio AS(
				SELECT rtdi.wRollTypeCode, rt.wPlayType ,rtdi.wRatio,rtdi.wAmount,rtdi.wIOURefNo,iou.wAgentCodeIn,iou.wCompNo,iou.wCageCodeIn,iou.wCurrCode
				FROM dbo.eRollTranDtlIOURatio rtdi INNER JOIN
					 cteAllRollTranDtl AS rtd ON rtd.RowID = rtdi.wReferRID INNER JOIN
					 cteAllRollTran AS rt ON rtd.wTranNo = rt.wTranNo INNER JOIN
				    cteIOUTran AS iou ON rtdi.wIOURefNo = iou.wRefNo INNER JOIN  --2018-09-05 加上Rolling過濾,只顯示本月的
					cteCurYearMonth AS cym ON rtd.wYearMth = cym.wYearMth AND rtd.wCompNo = cym.wCompNo AND rtd.wCageCodeIn = cym.wCageCodeIn
				WHERE   
					iou.wRollSource IN('CREDIT','CIO','IOU') -- 2018-09-30 1.只看 IOU 單 借貸來源 IN(批額, IOU, 公U) iou.wRollSource IN('CREDIT','CIO','IOU') 2.還有只COMPARE ROLLTYPRCODE IN ('I','CI') wRollTypeCode IN ('I','CI')	 
				AND 
					rtdi.wRollTypeCode IN ('I','CI')
				--INNER JOIN  dbo.eRollTranDtl rtd ON rtdi.wReferRID = rtd.RowID
			),
			cteHasCapital AS( --2018-10-04 用于Check 股東, 算M特批佣金差額
			 SELECT e.wAgentCodeIn AS wAgentCodeInCapital
			   FROM dbo.eCreditTran e
			   INNER JOIN (
					  SELECT wAgentCodeIn,
							 e.wCurrCode,
							 max(wCurDateTime) AS wInputDateTime
					  FROM dbo.eCreditTran e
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
			cteSettleItemSet --2018-09-06 IOURateDiff加上Group by , 因為有重復
			AS (
				SELECT 
					esis.wCompNo,
					esis.wCageCodeIn,
					esis.wCurrCode,
					esis.wRollTypeCode,
					--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
					esis.wCommRate02+esis.wCommRate10 AS wShareCommRate,	--2018-10-04 股東compare佣差時用這個									
					esis.wCommRate10   --2018-10-04 不是股東compare時佣差用這個
				FROM dbo.eSettleItemSet esis
				WHERE esis.wType = 'D'
					AND esis.wExpireYearMth = ''
					AND esis.wLineGrp = ''
					AND esis.wRollTypeCode <> 'C'
				GROUP BY esis.wCompNo,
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
					esis.wPlayType,
					esis.wAgentCodeIn,
					--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
					-- dbo.fnGetSettleItemSetBasicRate(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wBasicRate,
					-- dbo.fnGetSettleItemSetIOURateDiff(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wIOURateDiff

					--2018-10-02 如果AGENTCODEIN = AGENTCODEIN03 , 需要當做股東看, 所以對扣時LOGIC 都要看公司DEFAULT 的股東欄  并且要Agent自己的佣金要取wCommRate03
					--2018-10-04 Logic 修改 1.不論任何AGENT, 果個AGENT只要有股本係我地公司,我地就用佢的佣金SETTING 同 公司DEFAULT (股東+代理)佣金設定 黎COMPARE,2.其他CASE 就用佢的佣金SETTING 同 公司DEFAULT (代理)佣金設定 黎COMPARE
				    dbo.fnGetSettleItemSetBasicRateV2(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn03,esis.wAgentCodeIn10,hcpt.wAgentCodeInCapital,esis.wCommRate02,esis.wCommRate03,esis.wCommRate10,ISNULL(csis.wShareCommRate,0),ISNULL(csis.wCommRate10,0)) AS wBasicRate,
					dbo.fnGetSettleItemSetIOURateDiffV2(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn03,esis.wAgentCodeIn10,hcpt.wAgentCodeInCapital,esis.wCommRate02,esis.wCommRate03,esis.wCommRate10,ISNULL(csis.wShareCommRate,0),ISNULL(csis.wCommRate10,0)) AS wIOURateDiff
				FROM cteSettleItemSet csis
				INNER JOIN dbo.eSettleItemSet esis
					ON esis.wCompNo = csis.wCompNo
						AND esis.wCageCodeIn = csis.wCageCodeIn
						AND esis.wRollTypeCode = csis.wRollTypeCode
						AND esis.wCurrCode = csis.wCurrCode
				LEFT JOIN  cteHasCapital AS hcpt --2018-10-04 用于Check 股東, 算M特批佣金差額
					 ON esis.wAgentCodeIn = hcpt.wAgentCodeInCapital
				WHERE 
					 esis.wExpireYearMth = ''
					AND esis.wRollTypeCode <> 'C'
					AND esis.wType = 'I'
					AND esis.wStatus = 'C'
				),
				cteAllIOURateDiffGroup AS(
				  SELECT  aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode,aird.wPlayType,MAX(aird.wBasicRate) AS wBasicRate,MAX(aird.wIOURateDiff) AS wIOURateDiff
					FROM cteAllIOURateDiff aird
					GROUP BY aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode,aird.wPlayType				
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
					rtdir.wRatio
				FROM cteAllIOURateDiffGroup esis
				INNER JOIN cteRollTranDtlIOURatio rtdir
					ON esis.wCompNo = rtdir.wCompNo 
						AND esis.wCageCodeIn = rtdir.wCageCodeIn
						AND esis.wCurrCode = rtdir.wCurrCode
						AND esis.wRollTypeCode = rtdir.wRollTypeCode
						AND esis.wAgentCodeIn = rtdir.wAgentCodeIn
						AND esis.wPlayType = rtdir.wPlayType
						    --AND esis.wPlayType = 'LIVE' 要Join eRollTran有wPlayType
				--WHERE --esis.wAgentCodeIn = @sAgentCodeIn AND
					-- esis.wExpireYearMth = ''
					--AND esis.wRollTypeCode <> 'C'
					--AND esis.wType = 'I'
					--AND esis.wStatus = 'C'
					 
				--ORDER BY esis.wCurrCode
				)
				SELECT @sTotIOURateDiffAmount  = SUM(IIF(ird.wIOURateDiff < 0, 0, ird.wIOURateDiff) * ird.wAmount) 
					FROM cteIOURateDiffList ird;		
		END
	END
	/*End 2018-08-29 OP#21412*/

	;WITH cteAllIOUTran AS (
		  SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wAgentStaff, wOrgDate, wRefNo, wCurrCode,
		  wFxRate, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus, wLastSettleDate, wReturnType, wTotSetAmt, wTotSetAmtHKD, wReferRID,
		  wPeriodCodeIn, wUpdBy, wUpdDt, wAuthBy, wConditionType, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal, wSettleCompNo, wSPIOURefNo, wToken,
		  wCheckOutDateTime, wTranType, wAmount, wAmountHKD, wCustomerRid, wPenaltyRtnAmount, wPenaltyRtnRid, wPenaltyRtnAmountHKD, wBadDebt, wGuid, wSysRemark,
		  wIOUContractNoAgentCodeIn, wIOUContractNo, wCashIOUContractNo, wBPlayRefNo, wFBPlayRefNo, wTelbSessionID, wTelebetRid, wTelebetSessionID,
		  wRollSource, wRateType, wHoldStoreRate, wMaxIOUHoldAmt, wCreditAgentCodeIn, eit.wSourceCurrCode, eit.wSourceFxRate, eit.wHoldYearMth
		  FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wAgentStaff, wOrgDate, wRefNo, wCurrCode,
		  wFxRate, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus, wLastSettleDate, wReturnType, wTotSetAmt, wTotSetAmtHKD, wReferRID,
		  wPeriodCodeIn, wUpdBy, wUpdDt, wAuthBy, wConditionType, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal, wSettleCompNo, wSPIOURefNo, wToken,
		  wCheckOutDateTime, wTranType, wAmount, wAmountHKD, wCustomerRid, wPenaltyRtnAmount, wPenaltyRtnRid, wPenaltyRtnAmountHKD, wBadDebt, wGuid, wSysRemark,
		  wIOUContractNoAgentCodeIn, wIOUContractNo, wCashIOUContractNo, wBPlayRefNo, wFBPlayRefNo, wTelbSessionID, wTelebetRid, wTelebetSessionID,
		  wRollSource, wRateType, wHoldStoreRate, wMaxIOUHoldAmt, wCreditAgentCodeIn, vit.wSourceCurrCode, vit.wSourceFxRate, vit.wHoldYearMth
		  FROM arch.vwIOUTran AS vit
	)
	SELECT iou.RowID, m.wLocation AS wCompLocation, m.wLocationGrp AS wCompLocationGrp, iou.wCompNo, iou.wCageCodeIn, iou.wDate, iou.wCurDateTime, iou.wShift, 
			iou.wCounter, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, iou.wAgentCodeInRoll, iou.wAgentStaff, ISNULL(mc.wCustCName, '') AS wBorrower, iou.wOrgDate, 
			iou.wRefNo, iou.wCurrCode, iou.wFxRate, iou.wAmount, iou.wAmountHKD, iou.wCreditDay, iou.wPenaltyRate, iou.wRemark, iou.wGuarantorCodeIn, iou.wChqCodeIn, 
			iou.wStatus, iou.wLastSettleDate, iou.wReturnType, iou.wTotSetAmt, iou.wTotSetAmtHKD, iou.wReferRID, iou.wPeriodCodeIn, iou.wUpdBy, iou.wUpdDt, iou.wAuthBy, 
			iou.wConditionType, iou.wVoidRid, ISNULL(iou.wIsVoid, 'N') AS wIsVoid, iou.wCageTotal, iou.wGroupTotal, iou.wGroupAllTotal, iou.wSettleCompNo, iou.wSPIOURefNo, 
			iou.wToken, iou.wCheckOutDateTime, aR.wAgentCode AS wAgentCodeRoll, aR.wAgentCode_Old AS wAgentCode_OldRoll, 
			aR.wAgentCode_Src AS wAgentCode_SrcRoll, aR.wCName AS wAgentCNameRoll, m.wCName AS wCompCName, mc2.wShortName AS wCompShortName, 
			CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO') THEN (iou.wAmount - iou.wTotSetAmt) ELSE (iouCS.wAmount - iouCS.wTotSetAmt) END AS wPendingAmount, 
			CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO') THEN (iou.wAmountHKD - iou.wTotSetAmtHKD) ELSE (iouCS.wAmountHKD - iouCS.wTotSetAmtHKD) 
			END AS wPendingAmountHKD, a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, a.wCName AS wAgentCName, a.wEName AS wAgentEName, 
			a.wAgentCode_Display, a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp, a.wViewGrp, ag.wAgentCode AS wGuarantorCode, 
			ag.wAgentCode_Old AS wGuarantorCode_Old, ag.wAgentCode_Src AS wGuarantorCode_Src, ag.wCName AS wGuarantorCName, ag.wEName AS wGuarantorEName, 
			u.wCName AS wUserName, u.wUsrId AS wUsrID, iou.wTotSetAmt * 0.0 AS wAgentSelfTotalAmount, iou.wTotSetAmtHKD * 0.0 AS wAgentSelfTotalAmountHKD, 
			'N' AS wSMSSelected, iou.wCustomerRid AS wCustomerRowID, uu.wUsrId AS wAuthUsrID, uu.wCName AS wAuthCName, mc.wIDNo, 
			iou.wTotSetAmt * 0.0 AS wPenaltyAmount, iou.wPenaltyRtnAmount, iou.wPenaltyRtnRid, iou.wTotSetAmtHKD * 0.0 AS wPenaltyAmountHKD, 
			iou.wPenaltyRtnAmountHKD, (CASE WHEN (isnull(iou.wBadDebt, '') = '' OR
			iou.wBadDebt = 'N') THEN 'N' ELSE 'Y' END) AS wBadDebt, iou.wIOUContractNo, iou.wIOUContractNoAgentCodeIn, iou.wCashIOUContractNo, iou.wBPlayRefNo, 
			iou.wFBPlayRefNo
			,iou.wTelbSessionID,iou.wGuid,iou.wRollSource,iou.wRateType, iou.wTelebetRid, iou.wTelebetSessionID
			,iou.wHoldStoreRate,iou.wMaxIOUHoldAmt,iou.wCreditAgentCodeIn,aC.wAgentCode_Display AS wCreditAgentCode_Display, @HasIOUBonus AS wHasIOUBonus			
			,agiou.wFreezeAmt AS wRemainFreezeAmount, @HoldStoreAmount AS wHoldStoreAmount, @HoldStoreCurrCode AS wHoldStoreCurrCode, mc2.wCName AS wCageCName,
			oa.wOARefNo, iou.wSourceCurrCode, iou.wSourceFxRate,
			@sTotIOURateDiffAmount AS wTotIOURateDiffAmount,
			CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO')  THEN iou.wHoldYearMth ELSE iouCS.wHoldYearMth END AS wHoldYearMth
	FROM	cteAllIOUTran AS iou LEFT OUTER JOIN
			cteAllIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO') AND iou.wRefNo = iouCS.wRefNo INNER JOIN
			dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
			dbo.mAgent AS ag WITH (NOLOCK) ON iou.wGuarantorCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
			dbo.mAgent AS aR WITH (NOLOCK) ON iou.wAgentCodeInRoll = aR.wAgentCodeIn LEFT OUTER JOIN
			dbo.mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID LEFT OUTER JOIN
			dbo.mUsr AS uu WITH (NOLOCK) ON iou.wAuthBy = uu.RowID LEFT OUTER JOIN
			dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo LEFT OUTER JOIN
			dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID LEFT OUTER JOIN 
			dbo.mAgent AS aC WITH (NOLOCK) ON iou.wCreditAgentCodeIn = aC.wAgentCodeIn LEFT JOIN 
			dbo.mAgentIOU AS agiou ON iou.RowID = agiou.wRefRID AND iou.wRefNo = agiou.wRefNo LEFT OUTER JOIN
			dbo.mCage AS mc2 WITH (NOLOCK) ON mc2.wCageCodeIn = iou.wCageCodeIn LEFT JOIN
			dbo.eIOUTranOA oa WITH (NOLOCK) ON iou.RowID = oa.wIOURID


	WHERE (iou.RowID = @pRowID  AND @pRefNo = '') OR (@pRowID = 0 AND iou.wRefNo = @pRefNo AND @pRefNo <> '' AND iou.wTranType IN ('SO', 'IO', 'CIO'));

END


GO
