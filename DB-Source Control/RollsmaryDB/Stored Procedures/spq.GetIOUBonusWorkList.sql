SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUBonusWorkList] (
/*
 版面: 月結貸款配置管理

 2019-04-30 E城碼特別Handle BE A數 B數 包不包偷食
 (因爲Local有人改了, 未上UAT&Live, 而這Part今天要上Live,所以直接在UAT改,未Sync回Local)
 2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field
*/
	-- exec [spq].[GetIOUBonusWorkList] '','',3,null,null, 'F151299', null,1,99999
	@pLineGrp NVARCHAR(10),
	@pStatus VARCHAR(2),
	@pNormalMDay INT = 3,
	@pAgentCodeIn VARCHAR(14), -- 不帶此條件的話，傳  NULL
	@pConditionType VARCHAR(10), -- 不帶此條件的話，傳  NULL
	@pIOURefNos NVARCHAR(50),
	@pSort AS VARCHAR(30),
	@pPageNum AS INT,
	@pPageSize AS INT
	)
AS

--DECLARE
--	@pLineGrp NVARCHAR(10) = N'',
--	@pStatus VARCHAR(2) = '',
--	@pNormalMDay INT = 7,
--	@pAgentCodeIn VARCHAR(14) =NULL, -- 不帶此條件的話，傳  NULL
--	@pConditionType VARCHAR(10) = '', -- 不帶此條件的話，傳  NULL
--	@pIOURefNos NVARCHAR(50) = N'',
--	@pSort AS VARCHAR(30) = '',
--	@pPageNum AS INT = 1,
--	@pPageSize AS INT = 120
	

BEGIN
	SET NOCOUNT ON;

	--DECLARE @IOUBonus TABLE(
	--		RowID  BIGINT,
	--		wTranNo NVARCHAR(10),
	--		wCardCodeFilter NVARCHAR(5), 
	--		wCardCode  NVARCHAR(5),  
	--		wCompNo INT, 
	--		wCageCodeIn varchar(14),
	--		wInDateTime DATETIME, 
	--		wOutDateTime DATETIME,
	--		wAgentCodeIn varchar(14),
	--		wRolling NUMERIC(18,4), 
	--		wCustWinLoss NUMERIC(18,4),
	--		wPeriodCodeIn VARCHAR(14),
	--		wCurrCode VARCHAR(3),
	--		wFxRate NUMERIC(18,4),
	--		wRollC NUMERIC(18,4),
	--		wRollS NUMERIC(18,4),
	--		wRollI NUMERIC(18,4),
	--		wRollCI NUMERIC(18,4),
	--		wRollMI NUMERIC(18,4),
	--		wRateC NUMERIC(18,4), 
	--		wRateS NUMERIC(18,4),
	--		wRateI NUMERIC(18,4), 
	--		wRateCI NUMERIC(18,4),
	--		wRateMI NUMERIC(18,4),
	--		wRateC_O NUMERIC(18,4),
	--		wRateS_O NUMERIC(18,4), 
	--		wRateI_O NUMERIC(18,4), 
	--		wRateCI_O NUMERIC(18,4),
	--		wRateMI_O NUMERIC(18,4),
	--		wRateC_T NUMERIC(18,4), 
	--		wRateS_T NUMERIC(18,4), 
	--		wRateI_T NUMERIC(18,4), 
	--		wRateCI_T NUMERIC(18,4),
	--		wRateMI_T NUMERIC(18,4),
	--		wIOUAmount NUMERIC(18,4), 
	--		wIOUTotSetAmt NUMERIC(18,4), 
	--		wIOUOutstanding NUMERIC(18,4), 
	--		wChipTranICnt INT,
	--		wIOURefNos NVARCHAR(MAX),
	--		wDiffAmt NUMERIC(18,4), 
	--		wHoldAgentCodeIn VARCHAR(14), 
	--		wHoldDatetime DATETIME, 
	--		wCompleteDatetime DATETIME, 
	--		wCompleteYear VARCHAR(4), 
	--		wCompleteMonth VARCHAR(2), 
	--		wStatus CHAR(1), 
	--		wPartialPercentage NUMERIC(5,2),
	--		wShareRolling NUMERIC(18,6),
	--		wIOURolling NUMERIC(18,4), 
	--		wCIOURolling NUMERIC(18,4),
	--		wMIOURolling NUMERIC(18,4), 
	--		wUpdBy BIGINT, 
	--		wUpdDt DATETIME,
	--		wLastSettleYearMth VARCHAR(6),
	--		wAgentCode NVARCHAR(20), 
	--		wRollAgentCName NVARCHAR(30),
	--		wHoldAgentCode NVARCHAR(20), 
	--		wHoldAgentCName NVARCHAR(30), 
	--		wCompleteYearMth VARCHAR(6),
	--		wUpdByCName NVARCHAR(30),
	--		wCompCName NVARCHAR(30),
	--		wCageCName VARCHAR(14),
	--		wCounter VARCHAR(2),
	--		wAgentCode_Display NVARCHAR(MAX),
	--		wRecordCount INT
	--)
	--SELECT * FROM @IOUBonus; RETURN;

