SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetOperateTranDtl_PLACE]
(
/*From Rollex  Wcf.Views.cs.GetVwOperateTranDtlForPlace*/
/*
exec [spq].[GetOperateTranDtl_PLACE] @pCompNo = 10
*/
	@pCompNo  INT
)
AS
BEGIN

	SET NOCOUNT ON;
	WITH cteAllOperateTran AS (
		  SELECT eot.wRefNo, eot.RowID FROM RollsMary.dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.wRefNo, vot.RowID FROM arch.vwOperateTran AS vot
	),
	cteAllOperateTranDtl AS (
		  SELECT eotd.wOperateTranRID, eotd.wSeqNo, eotd.wRolling, eotd.wWinLoss, eotd.wStatusOperate, eotd.RowID, eotd.wStatusPlace, eotd.wExternalAgentCodeName, eotd.wCapital,
		  eotd.wOnTableCapitalAmt, eotd.wCapitalTemp, eotd.wOpenBalanceRemark, eotd.wGameSite, eotd.wAgentCodeIn, eotd.wUpdBy, eotd.wUpdDt FROM RollsMary.dbo.eOperateTranDtl AS eotd
		--   UNION ALL
		--   SELECT votd.wOperateTranRID, votd.wSeqNo, votd.wRolling, votd.wWinLoss, votd.wStatusOperate, votd.RowID, votd.wStatusPlace, votd.wExternalAgentCodeName, votd.wCapital,
		--   votd.wOnTableCapitalAmt, votd.wCapitalTemp, votd.wOpenBalanceRemark, votd.wGameSite, votd.wAgentCodeIn, votd.wUpdBy, votd.wUpdDt FROM arch.vwOperateTranDtl AS votd
	),
	cteOperateTranSeqNo AS (
		SELECT
    		otd.wOperateTranRID,
			wLastSeqNo = MAX(otd.wSeqNo),
			wRolling = SUM(otd.wRolling),
			wWinLoss = SUM(otd.wWinLoss)
		FROM cteAllOperateTranDtl otd
		WHERE otd.wStatusOperate != '9'
		GROUP BY otd.wOperateTranRID
	)
	SELECT	
		-- wGameStatus 是Extent取得: Rollex->WcfExtent.shared.cs
		 --wCapital=wCapitalAmt? 舊版沒有找到wCapitalAmt，只看到wCapital
		otd.RowID, 
		otd.wSeqNo, 
		ot.wRefNo, 
		otd.wStatusOperate, 
		otd.wStatusPlace, 
		wAgentCode =ISNULL(ma.wAgentCode, otd.wExternalAgentCodeName),
		wAgentCode_Display = ISNULL(ma.wAgentCode_Display, otd.wExternalAgentCodeName),
		otd.wCapital,
		otd.wOnTableCapitalAmt,
		otd.wCapitalTemp,
		otd.wOpenBalanceRemark,
		otd.wRolling, 
        otd.wWinLoss,	
		p.wCName AS wUpdCName,
		otd.wGameSite,
		wHaveStaff = ISNULL(comp.wHavePlaceStaff, 0)		
	FROM cteAllOperateTran ot INNER JOIN
		cteAllOperateTranDtl otd ON ot.RowID=otd.wOperateTranRID LEFT JOIN 
		RollsMary.dbo.mAgent AS ma ON otd.wAgentCodeIn=ma.wAgentCodeIn LEFT JOIN 
    	RollsMary.dbo.mUsr p ON p.RowID = otd.wUpdBy LEFT JOIN
    	RollsMary.dbo.mCompany comp ON otd.wGameSite = comp.wCompNo AND comp.wStatus = 'A' AND comp.wHaveStaff = 1
	WHERE otd.wGameSite = CAST(@pCompNo AS VARCHAR) AND otd.wStatusPlace = '1' AND 
		  ISNULL(comp.wHavePlaceStaff, 0) > 0 AND otd.wStatusOperate NOT IN('1','6','9') --要求離場不用確認, 因為改成場面離場, 自動營運離場
	ORDER BY otd.wUpdDt DESC 

END
GO
