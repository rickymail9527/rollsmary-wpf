SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[CRMDB_GetAgentHSWinLoss]
(	
	-- CRM Dashboard
	-- 7. GetAgentHSWinLoss
	-- exec apiGet.CRMDB_GetAgentHSWinLoss '100230010180'
	@pAgentCodeIn	VARCHAR(14)		-- AgentCodeIn
	
)
AS
BEGIN
	SET NOCOUNT ON
	
	declare @sRtnLst as TABLE
	(		
		wAccoumulateWinLossRatio numeric(22, 4)	NOT NULL		
	);	
	
	-- dhml
	--select * from @sRtnLst
	--return	
	
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn
	DECLARE @sRolling numeric(22, 4)
	DECLARE @sWinLoss numeric(22, 4)

	-- Total Rolling
	Select 
		@sRolling=sum(wRolling * cp.wFxRate)
	from 
		dbo.eRollTranDtl rd with (nolock)
	inner join 
		dbo.mCurrencyPeriod cp on cp.wYearMth=rd.wYear+rd.wMonth
	where 
		wAgentCodeIn=@pAgentCodeIn
		and cp.wToCurrCode='HKD'

	
	-- Total: Win/Loss
	Select 
		@sWinLoss=sum(isnull(wCustWinLoss,0) * cp.wFxRate)
	from 
		dbo.eRollTran rt with (nolock)
	inner join 
		dbo.mSettlePeriod mp on mp.wPeriodCodeIn =rt.wPeriodCodeIn
	inner join 
		dbo.mCurrencyPeriod cp on cp.wYearMth=mp.wYear+mp.wMonth
	where 
		rt.wAgentCodeIn=@sAgentCodeIn
		and cp.wToCurrCode='HKD'
	
	IF	isnull(@sRolling, 0) = 0
	BEGIN
		SELECT CAST(0 as numeric(22, 4) ) AS wAccoumulateWinLossRatio
	END
	ELSE 
	BEGIN
		SELECT CAST( ISNULL(@sWinLoss/@sRolling,0) as numeric(22, 4)) as wAccoumulateWinLossRatio
	END
	
END
GO
