SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[Finance_UnlockIVR]
(
/*
	版面: 15.14 Unlock IVR [BO] 解除轉賬/密碼認證限制 (IVR)

	EXEC [apiSet].[Finance_UnlockIVR] @pAgentCodeIn = '1000010053', @pDialCode = '86', @pTel = '99999999' @pErrCode = 0, @pErrMsg = ''
*/
	@pAgentCodeIn		VARCHAR(14),
	@pDialCode			VARCHAR(5),
	@pTel				VARCHAR(20),

	@pErrCode			INT				OUTPUT,
    @pErrMsg			NVARCHAR(200)	OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount	INT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sTestMode			INT = 0

	DECLARE @sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = @sNow,  -- For Checking Update is valid
			@sMainCompNo INT = 0,
			@sBaseJson NVARCHAR(MAX);

	DECLARE @sLastFreeAgentLockTime DATETIME2(7),
			@sRefRowID				BIGINT

	DECLARE @sApiAuthTranDtl_Json NVARCHAR(MAX)

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	SET @sBaseJson = (
		SELECT  @sTestMode AS TestMode,
				@sNonceToken AS NonceToken,
				@sLastUpdDT AS LastUpdDT
		FOR JSON PATH
	);

	--DBML
	IF 1 = 0 BEGIN
		SELECT @pErrCode AS ErrCode
	END

	BEGIN TRY
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		BEGIN

			IF ISNULL(@pAgentCodeIn,'') = '' OR ISNULL(@pDialCode,'') = '' OR ISNULL(@pTel,'') = ''
			BEGIN
				SET @pErrCode = 1000;
				SET @pErrMsg = N'ERR_REQUIRED_ATTR_MISSING';
				RAISERROR(@pErrMsg,16,1);
			END

			IF NOT EXISTS(SELECT 1 FROM Rollsmary.dbo.eUsrSMSTel eust
							  INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = @pAgentCodeIn AND ma.wAgentCodeIn = eust.wAgentCodeIn
							  WHERE eust.wSMSGrp = 'TEL_GRP_APP' 
									AND eust.wDialCode = @pDialCode 
									AND eust.wTel = @pTel 
									AND eust.wType IN ('AGENT','AUTH') 
									AND ma.wStatus = 'A' 
									AND ma.wType IN ('AGENT','AUTH') 
									AND eust.wStatus <>'T'
									)
			BEGIN
				SET @pErrCode = 8004;
				SET @pErrMsg = N'ERR_TEL_NOT_EXISTS';
				RAISERROR(@pErrMsg,16,1);
			END

			SELECT TOP (1) @sLastFreeAgentLockTime = aatd.StartDateTime
			FROM dbo.FinanceAppsApiAuthTranDtl aatd
			INNER JOIN dbo.FinanceAppsApiAuthTran aat ON aat.RowID = aatd.RefRowID 
			WHERE aat.AgentCodeIn = @pAgentCodeIn
			AND   aat.DialCode = @pDialCode
			AND   aat.Tel = @pTel
			AND	  aatd.ProcessID = 'FREE_ACCOUNT_LOCK'
			ORDER BY aatd.StartDateTime DESC

			SELECT TOP(1) @sRefRowID = aatd.RefRowID
			FROM dbo.FinanceAppsApiAuthTranDtl aatd
			INNER JOIN dbo.FinanceAppsApiAuthTran aat ON aat.RowID = aatd.RefRowID 
			WHERE ProcessID = 'ACCOUNT_LOCK' 
			AND	  aat.AgentCodeIn = @pAgentCodeIn
			AND   aat.DialCode = @pDialCode
			AND   aat.Tel = @pTel
			AND	  aatd.StartDateTime >= @sLastFreeAgentLockTime
			ORDER BY StartDateTime DESC
			IF @@ROWCOUNT = 0 BEGIN
				SET @pErrCode = 8020
				SET @pErrMsg = 'ERR_RECORDS_NOT_EXISTS'
				RAISERROR (@pErrMsg, 16, 1);     
			END

			--Create FREE_ACCOUNT_LOCK Log
			SET @sApiAuthTranDtl_Json =	(
				SELECT 0 AS RowID,
					   @sRefRowID AS RefRowID,
					   'FREE_ACCOUNT_LOCK' AS ProcessID,
					   @sNow AS StartDateTime,
					   '' AS QueryStr,
					   'I' AS RecordState
				FOR JSON PATH
			);			  

			EXEC spa.SetFinanceAppsApiAuthTranDtl @pBaseJson = @sBaseJson,  -- nvarchar(max)
			                           @pJson = @sApiAuthTranDtl_Json,		-- nvarchar(max)
			                           @pMainCompNo = @sMainCompNo,			-- int
			                           @pReturnResultSet = 'N',				-- char(1)
			                           @pErrCode = @pErrCode OUTPUT,		-- int
			                           @pErrMsg = @pErrMsg OUTPUT			-- nvarchar(200)
			IF @pErrCode > 0 BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        IF @sTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
	    END
	END TRY
	BEGIN CATCH
			DECLARE @sErrorNum			INT,
					@sCatchErrorMessage NVARCHAR(4000),
					@xstate				INT,
					@sProcedureName		VARCHAR(100),
					@sRtnCodeLog		INT,
					@sErrMessageLog		NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0 BEGIN
                IF @xstate <> 0 ROLLBACK;
		
                -- Write Log
                EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
            ELSE THROW;;
	 END CATCH
END
GO
