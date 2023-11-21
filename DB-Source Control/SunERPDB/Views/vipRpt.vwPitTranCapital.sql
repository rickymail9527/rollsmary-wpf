SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [vipRpt].[vwPitTranCapital]
AS	
	SELECT RowID,
           PitTranRID,
           SeqNo,
           PitDate,
           PitYear,
           PitMonth,
           CrtTimestamp,
           RecType,
           LeaveAction,
           Amt,
           AmtType,
           IsAddCapital,
           UUID,
           UpdBy,
           UpdDT,
           RecStatus,
           VoidUUID,
           VoidBy,
           VoidDT			
	FROM dbo.PitTranCapital
	WHERE PitDate >= CONVERT(DATE, DATEADD(MONTH, DATEDIFF(MONTH, 0, DATEADD(MONTH, -6, GETDATE())),0))
GO