PRINT '#01:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

	DECLARE @sLastSettleYearMth AS VARCHAR(6),
		@sTodayAccountDate AS DATETIME,
		@sTodayAccountYearMonth AS VARCHAR(6),
		@sFromAccountYearMonth AS VARCHAR(6),
		@sDefaultDiffAmt AS INT,
		@sDefaultPercentage AS INT

	SET @pStatus = (CASE WHEN @pStatus = '' THEN 'A' ELSE @pStatus END)
	SET @sDefaultDiffAmt = 20;
	SET @sDefaultPercentage = 100;
	SET @pIOURefNos = ISNULL(@pIOURefNos, '');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);

	--default sorting
	IF ISNULL(@pSort, '') = ''
            BEGIN
                SET @pSort = ( SELECT TOP 1
                                        wDefaultSort
                               FROM     mFunctionSort
                               WHERE    wFunctionCd = 'IOUBONUSLST' AND wDataType = 'GetIOUBonusWorkList'
                             )
            END

	IF @pPageSize <= 0
		SET @pPageSize = 0;

	SELECT @sLastSettleYearMth = MAX(wYearMth)
	FROM eSettleTran;

	SELECT @sTodayAccountDate = MAX(wDate)
	FROM eCompShift
	WHERE wComplete = 0;

	SET @sFromAccountYearMonth = CAST(YEAR(DATEADD(MONTH, - 3, @sTodayAccountDate)) AS VARCHAR(4)) + dbo.
		fnFillZero(MONTH(DATEADD(MONTH, - 3, @sTodayAccountDate)), 2);

	--SELECT @sLastSettleYearMth, @sTodayAccountDate
