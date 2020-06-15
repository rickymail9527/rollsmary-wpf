SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE [spa].[GenReadyTo_OpsTotalWinLossRollingByDate](
/*
 OP#20207   OPSMAN 營運總匯SMS 6/29
 2018-07-10 OP#20440 OPSMAN SMS 的發送次序調整 ->by Date, by Shift 的時間點, 要改成先發完每一張細單的detail 後, 再發匯總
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
