SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetPokerContact]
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

    DECLARE @sThisTableName VARCHAR(50) = 'PokerContact', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sBatchGuid VARCHAR(30);

				

    DECLARE @vDataSet_SetPokerContact  TABLE
    (
         RowNum      BIGINT,
         RowID  BIGINT,
         OwnerAgentCodeIn VARCHAR(14),
         AgentCodeIn VARCHAR(14),
         ChatID VARCHAR(64),
         RecStatus CHAR(1),
         UpdBy BIGINT,
         UpdDT DATETIME2(7),
         CrtBy BIGINT,
         CrtTimestamp DATETIME2(7),
		 RecordState VARCHAR(1)
    );
	

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetPokerContact
    (
        RowNum,    
        RowID,
        OwnerAgentCodeIn,
        AgentCodeIn,
        ChatID,
        RecStatus,
        UpdBy,
        UpdDT,
        CrtBy,
        CrtTimestamp,
		RecordState
    )  
    SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@RowID', 'bigint')) AS RowNum,   		
		   T.tmp.value('@RowID', 'bigint')         AS AgentCodeIn,      
           T.tmp.value('@OwnerAgentCodeIn', 'varchar(14)')	  AS PokerNickName,
		   T.tmp.value('@AgentCodeIn', 'varchar(14)')		  AS IsActivatePoker,
		   T.tmp.value('@ChatID', 'varchar(64)')			  AS IsInsurePoker,
		   T.tmp.value('@RecStatus', 'varchar(1)')			  AS IsPokerMNotic,	
		   T.tmp.value('@UpdBy', 'bigint')					  AS UpdBy,
		   T.tmp.value('@UpdDT', 'datetime2(7)')			  AS UpdDT,
		   T.tmp.value('@CrtBy', 'bigint')					  AS CrtBy,
		   T.tmp.value('@CrtTimestamp', 'datetime2(7)')			  AS CrtTimestamp,
		   T.tmp.value('@RecordState', 'VARCHAR(1)')		  AS RecordState
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp);



    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerContact))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerContact
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN

				SELECT @sRowID = RowID
                FROM @vDataSet_SetPokerContact
                WHERE RowNum = @sLoopStart

				IF(ISNULL(@sRowID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;                           
				END				
					
					INSERT INTO dbo.PokerContact
					(
						RowID,
						OwnerAgentCodeIn,
						AgentCodeIn,
						ChatID,
						RecStatus,
						UpdBy,
						UpdDT,
						CrtBy,
						CrtTimestamp
					)
					SELECT  @sRowID,
							dsspc.OwnerAgentCodeIn,
							dsspc.AgentCodeIn,
							dsspc.ChatID,
							dsspc.RecStatus,
							dsspc.UpdBy,
							dsspc.UpdDT,
							dsspc.CrtBy,
							dsspc.CrtTimestamp						
                FROM @vDataSet_SetPokerContact dsspc
                WHERE dsspc.RowNum = @sLoopStart;
				                
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerContact
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN
			

                UPDATE pc	
                SET pc.RowID=tmp.RowID,
                    pc.OwnerAgentCodeIn=tmp.OwnerAgentCodeIn,
                    pc.AgentCodeIn=tmp.AgentCodeIn,
                    pc.ChatID=tmp.ChatID,
                    pc.RecStatus=tmp.RecStatus,                   
                    pc.UpdBy=tmp.UpdBy,
                    pc.UpdDt=tmp.UpdDT,
					pc.CrtBy=tmp.CrtBy,
					pc.CrtTimestamp=tmp.CrtTimestamp
                FROM dbo.PokerContact                AS pc
                INNER JOIN @vDataSet_SetPokerContact AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pc.RowID = tmp.RowID;

            END;
          
	 ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerContact
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN

          
               
                UPDATE pc	
                SET 
                    pc.RecStatus='T',                   
                    pc.UpdBy=tmp.UpdBy,
                    pc.UpdDt=tmp.UpdDT				
                FROM dbo.PokerContact                AS pc
                INNER JOIN @vDataSet_SetPokerContact AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pc.RowID = tmp.RowID;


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
