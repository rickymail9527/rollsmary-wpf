SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create PROCEDURE [spq].[GetInstantRebateApplication_ByAgentCodeIn]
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
	
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn, @sCurrCode VARCHAR(3) = @pCurrCode

	SELECT aa.RowID, aa.RefNo, rad.MainType, ra.CurrCode, ISNULL(ra.AppliedAmt,0) AS AppliedAmt
	FROM sunerp.dbo.AgentApplication aa
	INNER JOIN sunerp.dbo.InstantRebateApplication ra
	ON aa.AppRID = ra.RowID
	INNER JOIN sunerp.dbo.InstantRebateApplicationDtl rad
	ON ra.RowID = rad.RefRID
	AND rad.RecStatus = 'A'
	WHERE aa.AgentCodeIn = @sAgentCodeIn
	AND aa.RecType = 'INSREBATE_APP'
	AND aa.RecStatus IN ('A','M') -- W: REVIEWING, P:PENDING, A:APPROVED, R:REJECTED, C:CANCELLED, F:DEPTFELLOW; M:DEPTCOMPLETE, T:DEPTCANCEL
	AND ra.TokenStatus IN ('P','A') --未使用,使用中
	AND (ra.CurrCode = @sCurrCode OR ISNULL(ra.CurrCode,'') = '')
	AND rad.MainType = @pMainType

END
GO
