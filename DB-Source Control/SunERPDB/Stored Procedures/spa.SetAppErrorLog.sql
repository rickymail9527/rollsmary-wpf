SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAppErrorLog]
(
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pNonceToken	VARCHAR(64),
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE
	    @sThisTableName			VARCHAR(50) = 'AppErrorLog', -- For RowID
	    @sBeginTranCount		INT = 0;
	
	DECLARE @vDataSet_SetAppErrorLog TABLE
		(
			wRowNum BIGINT IDENTITY(1, 1)
                             PRIMARY KEY ,
			CrtDT DATETIME2(7),
			BundleID VARCHAR(100),
			BuildNumber VARCHAR(50),
			DeviceID NVARCHAR(50),
			SystemVersion VARCHAR(10),
			DeviceName NVARCHAR(100),
			MACAddress VARCHAR(100),
			CompNo INT,
			CageCodeIn VARCHAR(14),
			ErrorType VARCHAR(50),
			ErrorMsg VARCHAR(500),
			ErrorStack VARCHAR(MAX)
		);
	SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 , @pErrMsg = '';

	INSERT INTO @vDataSet_SetAppErrorLog
			(
				CrtDT,
				BundleID,
				BuildNumber,
				DeviceID,
				SystemVersion,
				DeviceName,
				MACAddress,
				CompNo,
				CageCodeIn,
				ErrorType,
				ErrorMsg,
				ErrorStack
			)
			SELECT	
					CrtDT = T.tmp.value('@CrtDT','DATETIME2(7)'),
					BundleID = T.tmp.value('@BundleID','VARCHAR(100)'),
					BuildNumber = T.tmp.value('@BuildNumber',' VARCHAR(50)'),
					DeviceID = T.tmp.value('@DeviceID','NVARCHAR(50)'),
					SystemVersion = T.tmp.value('@SystemVersion','VARCHAR(10)'),
					DeviceName = T.tmp.value('@DeviceName','NVARCHAR(100)'),
					MACAddress = T.tmp.value('@MacAddress','VARCHAR(100)'),
					CompNo = T.tmp.value('@CompNo','INT'),
					CageCodeIn = T.tmp.value('@CageCodeIn','VARCHAR(14)'),
					ErrorType = T.tmp.value('@ErrorType','VARCHAR(50)'),
					ErrorMsg = T.tmp.value('@ErrorMsg','VARCHAR(500)'),
					ErrorStack= T.tmp.value('@ErrorStack','VARCHAR(500)')

			FROM	@pXML.nodes('/DataSet/Record') T (tmp)
	BEGIN TRY
	-- Try to make the transaction scope as small as possible to reduce locking

		IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END;
		IF @pActionType = 'I'
			BEGIN
		-- MAIN Logic here, example here is inserting dataset to
			INSERT INTO [SUNERP_Log].[dbo].[AppErrorLog]
				(
					CrtDT,
					BundleID,
					BuildNumber,
					DeviceID,
					SystemVersion,
					DeviceName,
					MACAddress,
					CompNo,
					CageCodeIn,
					ErrorType,
					ErrorMsg,
					ErrorStack
				)
				SELECT	CrtDT,
						BundleID,
						BuildNumber,
						DeviceID,
						SystemVersion,
						DeviceName,
						MACAddress,
						CompNo,
						CageCodeIn,
						ErrorType,
						ErrorMsg,
						ErrorStack
			FROM @vDataSet_SetAppErrorLog
		END;
	ELSE
		IF @pACtionType = 'U'
			BEGIN
				SET @pErrCode = 1;
                RAISERROR ('Update operation is not allowed', 16, 1);
    -- Comment field(s) not allow to update
    -- For exmaple Here, wCashChip & wNNChip is not allowed to update
      --          UPDATE  c
      --          SET     RowID = tmp.RowID ,
      --                  CrtDT = tmp.CrtDT,
						--BundleID = tmp.BundleID,
						--BuildNumber = tmp.BuildNumber,
						--DeviceID = tmp.DeviceID,
						--SystemVersion = tmp.SystemVersion,
						--MACAddress = tmp.MACAddress,
						--CompNo = tmp.CompNo,
						--CageCodeIn = tmp.CageCodeIn,
						--ErrorType = tmp.ErrorType,
						--ErrorMsg = tmp.ErrorMsg,
						--ErrorStack = tmp.ErrorStack

      --          FROM    [SUNERP_Log].[dbo].[AppErrorLog] c
      --                  INNER JOIN @vDataSet_SetAppErrorLog tmp ON c.RowID = tmp.RowID;
            END;
        ELSE
            IF @pActionType = 'D'
                BEGIN
	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
                    SET @pErrCode = 1;
                    RAISERROR ('Deleted operation is not allowed', 16, 1);
                END;

        IF @sBeginTranCount = 0
            AND @@trancount > 0
            BEGIN
				IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
            END;
	END TRY
	BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END;
		ELSE
			THROW;
		
	END CATCH;

END
GO
