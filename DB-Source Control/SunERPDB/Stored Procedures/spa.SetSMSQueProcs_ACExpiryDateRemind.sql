SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetSMSQueProcs_ACExpiryDateRemind]
/*
  行動碼過期前提示
  EXEC [spa].[SetSMSQueProcs_ACExpiryDateRemind] 0,'',0,''

  --2020-11-02 OP#41171 [Sunpeople SMS] Rollsmary 行動碼過期前提示
*/
(
    @pNow	     DATETIME2,
	@pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pMainCompNo INT = 10,
    @pErrCode    INT = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE 
		@sNow DATETIME2 = ISNULL(NULL, dbo.fnUTC8Now()),
		@sToday DATE,
		@sBeginTranCount INT = 0,
		@vXML XML,
		@sRecCount INT,
		@sRuningIndex INT = 1,
		@sJsonSMSQueRequest	NVARCHAR(MAX);
	SET @sToday = CAST(@sNow AS DATE);

	CREATE TABLE #sACExpiryDateRemindList
	(
		RowNum BIGINT,
		RowID BIGINT,
		ExpiryDateCount INT
	)

	;WITH cteUsrACExpiryDateList AS (
		SELECT u.RowID, u.wACExpiryDate 
		FROM RollsMary.dbo.mUsr u 
		WHERE DATEDIFF(DAY, @sToday, u.wACExpiryDate) <= 7 AND
			DATEDIFF(DAY, @sToday, u.wACExpiryDate) >= 0
		-- CAST(u.wACExpiryDate AS DATE) >= @sToday AND CAST(u.wACExpiryDate AS DATE) <= DATEADD(DAY, 7, @sToday)
	)

	INSERT INTO 
		#sACExpiryDateRemindList
	SELECT
		ROW_NUMBER() OVER(ORDER BY RowID),
		ued.RowID,
		DATEDIFF(DAY, @sToday, ued.wACExpiryDate)
	FROM cteUsrACExpiryDateList ued

	SELECT @sRecCount = Count(1) FROM #sACExpiryDateRemindList
	BEGIN TRY

		SET @sBeginTranCount = @@trancount;
				
		IF @sBeginTranCount = 0
		BEGIN 
			BEGIN TRAN;
		END;

		WHILE @sRuningIndex <= @sRecCount
		BEGIN 

			SET @sJsonSMSQueRequest = (
				SELECT  'AC_EXPIRY_DATE_COUNT' AS pSMSType,
						aced.RowID AS pUsrRID,
						aced.ExpiryDateCount AS pDateCount
						FROM #sACExpiryDateRemindList aced WHERE aced.RowNum = @sRuningIndex
				FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
			)
			
			SELECT @vXML = 
			(SELECT RowID = 0,
					CompNo = @pMainCompNo,
					SMSType = 'AC_EXPIRY_DATE_COUNT',
					ReferRID = 0,
					UUID = '',
					JsonRequest = @sJsonSMSQueRequest,
					JsonContent = '',
					RecStatus= 'O',
					CrtDT =@sNow,
					CrtBy = 1000000000,
					UpdBy = 1000000000,
					UpdDt = @sNow,
					Response = '',
					[Priority] = 1,
					ActionDT = @sNow,
					FailCount = 0
			FROM #sACExpiryDateRemindList aced WHERE aced.RowNum = @sRuningIndex
			FOR XML RAW('Record'), ROOT('DataSet'))

			EXEC spa.SetSMSQueProcs @pXML = @vXML,                 -- xml
									@pActionType = 'I',            -- char(1)
									@pMainCompNo = @pMainCompNo,             -- int
									@pTestMode = 0,               -- int
									@pIsReturnRID = '',           -- char(1)
									@pNonceToken = '',            -- varchar(64)
									@pErrCode = @pErrCode OUTPUT, -- int
									@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			IF @pErrCode <> 0
			BEGIN 
				RAISERROR(@pErrMsg, 16, 1);
			END;
			SET @sRuningIndex = @sRuningIndex + 1;
		END

		--SELECT * FROM dbo.SMSQueProcs ORDER BY CrtDT DESC

		IF @sBeginTranCount = 0 AND @@trancount > 0
		BEGIN 
			IF @pTestMode = 1
				ROLLBACK;
			ELSE 
				COMMIT;
		END;

	END TRY

	BEGIN CATCH
		DECLARE @sErrorNum INT,
				@sCatchErrorMessage NVARCHAR(4000),
				@sProcedureName VARCHAR(100),
				@sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000),
				@xstate INT;
                
		SET @sProcedureName = OBJECT_NAME(@@PROCID);
		SET @sErrorNum = ERROR_NUMBER();
		SET @sCatchErrorMessage = ERROR_MESSAGE();
		SET @xstate = XACT_STATE();
        

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END;
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

		IF @sBeginTranCount = 0
		BEGIN
			IF @xstate <> 0
				ROLLBACK;

			-- Write Log
			EXEC spa.WriteErrorLog	@pMainCompNo,
									@pMainCompNo,
									'DB',
									'ERROR',
									@sProcedureName,
									@pErrMsg,
									@sRtnCodeLog OUTPUT,
									@sErrMessageLog OUTPUT;
		END;
		ELSE
			THROW;
	END CATCH;

	IF OBJECT_ID('tempdb..#sACExpiryDateRemindList') IS NOT NULL
		DROP TABLE #sACExpiryDateRemindList
			
END
GO
