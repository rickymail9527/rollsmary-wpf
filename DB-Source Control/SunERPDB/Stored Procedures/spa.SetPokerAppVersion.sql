SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create PROCEDURE [spa].[SetPokerAppVersion]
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

    DECLARE @sThisTableName VARCHAR(50) = 'PokerAppVersion', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sBatchGuid VARCHAR(30);

			


    DECLARE @vDataSet_SetPokerAppVersion  TABLE
    (
			RowNum      BIGINT,
			RowID BIGINT,	
			AppName VARCHAR(24),
            Version VARCHAR(24),
            DownloadPath VARCHAR(255),
            RecStatus VARCHAR(1),
            UpdBy BIGINT,
            UpdDT DATETIME2(7),
            CrtBy BIGINT,
            CrtTimestamp DATETIME2(7),
			RecordState VARCHAR(1)
    );
	

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetPokerAppVersion
    (
        RowNum,
        RowID,
        AppName,
        Version,
        DownloadPath,
        RecStatus,
        UpdBy,
        UpdDT,
        CrtBy,
        CrtTimestamp,
        RecordState
    )     
    SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@RowID', 'BIGINT')) AS RowNum,   		
		   T.tmp.value('@RowID', 'BIGINT')				  AS RowID,                
		   T.tmp.value('@AppName', 'VARCHAR(24)')			  AS AppName,
		   T.tmp.value('@Version', 'VARCHAR(24)')			  AS Version,
		   T.tmp.value('@DownloadPath', 'VARCHAR(255)')		  AS DownloadPath,
		   T.tmp.value('@RecStatus', 'VARCHAR(1)')			  AS RecStatus,
		   T.tmp.value('@UpdBy', 'bigint')					  AS UpdBy,
		   T.tmp.value('@UpdDT', 'datetime2(7)')			  AS UpdDT,
		   T.tmp.value('@CrtBy', 'bigint')					  AS CrtBy,
		   T.tmp.value('@CrtTimestamp', 'datetime2(7)')			  AS CrtTimestamp,
		   T.tmp.value('@RecordState', 'VARCHAR(1)')		  AS RecordState
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;
	
    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerAppVersion))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerAppVersion
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN
	
			SELECT @sRowID = RowID
                FROM @vDataSet_SetPokerAppVersion
                WHERE RowNum = @sLoopStart

				IF(ISNULL(@sRowID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;                           
				END				
			  
			  
			  INSERT INTO dbo.PokerAppVersion
			  (
			      RowID,
			      AppName,
			      Version,
			      DownloadPath,
			      RecStatus,
			      UpdBy,
			      UpdDT,
			      CrtBy,
			      CrtTimestamp
			  )
              SELECT @sRowID,                 
                    AppName,
                    Version,
                    DownloadPath,
                    RecStatus,
                    UpdBy,
                    UpdDT,
                    CrtBy,
                    CrtTimestamp
                FROM @vDataSet_SetPokerAppVersion
                WHERE RowNum = @sLoopStart;
				                
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerAppVersion
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN
			

                UPDATE pa	
                SET pa.AppName=tmp.AppName,
                    pa.Version=tmp.Version,
                    pa.DownloadPath=tmp.DownloadPath,
                    pa.RecStatus=tmp.RecStatus,
                    pa.UpdBy=tmp.UpdBy,
                    pa.UpdDT=tmp.UpdDT                   
                FROM dbo.PokerAppVersion                AS pa
                INNER JOIN @vDataSet_SetPokerAppVersion AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pa.RowID = tmp.RowID;

            END;
        
	 ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerAppVersion
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN

                UPDATE pa
                SET pa.RecStatus = 'T',
                    pa.UpdBy = tmp.UpdBy,
                    pa.UpdDT = tmp.UpdDT					
                FROM dbo.PokerAppVersion                AS pa
                INNER JOIN @vDataSet_SetPokerAppVersion AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pa.RowID = tmp.RowID;
            END;
				  

            SET @sLoopStart = @sLoopStart + 1;

        END;

        -- Return RowID affected
    /*   SELECT
           	RowID = RowID
		--	AgentCodeIn = AgentCodeIn,
		--	RecordState =RecordState
             FROM
             	@vDataSet_SetPokerAgentRoll*/
				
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
