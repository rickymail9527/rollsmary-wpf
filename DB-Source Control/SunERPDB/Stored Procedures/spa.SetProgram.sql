SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProgram]
    @pJSON       NVARCHAR(MAX),
    @pMainCompNo INT,
    @pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

	 --for dbml		
    /*
	DECLARE @dbml AS TABLE(
		RowID bigint
	)
	SELECT * FROM  @dbml
	RETURN 
	--	*/

	IF @pjson IS NULL
		BEGIN
			RETURN;
		END

    DECLARE @sThisTableName VARCHAR(50) = 'SetProgram', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sBatchGuid VARCHAR(30);

			
			  
    DECLARE @vDataSet_SetProgram  TABLE
    (
        RowNum              BIGINT,
        RowID               BIGINT,    
		CrtTimestamp        DATETIME2(7),
		ProgramGroupRID     BIGINT,
		RefNo               VARCHAR(14),
		ProgramName         NVARCHAR(200),
		RecStatus           CHAR(1),
		CurrCode            VARCHAR(3),
		ShowType            VARCHAR(5),
		CapitalType         VARCHAR(10),
		CapitalAmt          NUMERIC(18,4),
		RollingMultipleSet  VARCHAR(50),
		UpdBy               BIGINT,
		UpdDt               DATETIME2(7),
		RecordState         VARCHAR(1)
    );
	

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetProgram
    (
        RowNum,
        RowID,    
		CrtTimestamp,
		ProgramGroupRID,
		RefNo,
		ProgramName,
		RecStatus,
		CurrCode,
		ShowType,
		CapitalType,
		CapitalAmt,
		RollingMultipleSet,
		UpdBy,
		UpdDt,
		RecordState
    )   
    SELECT RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
           RowID,    
		   CrtTimestamp,
		   ProgramGroupRID,
		   RefNo,
		   ProgramName,
		   RecStatus,
		   CurrCode,
		   ShowType,
		   CapitalType,
		   CapitalAmt,
		   RollingMultipleSet,
		   UpdBy,
		   UpdDt,
		   RecordState
    FROM OPENJSON(@pJSON)
        WITH
        (
        RowNum              BIGINT,
        RowID               BIGINT,    
		CrtTimestamp        DATETIME2(7),
		ProgramGroupRID     BIGINT,
		RefNo               VARCHAR(14),
		ProgramName         NVARCHAR(200),
		RecStatus           CHAR(1),
		CurrCode            VARCHAR(3),
		ShowType            VARCHAR(5),
		CapitalType         VARCHAR(10),
		CapitalAmt          NUMERIC(18,4),
		RollingMultipleSet  VARCHAR(50),
		UpdBy               BIGINT,
		UpdDt               DATETIME2(7),
		RecordState         VARCHAR(1)
        );
	

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM  @vDataSet_SetProgram))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM  @vDataSet_SetProgram
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN
	

				SELECT @sRowID = RowID
                FROM  @vDataSet_SetProgram
                WHERE RowNum = @sLoopStart

				IF(ISNULL(@sRowID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;      

						UPDATE  @vDataSet_SetProgram
                        SET RowID = @sRowID
                        WHERE RowNum = @sLoopStart
					                     
				END				

                INSERT INTO dbo.Program
                (
					RowID,    
					CrtTimestamp,
					ProgramGroupRID,
					RefNo,
					ProgramName,
					RecStatus,
					CurrCode,
					ShowType,
					CapitalType,
					CapitalAmt,
					RollingMultipleSet,
					UpdBy,
					UpdDt
                )            
             SELECT @sRowID,    
					@sNow,
					ProgramGroupRID,
					RefNo,
					ProgramName,
					RecStatus,
					CurrCode,
					ShowType,
					CapitalType,
					CapitalAmt,
					RollingMultipleSet,
					UpdBy,
					@sNow
                FROM @vDataSet_SetProgram
                WHERE RowNum = @sLoopStart;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetProgram
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN
			

                UPDATE p
                SET p.ProgramGroupRID=tmp.ProgramGroupRID,
				    --p.RefNo=tmp.RefNo,
					p.ProgramName=tmp.ProgramName,
					p.RecStatus=tmp.RecStatus,
					p.CurrCode=tmp.CurrCode,
					p.ShowType=tmp.ShowType,
					p.CapitalType=tmp.CapitalType,
					p.CapitalAmt=tmp.CapitalAmt,
					p.RollingMultipleSet=tmp.RollingMultipleSet,
					p.UpdBy=tmp.UpdBy,
					p.UpdDt=@sNow
                FROM dbo.Program       AS p
                INNER JOIN @vDataSet_SetProgram AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND p.RowID = tmp.RowID;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetProgram
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN

                UPDATE p
                SET p.RecStatus = 'T',
				    p.UpdBy=tmp.UpdBy,
					p.UpdDt=@sNow
                FROM dbo.Program               AS p
                INNER JOIN @vDataSet_SetProgram AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND p.RowID = tmp.RowID;
            END;

            SET @sLoopStart = @sLoopStart + 1;

        END;

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetProgram
		END

				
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
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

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
            EXEC spa.WriteErrorLog @pMainCompNo,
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



END;





GO
