SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spaGenRollexWelcomeSMS] (
	@pAgentCodeIn BIGINT
	/*
		-- Just for trigger queue to use SMS engine generate SMS.
		-- 2018-04-26 R#47842,Rollex 開戶SMS 轉用寫落Queue 由MARY 去GEN
		-- sp: [dbo].[spaGenSMS_RollexWelcome] call [spa].[SetQueProcs] 后 eQueProcs 要一個觸發
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	-- Just for trigger queue to use SMS engine generate SMS.

END
GO
