SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetVIPBirthDayRemind]
--[spq].[GetVIPBirthDayRemind]
	@pBirthDate  DATE,
	@pSendDateTime DATETIME
	/*
		-- Just for trigger queue to use SMS engine generate SMS.
		-- sp: [spa].[SetQueProcsVIPBirthdaySMS] call [spa].[SetQueProcs] 后 eQueProcs 要一個觸發
	*/

AS 
BEGIN
  SET NOCOUNT ON;
  	-- Just for trigger queue to use SMS engine generate SMS.
END
GO
