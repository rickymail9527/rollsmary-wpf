SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOperatingStatusFlow]
(
-- From Rollex: \Wcf.Views.cs ->GetOperatingStatusFlow
/*
DECLARE @pCurStatusOperate varchar(5)='3',@pSetStatusPlace varchar(5)='2',@pRefStatusPlace varchar(5), @pRefStatusOperate varchar(5)
EXEC [spq].[GetOperatingStatusFlow] @pCurStatusOperate, @pSetStatusPlace, @pRefStatusPlace OUTPUT,@pRefStatusOperate OUTPUT
SELECT  @pRefStatusOperate AS pRefStatusOperate,@pRefStatusPlace AS pRefStatusPlace
*/
	@pCurStatusOperate varchar(5),
	@pSetStatusPlace varchar(5),
	@pRefStatusPlace  varchar(5) OUTPUT,
	@pRefStatusOperate varchar(5) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;

     SET @pRefStatusPlace = @pSetStatusPlace;
	 SET @pRefStatusOperate = @pCurStatusOperate;

	 IF (@pCurStatusOperate  = '1') -- 設定中, 不需要確認
	 BEGIN
		 RETURN;
	 END
	 ELSE IF (@pCurStatusOperate = '2') --要求開場, 確認就開場, 不批准就番設定中
	 BEGIN
		IF(@pSetStatusPlace  = '2')
		BEGIN
			RETURN;
		END
		ELSE IF (@pSetStatusPlace  = '3')
		BEGIN
			SET @pRefStatusOperate = '2';
			SET @pRefStatusPlace  = '3'
		END
	 END
	 ELSE IF (@pCurStatusOperate = '3') --要求修改, 確認就再翻設定中, 不批准就繼續開場中
	 BEGIN
		IF(@pSetStatusPlace  = '2')
		BEGIN
			SET @pRefStatusOperate = '1';
			SET @pRefStatusPlace  = '1'
		END
		ELSE IF (@pSetStatusPlace  = '3')
		BEGIN
			SET @pRefStatusOperate = '3';
			SET @pRefStatusPlace = '3'
		END
	 END
	 ELSE IF (@pCurStatusOperate = '4') --要求取消, 確認就取消, 不批准就繼續開場中
	  BEGIN
		IF(@pSetStatusPlace = '2')
		BEGIN
			SET @pRefStatusOperate = '9';
			SET @pRefStatusPlace = '2'
		END
		ELSE IF (@pSetStatusPlace = '3')
		BEGIN
			SET @pRefStatusOperate = '4';
			SET @pRefStatusPlace = '3'
		END
	 END
	 ELSE IF (@pCurStatusOperate = '6') --要求離場, 確認就離場, , 不批准就繼續開場中
	 BEGIN
		IF(@pSetStatusPlace = '2')
		BEGIN
			SET @pRefStatusOperate = '10';
			SET @pRefStatusPlace = '2'
		END
		ELSE IF (@pSetStatusPlace = '3')
		BEGIN
			SET @pRefStatusOperate = '6';
			SET @pRefStatusPlace = '3'
		END
	 END

END
GO
