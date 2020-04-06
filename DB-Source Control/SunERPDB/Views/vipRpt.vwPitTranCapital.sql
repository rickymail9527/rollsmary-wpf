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
GO
