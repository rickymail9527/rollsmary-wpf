SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerUser]
    @pXML        XML,
    @pMainCompNo INT,
    @pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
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

    DECLARE @sThisTableName VARCHAR(50) = 'PokerUser', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sBatchGuid VARCHAR(30);

	
    DECLARE @vDataSet_SetPokerUser  TABLE
    (
        RowNum   BIGINT,
		UsrRID   BIGINT,
        NickName NVARCHAR(50),
        PreferLang VARCHAR(50),
        RecStatus CHAR(1),
		RecordState VARCHAR(1)
    );
	

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';



    INSERT INTO @vDataSet_SetPokerUser
    (
        RowNum,
        UsrRID,
        NickName,
        PreferLang,
        RecStatus,
        RecordState
    )   
    SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@UsrRID', 'bigint')) AS RowNum, 
	  	   T.tmp.value('@UsrRID', 'bigint')                  AS UsrRID, 
		   T.tmp.value('@NickName', 'nvarchar(50)')          AS NickName,       
           T.tmp.value('@PreferLang', 'varchar(50)')	     AS PreferLang,
		   T.tmp.value('@RecStatus', 'char(1)')		         AS RecStatus,		 
		   T.tmp.value('@RecordState', 'VARCHAR(1)')		 AS RecordState
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
    WHERE T.tmp.value('@UsrRID', 'bigint') IS NOT NULL;



    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerUser))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerUser
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN

				INSERT INTO dbo.PokerUser
				(
				    UsrRID,
				    NickName,
				    PreferLang,
				    RecStatus
				)
				SELECT vdspu.UsrRID,
					   vdspu.NickName,
					   vdspu.PreferLang,
					   vdspu.RecStatus
				FROM  @vDataSet_SetPokerUser vdspu
				 WHERE RowNum=@sLoopStart
                
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerUser
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN		


              UPDATE pu SET pu.NickName=vdspu.NickName,
							pu.PreferLang=vdspu.PreferLang
			  FROM @vDataSet_SetPokerUser vdspu 
			  INNER JOIN PokerUser pu ON pu.UsrRID=vdspu.UsrRID



            END;
          /*
	 ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerLevel
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN

                UPDATE pl
                SET pl.RecStatus = 'T',
                    pl.UpdBy = tmp.UpdBy,
                    pl.UpdDT = tmp.UpdDT
                FROM dbo.PokerNews                AS pl
                INNER JOIN @vDataSet_SetPokerLevel AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;
            END;
				  */ 

            SET @sLoopStart = @sLoopStart + 1;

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
