SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMSProgramCentreSettlement]
(
    @pProgramCentreRID AS BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
		pcs.CurrCode AS SettledCurrCode,
		pcs.RewardsAmt,
		pcs.ExpAmt AS UsedRewardsAmt,
		pcs.ExpAmt - (CASE WHEN pcs.ExpAmt < pcs.RewardsAmt THEN pcs.ExpAmt ELSE pcs.RewardsAmt END) AS ConsumptionAmt,
		pcs.ExpFreeAmt,
		pcs.ExpAmt - (CASE WHEN pcs.ExpAmt < pcs.RewardsAmt THEN pcs.ExpAmt ELSE pcs.RewardsAmt END) - pcs.ExpFreeAmt AS NetConsumptionAmt,
		pcs.CommAmt,
		pcs.ExpAmt - (CASE WHEN pcs.ExpAmt < pcs.RewardsAmt THEN pcs.ExpAmt ELSE pcs.RewardsAmt END) - pcs.ExpFreeAmt - pcs.CommAmt AS Total
    FROM
		dbo.ProgramCentreSettle AS pcs WITH(NOLOCK)
    WHERE 
		pcs.RecStatus = 'A'
	AND
		pcs.ProgramCentreRID = @pProgramCentreRID
END;























GO
