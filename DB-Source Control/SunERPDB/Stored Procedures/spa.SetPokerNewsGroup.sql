SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerNewsGroup]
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

	--SELECT PokerNewsRID,
 --          [Group] FROM PokerNewsGroup

    DECLARE @sThisTableName VARCHAR(50) = 'PokerNewsGroup', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sBatchGuid VARCHAR(30);

			

    DECLARE @vDataSet_SetPokerNewsGroup  TABLE
    (
        RowNum      BIGINT,
        PokerNewsRID       BIGINT,    
		[Group] VARCHAR(20), 
		RecordState VARCHAR(1)
    );
	

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetPokerNewsGroup
    (
        RowNum,
        PokerNewsRID,
		[Group],
		RecordState
    )   
    SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@PokerNewsRID', 'BIGINT')) AS RowNum,   
		   T.tmp.value('@PokerNewsRID', 'BIGINT')                    AS PokerNewsRID,    
		   T.tmp.value('@Group', 'VARCHAR(20)')                    AS [GROUP],    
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
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerNewsGroup))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerNewsGroup
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN
	
				

                INSERT INTO dbo.PokerNewsGroup
                (
                  PokerNewsRID,
				  [Group]      
                )            
              SELECT PokerNewsRID,
                     [Group]                   
                FROM @vDataSet_SetPokerNewsGroup
                WHERE RowNum = @sLoopStart;

            
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerNewsGroup
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN
			    UPDATE png SET png.PokerNewsRID=tmp.PokerNewsRID,
							   png.[Group]=tmp.[Group]
 				FROM dbo.PokerNewsGroup png
				INNER JOIN @vDataSet_SetPokerNewsGroup tmp ON png.PokerNewsRID=tmp.PokerNewsRID AND png.[Group]=tmp.[Group]
				WHERE 1=0
			/*
                UPDATE pn	
                SET pn.PokerTranRID=tmp.PokerTranRID,
					pn.EffectDT=tmp.EffectDT,
					pn.ExpireDT=tmp.EffectDT,
					pn.PrivacyView=tmp.PrivacyView,
					pn.PrivacyViewData=tmp.PrivacyViewData,
					pn.NewsDT=tmp.NewsDT,
					pn.IsPinTop=tmp.IsPinTop,
					pn.RecStatus=tmp.RecStatus,
					pn.UpdBy=tmp.UpdBy,
					pn.UpdDT=tmp.UpdDT
                FROM dbo.PokerNews                AS pn
                INNER JOIN @vDataSet_SetPokerNews AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;
					   */
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerNewsGroup
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN

                UPDATE png SET png.PokerNewsRID=tmp.PokerNewsRID,
							   png.[Group]=tmp.[Group]
 				FROM dbo.PokerNewsGroup png
				INNER JOIN @vDataSet_SetPokerNewsGroup tmp ON png.PokerNewsRID=tmp.PokerNewsRID AND png.[Group]=tmp.[Group]
				WHERE 1=0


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
