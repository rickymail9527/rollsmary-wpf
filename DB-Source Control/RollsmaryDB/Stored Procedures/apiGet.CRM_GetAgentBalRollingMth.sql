SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[CRM_GetAgentBalRollingMth] (
	/*
		exec [apiGet].[CRM_GetAgentBalRollingMth]  '2017-12-06 00:00:00', '2017-12-07 23:59:59'
	*/
	@pStartDateTime datetime='2000-01-01 00:00:00',
	@pEndDateTime   datetime='2900-12-31 23:59:59'
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	-- Wrap DateTime
	if (@pEndDateTime<@pStartDateTime)
	begin
		declare @sDateTime datetime
		set @sDateTime=@pStartDateTime
		set @pStartDateTime=@pEndDateTime
		set @pEndDateTime=@pStartDateTime
	end

	select	wYearMth, 
			wAgentCodeIn, 
			wCompNo, 
			wCurrCode, 
			(wRollingAPlay + wRollingBPlay) AS wRolling, 
			(wRollingAPlayHKD + wRollingBPlayHKD) AS wRollingHKD, 
			(wRollingKeyAPlay + wRollingKeyBPlay) AS wRollingKey, 
			(wRollingKeyAPlayHKD + wRollingKeyBPlayHKD) AS wRollingKeyHKD, 
			(wRollingClosedAPlay + wRollingClosedBPlay) AS wRollingClosed, 
			(wRollingClosedAPlayHKD + wRollingClosedBPlayHKD) AS wRollingClosedHKD, 
			(wRollingInstantSettledAPlay + wRollingInstantSettledBPlay) AS wRollingInstantSettled, 
			(wRollingInstantSettledAPlayHKD + wRollingInstantSettledBPlayHKD) AS wRollingInstantSettledHKD,
			wRollingBPlay, 
			wRollingBPlayHKD
	from 
			dbo.mAgentBalRollingMonth with (nolock)
	where
			 wUpdDt between @pStartDateTime and @pEndDateTime

END
GO
GRANT EXECUTE ON  [apiGet].[CRM_GetAgentBalRollingMth] TO [ITUserSU]
GO
