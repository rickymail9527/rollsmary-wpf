
CREATE PROCEDURE [apiGet].[CRM_GetAgentBalRollingMth] (
	/*
		exec [apiGet].[CRM_GetAgentBalRollingMth]  '2015-12-01 00:00:00', '2015-12-31 23:59:59'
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
			wRolling, 
			wRollingHKD, 
			wRollingKey, 
			wRollingKeyHKD, 
			wRollingClosed, 
			wRollingClosedHKD, 
			wRollingInstantSettled, 
			wRollingInstantSettledHKD,
			wRollingBPlay, 
			wRollingBPlayHKD
	from 
			dbo.mAgentBalRollingMth with (nolock)
	where
			wUpdDt between @pStartDateTime and @pEndDateTime

END