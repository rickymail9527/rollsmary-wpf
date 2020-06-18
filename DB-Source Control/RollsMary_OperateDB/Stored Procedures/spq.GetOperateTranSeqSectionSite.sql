SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateTranSeqSectionSite]
(
/*
	版面：營運管理Dtl->本單狀態
	EXEC  [spq].[GetOperateTranSeqSectionSite] 80212
*/
 
	@pOperateTranRID  BIGINT 
)
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteOperateTranSeqNo AS(
		SELECT 
				wOperateTranRID,
				wLastSeqNo = MAX(wSeqNo),
				wRolling = SUM(wRolling),
				wWinLoss = SUM(wWinLoss)
			FROM [dbo].[eOperateTranDtl]
			WHERE wStatusOperate != '9' AND wOperateTranRID = @pOperateTranRID			
			GROUP BY wOperateTranRID
	),
	cteSectionAll AS(
		SELECT wOperateTranRID,wOperateTranDtlRID,wSectionNo,wCurDateTime,wOrgCapital,wRolling,wWinLoss--, wRowNum = ROW_NUMBER() OVER(PARTITION BY wOperateTranDtlRID,wSectionNo ORDER BY wSectionNo,wOrgCapital DESC) 
			FROM [dbo].[eOperateTranDtlSection] AS otds --2017-07-15 從eOperateTranDtlSettle改為eOperateTranDtlSection
			WHERE otds.wOperateTranRID = @pOperateTranRID  --AND wOperateCompRID NOT IN(99999)
	),
	--cteSection AS(
	--	SELECT *  FROM cteSectionAll AS s WHERE s.wRowNum = 1
	--),
	cteSectionListAll AS(
		SELECT wOperateTranDtlRID,wSectionNo,wRowNum = ROW_NUMBER() OVER(PARTITION BY wOperateTranDtlRID,wSectionNo ORDER BY wOperateTranDtlRID,wSectionNo)
			FROM [dbo].[eOperateTranComp] WHERE wOperateTranRID = @pOperateTranRID
	),cteSectionList AS(
		SELECT wOperateTranDtlRID,wSectionNo
			FROM cteSectionListAll WHERE wRowNum = 1
	)
	SELECT otd.wOperateTranRID,otd.RowID AS wOperateTranDtlRID,otd.wSeqNo, COALESCE(s.wSectionNo,sl.wSectionNo,1) AS wSectionNo, ISNULL(s.wCurDateTime,otd.wUpdDt) AS wCurDateTime, 
			s.wOrgCapital AS wCapital, ISNULL(s.wRolling,0) AS wRolling, ISNULL(s.wWinLoss,0) AS wWinLoss,
			 wLastSeqCapital = otdsLast.wOrgCapital,
			 wLastSeqCommRate = otdLast.wCommRate,
			 wLastSeqCustFxRate = dbo.fnZeroThanOneElseValue(otdLast.wCustFxRate) / dbo.fnZeroThanOneElseValue(otd.wCustFxRateDiv),
			wLastSeqCapitalFxRate = dbo.fnZeroThanOneElseValue(otdLast.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(otd.wCapitalFxRateDiv),
			otd.wCustCurrCode,
			CAST('' AS NVARCHAR(50)) AS wLastSeqCustCurrencyCName ,--要從RollsMary->mCurrency取得，可用_os.OP_GetValue_OperateTranDtl,
			wTotalCurRolling = ISNULL(seq.wRolling,0),
			wTotalCurWinLoss = ISNULL(seq.wWinLoss,0)
		FROM [dbo].[eOperateTranDtl] AS otd	LEFT OUTER JOIN
			 cteSectionList as sl ON sl.wOperateTranDtlRID = otd.RowID LEFT OUTER JOIN
			 cteSectionAll AS s  ON s.wOperateTranDtlRID = otd.RowID AND sl.wSectionNo = s.wSectionNo LEFT OUTER JOIN --2017-07-19 從cteSection-->cteSectionAll 去掉了wRowNum,原因是一個sec
			 cteOperateTranSeqNo AS seq ON otd.wOperateTranRID = seq.wOperateTranRID  LEFT OUTER JOIN			
			 [dbo].[eOperateTranDtl] AS otdLast ON seq.wOperateTranRID = otdLast.wOperateTranRID AND otdLast.wSeqNo = seq.wLastSeqNo   AND otdlast.wStatusOperate != '9' LEFT JOIN -- 獲取最後一場非取消單號的本金
			 [dbo].[eOperateTranDtlSection] AS otdsLast ON otdsLast.wOperateTranDtlRID = otdLast.RowID AND otdsLast.wSectionNo = otdLast.wLastSectionNo
		WHERE otd.wOperateTranRID = @pOperateTranRID
		ORDER BY otd.wSeqNo, sl.wSectionNo;


END
GO
