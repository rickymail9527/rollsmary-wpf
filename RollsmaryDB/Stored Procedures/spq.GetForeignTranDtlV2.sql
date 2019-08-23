SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetForeignTranDtlV2]
(
/*
		版面:	海外管理,海外管理->海外記錄,海外管理->詳情
		Remark:	
		exec  [spq].[GetForeignTranDtlV2] NULL,'',NULL,NULL,NULL,'','','N','','','',20,1
*/
	@pAgentCodeIn VARCHAR(14) = ''
	,@pRefNo VARCHAR(20) = ''
	,@pStartDate DATETIME2 = ''
	,@pEndDate DATETIME2 = ''
	,@pSettleDate DATETIME2 = ''
	,@pStatus VARCHAR(20) = ''
	,@pForeignTourNo varchar(20) = ''
	,@pIsShowAll CHAR(1) = 'N'
	,@pIsTourFinish VARCHAR(1) = 'N'
	,@pGameSite VARCHAR(50)
	,@pLineGrp	NVARCHAR(10)		--20170522  R#31791  加上wLineGrp處理
	,@pPageSize INT = 20
	,@pPageNum INT = 1
)
AS
BEGIN

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pStartDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheForeignTran VARCHAR(1);

	SET @sTable = 'eForeignTran';
	SET @sDateTime = @pStartDate ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheForeignTran OUTPUT;

	;WITH cteAllForeignTran AS (
	   SELECT eft.RowID, eft.wForeignTourNo, eft.wRefNo, eft.wGameSiteCode, eft.wCustExtID, eft.wCustExtName, eft.wCustCName, eft.wEndDate, eft.wAgentCodeIn, eft.wCustomerRID, eft.wCurDateTime FROM dbo.eForeignTran AS eft
	   UNION ALL
	   SELECT vft.RowID, vft.wForeignTourNo, vft.wRefNo, vft.wGameSiteCode, vft.wCustExtID, vft.wCustExtName, vft.wCustCName, vft.wEndDate, vft.wAgentCodeIn, vft.wCustomerRID, vft.wCurDateTime FROM arch.vwForeignTran AS vft WHERE @sUseArcheForeignTran = 'Y'
	),
	cteAllForeignTranDtl AS (
		  SELECT eftd.RowID, eftd.wForeignTranRID, eftd.wSeqNo, eftd.wWinLoss, eftd.wCurDateTime, eftd.wAgentCodeIn, eftd.wExternalAgentCodeName, eftd.wCapital, eftd.wRolling, eftd.wStatusForeign, eftd.wStatusPlace,
		  eftd.wCustFxRate, eftd.wCustFxRateDiv, eftd.wCapitalFxRate, eftd.wCapitalFxRateDiv, eftd.wUpdBy, eftd.wCustCurrCode, eftd.wCapitalCurrCode, eftd.wIsTourFinish, eftd.wUpdDt FROM dbo.eForeignTranDtl AS eftd
		  UNION ALL
		  SELECT vftd.RowID, vftd.wForeignTranRID, vftd.wSeqNo, vftd.wWinLoss, vftd.wCurDateTime, vftd.wAgentCodeIn, vftd.wExternalAgentCodeName, vftd.wCapital, vftd.wRolling, vftd.wStatusForeign, vftd.wStatusPlace,
		  vftd.wCustFxRate, vftd.wCustFxRateDiv, vftd.wCapitalFxRate, vftd.wCapitalFxRateDiv, vftd.wUpdBy, vftd.wCustCurrCode, vftd.wCapitalCurrCode, vftd.wIsTourFinish, vftd.wUpdDt FROM arch.vwForeignTranDtl AS vftd WHERE @sUseArcheForeignTran = 'Y'
	),
	cteAllForeignTranDtlInOut AS (
		  SELECT eftdio.wAmount, eftdio.wForeignTranDtlRID, eftdio.wInOutType FROM dbo.eForeignTranDtlInOut AS eftdio
		  UNION ALL
		  SELECT vftdio.wAmount, vftdio.wForeignTranDtlRID, vftdio.wInOutType FROM arch.vwForeignTranDtlInOut AS vftdio WHERE @sUseArcheForeignTran = 'Y'
	),
	cteAllForeignTranDtlRoll AS (
		  SELECT eftdr.wRolling, eftdr.wCapital, eftdr.wCommRate, eftdr.wForeignTranDtlRID FROM dbo.eForeignTranDtlRoll AS eftdr
		  UNION ALL
		  SELECT vftdr.wRolling, vftdr.wCapital, vftdr.wCommRate, vftdr.wForeignTranDtlRID FROM arch.vwForeignTranDtlRoll AS vftdr WHERE @sUseArcheForeignTran = 'Y'
	),
	cteForeignTranDtlMaxSeq AS (
	SELECT 
		eftd.wForeignTranRID, 
		MAX(eftd.wSeqNo) AS wMaxSeqNo,
		SUM(ISNULL(eftdr.wRolling, 0)) AS wRolling,
		SUM(ISNULL(eftdr.wCapital, 0)) AS wCapital,
		SUM(ISNULL(eftdr.wCommRate, 0)) AS wCommRate,
		SUM(eftd.wWinLoss) AS wWinLoss
	FROM cteAllForeignTranDtl eftd
	LEFT JOIN cteAllForeignTranDtlRoll eftdr
		ON eftd.RowID = eftdr.wForeignTranDtlRID
	--WHERE 
	--	(wStatusForeign <> '9')
	GROUP BY eftd.wForeignTranRID
	),
    cteTurnoverTranSum AS (
		SELECT tt.ForeignTranRid,
		       wTotalTurnoverBetAmt = SUM(tt.TotalAmt),
		       wTotalTurnoverWinLossAmt = SUM(tt.WinLossAmt) 
		FROM SUNERP.dbo.TurnoverTran tt
		INNER JOIN dbo.eForeignTranDtl ftd ON ftd.RowID = tt.ForeignTranDtlRid AND ftd.wForeignTranRID = tt.ForeignTranRid
		WHERE tt.[Status] = 'A' AND ftd.wStatusForeign <> '9'
		GROUP BY tt.ForeignTranRid
	),
	cteForeignTranRoll AS (
		SELECT 
			eftdr.wForeignTranDtlRID,
			SUM(eftdr.wCapital) AS wCapital,
			SUM(eftdr.wRolling) AS wRolling
		FROM cteAllForeignTranDtlRoll eftdr
		GROUP BY eftdr.wForeignTranDtlRID
	),
	cteCashInOutByForeignTranRID AS (
		SELECT
			dtl.wForeignTranRID, 
			d.RowID, 
			d.wForeignTourNo, 
			d.wRefNo, 
			SUM(inout.wAmount) AS totalCash
		FROM            
			cteAllForeignTranDtlInOut AS inout 
		INNER JOIN cteAllForeignTranDtl AS dtl 
			ON inout.wForeignTranDtlRID = dtl.RowID 
		INNER JOIN cteAllForeignTran AS d 
			ON dtl.wForeignTranRID = d.RowID
		WHERE        
			inout.wInOutType IN ('CASH', 'TIPS', 'CASHI', 'REDEN', 'PCASH', 'EXPRE')
		GROUP BY 
			d.wRefNo, 
			d.wForeignTourNo, 
			dtl.wForeignTranRID, 
			d.RowID), 
	cteExpInoutByForeignTranRID AS (
		SELECT
			d.wForeignTourNo, 
			SUM(inout.wAmount) AS wTotalTourExp
		FROM
			cteAllForeignTranDtlInOut AS inout 
		INNER JOIN cteAllForeignTranDtl AS dtl 
			ON inout.wForeignTranDtlRID = dtl.RowID 
		INNER JOIN cteAllForeignTran AS d 
			ON dtl.wForeignTranRID = d.RowID
		WHERE
			inout.wInOutType = 'EXP'
		GROUP BY d.wForeignTourNo
	),
	cteStatus AS(
		SELECT * FROM dbo.fnSplit(ISNULL(@pStatus,''),',')
	),
	cteGameSite AS (
		SELECT * FROM dbo.fnSplit(ISNULL(@pGameSite,''),',')
	),
	cteData	AS (
	SELECT 
		eftd.RowID,
		eftd.wForeignTranRID,
		ISNULL(cashInout.totalCash , 0)AS wTotalCash,
		ISNULL(expInout.wTotalTourExp , 0)AS wTotalTourExp, 
		eft.wForeignTourNo,
		eftd.wSeqNo,
		eftd.wCurDateTime,
		eft.wGameSiteCode,
		lu.wTitle AS wGameSiteName,
		eftd.wAgentCodeIn,
		(CASE WHEN ISNULL(eft.wCustExtID, '') <> '' THEN 
			  eft.wCustExtName 
		   ELSE 
			  ISNULL(c.wCustCName, eft.wCustCName) 
		   END) AS wCustomerName_Mix,
		ISNULL(ma.wAgentCode, eftd.wExternalAgentCodeName) AS wAgentCode, 
		ISNULL(ma.wAgentCode_Display, eftd.wExternalAgentCodeName) AS wAgentCode_Display, 
		ISNULL(ma.wCName, eftd.wExternalAgentCodeName) AS wAgentCName,
		eft.wRefNo,
		ISNULL(cftr.wCapital, eftd.wCapital) AS wCapital, 
		ISNULL(cftr.wRolling, eftd.wRolling) AS wRolling,
		eftd.wWinLoss,
		eftd.wStatusForeign,
		eftd.wStatusPlace,
		eft.wEndDate,
		p.wCName AS wUpdCName,
		eftd.wUpdDt,

		curCust.wCName AS wLastSeqCustCurrencyCName,
		curCap.wCName AS wLastSeqCapitalCurrencyCName,
		dbo.fnZeroThanOneElseValue(eftd.wCustFxRate) / dbo.fnZeroThanOneElseValue(eftd.wCustFxRateDiv) AS wLastSeqCustFxRate, 
		dbo.fnZeroThanOneElseValue(eftd.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(eftd.wCapitalFxRateDiv) AS wLastSeqCapitalFxRate,
		ISNULL(cftr.wCapital, eftd.wCapital) AS wLastSeqCapital,
		ISNULL(cftd.wRolling, 0) AS wTotalCurRolling, 
		ISNULL(cftd.wWinLoss, 0) AS wTotalCurWinLoss,
		ISNULL(cftd.wCommRate, 0) AS wLastSeqCommRate,
		eftd.wIsTourFinish,
        -- 208-12-27：雙面轉碼
		wIsTurnoverTran  = IIF(tt.RowID > 0, 'Y', 'N'), -- 是否雙面轉碼
		wTurnoverTranBetAmt = ISNULL(tt.TotalAmt, 0), -- 投注額
		wTurnoverTranWinLossAmt = ISNULL(tt.WinLossAmt, 0), -- 輸贏數
		wTotalTurnoverBetAmt = ISNULL(ttsum.wTotalTurnoverBetAmt, 0), -- 總投注額
		wTotalTurnoverWinLossAmt = ISNULL(ttsum.wTotalTurnoverWinLossAmt, 0) -- 總輸贏數
	FROM cteAllForeignTranDtl eftd
	INNER JOIN cteAllForeignTran eft
		ON eftd.wForeignTranRID = eft.RowID
	INNER JOIN cteForeignTranDtlMaxSeq cftd
		ON cftd.wForeignTranRID = eft.RowID
	LEFT JOIN cteForeignTranRoll cftr
		ON cftr.wForeignTranDtlRID = eftd.RowID
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = eft.wAgentCodeIn
	LEFT JOIN cteCashInOutByForeignTranRID AS cashInout 
		ON cashInout.wForeignTranRID = eftd.wForeignTranRID
	LEFT JOIN cteExpInoutByForeignTranRID AS expInout 
		ON expInout.wForeignTourNo = eft.wForeignTourNo 
	LEFT JOIN dbo.mLookUp AS lu 
		ON lu.wType = 'F_GAMESITE' 
		AND lu.wCode = eft.wGameSiteCode
	LEFT OUTER JOIN	dbo.mCustomer AS c 
		ON c.RowID = eft.wCustomerRID 
		AND eft.wAgentCodeIn = c.wAgentCodeIn 
		AND c.wStatus = 'A'
	LEFT JOIN dbo.mUsr AS p 
		ON p.RowID = eftd.wUpdBy
	LEFT JOIN dbo.mCurrency AS curCust 
		ON curCust.wCurrCode = eftd.wCustCurrCode
	LEFT JOIN dbo.mCurrency AS curCap 
		ON curCap.wCurrCode = eftd.wCapitalCurrCode
	LEFT JOIN cteStatus cs
		ON cs.item = eftd.wStatusForeign
	LEFT JOIN cteGameSite cg
		ON cg.item = eft.wGameSiteCode
    LEFT JOIN SUNERP.dbo.TurnoverTran tt ON tt.ForeignTranRid = eftd.wForeignTranRID AND tt.ForeignTranDtlRid = eftd.RowID AND tt.[Status] = 'A'
    LEFT JOIN cteTurnoverTranSum ttsum ON ttsum.ForeignTranRid = eftd.wForeignTranRID
	WHERE 
		(
			eftd.wSeqNo = cftd.wMaxSeqNo
			OR @pIsShowAll = 'Y')
		AND (
			eftd.wAgentCodeIn = @pAgentCodeIn
			OR ISNULL(@pAgentCodeIn, '') = '')
		AND (
			eft.wRefNo = @pRefNo
			OR ISNULL(@pRefNo, '') = '')
		AND (
			eft.wEndDate = @pSettleDate
			OR ISNULL(@pSettleDate, '') = '')
		AND (
			@pStatus = '' OR cs.item IS NOT NULL)
		AND (
			eft.wForeignTourNo = @pForeignTourNo
			OR ISNULL(@pForeignTourNo, '0') = '0'
			OR @pForeignTourNo = '')
		AND (
			(eft.wCurDateTime BETWEEN @pStartDate AND @pEndDate)
			OR ISNULL(@pStartDate, '') = '')
		AND (
			@pIsTourFinish = ''
			OR eftd.wIsTourFinish = @pIsTourFinish)
		AND (
			@pGameSite = '' OR cg.item IS NOT NULL)
		AND (
			@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp	--20170522  R#31791  加上wLineGrp處理
		)
	),
	cteCnt AS (
		SELECT count(cd.RowID) AS wCnt
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd
		,cteCnt cc
	ORDER BY 
		cd.wUpdDt DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY

END
GO