PRINT '#02:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	-- --------------------------------------------------------------------------------
	-- Rolling Scope
	-----------------------------------------------------------------------------------
	--DECLARE @sRollingRowId TABLE (
	--	RowId BIGINT,
	--	wAgentCodeIn VARCHAR(14)
	--	)

	CREATE TABLE #sRollingRowId (
		RowId BIGINT,
		wTranNo VARCHAR(14),
		wAgentCodeIn VARCHAR(14)
		)

	/*
		eIOUBonus - Status 'A'[未處理]
	*/

	--2019-04-30 E城碼特別Handle BE A數 B數 包不包偷食
	SELECT tt.AdmissionID
	INTO #TelebetTranAPlayBEX --取得開數 Agent wRatio =0, 有B數單爲偷食
	FROM SUNERP.dbo.TelebetTran tt
	INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
	INNER JOIN dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
	INNER JOIN dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
	WHERE ebpta.wRatio = 0
	GROUP BY tt.AdmissionID;
	

	;WITH cteAllIOUBonus AS (
		SELECT wRollTranNo, wStatus FROM dbo.eIOUBonus AS eib
		UNION ALL
		SELECT wRollTranNo, wStatus FROM arch.vwIOUBonus AS vib
	)
	INSERT INTO #sRollingRowId
	-- 一條龍
	SELECT rt.RowId,
		rt.wTranNo,
		rt.wAgentCodeIn
	FROM dbo.eRollTran AS rt WITH (NOLOCK)
	INNER JOIN dbo.eROllTranDtl AS rtd WITH (NOLOCK)
		ON rt.wTranNo = rtd.wTranNo
	INNER JOIN dbo.mAgent AS a
		ON a.wAgentCodeIn = rt.wAgentCodeIn
	INNER JOIN dbo.eRollingCentreDtl dtl
		ON rt.wTranNo = dtl.wRefNo
		AND dtl.wType = 'ROLLING'
	INNER JOIN eRollingCentreDtl dtliou
		ON dtl.wBatchGuid = dtliou.wBatchGuid
		AND dtliou.wType = 'EIOU'
	LEFT JOIN #TelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-30 E城碼特別Handle BE A數 B數 包不包偷食
	WHERE a.wLineGrp NOT IN (
			SELECT DISTINCT wLineGrp
			FROM dbo.mCompanyLineGrp
			WHERE wExpireYearMth = ''
				AND wLineGrp != @pLineGrp
			)
		AND rt.wDate < @sTodayAccountDate
		AND (
				(
				rt.wCardCode LIKE '%Z%'
				AND DATEADD(DAY, 180, rt.wDate) >= @sTodayAccountDate
				)
			OR (
				rt.wRolling >= 25000000
				AND rt.wStatus = 'C'
				AND rt.wCustWinLoss < 0
				AND (DATEADD(DAY, @pNormalMDay, rt.wOutDateTime) >= @sTodayAccountDate
					)
				)
			)
		AND rtd.wYear + rtd.wMonth >= @sFromAccountYearMonth
		--2019-04-30 E城碼特別Handle BE A數 B數 包不包偷食(原本是A數,所以只需要A數 BE 包偷食)
		AND (ISNULL(rt.wShowType, '') IN ('', 'BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL)) 
		--AND ISNULL(rt.wShowType, '') IN ('', 'BX','E')
	GROUP BY rt.RowId, 
		rt.wTranNo,
		rt.wAgentCodeIn

	UNION
	-- 普通轉碼
	SELECT rt.RowId,
		rt.wTranNo,
		rt.wAgentCodeIn
	FROM dbo.eRollTran AS rt WITH (NOLOCK)
	INNER JOIN dbo.eROllTranDtl AS rtd WITH (NOLOCK)
		ON rt.wTranNo = rtd.wTranNo
	INNER JOIN dbo.mAgent AS a
		ON a.wAgentCodeIn = rt.wAgentCodeIn
	LEFT JOIN #TelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-30 E城碼特別Handle BE A數 B數 包不包偷食
	WHERE a.wLineGrp NOT IN (
			SELECT DISTINCT wLineGrp
			FROM dbo.mCompanyLineGrp
			WHERE wExpireYearMth = ''
				AND wLineGrp != @pLineGrp
			)
		AND rt.wDate < @sTodayAccountDate
		AND rtd.wIOURefNo != ''
		AND (
				(
				rt.wCardCode LIKE '%Z%'
				AND DATEADD(DAY, 180, rt.wDate) >= @sTodayAccountDate
				)
			OR (
				rt.wRolling >= 25000000
				AND rt.wStatus = 'C'
				AND rt.wCustWinLoss < 0
				AND (DATEADD(DAY, @pNormalMDay, rt.wOutDateTime) >= @sTodayAccountDate
					)
				)
			)
		AND rtd.wYear + rtd.wMonth >= @sFromAccountYearMonth
		--2019-04-30 E城碼特別Handle BE A數 B數 包不包偷食(原本是A數,所以只需要A數 BE 包偷食)
		AND (ISNULL(rt.wShowType, '') IN ('', 'BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL)) 
		--AND ISNULL(rt.wShowType, '') IN ('', 'BX','E')
	GROUP BY rt.RowId, 
		rt.wTranNo,
		rt.wAgentCodeIn

	UNION

	SELECT rt.RowId,
		rt.wTranNo,
		rt.wAgentCodeIn
	FROM cteAllIOUBonus AS iouB
	INNER JOIN dbo.eRollTran AS rt WITH (NOLOCK)
		ON iouB.wRollTranNo = rt.RowID
	LEFT JOIN #TelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-30 E城碼特別Handle BE A數 B數 包不包偷食
	WHERE 
		(ISNULL(@pStatus, '') = ''
		 OR ISNULL(iouB.wStatus, 'A') = @pStatus
		 )			
		AND iouB.wStatus != 'A'
		--2019-04-30 E城碼特別Handle BE A數 B數 包不包偷食(原本是A數,所以只需要A數 BE 包偷食)
		AND (ISNULL(rt.wShowType, '') IN ('', 'BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL)) 
		--AND ISNULL(rt.wShowType, '') IN ('', 'BX','E');

	---
	--Select * from #sRollingRowId
	--goto exitsp
PRINT '#03:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	-- --------------------------------------------------------------------------------
	-- Get Rolling Tran DetalInfo
	-----------------------------------------------------------------------------------
	-- Insert eRollTranDtl to TempTable


	
	Select rtd.*
	INTO #sRollTranDtl
	FROM #sRollingRowId x
	INNER JOIN dbo.eRollTranDtl rtd WITH (NOLOCK)
		ON x.wTranNo = rtd.wTranNo

	------
	;WITH cteAllIOUBonus AS (
		  SELECT
			 wRollTranNo, wDiffAmt, wHoldAgentCodeIn, wHoldDatetime, wCompleteDatetime, wCompleteYear, wCompleteMonth, wStatus, wPartialPercentage, wShareRolling,
			 wIOURolling, wCIOURolling, wUpdBy, wUpdDt, wMIOURolling
		  FROM dbo.eIOUBonus AS eib
		  UNION ALL
		  SELECT
			 wRollTranNo, wDiffAmt, wHoldAgentCodeIn, wHoldDatetime, wCompleteDatetime, wCompleteYear, wCompleteMonth, wStatus, wPartialPercentage, wShareRolling,
			 wIOURolling, wCIOURolling, wUpdBy, wUpdDt, wMIOURolling
		  FROM arch.vwIOUBonus AS vib
	), cteAllChipTran AS (
		SELECT RowID, wIOURefNo, wType, wStatus, wTranType FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wIOURefNo, wType, wStatus, wTranType FROM arch.vwChipTran AS vct WITH (nolock) 
	), cteAllIOUTran AS (
		  SELECT RowID, wAmount, wTotSetAmt, wRefNo, wTranType FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wAmount, wTotSetAmt, wRefNo, wTranType FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	), cteRollingIOU AS (
		SELECT ri.*, ISNULL(rdiou.wRefNo, dtl.wIOURefNo) AS wIOURefNo 
		FROM #sRollingRowId ri
		LEFT JOIN dbo.eRollingCentreDtl rd
		ON ri.wTranNo = rd.wRefNo
		AND rd.wType = 'ROLLING'
		LEFT JOIN dbo.eRollingCentreDtl rdiou
		ON rd.wBatchGuid = rdiou.wBatchGuid
		AND rdiou.wType = 'EIOU'
		LEFT JOIN dbo.eRollTranDtl dtl
		ON ri.wTranNo = dtl.wTranNo
		AND ISNULL(dtl.wIOURefNo, '') != ''
	), cteRollingIOUGrp AS (
		SELECT iou.wAgentCodeIn,
               iou.wTranNo,
               iou.RowId,
               iou.wIOURefNo 
		FROM cteRollingIOU iou
		GROUP BY iou.wAgentCodeIn,
               iou.wTranNo,
               iou.RowId,
               iou.wIOURefNo 

	), cteRollIOU
	AS (
		SELECT rtd.wTranNo,
			SUM(iou.wAmount) AS wAmount,
			SUM(iou.wTotSetAmt) AS wTotSetAmt,
			SUM(iou.wAmount - iou.wTotSetAmt) AS wOutstanding,
			SUM(ct.wCnt) AS wChipTranICnt
		FROM cteRollingIOUGrp rtd
		INNER JOIN cteAllIOUTran iou
			ON rtd.wIOURefNo = iou.wRefNo
		LEFT OUTER JOIN (
			SELECT ct.wIOURefNo,
				COUNT(*) AS wCnt
			FROM cteAllChipTran ct
			INNER JOIN cteRollingIOUGrp iou
			ON ct.wIOURefNo = iou.wIOURefNo
			WHERE wType = 'I'
				AND wStatus = 'O'
				AND wTranType = 'CS'
			GROUP BY ct.wIOURefNo
			) AS ct
			ON ct.wIOURefNo = iou.wRefNo
		WHERE iou.wTranType IN ('SO', 'IO', 'CIO')
		GROUP BY rtd.wTranNo
		),
     cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WITH (NOLOCK)
	),
	cteRoll
	AS (
		SELECT rtd.wTranNo,
			SUM(CASE WHEN rtdr.wRollTypeCode = 'C' THEN rtdr.wRollRatio ELSE 0 END) AS wRollC,
			SUM(CASE WHEN rtdr.wRollTypeCode = 'S' THEN rtdr.wRollRatio ELSE 0 END) AS wRollS,
			SUM(CASE WHEN rtdr.wRollTypeCode = 'I' THEN rtdr.wRollRatio ELSE 0 END) AS wRollI,
			SUM(CASE WHEN rtdr.wRollTypeCode = 'CI' THEN rtdr.wRollRatio ELSE 0 END) AS wRollCI,
			SUM(CASE WHEN rtdr.wRollTypeCode = 'MI' THEN rtdr.wRollRatio ELSE 0 END) AS wRollMI
		FROM #sRollTranDtl rtd
		INNER JOIN cteAllRollTranDtlRatio rtdr
			ON rtd.RowID = rtdr.wReferRID
		-- Adjust to C should not included 
		WHERE rtd.wShift != 4
		----------------------------------------
		GROUP BY rtd.wTranNo
	)	
	SELECT ROW_NUMBER() OVER (
			ORDER BY rt.wOutDateTime
			) AS RowID,
		rt.wTranNo,
		(CASE WHEN rt.wCardCode LIKE '%Z%' THEN 'Z' ELSE rt.wCardCode END) AS 
		wCardCodeFilter,
		rt.wCardCode,
		rt.wCompNo,
		rt.wCageCodeIn,
		rt.wInDateTime,
		rt.wOutDateTime,
		rt.wAgentCodeIn,
		rt.wRolling,
		rt.wCustWinLoss,
		rt.wPeriodCodeIn,
		rt.wCurrCode,
		rt.wFxRate,
		rtr.wRollC,
		rtr.wRollS,
		rtr.wRollI,
		rtr.wRollCI,
		rtr.wRollMI,		
		iou.wAmount AS wIOUAmount,
		iou.wTotSetAmt AS wIOUTotSetAmt,
		iou.wOutstanding AS wIOUOutstanding,
		ISNULL(iou.wChipTranICnt, 0) AS wChipTranICnt,
		(CASE WHEN rt.wCustWinLoss >= 0 THEN N'(贏) ' ELSE '' END) + (
			SELECT wIOURefNo + ','
			FROM cteRollingIOUGrp
			WHERE wTranNo = rt.wTranNo
			FOR XML PATH('')
			) AS wIOURefNos, --iou.wMaxIOURefNo, 		
		ISNULL(iouB.wDiffAmt, (CASE WHEN rt.wCardCode LIKE '%Z%' THEN @sDefaultDiffAmt ELSE 0 END
				)) AS wDiffAmt,
		iouB.wHoldAgentCodeIn,
		iouB.wHoldDatetime,
		iouB.wCompleteDatetime,
		iouB.wCompleteYear,
		iouB.wCompleteMonth,
		ISNULL(iouB.wStatus, '') AS wStatus,
		ISNULL(iouB.wPartialPercentage, @sDefaultPercentage) AS wPartialPercentage,
		iouB.wShareRolling,
		iouB.wIOURolling,
		iouB.wCIOURolling,
		iouB.wMIOURolling,
		iouB.wUpdBy,
		iouB.wUpdDt,
		@sLastSettleYearMth AS wLastSettleYearMth,
		ar.wAgentCode,
		ar.wCName AS wRollAgentCName,
		a.wAgentCode AS wHoldAgentCode,
		a.wCName AS wHoldAgentCName,
		(isnull(ioub.wCompleteYear, '') + isnull(ioub.wCompleteMonth, '')) AS 
		wCompleteYearMth,
		u.wCName AS wUpdByCName,
		c.wCName AS wCompCName,
		mc.wCName AS wCageCName,
		rt.wCounter,
		ar.wAgentCode_Display,
		sp.wYear + sp.wMonth as wYearMth			
	INTO #sRollInfoList
	FROM dbo.eROllTran rt WITH (NOLOCK)	
	INNER JOIN #sRollingRowId x
		ON rt.RowId = x.RowId
	LEFT OUTER JOIN cteRollIOU iou
		ON rt.wTranNo = iou.wTranNo
	LEFT OUTER JOIN dbo.mAgent ar WITH (NOLOCK)
		ON ar.wAgentCodeIn = rt.wAgentCodeIn
	LEFT OUTER JOIN dbo.mSettlePeriod sp
		ON rt.wPeriodCodeIn = sp.wPeriodCodeIn
	LEFT OUTER JOIN cteRoll rtr
		ON rt.wTranNo = rtr.wTranNo
	LEFT OUTER JOIN cteAllIOUBonus ioub
		ON ioub.wRollTranNo = rt.wTranNo
	LEFT OUTER JOIN dbo.mUsr u WITH (NOLOCK)
		ON ioub.wUpdBy = u.RowID
	LEFT OUTER JOIN dbo.mAgent a WITH (NOLOCK)
		ON a.wAgentCodeIn = iouB.wHoldAgentCodeIn
	LEFT OUTER JOIN dbo.mCompany c WITH (NOLOCK)
		ON rt.wCompNo = c.wCompNo
	LEFT OUTER JOIN dbo.mCage AS mc WITH (NOLOCK)
		ON rt.wCageCodeIn = mc.wCageCodeIn	
	LEFT JOIN #TelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-30 E城碼特別Handle BE A數 B數 包不包偷食
	WHERE (
			ISNULL(@pLineGrp, '') = ''
			OR ar.wLineGrp = @pLineGrp
			OR ar.wViewGrp = @pLineGrp -- R#30577 加上LineGrp處理 ->有wLineGrp的地方加上wViewGrp處理
			)		
		AND (
			ISNULL(@pStatus, '') = ''
			OR ISNULL(ioub.wStatus, 'A') = @pStatus
			)
		AND (
			iouB.wStatus = 'I'
			OR rt.wCardCode LIKE '%Z%'
			OR (ISNULL(rtr.wRollS, 0) + ISNULL(rtr.wRollI, 0) + ISNULL(rtr.wRollCI, 0) >= 25000000
				)
			)
		--2019-04-30 E城碼特別Handle BE A數 B數 包不包偷食(原本是A數,所以只需要A數 BE 包偷食)
		AND (ISNULL(rt.wShowType, '') IN ('', 'BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL)) 
		--AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'E')
		AND (
			rt.wAgentCodeIn = @pAgentCodeIn
			OR ISNULL(@pAgentCodeIn, '') = ''
			)
		AND (
			(
				@pConditionType = 'NORMAL'
				AND rt.wCardCode NOT LIKE '%Z%'
				)
			OR (
				@pConditionType <> 'NORMAL'
				AND rt.wCardCode LIKE '%Z%'
				)
			OR ISNULL(@pConditionType, '') = ''
			)
		AND (
			@pIOURefNos = ''
			OR (
				SELECT wIOURefNo + ','
				FROM cteRollingIOUGrp
				WHERE wTranNo = rt.wTranNo
				FOR XML PATH('')
				) LIKE '%' + @pIOURefNos + '%'
			)

PRINT '#04:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	-- --------------------------------------------------------------------------------
	-- Get Settle Rate List
	-----------------------------------------------------------------------------------
	;With cteYearMthLst
	AS (	
		SELECT DISTINCT wYearMth
			FROM #sRollInfoList
		--SELECT CAST(YEAR(@sTodayAccountDate) AS VARCHAR(4)) + dbo.fnFillZero(MONTH(@sTodayAccountDate), 2) 
		--	AS wYearMth

		--UNION ALL

		--SELECT CAST(YEAR(DATEADD(MONTH, - 1, @sTodayAccountDate)) AS VARCHAR(4)) + dbo.fnFillZero(MONTH(
		--			DATEADD(MONTH, - 1, @sTodayAccountDate)), 2)

		--UNION ALL

		--SELECT CAST(YEAR(DATEADD(MONTH, - 2, @sTodayAccountDate)) AS VARCHAR(4)) + dbo.fnFillZero(MONTH(
		--			DATEADD(MONTH, - 2, @sTodayAccountDate)), 2)

		--UNION ALL

		--SELECT @sFromAccountYearMonth
	),
	cteAllSettleItemSet AS (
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
				wLineGrp, wStatus, wEffectYearMth, wExpireYearMth, wCageCodeIn,
				wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10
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
				wLineGrp, wStatus, wEffectYearMth, wExpireYearMth, wCageCodeIn,
				wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10
		 FROM arch.vwSettleItemSetV2 AS vsis
	)
	SELECT wAgentCodeIn,
		wCompNo,
		wCageCodeIn,
		wYearMth,
		wCurrCode,
		max(isnull([C], 0)) AS wRateC,
		max(isnull([S], 0)) AS wRateS,
		max(isnull([I], 0)) AS wRateI,
		max(isnull([CI], 0)) AS wRateCI,
		max(isnull([MI], 0)) AS wRateMI,
		max(isnull([C_O], 0)) AS wRateC_O,
		max(isnull([S_O], 0)) AS wRateS_O,
		max(isnull([I_O], 0)) AS wRateI_O,
		max(isnull([CI_O], 0)) AS wRateCI_O,
		max(isnull([MI_O], 0)) AS wRateMI_O,
		max(isnull([C_T], 0)) AS wRateC_T,
		max(isnull([S_T], 0)) AS wRateS_T,
		max(isnull([I_T], 0)) AS wRateI_T,
		max(isnull([CI_T], 0)) AS wRateCI_T,
		max(isnull([MI_T], 0)) AS wRateMI_T
	INTO #sSettleRateList
	FROM (
		SELECT s.wAgentCodeIn,
			s.wCompNo,
			s.wCageCodeIn,
			a.wYearMth,
			s.wCurrCode,
			s.wRollTypeCode,
			(s.wRollTypeCode + '_O') AS wRollTypeCode_O,
			(s.wRollTypeCode + '_T') AS wRollTypeCode_T,
			wStatus,
			(
				CASE WHEN s.wAgentCodeIn = s.wAgentCodeIn10
						AND wAgentLevel10 IS NOT NULL THEN s.wCommRate10 WHEN s.wAgentCodeIn = s.
						wAgentCodeIn09
						AND wAgentLevel09 IS NOT NULL THEN s.wCommRate09 WHEN s.wAgentCodeIn = s.
						wAgentCodeIn08
						AND wAgentLevel08 IS NOT NULL THEN s.wCommRate08 WHEN s.wAgentCodeIn = s.
						wAgentCodeIn07
						AND wAgentLevel07 IS NOT NULL THEN s.wCommRate07 WHEN s.wAgentCodeIn = s.
						wAgentCodeIn06
						AND wAgentLevel06 IS NOT NULL THEN s.wCommRate06 WHEN s.wAgentCodeIn = s.
						wAgentCodeIn05
						AND wAgentLevel05 IS NOT NULL THEN s.wCommRate05 WHEN s.wAgentCodeIn = s.
						wAgentCodeIn04
						AND wAgentLevel04 IS NOT NULL THEN s.wCommRate04 WHEN s.wAgentCodeIn = s.
						wAgentCodeIn03
						AND wAgentLevel03 IS NOT NULL THEN s.wCommRate03 WHEN s.wAgentCodeIn = s.
						wAgentCodeIn02
						AND wAgentLevel02 IS NOT NULL THEN s.wCommRate02 WHEN s.wAgentCodeIn = s.
						wAgentCodeIn01
						AND wAgentLevel01 IS NOT NULL THEN s.wCommRate01 ELSE 0 END
				) AS wCommRate,
			(
				(CASE WHEN wAgentLevel10 IS NULL THEN s.wCommRate10 ELSE 0 END) + (CASE WHEN wAgentLevel09 IS NULL THEN s.wCommRate09 ELSE 0 END
					) + (CASE WHEN wAgentLevel08 IS NULL THEN s.wCommRate08 ELSE 0 END) + (CASE WHEN wAgentLevel07 IS NULL THEN s.wCommRate07 ELSE 0 END
					) + (CASE WHEN wAgentLevel06 IS NULL THEN s.wCommRate06 ELSE 0 END) + (CASE WHEN wAgentLevel05 IS NULL THEN s.wCommRate05 ELSE 0 END
					) + (CASE WHEN wAgentLevel04 IS NULL THEN s.wCommRate04 ELSE 0 END) + (CASE WHEN wAgentLevel03 IS NULL THEN s.wCommRate03 ELSE 0 END
					) + (CASE WHEN wAgentLevel02 IS NULL THEN s.wCommRate02 ELSE 0 END) + (CASE WHEN wAgentLevel01 IS NULL THEN s.wCommRate01 ELSE 0 END
					) + s.wIntroCommRate01 + s.wIntroCommRate02
				) AS wCommRate_O,
			(
				s.wCommRate01 + s.wCommRate02 + s.wCommRate03 + s.wCommRate04 + s.wCommRate05 + s.wCommRate06 + 
				s.wCommRate07 + s.wCommRate08 + s.wCommRate09 + s.wCommRate10 + s.wCompCommRate + s.
				wIntroCommRate01 + s.wIntroCommRate02
				) AS wCommRate_T
		FROM cteYearMthLst a
		INNER JOIN cteAllSettleItemSet s
			ON s.wEffectYearMth <= a.wYearMth
				AND (
					s.wExpireYearMth = ''
					OR s.wExpireYearMth >= a.wYearMth
					)
		INNER JOIN 
			(SELECT
					wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode
				FROM #sRollInfoList
				GROUP BY wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode
			) AS ri
			ON s.wCompNo = ri.wCompNo AND s.wCageCodeIn = ri.wCageCodeIn AND s.wAgentCodeIn = ri.wAgentCodeIn AND s.wCurrCode = ri.wCurrCode			
		) AS p
	pivot(max(wCommRate) FOR wRollTypeCode IN ([C], [S], [I], [CI],[MI])) AS s1
	pivot(max(wCommRate_O) FOR wRollTypeCode_O IN ([C_O], [S_O], [I_O], [CI_O],[MI_O])) AS s2
	pivot(max(wCommRate_T) FOR wRollTypeCode_T IN ([C_T], [S_T], [I_T], [CI_T],[MI_T])) AS s3
	GROUP BY wAgentCodeIn,
		wCompNo,
		wCageCodeIn,
		wYearMth,
		wCurrCode

PRINT '#05:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))	
	-- --------------------------------------------------------------------------------
	-- Return Result List
	-----------------------------------------------------------------------------------
	;WITH cteData 
	AS (
		SELECT 
			r.RowID,
			r.wTranNo,
			r.wCardCodeFilter,
			r.wCardCode,
			r.wCompNo,
			r.wCageCodeIn,
			r.wInDateTime,
			r.wOutDateTime,
			r.wAgentCodeIn,
			r.wRolling,
			r.wCustWinLoss,
			r.wPeriodCodeIn,
			r.wCurrCode,
			r.wFxRate,
			r.wRollC,
			r.wRollS,
			r.wRollI,
			r.wRollCI,
			r.wRollMI,
			sr.wRateC,
			sr.wRateS,
			sr.wRateI,
			sr.wRateCI,
			sr.wRateMI,
			sr.wRateC_O,
			sr.wRateS_O,
			sr.wRateI_O,
			sr.wRateCI_O,
			sr.wRateMI_O,
			sr.wRateC_T,
			sr.wRateS_T,
			sr.wRateI_T,
			sr.wRateCI_T,
			sr.wRateMI_T,
			r.wIOUAmount,
			r.wIOUTotSetAmt,
			r.wIOUOutstanding,
			r.wChipTranICnt,
			r.wIOURefNos, 
			r.wDiffAmt,
			r.wHoldAgentCodeIn,
			r.wHoldDatetime,
			r.wCompleteDatetime,
			r.wCompleteYear,
			r.wCompleteMonth,
			r.wStatus,
			r.wPartialPercentage,
			r.wShareRolling,
			r.wIOURolling,
			r.wCIOURolling,
			r.wMIOURolling,
			r.wUpdBy,
			r.wUpdDt,
			r.wLastSettleYearMth,
			r.wAgentCode,
			r.wRollAgentCName,
			r.wHoldAgentCode,
			r.wHoldAgentCName,
			r.wCompleteYearMth,
			r.wUpdByCName,
			r.wCompCName,
			r.wCageCName,
			r.wCounter,
			r.wAgentCode_Display			 
		FROM #sRollInfoList r
		LEFT OUTER JOIN #sSettleRateList sr
			ON r.wCompNo = sr.wCompNo
				AND sr.wCageCodeIn = r.wCageCodeIn
				AND sr.wAgentCodeIn = r.wAgentCodeIn
				AND sr.wYearMth = r.wYearMth
				AND sr.wCurrCode = r.wCurrCode
		),
	cteCnt
	AS (
		SELECT COUNT(RowID) AS wRecordCount
		FROM cteData
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY -- Sort More than one, First Sort = 1, Next Sort > 1 
		CASE WHEN CHARINDEX('|wCompCName_DESC|',@pSort) = 1
		THEN wCompCName
		END DESC,
		CASE WHEN CHARINDEX('|wCompCName|',@pSort) = 1
		THEN wCompCName
		END,
		CASE WHEN CHARINDEX('|wRollAgentCName_DESC|',@pSort) = 1
		THEN wRollAgentCName
		END DESC,
		CASE WHEN CHARINDEX('|wRollAgentCName|',@pSort) = 1
		THEN wRollAgentCName		
		END,
		CASE WHEN CHARINDEX('|wCardCode_DESC|',@pSort) = 1
		THEN wCardCode
		END DESC,
		CASE WHEN CHARINDEX('|wCardCode|',@pSort) = 1
		THEN wCardCode
		END,
		CASE WHEN CHARINDEX('|wOutDateTime_DESC|',@pSort) = 1
		THEN wOutDateTime
		END DESC,
		CASE WHEN CHARINDEX('|wOutDateTime|',@pSort) = 1
		THEN wOutDateTime
		END,
		CASE WHEN CHARINDEX('|wRolling_DESC|',@pSort) = 1
		THEN wRolling
		END DESC,
		CASE WHEN CHARINDEX('|wRolling|',@pSort) = 1
		THEN wRolling
		END,
		CASE WHEN CHARINDEX('|wIOUAmount_DESC|',@pSort) = 1
		THEN wIOUAmount
		END DESC,
		CASE WHEN CHARINDEX('|wIOUAmount|',@pSort) = 1
		THEN wIOUAmount
		END,
		CASE WHEN CHARINDEX('|wIOUOutstanding_DESC|',@pSort) = 1
		THEN wIOUOutstanding
		END DESC,
		CASE WHEN CHARINDEX('|wIOUOutstanding|',@pSort) = 1
		THEN wIOUOutstanding
		END,
		CASE WHEN CHARINDEX('|wChipTranICnt_DESC|',@pSort) = 1
		THEN wChipTranICnt
		END DESC,
		CASE WHEN CHARINDEX('|wChipTranICnt|',@pSort) = 1
		THEN wChipTranICnt
		END,
		CASE WHEN CHARINDEX('|wIOURefNos_DESC|',@pSort) = 1
		THEN wIOURefNos
		END DESC,
		CASE WHEN CHARINDEX('|wIOURefNos|',@pSort) = 1
		THEN wIOURefNos
		END,
		CASE WHEN CHARINDEX('|wHoldAgentCode_DESC|',@pSort) = 1
		THEN wHoldAgentCode
		END DESC,
		CASE WHEN CHARINDEX('|wHoldAgentCode|',@pSort) = 1
		THEN wHoldAgentCode
		END,
		CASE WHEN CHARINDEX('|wHoldAgentCName_DESC|',@pSort) = 1
		THEN wHoldAgentCName
		END DESC,
		CASE WHEN CHARINDEX('|wHoldAgentCName|',@pSort) = 1
		THEN wHoldAgentCName
		END,
		CASE WHEN CHARINDEX('|wCompleteYearMth_DESC|',@pSort) = 1
		THEN wCompleteYearMth
		END DESC,
		CASE WHEN CHARINDEX('|wCompleteYearMth|',@pSort) = 1
		THEN wCompleteYearMth
		END,
		CASE WHEN CHARINDEX('|wDiffAmt_DESC|',@pSort) = 1
		THEN wDiffAmt
		END DESC,
		CASE WHEN CHARINDEX('|wDiffAmt|',@pSort) = 1
		THEN wDiffAmt
		END,
		CASE WHEN CHARINDEX('|wCompleteDatetime_DESC|',@pSort) = 1
		THEN wCompleteDatetime
		END DESC,
		CASE WHEN CHARINDEX('|wCompleteDatetime|',@pSort) = 1
		THEN wCompleteDatetime
		END,
		CASE WHEN CHARINDEX('|wUpdByCName_DESC|',@pSort) = 1
		THEN wUpdByCName
		END DESC,
		CASE WHEN CHARINDEX('|wUpdByCName|',@pSort) = 1
		THEN wUpdByCName
		END,
		CASE WHEN CHARINDEX('|wUpdDt_DESC|',@pSort) = 1
		THEN wUpdDt
		END DESC,
		CASE WHEN CHARINDEX('|wUpdDt|',@pSort) = 1
		THEN wUpdDt
		END,
		CASE WHEN CHARINDEX('|wCompCName_DESC|',@pSort) > 1
		THEN wCompCName
		END DESC,
		CASE WHEN CHARINDEX('|wCompCName|',@pSort) > 1
		THEN wCompCName
		END,
		CASE WHEN CHARINDEX('|wRollAgentCName_DESC|',@pSort) > 1
		THEN wRollAgentCName
		END DESC,
		CASE WHEN CHARINDEX('|wRollAgentCName|',@pSort) > 1
		THEN wRollAgentCName		
		END,
		CASE WHEN CHARINDEX('|wCardCode_DESC|',@pSort) > 1
		THEN wCardCode
		END DESC,
		CASE WHEN CHARINDEX('|wCardCode|',@pSort) > 1
		THEN wCardCode
		END,
		CASE WHEN CHARINDEX('|wOutDateTime_DESC|',@pSort) > 1
		THEN wOutDateTime
		END DESC,
		CASE WHEN CHARINDEX('|wOutDateTime|',@pSort) > 1
		THEN wOutDateTime
		END,
		CASE WHEN CHARINDEX('|wRolling_DESC|',@pSort) > 1
		THEN wRolling
		END DESC,
		CASE WHEN CHARINDEX('|wRolling|',@pSort) > 1
		THEN wRolling
		END,
		CASE WHEN CHARINDEX('|wIOUAmount_DESC|',@pSort) > 1
		THEN wIOUAmount
		END DESC,
		CASE WHEN CHARINDEX('|wIOUAmount|',@pSort) > 1
		THEN wIOUAmount
		END,
		CASE WHEN CHARINDEX('|wIOUOutstanding_DESC|',@pSort) > 1
		THEN wIOUOutstanding
		END DESC,
		CASE WHEN CHARINDEX('|wIOUOutstanding|',@pSort) > 1
		THEN wIOUOutstanding
		END,
		CASE WHEN CHARINDEX('|wChipTranICnt_DESC|',@pSort) > 1
		THEN wChipTranICnt
		END DESC,
		CASE WHEN CHARINDEX('|wChipTranICnt|',@pSort) > 1
		THEN wChipTranICnt
		END,
		CASE WHEN CHARINDEX('|wIOURefNos_DESC|',@pSort) > 1
		THEN wIOURefNos
		END DESC,
		CASE WHEN CHARINDEX('|wIOURefNos|',@pSort) > 1
		THEN wIOURefNos
		END,
		CASE WHEN CHARINDEX('|wHoldAgentCode_DESC|',@pSort) > 1
		THEN wHoldAgentCode
		END DESC,
		CASE WHEN CHARINDEX('|wHoldAgentCode|',@pSort) > 1
		THEN wHoldAgentCode
		END,
		CASE WHEN CHARINDEX('|wHoldAgentCName_DESC|',@pSort) > 1
		THEN wHoldAgentCName
		END DESC,
		CASE WHEN CHARINDEX('|wHoldAgentCName|',@pSort) > 1
		THEN wHoldAgentCName
		END,
		CASE WHEN CHARINDEX('|wCompleteYearMth_DESC|',@pSort) > 1
		THEN wCompleteYearMth
		END DESC,
		CASE WHEN CHARINDEX('|wCompleteYearMth|',@pSort) > 1
		THEN wCompleteYearMth
		END,
		CASE WHEN CHARINDEX('|wDiffAmt_DESC|',@pSort) > 1
		THEN wDiffAmt
		END DESC,
		CASE WHEN CHARINDEX('|wDiffAmt|',@pSort) > 1
		THEN wDiffAmt
		END,
		CASE WHEN CHARINDEX('|wCompleteDatetime_DESC|',@pSort) > 1
		THEN wCompleteDatetime
		END DESC,
		CASE WHEN CHARINDEX('|wCompleteDatetime|',@pSort) > 1
		THEN wCompleteDatetime
		END,
		CASE WHEN CHARINDEX('|wUpdByCName_DESC|',@pSort) > 1
		THEN wUpdByCName
		END DESC,
		CASE WHEN CHARINDEX('|wUpdByCName|',@pSort) > 1
		THEN wUpdByCName
		END,
		CASE WHEN CHARINDEX('|wUpdDt_DESC|',@pSort) > 1
		THEN wUpdDt
		END DESC,
		CASE WHEN CHARINDEX('|wUpdDt|',@pSort) > 1
		THEN wUpdDt
		END

	OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY;

PRINT '#06:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
exitsp:

	IF OBJECT_ID('tempdb..#sRollingRowId') IS NOT NULL
		DROP TABLE #sRollingRowId

	IF OBJECT_ID('tempdb..#sRollTranDtl') IS NOT NULL
		DROP TABLE #sRollTranDtl

	IF OBJECT_ID('tempdb..#sRollInfoList') IS NOT NULL
		DROP TABLE #sRollInfoList

	IF OBJECT_ID('tempdb..#sSettleRateList') IS NOT NULL
		DROP TABLE #sSettleRateList

	IF OBJECT_ID('tempdb..#TelebetTranAPlayBEX') IS NOT NULL
		DROP TABLE #TelebetTranAPlayBEX;

END

GO
