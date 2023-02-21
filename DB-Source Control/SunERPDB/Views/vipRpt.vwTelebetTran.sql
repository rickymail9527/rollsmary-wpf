SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [vipRpt].[vwTelebetTran]
AS	
	SELECT RowID,
           CompNo,
           CageCodeIn,
           CageDate,
           CageShift,
           PitDate,
           PitYear,
           PitMonth,
           CrtTimestamp,
           CheckOutDT,
           AgentCodeIn,
           CustomerRID,
           TelbTranVer,
           AdmissionID,
           CurrCode,
           Ratio,
           SysStatus,
           SysStage,
           UpdBy,
           UpdDT,
           IsSCGunner
	FROM dbo.TelebetTran
GO
