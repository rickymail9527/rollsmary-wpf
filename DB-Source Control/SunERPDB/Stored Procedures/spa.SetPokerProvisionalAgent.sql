SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerProvisionalAgent]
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

    DECLARE @sThisTableName VARCHAR(50) = 'PokerProvisionalAgent', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sBatchGuid VARCHAR(30);

		
    DECLARE @vDataSet_SetPokerProvisionalAgent  TABLE
    (
        RowNum      BIGINT,
		[RowID] [bigint] ,
		[AgentCodeIn] [varchar] (14),
		[PokerBetLimitRID] [bigint] ,
		[ProvisionalDate] [date] ,
		[PokerGameType] [varchar] (20) ,
		[RecStatus] [char] (1),
		[UpdBy] [bigint],
		[UpdDT]  datetime2(7),
		[CrtBy] [bigint],
		[CrtTimestamp] datetime2(7),
		RecordState VARCHAR(1)
    );
	

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetPokerProvisionalAgent
    (
        RowNum,
        RowID,
        AgentCodeIn,
        PokerBetLimitRID,
        ProvisionalDate,
        PokerGameType,
        RecStatus,  
		UpdBy,
        UpdDT,
        CrtBy,
        CrtTimestamp,
        RecordState
    )  
    SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@RowID', 'BIGINT')) AS RowNum,   
		   T.tmp.value('@RowID', 'BIGINT')                    AS RowID,    
		   T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')         AS AgentCodeIn,      
    	   T.tmp.value('@PokerBetLimitRID', 'BIGINT')         AS PokerBetLimitRID,    
		   T.tmp.value('@ProvisionalDate', 'Date')			  AS ProvisionalDate,      
		   T.tmp.value('@PokerGameType', 'varchar(20)')       AS PokerGameType,    
		   T.tmp.value('@RecStatus', 'char(1)')				  AS RecStatus,      
		   T.tmp.value('@UpdBy', 'BIGINT')					  AS UpdBy,
		   T.tmp.value('@UpdDT', 'datetime2(7)')			  AS UpdDT,
		   T.tmp.value('@CrtBy', 'BIGINT')				      AS CrtBy,
		   T.tmp.value('@CrtTimestamp', 'datetime2(7)')		  AS CrtTimestamp,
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
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerProvisionalAgent))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerProvisionalAgent
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN
	

				SELECT @sRowID = RowID
                FROM @vDataSet_SetPokerProvisionalAgent
                WHERE RowNum = @sLoopStart

				IF(ISNULL(@sRowID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;                           
				END				

                INSERT INTO dbo.PokerProvisionalAgent
                (
                    RowID,
                    AgentCodeIn,
                    PokerBetLimitRID,
                    ProvisionalDate,
                    PokerGameType,
                    RecStatus,
                    UpdBy,
                    UpdDT,
                    CrtBy,
                    CrtTimestamp
                )
                             
              SELECT @sRowID,
                     AgentCodeIn,
                     PokerBetLimitRID,
                     ProvisionalDate,
                     PokerGameType,
                     RecStatus,
                     UpdBy,
                     UpdDT,
                     CrtBy,
                     CrtTimestamp  
                FROM @vDataSet_SetPokerProvisionalAgent
                WHERE RowNum = @sLoopStart;

                UPDATE @vDataSet_SetPokerProvisionalAgent
                SET RowID = @sRowID
                WHERE RowNum = @sLoopStart;
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerProvisionalAgent
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN

                UPDATE ppa	
                SET ppa.AgentCodeIn=ISNULL(tmp.AgentCodeIn,ppa.AgentCodeIn),
					ppa.PokerBetLimitRID=ISNULL(tmp.PokerBetLimitRID,ppa.PokerBetLimitRID),
					ppa.ProvisionalDate=ISNULL(tmp.ProvisionalDate,ppa.ProvisionalDate),
					ppa.PokerGameType=ISNULL(tmp.PokerGameType,ppa.PokerGameType),
					ppa.RecStatus=ISNULL(tmp.RecStatus,ppa.RecStatus),
					ppa.UpdBy=tmp.UpdBy,
					ppa.UpdDT=tmp.UpdDT
                FROM dbo.PokerProvisionalAgent                AS ppa
                INNER JOIN @vDataSet_SetPokerProvisionalAgent AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND ppa.RowID = tmp.RowID;

            END;
          
	 ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerProvisionalAgent
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN

                UPDATE ppa
                SET ppa.RecStatus = 'T',
                    ppa.UpdBy = tmp.UpdBy,
                    ppa.UpdDT = tmp.UpdDT
                FROM dbo.PokerProvisionalAgent                AS ppa
                INNER JOIN @vDataSet_SetPokerProvisionalAgent AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND ppa.RowID = tmp.RowID;
            END;
				  

            SET @sLoopStart = @sLoopStart + 1;

        END;

        -- Return RowID affected
    /*   SELECT
           	RowID = RowID
		--	AgentCodeIn = AgentCodeIn,
		--	RecordState =RecordState
             FROM
             	@@vDataSet_SetPokerProvisionalAgent*/
				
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
