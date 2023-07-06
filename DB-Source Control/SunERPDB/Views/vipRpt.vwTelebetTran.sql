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
	WHERE PitDate >= CONVERT(DATE, DATEADD(MONTH, DATEDIFF(MONTH, 0, DATEADD(MONTH, -6, GETDATE())),0))
GO
