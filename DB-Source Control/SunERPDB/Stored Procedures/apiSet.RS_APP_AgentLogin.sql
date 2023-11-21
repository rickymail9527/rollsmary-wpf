SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[RS_APP_AgentLogin]
(
/*
	Remark: OP#36912,Finance API, 獲取登錄電話相關戶口的信息，因為密碼是單向加密，所以需要去Server判斷

	EXEC [apiGet].[FinApp_GetLoginTelUser] @pDialCode = '852',      
										   @pTel = '12345678',
										   @pAppsId = '30DAEE0D-9176-4FFD-8054-1ABD3EE50046',
										   @pAgentCodeIn = '',
										   @pAppType = 'INTERNATIONAL'

*/
    @pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pAppId VARCHAR(80),
	@pPassword NCHAR(16)
	
)
AS
BEGIN
	SET NOCOUNT ON;	
    DECLARE @status CHAR(1),
			@pFailcnt INT,
			@pIsLogin BIT ,
			@pFristLogin BIT , 	
			@pMsg nvarchar(80),
			@pUpdateTime DATETIME2

	SET @pUpdateTime = (SELECT dbo.fnUTC8Now())

	-- 檢查帳戶是否存在
	IF EXISTS(SELECT aau.Tel FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel=@pTel AND aau.Status IN ('A', 'L'))
		BEGIN
			-- 檢查該帳戶密碼
			IF EXISTS(SELECT aau.[Password], aau.[Status] FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel=@pTel AND aau.[Password]=@pPassword)				
				BEGIN
					-- 檢查目前帳戶是否為鎖定(L) 
					SELECT @status=aau.[Status] FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel=@pTel AND aau.[Password]=@pPassword AND aau.Status IN ('A', 'L')
					IF(@status != 'L')
						BEGIN
							SET @pMsg = N''
							SET @pIsLogin = 1
							
							-- 查詢失敗次數
							SELECT @pFailcnt = aau.LoginFailCount FROM dbo.AgentAppUser aau WHERE aau.DialCode = @pDialCode AND aau.Tel=@pTel AND aau.Status IN ('A', 'L')
							IF(@pFailcnt > 0)
								BEGIN
									UPDATE dbo.AgentAppUser
									SET LoginFailCount = 0, UpdDT = @pUpdateTime
									WHERE Tel =@pTel AND Status IN ('A', 'L')
								END


							-- 檢查使用者是否使用該裝置第一次登入，如果找不到資料，代表第一次登入
							IF EXISTS(SELECT TOP(1) aaud.AppId FROM [dbo].[AgentAppUserLoginDtl] aaud WHERE aaud.AppId = @pAppId)
								BEGIN
									SET @pFristLogin = 0
								END
							ELSE
								SET @pFristLogin = 1							
						END
					ELSE
						BEGIN
							SET @pMsg =N'1011' --1011.密碼連續輸入錯誤超過3次，帳號已被鎖定，請稍後再試
							SET @pIsLogin = 0
							SET @pFristLogin = 0
						END						
				END
			ELSE 
				BEGIN
					-- 設定狀態
					SET @pIsLogin = 0
					SET @pFristLogin = 0

					-- 查詢目前失敗次數
					SELECT @pFailcnt = aau.LoginFailCount FROM dbo.AgentAppUser aau WHERE aau.Tel=@pTel AND aau.Status IN ('A', 'L')
					-- 錯誤次數+1
					SET	@pFailcnt = (@pFailcnt + 1)				

					-- 寫入錯誤次數
					IF(@pFailcnt = 3)
						BEGIN
							UPDATE dbo.AgentAppUser
							SET LoginFailCount = @pFailcnt, Status = 'L', UpdDT = @pUpdateTime
							WHERE Tel =@pTel AND Status IN ('A', 'L')
						END
						
					ELSE
						BEGIN
							UPDATE dbo.AgentAppUser
							SET LoginFailCount = @pFailcnt, UpdDT = @pUpdateTime
							WHERE Tel =@pTel AND Status IN ('A', 'L')
						END					

					-- 檢查錯誤次數
					IF(@pFailcnt <= 3 AND @pFailcnt > 1)
						BEGIN
							SET @pMsg =N'1007' --1007.因安全性考量，如輸入錯誤密碼超過3次，系統會自動將該帳號鎖住
						END
					ELSE　IF(@pFailcnt >= 3)
						BEGIN
						    SET @pMsg =N'1011' --1011.密碼連續輸入錯誤超過3次，帳號已被鎖定，請稍後再試
						END
					ELSE
						BEGIN
							SET @pMsg =N'1006'--1006.帳號密碼不正確
						END					
				END
			
		END
	ELSE
			BEGIN
				SET @pMsg =N'1010' --1010.ERR_TEL_NOT_EXISTS
				SET @pIsLogin = 0
				SET @pFristLogin = 0
			END

	---return select
	SELECT @pIsLogin AS IsLogin, @pFristLogin AS FristLogin, @pMsg AS Msg;
END

GO
