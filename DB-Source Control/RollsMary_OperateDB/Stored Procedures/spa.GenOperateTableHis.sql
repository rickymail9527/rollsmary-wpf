SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GenOperateTableHis] (
	@pRefNo VARCHAR(15)
	/*
		-- Just for trigger queue to use SMS engine generate SMS.
		-- OP#19876,營運 (OP#19876, [OpsMAN] 營運管理層報數群訊息)
		-- sp: [spa].[GenOperateTableHisSMS] call [spa].[SetQueProcs] 后 eQueProcs 要一個觸發
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	-- Just for trigger queue to use SMS engine generate SMS.

END
GO
