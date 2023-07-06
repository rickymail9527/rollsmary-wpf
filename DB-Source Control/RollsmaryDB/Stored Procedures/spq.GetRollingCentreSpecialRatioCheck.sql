SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingCentreSpecialRatioCheck]
(
	@pAgentCodeIn VARCHAR(14)
)
AS

--DECLARE
--	@pAgentCodeIn VARCHAR(14) = '1600043653'
BEGIN
	--OP#25772
	--[一條龍]一條龍後特別轉碼設定
	--Request:因為系統轉用一條龍後轉碼的比例不會再由賬房去輸入決定其佣金, 所以請幫忙設定B , C , D , K , G , M , Y線(連下線)有舊M, 現金買碼M計
	--特定LINE GRP/ 特定AGENT 下線
	--只要 @sResult > 1 就需要轉
		

	SET NOCOUNT ON;
	-- Remark setting
	SELECT 0 AS wCount
	RETURN
	/*
	--OP#30783 SKIP AGENT
	IF ((SELECT COUNT(*) FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	AND ma.wAgentCode IN ('KK255')) > 0)
	BEGIN

		SELECT 0 AS wCount
		RETURN
	END

	----------------------------------------------------------------------------------

	DECLARE @sResult INT

	DECLARE @sLineTable TABLE (
		wLineGrp VARCHAR(10)
	)

	INSERT INTO @sLineTable (wLineGrp) VALUES ('B')
	INSERT INTO @sLineTable (wLineGrp) VALUES ('C')
	INSERT INTO @sLineTable (wLineGrp) VALUES ('D')
	INSERT INTO @sLineTable (wLineGrp) VALUES ('K')
	INSERT INTO @sLineTable (wLineGrp) VALUES ('G')
	INSERT INTO @sLineTable (wLineGrp) VALUES ('M')
	INSERT INTO @sLineTable (wLineGrp) VALUES ('Y')
	
	--SELECT * FROM @sLineTable

	SELECT @sResult = COUNT(*) FROM dbo.mAgent ma
	INNER JOIN @sLineTable lt
	ON ma.wLineGrp = lt.wLineGrp
	INNER JOIN dbo.mAgentIOU iou
	ON ma.wAgentCodeIn = iou.wAgentCodeIn
	WHERE ma.wAgentCodeIn = @pAgentCodeIn 
	
	IF @sResult = 0
	BEGIn	

		DECLARE @sUplvAgent TABLE (
			wAgentCodeIn VARCHAR(14)
		)

		INSERT INTO @sUplvAgent (wAgentCodeIn) 
		SELECT wAgentCodeIn FROM dbo.mAgent ma
		WHERE ma.wAgentCode_Old IN ('ZZZZZK1') AND ma.wType = 'AGENT'

		SELECT @sResult = COUNT(*) FROM dbo.mAgentLevel mal
		INNER JOIN @sUplvAgent lt
		ON mal.wLvlAgentCodeIn = lt.wAgentCodeIn
		AND mal.wExpireYearMth = ''
		INNER JOIN dbo.mAgentIOU iou
		ON mal.wAgentCodeIn = iou.wAgentCodeIn
		WHERE mal.wAgentCodeIn = @pAgentCodeIn


	END
	
	SELECT @sResult AS wCount
	*/

END







GO
