SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GenOpsTotalWinLossRollingByDate](
/*
 OP#20207   OPSMAN 營運總匯SMS 6/29
 Just for trigger queue to use SMS engine generate SMS.
 sp: [spa].[GenOpsTotalWinLossRollingByDateSMS] call [spa].[SetQueProcs] 后 eQueProcs 要一個觸發
 2018-07-04
 @pThisDayStartDateTime='2018-07-03 10:42:46.7218906', @pThisDayEndDateTime='2018-07-04 10:42:46.7218906', @pType='ByDate'
*/
  @pThisDayStartDateTime DATETIME2(7),
  @pThisDayEndDateTime  DATETIME2(7),
  @pType  VARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON;
	-- Just for trigger queue to use SMS engine generate SMS.

END	
GO
