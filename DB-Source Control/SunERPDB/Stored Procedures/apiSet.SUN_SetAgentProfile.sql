SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SUN_SetAgentProfile]
(
/*
******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
SUN API
2. Set Agent Profile 個人化設定(貸款到期前通知)
目前僅設置貸款到期前通知(zeplin:Taro-個人化設定->儲存)
declare @sMsg nvarchar(100)
exec [apiSet].[SUN_SetAgentProfile] '1000010180','20', '','',@sMsg output
select @sMsg

*/

	@pAgentCodeIn VARCHAR(14),
	@pNotifyBeforeDueDate INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
)
AS 
BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount INT = 0,
			@sEnableAppsSetting VARCHAR(1)
	

	SELECT @sEnableAppsSetting =  EnableAppsSetting FROM dbo.AgentProfileExt WHERE AgentCodeIn = @pAgentCodeIn AND RecStatus = 'A'
	IF (ISNULL(@sEnableAppsSetting,'') <> 'Y')
	BEGIN
		SET @pErrCode = 100005
		SET @pErrMsg = N'未開通戶口APP個人化設定,不能儲存'
	END
	ELSE
    BEGIN
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END

		UPDATE dbo.AgentProfileExt
			SET NotifyBeforeDueDate  = @pNotifyBeforeDueDate,
				UpdDT = dbo.fnUTC8Now()
			WHERE AgentCodeIn = @pAgentCodeIn;

		IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0
		BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END
	END
END TRY
BEGIN CATCH
	DECLARE 
        @sErrorNum INT, 
        @sCatchErrorMessage NVARCHAR(4000), 
        @xstate INT,
        @sProcedureName VARCHAR(100),
        @sRtnCodeLog INT,
        @sErrMessageLog NVARCHAR(4000)
        
		SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
    IF ISNULL(@pErrCode, 0) = 0 BEGIN
        SET @pErrCode = 999;
    END
    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
	
	IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
		EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	END
	ELSE
		THROW
END CATCH
GO
