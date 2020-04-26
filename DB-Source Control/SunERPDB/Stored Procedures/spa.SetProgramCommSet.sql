SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProgramCommSet]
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

    DECLARE @sThisTableName VARCHAR(50) = 'SetProgramCommSet', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sBatchGuid VARCHAR(30);

			
			  
    DECLARE @vDataSet_SetProgramCommSet TABLE
    (
        RowNum              BIGINT,
        RowID               BIGINT,    
		CrtTimestamp        DATETIME2(7),
		CommRate            NUMERIC(12,6),
		RewardsRate         NUMERIC(12,6),
		ProgramDtlRID        BIGINT,
		RangeStart          INT,
		RangeEnd            INT,
		UpdBy               BIGINT,
		UpdDT               DATETIME2(7),
		RecordState         VARCHAR(1)
    );
	

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetProgramCommSet 
    (
        RowNum,
        RowID,    
		CrtTimestamp,
		CommRate,
		RewardsRate,
		ProgramDtlRID,
		RangeStart,
		RangeEnd,
		UpdBy,
		UpdDT,
		RecordState
    )   
    SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
			RowID,    
			CrtTimestamp,
			CommRate,
			RewardsRate,
			ProgramDtlRID,
			RangeStart,
			RangeEnd,
			UpdBy,
			UpdDT,
			RecordState
    FROM OPENJSON(@pJSON)
        WITH
        (
        RowNum              BIGINT,
        RowID               BIGINT,    
		CrtTimestamp        DATETIME2(7),
		CommRate            NUMERIC(12,6),
		RewardsRate         NUMERIC(12,6),
		ProgramDtlRID        BIGINT,
		RangeStart          INT,
		RangeEnd            INT,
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
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM  @vDataSet_SetProgramCommSet))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM  @vDataSet_SetProgramCommSet 
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN
	

				SELECT @sRowID = RowID
                FROM  @vDataSet_SetProgramCommSet 
                WHERE RowNum = @sLoopStart

				IF(ISNULL(@sRowID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;      

						UPDATE  @vDataSet_SetProgramCommSet 
                        SET RowID = @sRowID
                        WHERE RowNum = @sLoopStart
					                     
				END				

                INSERT INTO dbo.ProgramCommSet
                (
					    RowID,    
						CrtTimestamp,
						CommRate,
						RewardsRate,
						ProgramDtlRID,
						RangeStart,
						RangeEnd,
						UpdBy,
						UpdDT
                )            
             SELECT @sRowID,    
					@sNow,
					CommRate,
				    RewardsRate,
				    ProgramDtlRID,
				    RangeStart,
				    RangeEnd,
					UpdBy,
					@sNow
                FROM @vDataSet_SetProgramCommSet
                WHERE RowNum = @sLoopStart;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetProgramCommSet
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN
			

                UPDATE pcs
                SET pcs.CommRate=tmp.CommRate,
				    pcs.RewardsRate=tmp.RewardsRate,
					--pcs.ProgramDtlRID=tmp.ProgramDtlRID,
					pcs.RangeStart=tmp.RangeStart,
					pcs.RangeEnd=tmp.RangeEnd,
					pcs.UpdBy=tmp.UpdBy,
					pcs.UpdDt=@sNow
                FROM dbo.ProgramCommSet      AS pcs
                INNER JOIN @vDataSet_SetProgramCommSet AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pcs.RowID = tmp.RowID;
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetProgramCommSet
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN

                DELETE pcs
                FROM dbo.ProgramCommSet               AS pcs
                INNER JOIN @vDataSet_SetProgramCommSet  AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pcs.RowID = tmp.RowID;
            END;

            SET @sLoopStart = @sLoopStart + 1;

        END;

	     -- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetProgramCommSet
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
