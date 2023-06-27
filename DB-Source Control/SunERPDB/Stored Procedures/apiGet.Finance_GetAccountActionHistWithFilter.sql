SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAccountActionHistWithFilter]
(
/*
	Finance App
	11.1 Get Account Info With Filter  帳戶紀錄-獲取帳戶行動紀錄

	EXEC [apiGet].[Finance_GetAccountActionHistWithFilter]  '1000010856', '853', '66660000',  'ALL'
	EXEC [apiGet].[Finance_GetAccountActionHistWithFilter]  '1000049328', '86', '88888888',  'ALL' , NULL, NULL

	EXEC [apiGet].[Finance_GetAccountActionHistWithFilter]  '1000049328', '86', '88888888',  'ALL', NULL, '9999-12-31', 10, N'["密碼","成功"]'
*/
	@pAgentCodeIn	VARCHAR(14) = '',
	@pDialCode 		VARCHAR(5) = '',						-- Dial Code
	@pTel	  		VARCHAR(20) = '',						-- Telephone No.
	@pActionStatus	VARCHAR(3) = 'ALL',						-- S/F/ALL
	@pFromDate		DATETIME2(7) = '1900-01-01',			-- 發送時間 由
	@pToDate		DATETIME2(7) = '9999-12-31',			-- 發送時間 至
	@pTop			INT = 50,
	@pMsgKeywords   NVARCHAR(max) = '[]',
	@pAppType		VARCHAR(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sActionTypes VARCHAR(100)

	SELECT @sActionTypes = ActionTypes
	FROM [SUNERP].[dbo].[FinanceAppsAccountInfoSetting]
	WHERE AgentCodeIn = @pAgentCodeIn
	IF @sActionTypes IS NULL BEGIN
		SET @sActionTypes = N'["ALL"]'	--Found no record -> default ALL
	END

	IF @pToDate IS NULL BEGIN
		SET @pToDate = '9999-12-31'
	END
	ELSE IF @pToDate < '9999-12-31' BEGIN
		SET @pToDate = DATEADD(DAY, 1, @pToDate)
	END

	DECLARE @sFilter TABLE (
		KeywordId INT IDENTITY(1,1),
		Keyword NVARCHAR(max)
	)

	INSERT INTO @sFilter
	(
	    Keyword
	)
	SELECT Keywords.value
	FROM OPENJSON(@pMsgKeywords) AS Keywords
	IF @@rowcount = 0 BEGIN
		SELECT TOP (@pTop)
			faai.RowID,
			faai.CrtTimestamp,
			faai.DialCode,
			faai.Tel,
			faai.AgentCodeIn,
			faai.ActionType,
			faai.ActionStatus,
			(CASE	
				--APPS_LOGIN
				WHEN faai.ActionType = 'APPS_LOGIN'  AND faai.ActionStatus = 'S'
				THEN N'閣下於 ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 23))+ ' ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 24))  + N' 成功登入'

				WHEN faai.ActionType = 'APPS_LOGIN'  AND faai.ActionStatus = 'F'
				THEN N'閣下於 ' + (CONVERT(VARCHAR, faai.CrtTimestamp, 23)) + ' ' + (CONVERT(VARCHAR, faai.CrtTimestamp, 24)) + N' 登入失敗'

				--APPS_TRANSFER
				WHEN faai.ActionType = 'APPS_TRANSFER'  AND faai.ActionStatus = 'S' AND ISNULL(faai.RefRid, 0) > 0
				THEN N'閣下於 ' +  (CONVERT(varchar, faai.CrtTimestamp, 23))+ ' ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 24))  + N' 成功轉賬' +
					fatdh.CurrCode +  CONVERT(VARCHAR(8),CONVERT(DECIMAL(8,4),(fatdh.Amount/10000)))  + N' 萬 至 ' +  maSub.wAgentCode_Old + ' ' +  maSub.wCName

				WHEN faai.ActionType = 'APPS_TRANSFER'  AND faai.ActionStatus = 'S' AND ISNULL(faai.RefRid, 0) <= 0
				THEN N'閣下於 ' + CONVERT(VARCHAR(8),CONVERT(DECIMAL(8,4),(fatdh.Amount/10000)))  + ' ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 24))  + N' 成功轉賬'
			
				WHEN faai.ActionType = 'APPS_TRANSFER'  AND faai.ActionStatus = 'F' AND ISNULL(faai.RefRid, 0) > 0
				THEN N'閣下於 ' +  (CONVERT(varchar, faai.CrtTimestamp, 23))+ ' ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 24))  + N' 轉賬' + 
					fatdh.CurrCode + CONVERT(VARCHAR(8),CONVERT(DECIMAL(8,4),(fatdh.Amount/10000)))  + N' 萬 至 ' +  maSub.wAgentCode_Old + ' ' +  maSub.wCName +  N' 失敗'

				WHEN faai.ActionType = 'APPS_TRANSFER'  AND faai.ActionStatus = 'F' AND ISNULL(faai.RefRid, 0) <= 0
				THEN N'閣下於 ' +  CONVERT(VARCHAR(8),CONVERT(DECIMAL(8,4),(fatdh.Amount/10000)))  + ' ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 24))  + N' 轉賬失敗'

				--RESET_LOGIN_PW
				WHEN faai.ActionType = 'RESET_LOGIN_PW'  AND faai.ActionStatus = 'S'
				THEN N'閣下於 ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 23))+ ' ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 24))  + N' 成功修改登入密碼'

				WHEN faai.ActionType = 'RESET_LOGIN_PW'  AND faai.ActionStatus = 'F'
				THEN N'閣下於 ' + (CONVERT(VARCHAR, faai.CrtTimestamp, 23)) + ' ' + (CONVERT(VARCHAR, faai.CrtTimestamp, 24)) + N' 登入密碼修改失敗'

				--PW_AUTH
				WHEN faai.ActionType = 'PW_AUTH'  AND faai.ActionStatus = 'S'
				THEN N'閣下於 ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 23))+ ' ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 24))  + N' 密碼認證成功'

				WHEN faai.ActionType = 'PW_AUTH'  AND faai.ActionStatus = 'F'
				THEN N'閣下於 ' + (CONVERT(VARCHAR, faai.CrtTimestamp, 23)) + ' ' + (CONVERT(VARCHAR, faai.CrtTimestamp, 24)) + N' 密碼認證失敗'

				--RESET_TRAN_PW
				WHEN faai.ActionType = 'RESET_TRAN_PW'  AND faai.ActionStatus = 'S'
				THEN N'閣下於 ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 23))+ ' ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 24))  + N' 成功修改交易認證碼密碼'

				WHEN faai.ActionType = 'RESET_TRAN_PW'  AND faai.ActionStatus = 'F'
				THEN N'閣下於 ' + (CONVERT(VARCHAR, faai.CrtTimestamp, 23)) + ' ' + (CONVERT(VARCHAR, faai.CrtTimestamp, 24)) + N' 修改交易認證碼密碼失敗'
			END) AS Remarks
		FROM SUNERP.dbo.FinanceAppsAccountInfo faai
		LEFT JOIN SUNERP.dbo.FinanceAppsTransferDtlHist fatdh ON faai.ActionType = 'APPS_TRANSFER' AND  faai.RefRid = fatdh.RowID
		LEFT JOIN RollsMary.dbo.mAgent maSub ON fatdh.ToAgentCodeIn = maSub.wAgentCodeIn
		INNER JOIN (SELECT value FROM OpenJson(@sActionTypes)) s ON (ISNULL(s.value, 'ALL')  = 'ALL' OR faai.ActionType = s.value)
		WHERE --(faai.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '') AND
			(faai.Tel = @pTel OR ISNULL(@pTel,'') = '')
			AND (faai.DialCode = @pDialCode OR ISNULL(@pDialCode,'') = '')
			AND (ISNULL(@pFromDate,'') = ''  OR  @pFromDate <= faai.CrtTimestamp) 
			AND (ISNULL(@pToDate,'') = '' OR @pToDate > faai.CrtTimestamp)
			AND (faai.ActionStatus = @pActionStatus OR @pActionStatus = 'ALL')
			AND faai.AppType = @pAppType
		ORDER BY CrtTimestamp DESC
	END 
	ELSE BEGIN 
		;WITH aai AS (
			SELECT 
				faai.RowID,
				faai.CrtTimestamp,
				faai.DialCode,
				faai.Tel,
				faai.AgentCodeIn,
				faai.ActionType,
				faai.ActionStatus,
				(CASE	
					--APPS_LOGIN
					WHEN faai.ActionType = 'APPS_LOGIN'  AND faai.ActionStatus = 'S'
					THEN N'閣下於 ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 23))+ ' ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 24))  + N' 成功登入'

					WHEN faai.ActionType = 'APPS_LOGIN'  AND faai.ActionStatus = 'F'
					THEN N'閣下於 ' + (CONVERT(VARCHAR, faai.CrtTimestamp, 23)) + ' ' + (CONVERT(VARCHAR, faai.CrtTimestamp, 24)) + N' 登入失敗'

					--APPS_TRANSFER
					WHEN faai.ActionType = 'APPS_TRANSFER'  AND faai.ActionStatus = 'S' AND ISNULL(faai.RefRid, 0) > 0
					THEN N'閣下於 ' +  (CONVERT(varchar, faai.CrtTimestamp, 23))+ ' ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 24))  + N' 成功轉賬' +
						fatdh.CurrCode +  CONVERT(VARCHAR(8),CONVERT(DECIMAL(8,4),(fatdh.Amount/10000)))  + N' 萬 至 ' +  maSub.wAgentCode_Old + ' ' +  maSub.wCName

					WHEN faai.ActionType = 'APPS_TRANSFER'  AND faai.ActionStatus = 'S' AND ISNULL(faai.RefRid, 0) <= 0
					THEN N'閣下於 ' + CONVERT(VARCHAR(8),CONVERT(DECIMAL(8,4),(fatdh.Amount/10000)))  + ' ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 24))  + N' 成功轉賬'
			
					WHEN faai.ActionType = 'APPS_TRANSFER'  AND faai.ActionStatus = 'F' AND ISNULL(faai.RefRid, 0) > 0
					THEN N'閣下於 ' +  (CONVERT(varchar, faai.CrtTimestamp, 23))+ ' ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 24))  + N' 轉賬' + 
						fatdh.CurrCode + CONVERT(VARCHAR(8),CONVERT(DECIMAL(8,4),(fatdh.Amount/10000)))  + N' 萬 至 ' +  maSub.wAgentCode_Old + ' ' +  maSub.wCName +  N' 失敗'

					WHEN faai.ActionType = 'APPS_TRANSFER'  AND faai.ActionStatus = 'F' AND ISNULL(faai.RefRid, 0) <= 0
					THEN N'閣下於 ' +  CONVERT(VARCHAR(8),CONVERT(DECIMAL(8,4),(fatdh.Amount/10000)))  + ' ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 24))  + N' 轉賬失敗'

					--RESET_LOGIN_PW
					WHEN faai.ActionType = 'RESET_LOGIN_PW'  AND faai.ActionStatus = 'S'
					THEN N'閣下於 ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 23))+ ' ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 24))  + N' 成功修改登入密碼'

					WHEN faai.ActionType = 'RESET_LOGIN_PW'  AND faai.ActionStatus = 'F'
					THEN N'閣下於 ' + (CONVERT(VARCHAR, faai.CrtTimestamp, 23)) + ' ' + (CONVERT(VARCHAR, faai.CrtTimestamp, 24)) + N' 登入密碼修改失敗'

					--PW_AUTH
					WHEN faai.ActionType = 'PW_AUTH'  AND faai.ActionStatus = 'S'
					THEN N'閣下於 ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 23))+ ' ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 24))  + N' 密碼認證成功'

					WHEN faai.ActionType = 'PW_AUTH'  AND faai.ActionStatus = 'F'
					THEN N'閣下於 ' + (CONVERT(VARCHAR, faai.CrtTimestamp, 23)) + ' ' + (CONVERT(VARCHAR, faai.CrtTimestamp, 24)) + N' 密碼認證失敗'

					--RESET_TRAN_PW
					WHEN faai.ActionType = 'RESET_TRAN_PW'  AND faai.ActionStatus = 'S'
					THEN N'閣下於 ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 23))+ ' ' +  (CONVERT(VARCHAR, faai.CrtTimestamp, 24))  + N' 成功修改交易認證碼密碼'

					WHEN faai.ActionType = 'RESET_TRAN_PW'  AND faai.ActionStatus = 'F'
					THEN N'閣下於 ' + (CONVERT(VARCHAR, faai.CrtTimestamp, 23)) + ' ' + (CONVERT(VARCHAR, faai.CrtTimestamp, 24)) + N' 修改交易認證碼密碼失敗'
				END) AS Remarks
			FROM SUNERP.dbo.FinanceAppsAccountInfo faai
			LEFT JOIN SUNERP.dbo.FinanceAppsTransferDtlHist fatdh ON faai.ActionType = 'APPS_TRANSFER' AND  faai.RefRid = fatdh.RowID
			LEFT JOIN RollsMary.dbo.mAgent maSub ON fatdh.ToAgentCodeIn = maSub.wAgentCodeIn
			INNER JOIN (SELECT value FROM OpenJson(@sActionTypes)) s ON (ISNULL(s.value, 'ALL')  = 'ALL' OR faai.ActionType = s.value)
			WHERE --(faai.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '') AND 
				(faai.Tel = @pTel OR ISNULL(@pTel,'') = '')
				AND (faai.DialCode = @pDialCode OR ISNULL(@pDialCode,'') = '')
				AND (ISNULL(@pFromDate,'') = ''  OR  @pFromDate <= faai.CrtTimestamp) 
				AND (ISNULL(@pToDate,'') = '' OR @pToDate > faai.CrtTimestamp)
				AND (faai.ActionStatus = @pActionStatus OR @pActionStatus = 'ALL')
				AND faai.AppType = @pAppType
		),
		cte AS (
			SELECT 
				F.KeywordId, aai.*
			FROM aai
			INNER JOIN @sFilter F ON aai.Remarks LIKE '%' + F.Keyword +'%' AND F.KeywordId = 1
			UNION ALL
			SELECT 
				F.KeywordId,
				CTE.RowID,
				CTE.CrtTimestamp,
				CTE.DialCode,
				CTE.Tel,
				CTE.AgentCodeIn,
				CTE.ActionType,
				CTE.ActionStatus,
				CTE.Remarks
			FROM cte AS CTE
			INNER JOIN @sFilter F ON CTE.Remarks LIKE '%' + F.Keyword +'%' AND F.KeywordId = (CTE.KeywordId + 1)
		)
		SELECT Top (@pTop) * FROM cte
		WHERE KeywordId IN (SELECT MAX(KeywordId) FROM @sFilter)
		ORDER BY CrtTimestamp DESC

	END
	
END

GO
