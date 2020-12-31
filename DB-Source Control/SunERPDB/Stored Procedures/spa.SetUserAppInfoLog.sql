SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetUserAppInfoLog]
    @pXML				XML,
    @pMainCompNo		INT,
	@pTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pIsReturnRID		VARCHAR(1),
    @pNonceToken		VARCHAR(64) ,
    @pErrCode			INT = 0 OUTPUT ,
    @pErrMsg			NVARCHAR(200) OUTPUT
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
    SET NOCOUNT ON;
    DECLARE 
		@sThisTableName		VARCHAR(50) = 'UserAppInfoLog' , -- For RowID
        @sBeginTranCount	INT = 0 ,
        @sRecCount			INT = 0 ,
        @sRuningIndex		INT = 1 ,
        @sRowID				BIGINT = 0

    DECLARE @vDataSet_UserAppInfoLog TABLE
    (
        wRowNum			BIGINT IDENTITY(1, 1) PRIMARY KEY ,
        RowID			BIGINT, 
		CompNo			INT, 
		CageCodeIn		VARCHAR(14), 
		CrtTimestamp	DATETIME2(7), 
		UserRID			BIGINT, 
		MacAddress		VARCHAR(100), 
		AppName			VARCHAR(50), 
		AppAction		VARCHAR(20), 
		RecStatus		CHAR(1), 
		UpdDT			DATETIME2(7),
		RecordState		VARCHAR(1)
    );

    SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';


    INSERT INTO @vDataSet_UserAppInfoLog
    (
        RowID,
        CompNo,
        CageCodeIn,
        CrtTimestamp,
        UserRID,
        MacAddress,
        AppName,
        AppAction,
        RecStatus,
        UpdDT,
		RecordState
    )
    SELECT  
		RowID			= T.tmp.value('@RowID',			'BIGINT'), 
		CompNo			= T.tmp.value('@CompNo',		'INT'), 
		CageCodeIn		= T.tmp.value('@CageCodeIn',	'VARCHAR(14)'), 
		CrtTimestamp	= T.tmp.value('@CrtTimestamp',	'DATETIME2(7)'), 
		UserRID			= T.tmp.value('@UserRID',		'BIGINT'), 
		MacAddress		= T.tmp.value('@MacAddress',	'VARCHAR(100)'), 
		AppName			= T.tmp.value('@AppName',		'VARCHAR(50)'), 
		AppAction		= T.tmp.value('@AppAction',		'VARCHAR(20)'), 
		RecStatus		= T.tmp.value('@RecStatus',		'CHAR(1)'), 
		UpdDT			= T.tmp.value('@UpdDT',			'DATETIME2(7)'),
		RecordState		= T.tmp.value('@RecordState',	'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T ( tmp )
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
    
	
    BEGIN TRY
	-- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;
        
        IF (SELECT COUNT(*) FROM @vDataSet_UserAppInfoLog vdsuail WHERE vdsuail.RecordState = 'I') > 0
        BEGIN
			-- MAIN Logic here, example here is inserting dataset to eChipTran
			INSERT INTO dbo.UserAppInfoLog
			(
			    CompNo,
			    CageCodeIn,
			    CrtTimestamp,
			    UserRID,
			    MacAddress,
			    AppName,
			    AppAction,
			    RecStatus,
			    UpdDT
			)
			SELECT
                CompNo,
                CageCodeIn,
                CrtTimestamp,
                UserRID,
                MacAddress,
                AppName,
                AppAction,
                RecStatus,
                UpdDT
			FROM @vDataSet_UserAppInfoLog
			WHERE RecordState = 'I'
        END;
        
        IF (SELECT COUNT(*) FROM @vDataSet_UserAppInfoLog vdsuail WHERE vdsuail.RecordState = 'U') > 0
        BEGIN
        	-- Comment field(s) not allow to update
        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
            UPDATE uail
            SET
				CompNo = tmp.CompNo, 
				CageCodeIn = tmp.CageCodeIn,
				RecStatus = tmp.RecStatus, 
				UpdDT = tmp.UpdDT
            FROM dbo.UserAppInfoLog uail
            INNER JOIN @vDataSet_UserAppInfoLog tmp 
				ON uail.RowID = tmp.RowID
			WHERE
				RecordState = 'U'
            END;
        
        IF (SELECT COUNT(*) FROM @vDataSet_UserAppInfoLog vdsuail WHERE vdsuail.RecordState = 'D') > 0
        BEGIN
        	--DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
            SET @pErrCode = 1;
            RAISERROR ('Deleted operation is not allowed', 16, 1);
        END;

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT  RowID = RowID
			FROM    @vDataSet_UserAppInfoLog;
		END

        IF @sBeginTranCount = 0 AND @@trancount > 0
        BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
        END;
		
    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT ,
            @sCatchErrorMessage NVARCHAR(4000) ,
            @xstate INT ,
            @sProcedureName VARCHAR(100) ,
            @sRtnCodeLog INT ,
            @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);
        
        SET  @sErrorNum = ERROR_NUMBER();
        SET	 @sCatchErrorMessage = ERROR_MESSAGE();
		SET	 @xstate = XACT_STATE();
        SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
        
			-- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END;
        ELSE
            THROW;
    END CATCH;

		   

END;


GO
