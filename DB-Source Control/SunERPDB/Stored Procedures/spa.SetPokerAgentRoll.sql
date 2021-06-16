SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[setPokerAgentRoll]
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

    DECLARE @sThisTableName VARCHAR(50) = 'PokerAgentRoll', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sBatchGuid VARCHAR(30),
		    @sCompNo INT,
			@sAgentCodeIn VARCHAR(14),
			@sCardCode NVARCHAR(5)

	DECLARE @pGetPokerCardCodeRtn TABLE
		(
			CardCode VARCHAR(10),
			IsNewCode  VARCHAR(1)	
		)

    DECLARE @vDataSet_SetPokerAgentRoll  TABLE
    (
        RowNum            BIGINT ,
        RowID             BIGINT,     
        AgentCodeIn       VARCHAR(14),
		AuthAgentCodeIn   VARCHAR(14),
		CompNo			  INT,
		CageCodeIn		  VARCHAR(14),
		CurrCode		  VARCHAR(3),
		ChipCode		  VARCHAR(10),
		FxRate			  NUMERIC(12,6),
        CapitalAmt        NUMERIC(18, 4),
        ChipAmt           NUMERIC(18, 4),
        TableChipAmt      NUMERIC(18, 4),
        WinLossAmt        NUMERIC(18, 4),
        StartDT           DATETIME2(7),
        EndDT             DATETIME2(7),
		SysRemark         NVARCHAR(200),
		SMSRemark         NVARCHAR(200),
        RecStatus         CHAR(1),
        RecStage          VARCHAR(10),
        CompCommRate      NUMERIC(18, 4),
        AgentCommRate     NUMERIC(18, 4),
        IsOwner           CHAR(1),
        CrtBy             BIGINT,
        CrtTimestamp      DATETIME2(7),
        UpdBy             BIGINT,
        UpdDT             DATETIME2(7),
		RollingCentreBatchGuid VARCHAR(30),
        RollingCentreRefNo     VARCHAR(30),
		HasSendSMS		  CHAR(1),
		CardCode          NVARCHAR(5),
        RecordState       VARCHAR(1)
    );
	

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetPokerAgentRoll
    (	RowNum,
        RowID,      
        AgentCodeIn,
		AuthAgentCodeIn,
		CompNo,
		CageCodeIn,
		CurrCode,
		ChipCode,
		FxRate,
        CapitalAmt,
        ChipAmt,
        TableChipAmt,
        WinLossAmt,
        StartDT,
        EndDT,
		SysRemark,
		SMSRemark,
        RecStatus,
        RecStage,
        CompCommRate,
        AgentCommRate,
        IsOwner,
        CrtBy,
        CrtTimestamp,
        UpdBy,
        UpdDT,
		RollingCentreBatchGuid,
		RollingCentreRefNo,
		HasSendSMS,
		CardCode,
        RecordState
    )
    SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@RowID', 'BIGINT')) AS RowNum,   
		   T.tmp.value('@RowID', 'BIGINT')                  AS RowID,      
           T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')       AS AgentCodeIn,
		   T.tmp.value('@AuthAgentCodeIn', 'VARCHAR(14)')   AS AuthAgentCodeIn,
		   T.tmp.value('@CompNo', 'int')   AS CompNo,
		   T.tmp.value('@CageCodeIn', 'VARCHAR(14)')   AS CageCodeIn,
		   T.tmp.value('@CurrCode', 'VARCHAR(3)')       AS CurrCode,
		   T.tmp.value('@ChipCode', 'VARCHAR(10)')   AS ChipCode,
           T.tmp.value('@FxRate', 'NUMERIC(12, 6)')     AS FxRate,
           T.tmp.value('@CapitalAmt', 'NUMERIC(18, 4)')     AS CapitalAmt,
           T.tmp.value('@ChipAmt', 'NUMERIC(18, 4)')        AS ChipAmt,
           T.tmp.value('@TableChipAmt', 'NUMERIC(18, 4)')   AS TableChipAmt,
           T.tmp.value('@WinLossAmt', 'NUMERIC(18, 4)')     AS WinLossAmt,
           T.tmp.value('@StartDT', 'DATETIME2(7)')          AS StartDT,
           T.tmp.value('@EndDT', 'DATETIME2(7)')            AS EndDT,
		   T.tmp.value('@SysRemark', 'NVARCHAR(200)')       AS SysRemark,
		   T.tmp.value('@SMSRemark', 'NVARCHAR(200)')       AS SMSRemark,
           T.tmp.value('@RecStatus', 'CHAR(1)')             AS RecStatus,
           T.tmp.value('@RecStage', 'VARCHAR(10)')          AS RecStage,
           T.tmp.value('@CompCommRate', 'NUMERIC(18, 4)')   AS CompCommRate,
           T.tmp.value('@AgentCommRate', 'NUMERIC(18, 4)')  AS AgentCommRate,
           T.tmp.value('@IsOwner', 'CHAR(1)')               AS IsOwner,
           T.tmp.value('@CrtBy', 'BIGINT')                  AS CrtBy,
           T.tmp.value('@CrtTimestamp', 'DATETIME2(7)')     AS CrtTimestamp,
           T.tmp.value('@UpdBy', 'BIGINT')                  AS UpdBy,
           T.tmp.value('@UpdDT', 'DATETIME2(7)')            AS UpdDT,
		   T.tmp.value('@RollingCentreBatchGuid', 'VARCHAR(30)')            AS RollingCentreBatchGuid,
		   T.tmp.value('@RollingCentreRefNo', 'VARCHAR(30)')            AS RollingCentreRefNo,
		   T.tmp.value('@HasSendSMS', 'CHAR(1)')            AS HasSendSMS,
		   T.tmp.value('@CardCode', 'NVARCHAR(5)')              AS CardCode,		   
           T.tmp.value('@RecordState', 'VARCHAR(1)')        AS RecordState
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;



    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerAgentRoll))
        BEGIN

			IF  ISNULL((SELECT CardCode FROM @vDataSet_SetPokerAgentRoll dspar WHERE RowNum=@sLoopStart),'')='' BEGIN			                                                                                                   


				SET @sCompNo=(SELECT CompNo  FROM @vDataSet_SetPokerAgentRoll  WHERE RowNum=@sLoopStart)
				SET @sAgentCodeIn=(SELECT AgentCodeIn  FROM @vDataSet_SetPokerAgentRoll  WHERE RowNum=@sLoopStart)
		
			
				DELETE FROM @pGetPokerCardCodeRtn

				INSERT INTO @pGetPokerCardCodeRtn
				EXEC spq.GetPokerCardCode @pCompNo = @sCompNo,             -- int
										  @pAgentCodeIn = @sAgentCodeIn,       -- varchar(14)
										  @pUsingCardCodeXML = NULL -- xml


				 SET @sCardCode=(SELECT CardCode FROM @pGetPokerCardCodeRtn)

				 UPDATE dspar SET dspar.CardCode = @sCardCode
				 FROM @vDataSet_SetPokerAgentRoll dspar
				 WHERE RowNum=@sLoopStart AND dspar.RecordState = 'I'
			
			 
			 END



            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerAgentRoll
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN
		--	SELECT * FROM @vDataSet_SetPokerAgentRoll WHERE RowNum = @sLoopStart 
				IF EXISTS (SELECT 1 FROM @vDataSet_SetPokerAgentRoll AS d 
				INNER JOIN dbo.PokerAgentRoll AS par 
				ON par.AgentCodeIn = d.AgentCodeIn AND par.CompNo = d.CompNo AND par.CardCode=D.CardCode 
				WHERE par.RecStatus = 'A'  AND d.RowNum = @sLoopStart  )
				BEGIN
					SET @pErrCode = 999;
					SET @pErrMsg = N'已有記錄';
				    RAISERROR(@pErrMsg, 16, 1);
				END

				SELECT @sRowID = RowID
                FROM @vDataSet_SetPokerAgentRoll
                WHERE RowNum = @sLoopStart

				IF(ISNULL(@sRowID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;                           
				END				

                INSERT INTO dbo.PokerAgentRoll
                (
                    RowID,               
                    AgentCodeIn,
					AuthAgentCodeIn,
					CompNo,
					CageCodeIn,
					CurrCode,
					ChipCode,
					FxRate,
                    CapitalAmt,
                    ChipAmt,
                    TableChipAmt,
                    WinLossAmt,
                    StartDT,
                    EndDT,
					SysRemark,
					SMSRemark,
                    RecStatus,
                    RecStage,
                    CompCommRate,
                    AgentCommRate,
                    IsOwner,
                    CrtBy,
                    CrtTimestamp,
                    UpdBy,
                    UpdDT,
					RollingCentreBatchGuid,
					RollingCentreRefNo,
					HasSendSMS,
					CardCode
                )
                SELECT @sRowID,                    
                       AgentCodeIn,
					   AuthAgentCodeIn,
					   CompNo,
					   CageCodeIn,
					   CurrCode,
					   ChipCode,
					   FxRate,
                       ISNULL( CapitalAmt,0),
                       ISNULL(ChipAmt,0),
                       ISNULL(TableChipAmt,0),
                       ISNULL(WinLossAmt,0),
                       StartDT,
                       EndDT,
					   ISNULL(SysRemark,''),
					   ISNULL(SMSRemark,''),
                       RecStatus,
                       RecStage,
                       isnull(CompCommRate,0),
                       isnull(AgentCommRate,0), 
                       ISNULL(IsOwner,'N'),
                       CrtBy,
                       @sNow            AS CrtTimestamp,
                       UpdBy,
                       @sNow            AS UpdDT,
					   ISNULL(RollingCentreBatchGuid, RollsMary.dbo.fnGetGuid(@pMainCompNo, 'PTA')),
					   ISNULL(RollingCentreRefNo, ''),
					   'N',
					   ISNULL(CardCode,'')
                FROM @vDataSet_SetPokerAgentRoll
                WHERE RowNum = @sLoopStart;

                UPDATE @vDataSet_SetPokerAgentRoll
                SET RowID = @sRowID
                WHERE RowNum = @sLoopStart;
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerAgentRoll
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN

                UPDATE pn
                SET pn.AgentCodeIn = ISNULL(tmp.AgentCodeIn,0),
					pn.AuthAgentCodeIn = tmp.AuthAgentCodeIn,
					pn.CurrCode= tmp.CurrCode,
					pn.ChipCode= tmp.ChipCode,
					pn.FxRate= tmp.FxRate,
                    pn.CapitalAmt = ISNULL(tmp.CapitalAmt,0),
                    pn.ChipAmt =  ISNULL(tmp.ChipAmt,0), 
                    pn.TableChipAmt =  ISNULL(tmp.TableChipAmt,0),
                    pn.WinLossAmt = ISNULL(tmp.WinLossAmt,0),
                    pn.StartDT = tmp.StartDT,
                    pn.EndDT = tmp.EndDT,
					pn.SysRemark = ISNULL(tmp.SysRemark,''),
					pn.SMSRemark =ISNULL( tmp.SMSRemark,''),
                    pn.RecStatus = tmp.RecStatus,
                    pn.RecStage = tmp.RecStage,
                    pn.CompCommRate = ISNULL(tmp.CompCommRate,0),
                    pn.AgentCommRate =ISNULL( tmp.AgentCommRate,0),
                    pn.IsOwner = ISNULL(tmp.IsOwner,'N'),
                    pn.UpdBy = tmp.UpdBy,
                    pn.UpdDT = @sNow,
					pn.RollingCentreBatchGuid = IIF(pn.RollingCentreBatchGuid = '', ISNULL(tmp.RollingCentreBatchGuid, ''), pn.RollingCentreBatchGuid),
					pn.RollingCentreRefNo = IIF(pn.RollingCentreRefNo = '', ISNULL(tmp.RollingCentreRefNo, ''), pn.RollingCentreRefNo),
					pn.HasSendSMS= ISNULL(tmp.HasSendSMS,pn.HasSendSMS),
					pn.CardCode=ISNULL(tmp.CardCode,pn.CardCode)
                FROM dbo.PokerAgentRoll                AS pn
                INNER JOIN @vDataSet_SetPokerAgentRoll AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerAgentRoll
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN
                UPDATE pn
                SET pn.RecStatus = 'T',
                    pn.UpdBy = tmp.UpdBy,
                    pn.UpdDT = @sNow
                FROM dbo.PokerAgentRoll                AS pn
                INNER JOIN @vDataSet_SetPokerAgentRoll AS tmp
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
