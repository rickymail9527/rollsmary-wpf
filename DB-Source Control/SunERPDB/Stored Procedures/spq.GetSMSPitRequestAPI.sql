SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSPitRequestAPI]
(
    @pRowID AS BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;
	--/*
    SELECT ptra.CustTel, ptra.ShowType, amt, ptra.AppointmentDT, ptra.CompNo, ptra.CurrCode, ptra.CustName, mc.wCName, ptra.AgentCodeIn, ptra.LoginAppAgentCodeIn
	FROM dbo.PitTranRequest_Api AS ptra
	LEFT JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = ptra.CompNo
	WHERE ptra.RowID = @pRowID
END;







GO
