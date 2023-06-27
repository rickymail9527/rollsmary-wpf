SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[CheckTelebetTranDataByAdmission] (
	@pAdmissionID BIGINT
	)
AS
BEGIN
	SET NOCOUNT ON;
--DECLARE @pAdmissionID BIGINT = 3217383     

	SELECT 'TelebetTran', * 
	FROM dbo.TelebetTran tt
	WHERE tt.AdmissionID = @pAdmissionID

	SELECT 'TelebetTranDtl', * 
	FROM dbo.TelebetTranDtl ttd
	WHERE ttd.AdmissionID = @pAdmissionID
	ORDER BY ttd.CrtTimestamp DESC 

	;WITH cteTelebetTranDtl AS (
		SELECT ttd.RowID, ttd.Amount, ttd.Amount * (1 - (tt.Ratio / 100)) AS ActualAmount
		FROM dbo.TelebetTranDtl ttd
		INNER JOIN dbo.TelebetTran tt
			ON tt.AdmissionID = ttd.AdmissionID
		WHERE ttd.AdmissionID = @pAdmissionID
			AND ttd.SysStatus = 'C'
	), cteAdmissionIDFundInSource AS (
		SELECT ttd.RowID, SUM(aifis.Amount) AS Amount, SUM(aifis.ActualAmount) AS ActualAmount
		FROM dbo.TelebetTranDtl ttd
		INNER JOIN dbo.AdmissionIDFundInSource aifis
			ON aifis.UUID = ttd.UUID
			AND aifis.AdmissionID = ttd.AdmissionID
		WHERE aifis.AdmissionID = @pAdmissionID
		GROUP BY ttd.RowID
	)
	SELECT 'FundInOut_Balance', ttd.ActionType,
		   ctt.RowID,
           ctt.Amount,
           caifis.Amount,
           ctt.ActualAmount,
           caifis.ActualAmount 
	FROM cteTelebetTranDtl ctt
	INNER JOIN dbo.TelebetTranDtl ttd
		ON ttd.RowID = ctt.RowID
	LEFT JOIN cteAdmissionIDFundInSource caifis
		ON caifis.RowID = ctt.RowID


	SELECT 'TelebetTranCheckOut', * FROM dbo.TelebetTranCheckOut ttco
	WHERE ttco.AdmissionID = @pAdmissionID 

	SELECT 'SUM-TelebetTranDailySettlement', ISNULL(SUM(ttds.Rolling),0)
	FROM dbo.TelebetTranDailySettlement ttds
	WHERE ttds.AdmissionID = @pAdmissionID

	SELECT 'SUM-TelebetGameHistBal', ISNULL(SUM(tghb.RollingAmt),0)
	FROM dbo.TelebetGameHistBal tghb
	WHERE tghb.AdmissionID = @pAdmissionID

	SELECT 'TelebetGameHist', DATEDIFF(SECOND, tgh.TranDateTime, tgh.UpdDT), * 
	FROM dbo.TelebetGameHist tgh
	WHERE tgh.AdmissionID = @pAdmissionID
	ORDER BY tgh.TranDateTime

	SELECT 'TelebetGameHistBal', * FROM dbo.TelebetGameHistBal tghb
	WHERE tghb.AdmissionID = @pAdmissionID

	SELECT 'TelebetRollTran', trt.*, ISNULL(ertd.wRolling, 0) AS wRolling
	FROM dbo.TelebetRollTran trt
	LEFT JOIN dbo.TelebetTran tt
		ON tt.AdmissionID = trt.AdmissionID
	LEFT JOIN Rollsmary.dbo.eRollTranDtl ertd
		ON ertd.wGuid = trt.UUID
	WHERE trt.AdmissionID = @pAdmissionID
	AND tt.AgentCodeIn = ISNULL(ertd.wAgentCodeIn, tt.AgentCodeIn)
	ORDER BY trt.PitDate, trt.CompNo

	SELECT 'TelebetTranDailySettlement', * 
	FROM dbo.TelebetTranDailySettlement ttds
	WHERE ttds.AdmissionID = @pAdmissionID
	order BY ttds.PitDate, ttds.CompNo

	SELECT 'TelebetTranDailySnapshot', * 
	FROM dbo.TelebetTranDailySnapshot ttds
	WHERE ttds.AdmissionID = @pAdmissionID
	order BY ttds.PitDate, ttds.CompNo

	SELECT 'TelebetTranCheckOut', * 
	FROM dbo.TelebetTranCheckOut ttco
	WHERE ttco.AdmissionID = @pAdmissionID
END
GO
