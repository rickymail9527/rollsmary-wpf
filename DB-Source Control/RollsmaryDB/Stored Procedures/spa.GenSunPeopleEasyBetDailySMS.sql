SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GenSunPeopleEasyBetDailySMS] (
	@pDate DATE
	/*
		exec [spq].[GetEasyBetAgentDailySMSCustLst] '1000049270', '2017-08-20'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	-- Just for trigger queue to use SMS engine generate SMS.
	IF (SELECT COUNT(1) FROM dbo.eTelebetTranInfo_EasyBet ttib WHERE wDate = @pDate	AND ttib.wType = 'DAY_END_SETTLE') = 0
	BEGIN
		RAISERROR ('No Records', 16, 1);
	END 

END
GO
