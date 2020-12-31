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
GO
