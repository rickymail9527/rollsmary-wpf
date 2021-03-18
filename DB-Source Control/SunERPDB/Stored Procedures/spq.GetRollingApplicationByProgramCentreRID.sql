SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingApplicationByProgramCentreRID]
(   
	  @pProgramCentreRID BIGINT
)
AS
BEGIN
SET NOCOUNT ON

SELECT ra.ProgramCentreRID, 
	aa.AppliedDt,
	ra.CurrCode,
	ra.AppliedAmt, 
	aa.RecStatus AS RecStatus, 
	ra.TokenStatus,
	rad.CrtTimestamp
FROM dbo.RollingApplication AS ra
INNER JOIN dbo.RollingApplicationDtl AS rad ON  rad.RefRID = ra.RowID	AND rad.MainType='ONETOONE_CH_PROGRAM'
INNER JOIN dbo.AgentApplication AS aa ON ra.RowID = aa.AppRID AND aa.RecType = 'ROLLING_APP'
WHERE ra.ProgramCentreRID=@pProgramCentreRID 
ORDER BY rad.CrtTimestamp desc


END
GO
