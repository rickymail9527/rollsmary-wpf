SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[GenOpsManTableHisTotalAndDetailSMS]
/*
	版面:  	job call sp系統每日自動於00:30, 8:30, 16:30 執行

	Remark:2018-07-10 OP#20440 OPSMAN SMS 的發送次序調整, 改為由[spa].[GenOpsManTableHisTotalAndDetailSMS] 調用 
	exec [spa].[GenOpsManTableHisTotalAndDetailSMS]
*/
AS
BEGIN
	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now(),
			@sShift1DateTime DATETIME2(7);	


	EXEC [spa].[GenOperateTableHisSMS]; --Call的時間在每日的 00:30, 8:30, 16:30 執行

	EXEC [spa].[GenOpsTotalWinLossRollingByShiftSMS]; --Call的時間在每日的 00:30， 8:30， 16:30

	--早更 8:30 的時間范圍內才執行
	SET  @sShift1DateTime =  CONVERT(VARCHAR(10), GETDATE(), 20) + ' 08:30'
	IF ABS(DATEDIFF(MINUTE, @sNow , @sShift1DateTime)) < 10 --用10 Min來判定
	BEGIN 
		EXEC [spa].[GenOpsTotalWinLossRollingByDateSMS]   --Call的時間在每日的 8:30
	END	

END	
GO
