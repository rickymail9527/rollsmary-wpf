SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentDailyCashOut]
(
	@pAgentCodeIn		AS NVARCHAR(14),
	@pCashOut			AS NUMERIC(18,4)
)
AS

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
		
	DECLARE @sAgentCodeIn AS	VARCHAR(14) = @pAgentCodeIn
	, @sCashOut AS NUMERIC(18,4) = @pCashOut
	, @sDailyLimit AS NUMERIC(18,4) = 10000000
	, @sDailyIn AS NUMERIC(18,4) = 0
	, @sDailyOut AS NUMERIC(18,4) = 0
	, @sToday AS DATE = GETDATE()


	SELECT
	@sDailyIn = SUM(etcd.wAmountHKD * CASE WHEN etcd.wType = 'CASH' THEN 1 ELSE 0 END) ,
	@sDailyOut = SUM(etcd.wAmountHKD * CASE WHEN etcd.wRelatType = 'CASH' THEN 1 ELSE 0 END) 
	FROM dbo.eTransferCentreDtl etcd 
	WHERE etcd.wAgentCodeIn = @sAgentCodeIn
	AND etcd.wCurDateTime >= @sToday
	GROUP BY etcd.wAgentCodeIn

	SELECT @sAgentCodeIn, ISNULL(@sDailyIn, 0) AS wInAmountHKD, ISNULL(@sDailyOut, 0) AS wOutAmountHKD, (@sCashOut + ISNULL(@sDailyOut, 0)) - ISNULL(@sDailyIn, 0) - @sDailyLimit AS wDailyLimit


GO
