SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [vipRpt].[vwPitTran]
AS
	SELECT pt.AdmissionID,
           pt.AgentCodeIn,
           pt.AgentStaffName,
           pt.AgentType,
           pt.CageCodeIn,
           pt.CheckInDT,
           pt.CheckOutDT,
           pt.ChipCode,
           pt.CompNo,
           pt.CrtTimestamp,
           pt.CurrCode,
           pt.FxRate,
           pt.MDAgentType,
           pt.OperateType,
           pt.PitAuthType,
           pt.PitDate,
           pt.PitMonth,
           pt.PitYear,
           pt.PlayType,
           pt.RecStatus,
           pt.Remark,
           pt.RollTranNo,
           pt.RouteUsrID,
           pt.RowID,
           pt.SMSRemark,
           pt.UpdBy,
           pt.UpdDT 
     FROM dbo.PitTran AS pt
	 WHERE pt.PitDate >= CONVERT(DATE, DATEADD(MONTH, DATEDIFF(MONTH, 0, DATEADD(MONTH, -6, GETDATE())),0))
GO
