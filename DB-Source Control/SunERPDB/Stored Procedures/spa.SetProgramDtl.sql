SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProgramDtl]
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

    DECLARE @sThisTableName VARCHAR(50) = 'SetProgramDtl', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sBatchGuid VARCHAR(30);

			
			  
    DECLARE @vDataSet_SetProgramDtl  TABLE
    (
        RowNum              BIGINT,
        RowID               BIGINT,    
		CrtTimestamp        DATETIME2(7),
		ProgramRID          BIGINT,
		ProgramDtlName      NVARCHAR(20),
		RecStatus           CHAR(1),
		UpdBy               BIGINT,
		UpdDt               DATETIME2(7),
		RecordState         VARCHAR(1)
    );
	

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetProgramDtl
    (
        RowNum,
        RowID,    
		CrtTimestamp,
		ProgramRID,
		ProgramDtlName,
		RecStatus,
		UpdBy,
		UpdDt,
		RecordState
    )   
    SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
			RowID,    
			CrtTimestamp,
			ProgramRID,
			ProgramDtlName,
			RecStatus,
			UpdBy,
			UpdDt,
			RecordState
     FROM OPENJSON(@pJSON)
        WITH
        (
        RowNum              BIGINT,
        RowID               BIGINT,    
		CrtTimestamp        DATETIME2(7),
		ProgramRID          BIGINT,
		ProgramDtlName      NVARCHAR(20),
		RecStatus           CHAR(1),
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
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM  @vDataSet_SetProgramDtl))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM  @vDataSet_SetProgramDtl
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN
	

				SELECT @sRowID = RowID
                FROM  @vDataSet_SetProgramDtl
                WHERE RowNum = @sLoopStart

				IF(ISNULL(@sRowID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;      

						UPDATE  @vDataSet_SetProgramDtl
                        SET RowID = @sRowID
                        WHERE RowNum = @sLoopStart
					                     
				END				

                INSERT INTO dbo.Programdtl
                (
					  RowID,    
					  CrtTimestamp,
					  ProgramRID,
					  ProgramDtlName,
				      RecStatus,
					  UpdBy,
					  UpdDt
                )            
             SELECT @sRowID,    
					@sNow,
					ProgramRID,
					ProgramDtlName,
				    RecStatus,
					UpdBy,
					@sNow
                FROM @vDataSet_SetProgramDtl
                WHERE RowNum = @sLoopStart;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetProgramDtl
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN
			

                UPDATE pd
                SET --pd.ProgramRID=tmp.ProgramRID,
				    pd.ProgramDtlName=tmp.ProgramDtlName,
					--pd.RecStatus=tmp.RecStatus,
					pd.UpdBy=tmp.UpdBy,
					pd.UpdDt=@sNow
                FROM dbo.ProgramDtl       AS pd
                INNER JOIN @vDataSet_SetProgramDtl AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pd.RowID = tmp.RowID;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetProgramDtl
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN

                UPDATE pd
                SET pd.RecStatus = 'T',
				    pd.UpdBy=tmp.UpdBy,
					pd.UpdDt=@sNow
                FROM dbo.ProgramDtl               AS pd
                INNER JOIN @vDataSet_SetProgramDtl AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pd.RowID = tmp.RowID;
            END;

            SET @sLoopStart = @sLoopStart + 1;

        END;

		 -- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID,
				ProgramDtlName
			FROM @vDataSet_SetProgramDtl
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
