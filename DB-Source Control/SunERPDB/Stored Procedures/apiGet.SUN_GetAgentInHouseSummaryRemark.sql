SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE  [apiGet].[SUN_GetAgentInHouseSummaryRemark]
	
	-- exec [apiGet].[SUN_GetAgentInHouseSummaryRemark] 2100188848
	--	select * from eCustWinLossRemark where wCustWinLossTranRID =1000137088 order by wUpdDt desc
	@pRowID BIGINT,
	@pDate	DATE=NULL		
AS
BEGIN
	SET NOCOUNT ON
	CREATE TABLE #sRemarkLst
		(
			wDateTime				DATETIME2(7),
			wActionType				VARCHAR(3),	
			wRemark					NVARCHAR(50)
		)
	-- dbml
	
	--declare  @sRtnLst as TABLE
	--(
	--		wDateTime				DATETIME2(7),
	--		wActionType				VARCHAR(3),	
	--		wRemark					NVARCHAR(50)
	--)
	--select * from @sRtnLst 
	--return
	
	
	;WITH cteTranNoLst AS (
		SELECT 
			RollTranNo AS wRollTranNo	 
		FROM 
			PitTran WITH (NOLOCK) WHERE RowID=@pRowID AND RecStatus <>'D'
		GROUP BY 
			RollTranNo 
	 ), 
	 cteWinLoss AS (
		SELECT RowID 
		FROM PitTran WITH (NOLOCK)
		WHERE RollTranNo  IN (SELECT RollTranNo FROM cteTranNoLst)
			AND PitDate <=@pDate 
			AND RecStatus <>'D'
	 ), 
	cteRemarkHist AS (
		SELECT ptc.UpdDt AS wUpdDt, 
			 ptc.AmtType AS wAmtType,
			 ptc.Amt AS wAmt, ptc.LeaveAction AS wAction,
			 ptc.RecType AS wRemarkType
		FROM PitTranCapital ptc WITH (NOLOCK)
		WHERE ptc.PitTranRID IN (SELECT RowID FROM cteWinLoss)
			AND ptc.PitDate IS NULL
			AND ptc.RecStatus = 'A'
	
	),cteTran AS
	(SELECT e.wUpdDt AS wDateTime, 
		 e.wAmtType,
		 e.wAmt ,
		 cap.wTitle  AS wAmtDesc		
	FROM cteRemarkHist e
	LEFT JOIN RollsMary.dbo.mLookup cap WITH (NOLOCK) ON cap.wCode=e.wAmtType AND cap.wType='STAGE_CAP_TYPE'
	WHERE e.wRemarkType='CAPITAL' -- and e.wCustWinLossTranRID =@pRowID 
	)
	, cteTranLeave AS
	(SELECT e.wUpdDt AS wDateTime, 
		 e.wAmtType,
		 e.wAmt ,
		 cap.wTitle  AS wAmtDesc,
		 e.wAction		
	FROM cteRemarkHist e
	LEFT JOIN RollsMary.dbo.mLookup cap WITH (NOLOCK) ON cap.wCode=e.wAction AND cap.wType='STAGE_ACT_TYPE'
	WHERE e.wRemarkType='LEAVE'  -- and e.wCustWinLossTranRID =@pRowID 
	),
	cteActionType AS
	 (SELECT 'SM' AS wAmtType, CAST('OUT' AS VARCHAR(5)) AS wActionType
		--union all Select 'MM', 'OUT'
		--union all Select 'CMM', 'OUT'
		--union all Select 'M', 'OUT'
		--union all Select 'C', 'OUT'
		--union all Select 'WC', 'OUT'
		--union all Select 'CC', 'OUT'
		--union all Select 'CA', 'OUT'
		--union all Select 'CH', 'OUT'
		--union all Select 'WKM', 'OUT'
		--union all Select 'CCRD', 'OUT'
		--union all Select 'WKC', 'OUT'	
	),
	cteActionLeave AS
	 (SELECT 'R' AS wAction, CAST('IN' AS VARCHAR(5)) AS wActionType
		--union all Select 'D', 'IN'
		--union all Select 'TIP', 'IN'		
		--union all Select 'M', 'OUT'
		--union all Select 'C', 'OUT'
		--union all Select 'WC', 'OUT'
		--union all Select 'CC', 'OUT'
		--union all Select 'CA', 'OUT'
		--union all Select 'CH', 'OUT'
		--union all Select 'WKM', 'OUT'
		--union all Select 'CCRD', 'OUT'
		--union all Select 'WKC', 'OUT'	
	)
	INSERT INTO #sRemarkLst (wDateTime, wActionType , wRemark)
	SELECT wDateTime, ISNULL(a.wActionType,'OUT') , FORMAT(wAmt,'###,###.####')+ISNULL(wAmtDesc,'') AS wRemark FROM cteTran e
	LEFT JOIN cteActionType a ON a.wAmtType =e.wAmtType 
	UNION ALL	
	SELECT wDateTime, ISNULL(a.wActionType,'IN') , ISNULL(wAmtDesc,'')+FORMAT(wAmt,'###,###.####') AS wRemark FROM cteTranLeave e
	LEFT JOIN cteActionLeave  a ON a.wAction =e.wAction  
	
	SELECT * FROM #sRemarkLst ORDER BY wDateTime DESC

	IF OBJECT_ID('tempdb..#sRemarkLst') IS NOT NULL
			DROP TABLE #sRemarkLst

END

GO
