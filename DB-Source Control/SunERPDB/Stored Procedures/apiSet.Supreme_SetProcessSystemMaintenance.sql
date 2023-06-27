SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[Supreme_SetProcessSystemMaintenance] (
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	@pIsMaintenance BIT,
	@pResultJson	NVARCHAR(MAX) OUTPUT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON
    SET XACT_ABORT ON
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED

    DECLARE
        @sBeginTranCount int = 0,
        @sNow            datetime2 = [dbo].[fnUTC8Now](),
		@sJson			 nvarchar(max),
		--@sThisRID BIGINT,
		@sRecordState varchar(1),
		@sUpdBy BIGINT,

        @sIsReturnResult char(1),
        @sTestMode	     int = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
        @sNonceToken     varchar(64),
		@sAuthByLst      nvarchar(max),
		@sAuthByGUID     uniqueidentifier,
		@sCheckCode varchar (200)

    SET @sBeginTranCount = @@TRANCOUNT
    SELECT @pErrCode = 0 , @pErrMsg = ''


CREATE TABLE #BaseJsonDataTable
(
    TestMode       INT,
    NonceToken     VARCHAR(64),
    LastUpdDT      DATETIME2(7),
    IsReturnResult CHAR(1)
    --,AuthByLst      NVARCHAR(MAX)
	, AuthByGUID	   UNIQUEIDENTIFIER
)



	-- Use this name to avoid the common name used by base Set SP
	CREATE TABLE #sDataSet_SysMaint
	(
		RowID bigint,
		CrtTimestamp datetime2,
		LangCode varchar (10),
		MessageText nvarchar (500),
		RecStatus char (1),
		UpdBy bigint,
		UpdDT datetime2,
		RecordState varchar(1)
	)

	CREATE TABLE #sDataSet_rawSysMaint
	(
		RowID bigint,
		--CrtTimestamp datetime2,
		LangCode varchar (10),
		MessageText nvarchar (500),
		--RecStatus char (1),
		UpdBy bigint,
		UpdDT datetime2
		--, RecordState varchar(1)
	)

	CREATE TABLE #sResultTable_SetSysMaint(
        RowID bigint	    
	)

	INSERT INTO #BaseJsonDataTable (TestMode, NonceToken, LastUpdDT, IsReturnResult, AuthByGUID)
	SELECT  TestMode, NonceToken, LastUpdDT, IsReturnResult, AuthByGUID
	FROM 
		OPENJSON(@pBaseJson) 
	WITH (			 	  
        TestMode INT '$.TestMode',
        NonceToken VARCHAR(64) '$.NonceToken',
        LastUpdDT DATETIME2(7) '$.LastUpdDT',
        IsReturnResult CHAR(1) '$.IsReturnResult', 
		AuthByGUID UNIQUEIDENTIFIER '$.AuthByGUID'
	);

    INSERT INTO #sDataSet_rawSysMaint
    (
        RowID,
        LangCode,
        MessageText,
        UpdBy,
        UpdDT
    )
	SELECT
        RowID,
        LangCode,
        MessageText,
        UpdBy,
        UpdDT
    FROM
		OPENJSON(@pJson)
    WITH (
		RowID bigint '$.RowID',
		LangCode varchar (10) '$.LangCode',
		MessageText nvarchar (500) '$.MessageText',
		UpdBy bigint '$.UpdBy',
		UpdDT datetime2 '$.UpdDT'
    )

    BEGIN TRY
        IF @sBeginTranCount = 0 BEGIN
            BEGIN TRAN
        END

        IF EXISTS(SELECT 1 FROM #BaseJsonDataTable b) BEGIN
            SELECT TOP 1 @sIsReturnResult = ISNULL(b.IsReturnResult, 'N'), @sTestMode = ISNULL(b.TestMode, 0), @sNonceToken = ISNULL(b.NonceToken, ''), @sAuthByGUID = AuthByGUID FROM #BaseJsonDataTable b
        END


		/*------------------------------------------------------------------------------------------------------------------------------------------------
			#Validation
		---------------------------------------------------------------------------------------------------------------------------------------------------*/

		SET @sCheckCode = ''
		;WITH	tGrp AS (
			SELECT LangCode
			FROM #sDataSet_rawSysMaint
			GROUP BY LangCode HAVING	COUNT(1) > 1
		)
		SELECT @sCheckCode = STRING_AGG(t.LangCode, ', ') WITHIN GROUP (ORDER BY t.LangCode)
		FROM tGrp AS t
		
		IF @sCheckCode IS NOT NULL BEGIN	
			SET @pErrCode = 70001;
			SET @pErrMsg = CONCAT('LangCode duplication is found in provided records. Please ensure LangCode is unique. (', @sCheckCode, ')');
			THROW @pErrCode, @pErrMsg, 1;
		END


		/*------------------------------------------------------------------------------------------------------------------------------------------------
			#SysTable
		---------------------------------------------------------------------------------------------------------------------------------------------------*/
		UPDATE st 
			SET st.ItemValue = CASE WHEN @pIsMaintenance = 1 THEN 'Y' ELSE	'N' END
		FROM SUNERP.dbo.SysTable AS st WHERE ItemCode = 'SUPREME_IN_MAINTENANCE'
		
		/*------------------------------------------------------------------------------------------------------------------------------------------------
			Update SysMaint
		---------------------------------------------------------------------------------------------------------------------------------------------------*/
        IF EXISTS (SELECT 1 FROM #sDataSet_rawSysMaint) BEGIN

			-- Get value for Local var
			SELECT TOP 1
				@sUpdBy = UpdBy
			FROM #sDataSet_rawSysMaint


            -- 1 Terminate Orig rec
			INSERT INTO #sDataSet_SysMaint
            (
                RowID,
                CrtTimestamp,
                LangCode,
                MessageText,
                RecStatus,
                UpdBy,
                UpdDT,
                RecordState
            )
			SELECT 
				RowID,
                CrtTimestamp,
                LangCode,
                MessageText,
                RecStatus,
                UpdBy,
                UpdDT,
				'D'
			FROM dbo.SupremeSystemMaintenance WHERE RecStatus = 'A'

			------------------------------------------------------------------------------------------------------------------------------------------------
			-- 2 Add new rec
            INSERT INTO #sDataSet_SysMaint
            (
                RowID,
                CrtTimestamp,
                LangCode,
                MessageText,
                RecStatus,
                UpdBy,
                UpdDT,
                RecordState
            )
			SELECT
                0,
                @sNow,
                LangCode,
                MessageText,
                'A',
                @sUpdBy,
                @sNow,
                'I'
			FROM #sDataSet_rawSysMaint


			SET @sJson = ''
			SET @sJson =
				(SELECT * FROM #sDataSet_SysMaint
						  FOR JSON PATH, INCLUDE_NULL_VALUES);

			--// Call Set SP
			EXEC spa.SetSupremeSystemMaintenance @pBaseJson =@pBaseJson,                   -- nvarchar(max)
			                        @pJson = @sJson,                       -- nvarchar(max)
			                        @pResultJson = @pResultJson OUTPUT, -- nvarchar(max)
			                        @pErrCode = @pErrCode OUTPUT,       -- int
			                        @pErrMsg = @pErrMsg OUTPUT          -- nvarchar(200)

			--
			INSERT INTO #sResultTable_SetSysMaint (RowID)
			SELECT TOP 1 RowID
						FROM
							OPENJSON(@pResultJson)
						WITH (
							RowID BIGINT '$.RowID'
						)

        END -- Exist Raw


		------------------------------------------------------------------------------------------------------------------------------------------------

		SET @pResultJson = (SELECT RowID FROM #sResultTable_SetSysMaint FOR JSON PATH)
        IF @sIsReturnResult = 'Y' BEGIN
            SELECT RowID FROM #sResultTable_SetSysMaint
        END

        IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0 BEGIN
            IF @sTestMode = 1 BEGIN
                ROLLBACK
            END
            ELSE BEGIN
                COMMIT
            END
        END

    END TRY
    BEGIN CATCH
        DECLARE
            @sErrorNum int,
            @sCatchErrorMessage nvarchar(4000),
            @xstate int,
            @sProcedureName varchar(100),
            @sRtnCodeLog int,
            @sErrMessageLog nvarchar(4000)

        SET @sErrorNum = ERROR_NUMBER()
        SET @sCatchErrorMessage = ERROR_MESSAGE()
        SET @xstate = XACT_STATE()
        SET @sProcedureName = OBJECT_NAME(@@PROCID)

        IF ISNULL(@pErrCode, 0) = 0 BEGIN
            SET @pErrCode = @sErrorNum
        END

        IF @pErrMsg = '' BEGIN
            SET @pErrMsg = @sCatchErrorMessage
        END

        IF @sBeginTranCount = 0 BEGIN
            IF @xstate <> 0 BEGIN
                ROLLBACK
            END

			--ErrorMsg Handling
			SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage)
			IF (@pErrCode > 50000 AND @sErrorNum <> 50000)SET @pErrCode = @sErrorNum
			EXEC [GM].util.SetErrMsg
					@pErrCode = @pErrCode,			-- int
					@pErrMsg = @pErrMsg OUTPUT		-- nvarchar(400)

            -- Write Log
            EXEC spa.WriteErrorLog  0, 0, 'DB', 'ERROR', @sProcedureName,  @pErrMsg,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END
        ELSE
            THROW

    END CATCH

    DROP TABLE IF EXISTS #sResultTable_SetSysMaint
    DROP TABLE IF EXISTS #BaseJsonDataTable
    DROP TABLE IF EXISTS #sDataSet_rawSysMaint
	DROP TABLE IF EXISTS #sDataSet_DocumentUrl
END
GO
