SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSupremeAgentPermission]
/*
	Description:
	************
	This SP is used to insert or update dbo.SupremeAgentPermission

	Remarks: 
	********
	

	*/
	@pBaseJson        nvarchar(max),
    @pJson            nvarchar(max),
    @pResultJson      nvarchar(max) OUTPUT,
    @pErrCode         int = 0 OUTPUT,
    @pErrMsg          nvarchar(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON
    SET XACT_ABORT ON
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED

	
	 DECLARE
        @sBeginTranCount int = 0,
		@sThisTableName      varchar(50) = 'SupremeAgentPermission',
		@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now(),
        @sIsReturnResult char(1),
		@sMainCompNo		INT = 95,
		@sLoopStart				INT = 1,
		@sFunctionCode			VARCHAR(100),
		@sRecType				VARCHAR(20),--AGENT/APPAUTH
		@sRecStatus			CHAR(1),--A/T
		@sAgentCodeIn       VARCHAR(14),
        @sDialCode          VARCHAR(5),
        @sTel               VARCHAR(50),
		@sOwnerAgentCodeIn       VARCHAR(14),
        @sOwnerDialCode          VARCHAR(5),
        @sOwnerTel               VARCHAR(50),
        @sTestMode	     int = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
        @sNonceToken     varchar(64)

   

    DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64),
		IsReturnResult CHAR(1)
	);

	DECLARE @vDataSet_SetSupremeAgentPermission TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		AgentCodeIn			VARCHAR(14),
		DialCode			VARCHAR(5),
		Tel					VARCHAR(50),
		FunctionCode		VARCHAR(100),
		RecType				VARCHAR(20),
		RecStatus			CHAR(1),
		UpdBy				BIGINT,
		RecordState			VARCHAR(1)
	);


	INSERT INTO @BaseJsonDataTable
	(
	    TestMode,
	    NonceToken,
		IsReturnResult
	)
	SELECT
	TestMode,
	NonceToken,
	IsReturnResult
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken',
		IsReturnResult  CHAR(1)  '$.IsReturnResult'
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, ''),
			@sIsReturnResult = ISNULL(b.IsReturnResult, 'N')
		FROM @BaseJsonDataTable b
	END



	INSERT INTO @vDataSet_SetSupremeAgentPermission
	(
	    AgentCodeIn,
		DialCode,
		Tel,
		FunctionCode,
		RecType,
		RecStatus,
		UpdBy,
	    RecordState
	)
	SELECT
		AgentCodeIn,
		DialCode,
		Tel,
		FunctionCode,		
		RecType,
		RecStatus,
		UpdBy,
		RecordState
	FROM OPENJSON(@pJson) WITH (
		AgentCodeIn			VARCHAR(14)		'$.AgentCodeIn',
		DialCode			VARCHAR(5)		'$.DialCode',
		Tel					VARCHAR(50)		'$.Tel',
		FunctionCode		VARCHAR(100)	'$.FunctionCode',
		RecType				VARCHAR(20)		'$.RecType',
		RecStatus			CHAR(1)			'$.RecStatus',
		UpdBy				BIGINT			'$.UpdBy',
		RecordState			VARCHAR(1)		'$.RecordState'
	)

	
	SET @sBeginTranCount = @@TRANCOUNT
    SELECT @pErrCode = 0 , @pErrMsg = ''


	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetSupremeAgentPermission))
			BEGIN
				-- checking 
				-- ref [SunFinance_LAB].[mary].[AgentPermission_Update]
				SELECT
				@sFunctionCode = vds.FunctionCode,@sRecType = vds.RecType, @sRecStatus = vds.RecStatus,
				@sAgentCodeIn = vds.AgentCodeIn, @sDialCode = vds.DialCode, @sTel = vds.Tel
				FROM @vDataSet_SetSupremeAgentPermission vds
				WHERE 
				wRowNum = @sLoopStart

				IF (SELECT COUNT(1) FROM dbo.SupremePermission AS sp WITH (NOLOCK) WHERE sp.FunctionCode = @sFunctionCode) = 0
				BEGIN
					SET @pErrCode = 1134;
					SET @pErrMsg = 'FeatureCd not exists: @sFeatureCd=' + ISNULL(@sFunctionCode, 'NULL')-- 現有 errormsg 暫時跟舊LOGIC -- N'輸入的權限不存在';
					RAISERROR(@pErrMsg, 16, 1);
				END
				
				-- PO#44724,授權用戶可以為這個電話號設定, 他自身已有的權限, 不包括 "轉帳" (由於轉帳會用到IVR, 這個單純有 APP Login 是不能實現的)
				IF(@sRecType = 'APPAUTH' AND @sRecStatus = 'Y' )
				BEGIN
					IF (@sFunctionCode = 'Transfer' )
					BEGIN
						SET @pErrCode = 1134;
						SET @pErrMsg = 'Auth account cannet set Transfer, @sRecType = APPAUTH, @sFeatureCd= Transfer';-- 現有 errormsg 暫時跟舊LOGIC -- N'輸入的權限不存在';
						RAISERROR(@pErrMsg, 16, 1);
					END 
					-- look for the owner
					SELECT @sOwnerAgentCodeIn = aas.AppAuthAgentCodeIn, @sOwnerDialCode = aas.AppAuthDialCode, @sOwnerTel = aas.AppAuthTel
					FROM dbo.SupremeAppAuthSettingDtl aas 
					WHERE  aas.AgentCodeIn = @sAgentCodeIn AND aas.DialCode = @sDialCode AND aas.Tel = @sTel 
					AND aas.RecStatus = 'A'

					IF( SELECT COUNT(1)
						FROM dbo.SupremeAgentPermission ap 
						WHERE ap.AgentCodeIn = @sOwnerAgentCodeIn AND ap.DialCode = @sOwnerDialCode AND ap.Tel = @sOwnerTel
						AND ap.FunctionCode = @sFunctionCode AND ap.RecStatus = 'A') = 0
					BEGIN
						SET @pErrCode = 1134;
						SET @pErrMsg = 'Auth account cannet set the permission the owner (AgentCodeIn:'+@sOwnerAgentCodeIn +',DialCode:'+ @sOwnerDialCode +',tel:'+ @sOwnerTel +') not has, @sFeatureCd=' + ISNULL(@sFunctionCode, 'NULL');-- 現有 errormsg 暫時跟舊LOGIC -- N'輸入的權限不存在';
						RAISERROR(@pErrMsg, 16, 1);
					END
				END

				IF (SELECT RecordState FROM @vDataSet_SetSupremeAgentPermission WHERE wRowNum = @sLoopStart) = 'I' BEGIN
					
					INSERT INTO dbo.SupremeAgentPermission
					(
					    AgentCodeIn,
						DialCode,
						Tel,
						FunctionCode,
						CrtTimestamp,
						RecType,
						RecStatus,
						UpdBy,
						UpdDT
					)
					SELECT
						AgentCodeIn,
						DialCode,
						Tel,
						FunctionCode,
					    @sUpdDT AS CrtTimestamp,
						ISNULL(RecType, ''),
						RecStatus,
						UpdBy,
						@sUpdDT AS UpdDT

					FROM
						@vDataSet_SetSupremeAgentPermission
					WHERE 
						wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetSupremeAgentPermission where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						tc
					SET
						RecStatus= tmp.RecStatus,
						UpdBy = tmp.UpdBy,
						UpdDT = @sUpdDT
					FROM dbo.SupremeAgentPermission tc
					INNER JOIN @vDataSet_SetSupremeAgentPermission tmp 
						ON tmp.AgentCodeIn = tc.AgentCodeIn
						AND tmp.DialCode = tc.DialCode
						AND tmp.Tel = tc.Tel
						AND tmp.FunctionCode = tc.FunctionCode
					WHERE tmp.wRowNum = @sLoopStart 

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetSupremeAgentPermission where wRowNum = @sLoopStart) = 'D' BEGIN
											
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1

			END


		SET @pResultJson = (SELECT AgentCodeIn, DialCode, Tel, RecType, FunctionCode FROM @vDataSet_SetSupremeAgentPermission FOR JSON PATH)
		-- Return RowID affected
		IF (@sIsReturnResult = 'Y') BEGIN
			SELECT
        		AgentCodeIn, 
				DialCode, 
				Tel, 
				RecType,
				FunctionCode
			FROM @vDataSet_SetSupremeAgentPermission
		END

	   IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END

	END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH





END
GO
