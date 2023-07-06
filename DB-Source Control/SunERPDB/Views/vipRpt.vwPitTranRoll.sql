SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [vipRpt].[vwPitTranRoll]
AS	
	SELECT RowID,
           PitTranRID,
           PitDate,
           PitYear,
           PitMonth,
           CrtTimestamp,
           Rolling,
           WinLoss,
           UUID,
           RecStatus,
           IsShiftSum,
           UpdBy,
           UpdDT,
           TableAmt,
           TmpTableAmt			
	FROM dbo.PitTranRoll
	WHERE PitDate >= CONVERT(DATE, DATEADD(MONTH, DATEDIFF(MONTH, 0, DATEADD(MONTH, -6, GETDATE())),0))
GO
