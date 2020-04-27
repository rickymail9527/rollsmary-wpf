SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSMSDeptRespRoomRemind]
	@pDeptRespRoomRid  BIGINT,
	@pSendDateTime DATETIME
	/*
		-- Just for trigger queue to use SMS engine generate SMS.
		-- sp: [spa].[SetQueProcsDeptRespRoomSMS] call [spa].[SetQueProcs] 后 eQueProcs 要一個觸發
	*/

AS 
BEGIN
  SET NOCOUNT ON;
  	-- Just for trigger queue to use SMS engine generate SMS.
END
GO
