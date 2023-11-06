SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetFinAppRefreshToken]
/*
	Description:
	************
	This SP is used to insert or update dbo.SunPeopleUsrRefreshToken

	Remarks: 
	********
	*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount		INT = 0,
    @sLoopStart				INT = 1,
	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode				INT = 0	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	DECLARE @vDataSet_SetFinAppRefreshToken TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		CrtTimestamp		DATETIME2(7),
		AppsId				VARCHAR(80),
		DialCode			VARCHAR(5),
		Tel					VARCHAR(20),
		DeviceType          NVARCHAR(20),
		DeviceName          NVARCHAR(100),
		TokenUID			NVARCHAR(256),
		HashKey				VARCHAR(50),
		RecStatus			CHAR(1),
		UpdDt				DATETIME2(7),
		IsPrivateMode		VARCHAR(1),
		ExpireReasonCd		VARCHAR(10),
        ExpireDateTime      DATETIME2(7),
		AppType				VARCHAR(20),
		RecordState			VARCHAR(1)
	);

	-- insert baseJson and Json into temp tables 
	IF @pBaseJson <> '' BEGIN
	                       
		INSERT INTO @BaseJsonDataTable
		(
		    TestMode,
		    NonceToken
		)
		SELECT
			TestMode,
			NonceToken
		FROM OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT '$.TestMode', 
			NonceToken VARCHAR(64) '$.NonceToken'			
		);

		IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0)
			FROM @BaseJsonDataTable b
		END

	END

	INSERT INTO @vDataSet_SetFinAppRefreshToken
	(
		RowID,
	    CrtTimestamp,
		AppsId, 
	    DialCode,
	    Tel,
		DeviceType,
		DeviceName,
	    TokenUID,
		HashKey,
	    RecStatus,
	    UpdDt,
		IsPrivateMode,
		ExpireReasonCd,
        ExpireDateTime,
		AppType, --2021 Add AppType
	    RecordState
	)
	SELECT
		RowID,
	    CrtTimestamp,
		AppsId,
	    DialCode,
	    Tel,
		ISNULL(DeviceType, N''),
		ISNULL(DeviceName, N''),
	    TokenUID,
		HashKey,
	    RecStatus,
	    UpdDt,
		IsPrivateMode,
		ExpireReasonCd,
        ExpireDateTime,
		AppType, --2021 Add AppType
	    RecordState		
	FROM OPENJSON(@pJson) WITH (
		RowID			BIGINT        '$.RowID',
		CrtTimestamp	DATETIME2(7)  '$.CrtTimestamp',
		AppsId			VARCHAR(80)   '$.AppsId',
		DialCode		VARCHAR(5)    '$.DialCode',
		Tel				VARCHAR(20)   '$.Tel',
		DeviceType      NVARCHAR(20)  '$.DeviceType',
		DeviceName      NVARCHAR(100) '$.DeviceName',
		TokenUID		NVARCHAR(256) '$.TokenUID',
		HashKey			VARCHAR(50)	  '$.HashKey',
		RecStatus		VARCHAR(1)    '$.RecStatus',
		UpdDt			DATETIME2(7)  '$.UpdDt',
		IsPrivateMode   varchar(1)  '$.IsPrivateMode',
		ExpireReasonCd	varchar(10)  '$.ExpireReasonCd',
        ExpireDateTime  DATETIME2(7) '$.ExpireDateTime',
		AppType			VARCHAR(20) '$.AppType',
		RecordState		VARCHAR(1)    '$.RecordState'
	)

	SET @sBeginTranCount = @@trancount;
    SET @pErrCode = 0;
	SET @pErrMsg = '';

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetFinAppRefreshToken))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetFinAppRefreshToken WHERE wRowNum = @sLoopStart) = 'I' BEGIN

					--SET @sRowID = (SELECT RowID  FROM @vDataSet_SetAgentActivity WHERE wRowNum = @sLoopStart)

					--EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					--SET IDENTITY_INSERT dbo.AgentContribution ON

					INSERT INTO dbo.FinAppRefreshToken
					(
					    --RowID,
					    CrtTimestamp,
						AppsId,
					    DialCode,
					    Tel,
						HashKey,
						DeviceName,
						DeviceType, 
					    TokenUID,
					    RecStatus,
						IsPrivateMode,
                        ExpireDateTime,
						ExpireReasonCd,
					    UpdDT,
						AppType --2021 Add AppType -kim 
					)
					SELECT
						--RowID,,
						CrtTimestamp,
						AppsId,
					    DialCode,
					    Tel,
						HashKey,
						DeviceName,
						DeviceType,
					    TokenUID,
						RecStatus,
						IsPrivateMode,
                        ExpireDateTime,
						ExpireReasonCd,
					    UpdDT,
						AppType --2021 Add AppType -kim 

					FROM
						@vDataSet_SetFinAppRefreshToken
					WHERE 
						wRowNum = @sLoopStart

					--SET IDENTITY_INSERT dbo.AgentContribution OFF
					--UPDATE @vDataSet_SetAgentActivity SET RowID = @sRowID WHERE wRowNum = @sLoopStart
					
				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetFinAppRefreshToken where wRowNum = @sLoopStart) = 'U' BEGIN						
					
					UPDATE 
						fart
					SET
						AppsId = ISNULL(tmp.AppsId,fart.AppsId),
						DialCode = ISNULL(tmp.DialCode,fart.DialCode),
						Tel = ISNULL(tmp.Tel,fart.Tel),
						DeviceType = ISNULL(tmp.DeviceType,fart.DeviceType),
						DeviceName = ISNULL(tmp.DeviceName,fart.DeviceName),
						TokenUID = ISNULL(tmp.TokenUID,fart.TokenUID),
						HashKey = ISNULL(tmp.HashKey,fart.HashKey),
						RecStatus = ISNULL(tmp.RecStatus,fart.RecStatus),
						IsPrivateMode = ISNULL(tmp.IsPrivateMode,fart.IsPrivateMode),
						ExpireReasonCd = ISNULL(tmp.ExpireReasonCd,fart.ExpireReasonCd),
						ExpireDateTime = ISNULL(tmp.ExpireDateTime,fart.ExpireDateTime),
						UpdDT = @sUpdDt
					FROM dbo.FinAppRefreshToken fart
					INNER JOIN @vDataSet_SetFinAppRefreshToken tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = fart.RowID
						AND fart.AppType = tmp.AppType		--2021 Add AppType -kim 	
				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetFinAppRefreshToken where wRowNum = @sLoopStart) = 'D' BEGIN

					DELETE fart
					FROM dbo.FinAppRefreshToken fart 
					INNER JOIN @vDataSet_SetFinAppRefreshToken tmp
					ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = fart.RowID
						AND fart.AppType = tmp.AppType		--2021 Add AppType -kim 	

				END

				SET @sLoopStart += 1

			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetFinAppRefreshToken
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
  		EXEC SUNERP.spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
			THROW
    END CATCH

END




GO
