SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GenInactiveAgentMDFollowSMS] (
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	-- Just for trigger queue to use SMS engine generate SMS.

END
GO
