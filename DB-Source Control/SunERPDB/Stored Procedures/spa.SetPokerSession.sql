SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerSession]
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

    DECLARE @sThisTableName VARCHAR(50) = 'PokerSession', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sBatchGuid VARCHAR(30);

			



    DECLARE @vDataSet_SetPokerSession  TABLE
    (
			RowNum      BIGINT,
			RowID BIGINT,
			AgentCodein VARCHAR(14),
			AppName VARCHAR(24),
            ExtToken VARCHAR(500),
            IpAddr VARCHAR(100),
			UserType VARCHAR(10),
            RecStatus VARCHAR(1),
            UpdBy BIGINT,
            UpdDT DATETIME2(7),
            VoidBy BIGINT,
            VoidDT DATETIME2(7),
			UsrRID BIGINT,
			RecordState VARCHAR(1)
    );
	

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetPokerSession
    (
        RowNum,
        RowID,
        AgentCodein,
        AppName,
        ExtToken,
        IpAddr,
		UserType,
        RecStatus,
        UpdBy,
        UpdDT,
        VoidBy,
        VoidDT,
		UsrRID,
        RecordState
    )   
    SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@RowID', 'BIGINT')) AS RowNum,   		
		   T.tmp.value('@RowID', 'bigint')				  AS RowID,      
           T.tmp.value('@AgentCodein', 'VARCHAR(14)')		  AS AgentCodein,
		   T.tmp.value('@AppName', 'VARCHAR(24)')			  AS AppName,
		   T.tmp.value('@ExtToken', 'VARCHAR(500)')			  AS ExtToken,
		   T.tmp.value('@IpAddr', 'VARCHAR(100)')			  AS IpAddr,
		    T.tmp.value('@UserType', 'VARCHAR(100)')		  AS UserType,		   
		   T.tmp.value('@RecStatus', 'VARCHAR(1)')			  AS RecStatus,
		   T.tmp.value('@UpdBy', 'bigint')					  AS UpdBy,
		   T.tmp.value('@UpdDT', 'datetime2(7)')			  AS UpdDT,
		   T.tmp.value('@VoidBy', 'bigint')					  AS VoidBy,
		   T.tmp.value('@VoidDT', 'datetime2(7)')			  AS VoidDT,
		   T.tmp.value('@UsrRID', 'bigint')				  AS UsrRID,		   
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
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerSession))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerSession
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN
	
			SELECT @sRowID = RowID
                FROM @vDataSet_SetPokerSession
                WHERE RowNum = @sLoopStart

				IF(ISNULL(@sRowID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;                           
				END				
			  
			  
			  INSERT INTO dbo.PokerSession
			  (
			      RowID,
			      AgentCodein,
			      AppName,
			      ExtToken,
			      IpAddr,
				  UserType,
			      RecStatus,
			      UpdBy,
			      UpdDT,
			      VoidBy,
			      VoidDT,
				  UsrRID
			  )
			
              SELECT @sRowID,
                     AgentCodein,
                     AppName,
                     ExtToken,
                     IpAddr,
					 UserType,
                     RecStatus,
                     UpdBy,
                     UpdDT,
                     NULL as VoidBy,
                     NULL AS VoidDT,
					 ISNULL(UsrRID,0)
                FROM @vDataSet_SetPokerSession
                WHERE RowNum = @sLoopStart;
				                
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerSession
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN
			

                UPDATE ps	
                SET ps.AgentCodein= tmp.AgentCodein,
                    ps.AppName=tmp.AppName,
                    ps.ExtToken=tmp.ExtToken,
                    ps.IpAddr=tmp.IpAddr,
					ps.UserType=TMP.UserType,
                    ps.RecStatus=tmp.RecStatus,
                    ps.UpdBy=tmp.UpdBy,
                    ps.UpdDT=tmp.UpdDT,
					ps.UsrRID=ISNULL(tmp.UsrRID,0)
			 	    --     pa.VoidBy=tmp.VoidBy,
				    --     pa.VoidDT=tmp.VoidDT
                FROM dbo.PokerSession                AS ps
                INNER JOIN @vDataSet_SetPokerSession AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND ps.RowID = tmp.RowID;

            END;
        
	 ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerSession
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN

                UPDATE ps
                SET ps.RecStatus = 'T',
                    ps.UpdBy = tmp.UpdBy,
                    ps.UpdDT = tmp.UpdDT,
					ps.VoidBy=tmp.VoidBy,
					ps.VoidDT=tmp.VoidDT
                FROM dbo.PokerSession                AS ps
                INNER JOIN @vDataSet_SetPokerSession AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND ps.RowID = tmp.RowID;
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
