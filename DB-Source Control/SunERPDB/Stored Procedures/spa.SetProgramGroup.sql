SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProgramGroup]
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

			
			  
    DECLARE @vDataSet_SetProgramGroup  TABLE
    (
        RowNum              BIGINT,
        RowID               BIGINT,   
		CompNo              INT,
		CageCodeIn          VARCHAR(14),
		CrtTimestamp        DATETIME2(7),
		GroupName           NVARCHAR(200),
		StartDate           DATE,
		EndDate             DATE,
		RecStatus           CHAR(1),
		UpdBy               BIGINT,
		UpdDT               DATETIME2(7),
		RecordState         VARCHAR(1)
    );
	

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetProgramGroup
    (
        RowNum,
        RowID,   
		CompNo,
		CageCodeIn,
		CrtTimestamp,
		GroupName,
		StartDate,
		EndDate,
		RecStatus,
		UpdBy,
		UpdDT,
		RecordState
    )   
    SELECT  
	    RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
        RowID,   
		CompNo,
		CageCodeIn,
		CrtTimestamp,
		GroupName,
		StartDate,
		EndDate,
		RecStatus,
		UpdBy,
		UpdDT,
		RecordState
     FROM OPENJSON(@pJSON)
        WITH
        (
        RowNum              BIGINT,
        RowID               BIGINT,   
		CompNo              INT,
		CageCodeIn          VARCHAR(14),
		CrtTimestamp        DATETIME2(7),
		GroupName           NVARCHAR(200),
		StartDate           DATE,
		EndDate             DATE,
		RecStatus           CHAR(1),
		UpdBy               BIGINT,
		UpdDT               DATETIME2(7),
		RecordState         VARCHAR(1)
        );
	

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM  @vDataSet_SetProgramGroup))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM  @vDataSet_SetProgramGroup
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN
	

				SELECT @sRowID = RowID
                FROM  @vDataSet_SetProgramGroup
                WHERE RowNum = @sLoopStart

				IF(ISNULL(@sRowID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;      

						UPDATE  @vDataSet_SetProgramGroup
                        SET RowID = @sRowID
                        WHERE RowNum = @sLoopStart
					                     
				END				

                INSERT INTO dbo.ProgramGroup
                (
					RowID,   
					CompNo,
					CageCodeIn,
					CrtTimestamp,
					GroupName,
					StartDate,
					EndDate,
					RecStatus,
					UpdBy,
					UpdDT
                )            
             SELECT @sRowID,    
					0,
					'',
					@sNow,
					GroupName,
					StartDate,
					EndDate,
					RecStatus,
					UpdBy,
					@sNow
                FROM @vDataSet_SetProgramGroup
                WHERE RowNum = @sLoopStart;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetProgramGroup
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN
			    IF EXISTS(SELECT 1 FROM  @vDataSet_SetProgramGroup dsspg 
				          inner JOIN dbo.Program p ON dsspg.RowID = p.ProgramGroupRID AND p.RecStatus IN ('P')
						  WHERE dsspg.RecStatus = 'R'
						  )
				BEGIN
				SET @pErrCode=1001;
		        SET @pErrMsg=N'Not All Program are ready to be finished';
		        RETURN;
				END

				IF EXISTS(SELECT 1 FROM  @vDataSet_SetProgramGroup dsspg 
				          inner JOIN dbo.Program p ON dsspg.RowID = p.ProgramGroupRID AND p.RecStatus IN ('P','A','R')
						  WHERE dsspg.RecStatus = 'S'
						  )
				BEGIN
				SET @pErrCode=1002;
		        SET @pErrMsg=N'Not All Program are settled';
		        RETURN;
				END

				IF EXISTS(SELECT 1 FROM  @vDataSet_SetProgramGroup dsspg 
				          inner JOIN dbo.Program p ON dsspg.RowID = p.ProgramGroupRID AND p.RecStatus IN ('P','A','R','S')
						  WHERE dsspg.RecStatus = 'T'
						  )
				BEGIN
				SET @pErrCode=1003;
		        SET @pErrMsg=N'Not All Program are terminated';
		        RETURN;
				END

                UPDATE pg
                SET-- pg.CompNo=tmp.CompNo,
				   -- pg.CageCodeIn=tmp.CageCodeIn,
					pg.GroupName=tmp.GroupName,
					pg.StartDate=tmp.StartDate,
					pg.EndDate=tmp.EndDate,
					pg.RecStatus=tmp.RecStatus,
					pg.UpdBy=tmp.UpdBy,
					pg.UpdDT=@sNow
                FROM dbo.ProgramGroup       AS pg
                INNER JOIN @vDataSet_SetProgramGroup AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pg.RowID = tmp.RowID;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetProgramGroup
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN

                UPDATE pg
                SET pg.RecStatus = 'T',
				    pg.UpdBy=tmp.UpdBy,
					pg.UpdDT=@sNow
                FROM dbo.ProgramGroup             AS pg
                INNER JOIN @vDataSet_SetProgramGroup AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pg.RowID = tmp.RowID;
            END;

            SET @sLoopStart = @sLoopStart + 1;

        END;

			 -- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetProgramGroup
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
