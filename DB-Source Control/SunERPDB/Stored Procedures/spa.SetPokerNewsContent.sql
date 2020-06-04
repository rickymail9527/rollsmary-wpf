SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerNewsContent]
    @pXML        XML,
    @pMainCompNo INT,
    @pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT,
	@pRowID			BIGINT OUTPUT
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

    DECLARE @sThisTableName VARCHAR(50) = 'PokerNewsContent', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sBatchGuid VARCHAR(30);

			


    DECLARE @vDataSet_SetPokerNewsContent  TABLE
    (
        RowNum       BIGINT,
        RowID        BIGINT,    
		PokerNewsRID BIGINT, 
        Lang	     VARCHAR(10),
		Title	     NVARCHAR(200),
		Subtitle    NVARCHAR(200),
		Details		 NVARCHAR(MAX),
        IsDefault	 CHAR(1),
        RecStatus	 CHAR(1),
        UpdBy		 BIGINT,
        UpdDT        DATETIME2(7),       
        CrtBy		 BIGINT,
        CrtTimestamp DATETIME2(7),
		RecordState VARCHAR(1)
    );
	

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetPokerNewsContent
    (
        RowNum,
        RowID,
        PokerNewsRID,
        Lang,
        Title,
		Subtitle,
        Details,
        IsDefault,
        RecStatus,
        UpdBy,
        UpdDT,
        CrtBy,
        CrtTimestamp,
        RecordState
    )   
    SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@RowID', 'BIGINT')) AS RowNum,   
		   T.tmp.value('@RowID', 'BIGINT')                    AS RowID,    
		   T.tmp.value('@PokerNewsRID', 'BIGINT')             AS PokerNewsRID,      
           T.tmp.value('@Lang', 'VARCHAR(10)')                AS Lang,
		   T.tmp.value('@Title', 'NVARCHAR(200)')              AS Title,
		   T.tmp.value('@Subtitle', 'NVARCHAR(200)')              AS Subtitle,
		   T.tmp.value('@Details', 'NVARCHAR(MAX)')           AS Details,
		   T.tmp.value('@IsDefault', 'CHAR(1)')				  AS IsDefault,
		   T.tmp.value('@RecStatus', 'CHAR(1)')             AS RecStatus,		
		   T.tmp.value('@UpdBy', 'BIGINT')					  AS UpdBy,      
           T.tmp.value('@UpdDT', 'DATETIME2(7)')			  AS UpdDT,
		   T.tmp.value('@CrtBy', 'BIGINT')				      AS CrtBy,      
		   T.tmp.value('@CrtTimestamp', 'DATETIME2(7)')		  AS CrtTimestamp,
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
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerNewsContent))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerNewsContent
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN
	

				SELECT @sRowID = RowID
                FROM @vDataSet_SetPokerNewsContent
                WHERE RowNum = @sLoopStart

				IF(ISNULL(@sRowID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT; 

						UPDATE @vDataSet_SetPokerNewsContent
                        SET RowID = @sRowID
                        WHERE RowNum = @sLoopStart
					                          
				END				

                INSERT INTO dbo.PokerNewsContent
                (
                    RowID,
                    PokerNewsRID,
                    Lang,
                    Title,
                    Subtitle,
                    Details,
                    IsDefault,
                    RecStatus,
                    UpdBy,
                    UpdDT,
                    CrtBy,
                    CrtTimestamp
                )
             
              SELECT @sRowID,
                    PokerNewsRID,
                    Lang,
                    Title,
					Subtitle,
                    Details,				
                    IsDefault,
                    RecStatus,
                    UpdBy,
                    UpdDT,
                    CrtBy,
                    CrtTimestamp
                FROM @vDataSet_SetPokerNewsContent
                WHERE RowNum = @sLoopStart;

                UPDATE @vDataSet_SetPokerNewsContent
                SET RowID = @sRowID
                WHERE RowNum = @sLoopStart;
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerNewsContent
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN
						

                UPDATE pn	
                SET pn.PokerNewsRID=tmp.PokerNewsRID,
					pn.Lang=tmp.Lang,
					pn.Title=tmp.Title,
					pn.Subtitle=tmp.Subtitle,
					pn.Details=tmp.Details,
					pn.IsDefault=tmp.IsDefault,
					pn.RecStatus=tmp.RecStatus,
					pn.UpdBy=tmp.UpdBy,
					pn.UpdDT=tmp.UpdDT
                FROM dbo.PokerNewsContent                AS pn
                INNER JOIN @vDataSet_SetPokerNewsContent AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerNewsContent
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN

                UPDATE pn
                SET pn.RecStatus = 'T',
                    pn.UpdBy = tmp.UpdBy,
                    pn.UpdDT = tmp.UpdDT
                FROM dbo.PokerNewsContent                AS pn
                INNER JOIN @vDataSet_SetPokerNewsContent AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;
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

		SELECT @pRowID = RowID FROM @vDataSet_SetPokerNewsContent
				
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
