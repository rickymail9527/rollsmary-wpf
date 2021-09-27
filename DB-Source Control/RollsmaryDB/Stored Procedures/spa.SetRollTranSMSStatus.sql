SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetRollTranSMSStatus] 
	@pRollTranRid bigint,
	@pRtnCode INT = 0 OUTPUT,
	@pErrMessage NVARCHAR(MAX) = '' OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @sCntRollTran INT = 0

	SELECT @sCntRollTran = COUNT(1) 
	FROM dbo.eRollTran ert
	WHERE ert.RowID = @pRollTranRid

	IF (@sCntRollTran = 1)
	BEGIN 
		UPDATE ert
		SET ert.wStatus_SMS = 'C'
		FROM dbo.eRollTran ert
		WHERE ert.RowID = @pRollTranRid
	END
	ELSE
	BEGIN
		SET @pRtnCode = 1
		SET @pErrMessage = '沒有找到轉碼卡';
	END
END



GO
