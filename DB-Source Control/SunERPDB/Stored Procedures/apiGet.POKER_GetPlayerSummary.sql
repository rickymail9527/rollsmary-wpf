SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[POKER_GetPlayerSummary]
/*
	版面: API
*/
(
    @pAgentCodeIn VARCHAR(14),
	@pFromDate DATE
)
AS

--DECLARE     @pAgentCodeIn VARCHAR(14) = '',
--	@pFromDate DATE = '2019-03-23'
BEGIN
	SET NOCOUNT ON;

	;WITH cteAgentList AS (
		SELECT pta.AgentCodeIn FROM dbo.PokerAgentRoll AS pta
		WHERE @pFromDate <= pta.EndDT AND pta.RecStatus = 'T' AND pta.RecStage = 'TERM'
		GROUP BY pta.AgentCodeIn
	), ctePokerTranAgent AS (
		SELECT ptar.PokerTranRID, pta.AgentCodeIn, SUM(ptar.WinLossAmt) AS WinLossAmt, DATEDIFF(mi,ptar.StartDT, ptar.EndDT) AS StayTimeMins, SUM(ptar.ChipAmt) AS CapitalAmt, MAX(ptar.EndDT) AS EndDT,
			/*SUM(CASE WHEN @pFromDate <= pta.EndDT THEN DATEDIFF(mi,pta.StartDT, pta.EndDT) ELSE 0 END) AS TotalStayTimeMins*/SUM(DATEDIFF(mi,ptar.StartDT, ptar.EndDT)) AS TotalStayTimeMins, /*SUM(CASE WHEN @pFromDate <= pta.EndDT THEN pta.CapitalAmt ELSE 0 END) AS TotalCapitalAmt*/
			SUM(ptar.ChipAmt) AS TotalCapitalAmt
		FROM cteAgentList AS cal
		INNER JOIN dbo.PokerAgentRoll AS pta ON pta.RecStatus = 'T' AND pta.RecStage = 'TERM' AND pta.AgentCodeIn = cal.AgentCodeIn
		INNER JOIN dbo.PokerTranAgentRoll AS ptar ON pta.RowID = ptar.PokerAgentRollRID
		GROUP BY ptar.RowID, ptar.PokerTranRID, pta.AgentCodeIn, ptar.StartDT, ptar.EndDT
	)
	SELECT pta.AgentCodeIn, COUNT(1) AS GameCount, AVG(pta.CapitalAmt / CAST(10000 AS NUMERIC(18,4)) /*/ (pt.BigBlind * 100)*/) AS AvgCapitalCount, 
		CAST(CAST(AVG(StayTimeMins) AS NUMERIC(12,6))/CAST(60 AS NUMERIC(12,6))AS NUMERIC(12,2)) AS AvgStayTime,
		SUM(CASE WHEN pta.WinLossAmt > 0 THEN 1 ELSE 0 END) AS WinCount, SUM(CASE WHEN pta.WinLossAmt < 0 THEN 1 ELSE 0 END) AS LossCount, MAX(pta.EndDT) AS UpdBT,
		CAST(CAST(SUM(TotalStayTimeMins) AS NUMERIC(12,6))/CAST(60 AS NUMERIC(12,6))AS NUMERIC(12,2)) AS TotalStayTime,  SUM(pta.TotalCapitalAmt / CAST(10000 AS NUMERIC(18,4)) /*/ (pt.BigBlind * 100)*/) AS TotalCapitalCount
	FROM ctePokerTranAgent pta
	INNER JOIN dbo.PokerTran AS pt ON pt.RowID = pta.PokerTranRID
	GROUP BY pta.AgentCodeIn

END
GO
