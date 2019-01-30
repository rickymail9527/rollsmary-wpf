SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GenEasyBetDailySMS] (
	@pAgentCodeIn VARCHAR(14),
	@pDate DATE
	/*
		exec [spq].[GetEasyBetAgentDailySMSCustLst] '1000049270', '2017-08-20'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	-- Just for trigger queue to use SMS engine generate SMS.

END
GO
