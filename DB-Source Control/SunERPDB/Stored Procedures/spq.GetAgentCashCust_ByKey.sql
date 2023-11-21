SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create PROCEDURE [spq].[GetAgentCashCust_ByKey]
(
    @pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
    SET NOCOUNT ON
    /****** Script for SelectTopNRows command from SSMS  ******/

	DECLARE @sIsCashCustomer VARCHAR(1) = 'Y'
	, @sIsMthEnd VARCHAR(1) = 'N'

	SELECT @sIsCashCustomer = RollsMary.dbo.fnGetCashCustByAgent(@pAgentCodeIn)
	SELECT @sIsMthEnd = mai.wValue FROM RollsMary.dbo.mAgentIdentity mai WHERE mai.wAgentCodeIn = @pAgentCodeIn AND mai.wType = 'CASHCUST_MTH'


	SELECT @pAgentCodeIn AS AgentCodeIn,
	@sIsCashCustomer AS IsCashCustomer,
	@sIsMthEnd AS IsMthEndSettle	

END;
GO
