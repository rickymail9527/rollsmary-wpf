SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingApplication_ByAgentCodeIn]
(
	@pAgentCodeIn varchar(14),
	@pCurrCode VARCHAR(3),
	@pMainType VARCHAR(30)

)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn, @sCurrCode VARCHAR(3) = @pCurrCode, @sNow DATETIME2 = dbo.fnUTC8Now()

	SELECT aa.RowID, aa.RefNo, rad.MainType, ra.CurrCode, ISNULL(ra.AppliedAmt,0) AS AppliedAmt, ra.StartDateTime, ra.EndDateTime , CONCAT(pc.RefNo,'-',p.ProgramName) AS ProgramName
	FROM sunerp.dbo.AgentApplication aa
	INNER JOIN sunerp.dbo.RollingApplication ra
	ON aa.AppRID = ra.RowID
	INNER JOIN sunerp.dbo.RollingApplicationDtl rad
	ON ra.RowID = rad.RefRID
	AND rad.RecStatus = 'A'
	LEFT JOIN dbo.ProgramCentre pc
	ON ra.ProgramCentreRID = pc.RowID
	LEFT JOIN dbo.Program p
	ON pc.ProgramRID = p.RowID
	WHERE aa.AgentCodeIn = @sAgentCodeIn
	AND aa.RecType = 'ROLLING_APP'
	AND aa.RecStatus IN ('A','M') -- W: REVIEWING, P:PENDING, A:APPROVED, R:REJECTED, C:CANCELLED, F:DEPTFELLOW; M:DEPTCOMPLETE, T:DEPTCANCEL
	AND ra.TokenStatus IN ('P','A') --未使用,使用中
	AND (ra.CurrCode = @sCurrCode OR ISNULL(ra.CurrCode,'') = '')
	AND ((@pMainType = '' AND ((rad.MainType = 'PERIOD_ROLLING' AND @sNow BETWEEN ra.StartDateTime AND ISNULL(ra.EndDateTime,DATEADD(YEAR,1,GETDATE()))) OR rad.MainType IN ('ONETIME_ROLLING','ONETOONE_CH_PROGRAM'))) 
		OR rad.MainType = @pMainType)

END
GO
