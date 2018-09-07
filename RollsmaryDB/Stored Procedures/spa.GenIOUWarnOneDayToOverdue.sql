SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE [spa].[GenIOUWarnOneDayToOverdue] (
	@pRefNo VARCHAR(15)
	/*
		-- Just for trigger queue to use SMS engine generate SMS.
		-- R#43375,OP#15508
		-- sp: [spa].[GenIOUWarnOneDayToOverdueSMS] call [spa].[SetQueProcs] 后 eQueProcs 要一個觸發
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	-- Just for trigger queue to use SMS engine generate SMS.

END
GO
