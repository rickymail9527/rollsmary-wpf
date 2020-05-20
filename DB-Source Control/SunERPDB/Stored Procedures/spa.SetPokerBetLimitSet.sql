SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerBetLimitSet]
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

    DECLARE @sThisTableName VARCHAR(50) = 'PokerBetLimitSet', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sBatchGuid VARCHAR(30);
							

    DECLARE @vDataSet_SetPokerBetLimitSet  TABLE
    (
        RowNum   BIGINT,
	    [RowID] [bigint],
		[CompNo] [int],
		[CageCodeIn] [varchar] (14) ,
		[CurrCode] [varchar] (3) ,
		[BigBlind] [numeric] (18, 4),
		[SmallBlind] [numeric] (18, 4),
		[MinCapital] [numeric] (18, 4),
		[EffectDT]  DATETIME2(7),
		[RecStatus] [CHAR](1) ,
		[UpdBy] [bigint],
		[UpdDT]  DATETIME2(7),
		[CrtBy] [bigint],
		[CrtTimestamp] DATETIME2(7),
		RecordState VARCHAR(1)
    );
	

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';


    INSERT INTO @vDataSet_SetPokerBetLimitSet
    (
        RowNum,
        RowID,
        CompNo,
        CageCodeIn,
        CurrCode,
        BigBlind,
        SmallBlind,
        MinCapital,
        EffectDT,
        RecStatus,
        UpdBy,
        UpdDT,
        CrtBy,
        CrtTimestamp,
        RecordState
    )  
    SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@RowID', 'BIGINT')) AS RowNum,   
		   T.tmp.value('@RowID', 'BIGINT')                    AS RowID,    
		   T.tmp.value('@CompNo', 'INT')			  AS CompNo,      
           T.tmp.value('@CageCodeIn', 'VARCHAR(14)')				  AS CageCodeIn,
		   T.tmp.value('@CurrCode', 'VARCHAR(3)')					  AS CurrCode,
		   T.tmp.value('@BigBlind', 'numeric(18,4)')				  AS BigBlind,
		   T.tmp.value('@SmallBlind', 'numeric(18,4)')				  AS SmallBlind,
		   T.tmp.value('@MinCapital', 'numeric(18,4)')				  AS MinCapital,
		   T.tmp.value('@EffectDT', 'DATETIME2(7)')					  AS EffectDT,
		   T.tmp.value('@RecStatus', 'CHAR(1)')				  AS RecStatus, 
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
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerBetLimitSet))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerBetLimitSet
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN
	

				SELECT @sRowID = RowID
                FROM @vDataSet_SetPokerBetLimitSet
                WHERE RowNum = @sLoopStart

				IF(ISNULL(@sRowID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;                           
				END				

                INSERT INTO dbo.PokerBetLimitSet
                (
                    RowID,
                    CompNo,
                    CageCodeIn,
                    CurrCode,
                    BigBlind,
                    SmallBlind,
                    MinCapital,
                    EffectDT,
                    RecStatus,
                    UpdBy,
                    UpdDT,
                    CrtBy,
                    CrtTimestamp
                )          
                
             SELECT @sRowID,                     
                    CASE WHEN ISNULL(CompNo,0)=0 THEN mc.wCompNo ELSE  [@vDataSet_SetPokerBetLimitSet].CompNo END,
                    CageCodeIn,
                    CurrCode,
                    BigBlind,
                    SmallBlind,
                    MinCapital,
                    EffectDT,
                    RecStatus,
                    UpdBy,
                    UpdDT,
                    CrtBy,
                    CrtTimestamp               
                FROM @vDataSet_SetPokerBetLimitSet 
				INNER JOIN Rollsmary.dbo.mCage mc ON mc.wCageCodeIn=[@vDataSet_SetPokerBetLimitSet].CageCodeIn
                WHERE RowNum = @sLoopStart;

                UPDATE @vDataSet_SetPokerBetLimitSet
                SET RowID = @sRowID
                WHERE RowNum = @sLoopStart;
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerBetLimitSet
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN
			

                UPDATE pbls	
                SET pbls.CompNo=tmp.CompNo,
					pbls.CageCodeIn=tmp.CageCodeIn,
					pbls.CurrCode=tmp.CurrCode,
					pbls.BigBlind=tmp.BigBlind,
					pbls.SmallBlind=tmp.SmallBlind,
					pbls.MinCapital=tmp.MinCapital,
					pbls.EffectDT=tmp.EffectDT,
					pbls.RecStatus=tmp.RecStatus,
					pbls.UpdBy=tmp.UpdBy,
					pbls.UpdDT=tmp.UpdDT
                FROM dbo.PokerBetLimitSet                AS pbls
                INNER JOIN @vDataSet_SetPokerBetLimitSet AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pbls.RowID = tmp.RowID;

            END;
          
	 ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerBetLimitSet
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN

                UPDATE pbls
                SET pbls.RecStatus = 'T',
                    pbls.UpdBy = tmp.UpdBy,
                    pbls.UpdDT = tmp.UpdDT
                FROM dbo.PokerBetLimitSet                AS pbls
                INNER JOIN @vDataSet_SetPokerBetLimitSet AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pbls.RowID = tmp.RowID;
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
