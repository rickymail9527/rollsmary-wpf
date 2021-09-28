SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnChangeTelebetLoginCageCodeInToActual]
(
/*
2019-04-02 晨麗3登入可以確認晨麗2的E城出碼(同樣COD2可確認COD2),
		同樣"E城結算"也要,
		即將晨麗3的CageCodeIn 改爲 晨麗2的

2019-05-06 西港 跟晨2,晨3 的方式一樣, 登入CageCodeIn=5400000002可以確認5400000001的

*/
  @pCageCodeIn VARCHAR(14)
)
RETURNS VARCHAR(14)
AS
BEGIN
	DECLARE @sActualCageCodeIn VARCHAR(14)

	SET @sActualCageCodeIn = @pCageCodeIn;

	IF @pCageCodeIn = '3400000002' --晨麗3
	BEGIN
		SET @sActualCageCodeIn = '3400000001' --晨麗2
	END
	ELSE IF @pCageCodeIn = '3600000002' --COD2
	BEGIN
		SET @sActualCageCodeIn = '3600000001' --COD1
	END
	ELSE IF @pCageCodeIn = '5400000002' --西港2
	BEGIN
		SET @sActualCageCodeIn = '5400000001' --西港1
	END

	RETURN @sActualCageCodeIn;

END
GO
