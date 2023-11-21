SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptMTBRollingComm]
(
	/*
	exec [spq].[GetRptMTBRollingComm] '33000000010009', '202210'
	*/
	@pAgentCodeIn 	AS 		VARCHAR(14),
	@pYearMth		AS		VARCHAR(6)  -- 年月 列：201602
)
AS
BEGIN
   SET NOCOUNT ON;
   SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	DECLARE @sCommRate AS TABLE (
		CurrCode VARCHAR(3),
		Ratio NUMERIC(12,6),
		CommRate NUMERIC(12,6)
	)
	INSERT INTO @sCommRate ( CurrCode, Ratio, CommRate)
	VALUES 
	('PHP', 0, 1.4),
	('PHP', 45, 0),
	('HKD', 0, 1.85),
	('HKD', 50, 0.75),
	('HKD', 80, 0),
	('UDC', 0, 1.9),
	('UDC', 50, 0.9),
	('UDC', 85, 0)

	SELECT 
		tt.AdmissionID,
		tt.CurrCode,
		tt.Ratio,
		tt.AgentCodeIn,
		ma.wAgentCode,
		mc.wTelbCustomerID,
		mc.wCustCName,
		ttds.PitDate,
		ttds.Rolling,
		ttds.RollingC,
		ttds.RollingS,
		ttds.RollingI,
		ttds.RollingCI,
		ttds.RollingMI,
		ISNULL(scr.CommRate, 0) AS CommRate,
		ttds.Rolling * ISNULL(scr.CommRate, 0) / 100 AS Commission

	FROM dbo.TelebetTranDailySettlement ttds
	INNER JOIN dbo.TelebetTran tt
		ON tt.AdmissionID = ttds.AdmissionID
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = tt.AgentCodeIn
	INNER JOIN RollsMary.dbo.mCustomer mc
		ON tt.CustomerRID = mc.RowID
	LEFT JOIN @sCommRate scr
		ON scr.CurrCode = tt.CurrCode
		AND scr.Ratio = tt.Ratio
	WHERE (ma.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		AND ttds.PitYear + ttds.PitMonth = @pYearMth
END

GO
