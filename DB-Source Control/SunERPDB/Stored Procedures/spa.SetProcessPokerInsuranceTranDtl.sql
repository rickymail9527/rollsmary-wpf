SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPokerInsuranceTranDtl]
	@pPokerTranRID BIGINT=0,
	@pPokaiAppRID VARCHAR(36)='',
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
	/*
	DECLARE @dbml AS TABLE(
		RowID bigint
	)
	SELECT * FROM  @dbml
	RETURN 
	--*/

    DECLARE @sThisTableName VARCHAR(50) = 'PokerInsuranceTranDtl', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sPokerInsTranRID BIGINT,
			@sPokerInsuranceTranDtl XML,
			@sPokerInsuranceTran XML;
    
    DECLARE @vDataSet_SetPokerInsuranceTranDtl TABLE
    (       
        RowID           BIGINT,
        PokerInsTranRID BIGINT,
        AgentCodeIn     VARCHAR(14),
        RecType         VARCHAR(10),
        InsuranceAmt    NUMERIC(18, 4),
        InsuranceRate   NUMERIC(12, 6),
		Outs            INT,
        RecStatus       CHAR(1),
		RecStage		VARCHAR(10),
        Amount          NUMERIC(18, 4),
        UpdBy           BIGINT,
        UpdDT           DATETIME2(7),
        CardDetail      NVARCHAR,
        CrtBy           BIGINT,
        CrtTimestamp    DATETIME2(7),
        RecordState     VARCHAR(1)
    );

	/*CREATE TABLE #temp_Outs(
	Outs INT,
	InsuranceRate numeric(12,6)
	)*/
	
    SET @sBeginTranCount = @@trancount;
 --   SELECT @pErrCode = 0,
 --          @pErrMsg  = '';

    INSERT INTO @vDataSet_SetPokerInsuranceTranDtl
    (
        RowID,
        PokerInsTranRID,
        AgentCodeIn,
        RecType,
        InsuranceAmt,
        InsuranceRate,
		Outs,
        RecStatus,
		RecStage,
        Amount,
        UpdBy,
        UpdDT,
        CardDetail,
        CrtBy,
        CrtTimestamp,
        RecordState
    )
    SELECT T.tmp.value('@RowID', 'BIGINT')                 AS RowID,
           T.tmp.value('@PokerInsTranRID', 'BIGINT')       AS PokerInsTranRID,
           T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')      AS AgentCodeIn,
           T.tmp.value('@RecType', 'VARCHAR(10)')          AS RecType,
           T.tmp.value('@InsuranceAmt', 'NUMERIC(18, 4)')  AS InsuranceAmt,
           T.tmp.value('@InsuranceRate', 'NUMERIC(12, 6)') AS InsuranceRate,
		   T.tmp.value('@Outs', 'INT')					   AS Outs,
           T.tmp.value('@RecStatus', 'VARCHAR(10)')        AS RecStatus,
		   T.tmp.value('@RecStage', 'VARCHAR(10)')         AS RecStage,
           T.tmp.value('@Amount', 'NUMERIC(18, 4)')        AS Amount,
           T.tmp.value('@UpdBy', 'BIGINT')                 AS UpdBy,
           T.tmp.value('@UpdDT', 'DATETIME2(7)')           AS UpdDT,
           T.tmp.value('@CardDetail', 'NVARCHAR')          AS CardDetail,
           T.tmp.value('@CrtBy', 'BIGINT')                 AS CrtBy,
           T.tmp.value('@CrtTimestamp', 'DATETIME2(7)')    AS CrtTimestamp,
           T.tmp.value('@RecordState', 'VARCHAR(1)')       AS RecordState
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;

	

		DECLARE @vDataSet_SetPokerInsuranceTran TABLE
	(
		RowNum            BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID BIGINT,
		PokerTranRID BIGINT,
		PokerTranRefNo VARCHAR(20),
		SeqNo INT,
		CapitalChipAmt NUMERIC(18, 4),
		SysBalChipAmt NUMERIC(18,4),
		BalChipAmt NUMERIC(18, 4),
		WinLossAmt NUMERIC(18, 4),
		StartDT DATETIME2(7),
		EndDT DATETIME2(7),
		RecStatus CHAR(1),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		CrtBy BIGINT,
		CrtTimestamp DATETIME2(7),
		RecordState       VARCHAR(1)
	);



    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;			


	 SET @sPokerInsTranRID =(SELECT TOP 1 pit.RowID FROM dbo.PokerTran pt 
		INNER JOIN dbo.PokerInsuranceTran pit ON pit.PokerTranRID=pt.RowID
		WHERE pit.RecStatus='A' 
		AND (pt.RowID=@pPokerTranRID OR ISNULL(@pPokerTranRID,0)=0)
		AND (pt.PokaiAppRID=@pPokaiAppRID OR ISNULL(@pPokaiAppRID,'')='')
		)

	UPDATE  @vDataSet_SetPokerInsuranceTranDtl SET PokerInsTranRID=@sPokerInsTranRID


	

		  	--SELECT @sRowID,@sPokerInsTranRID

	IF ((SELECT COUNT(1) FROM dbo.PokerInsuranceTranDtl pitd WHERE pitd.PokerInsTranRID=@sPokerInsTranRID AND pitd.RecStatus='A')>0) BEGIN


	     SELECT TOP 1  @sRowID=pitd.RowID                                                                                    
		  FROM @vDataSet_SetPokerInsuranceTranDtl spitd
		  INNER JOIN  dbo.PokerInsuranceTranDtl pitd ON pitd.PokerInsTranRID=spitd.PokerInsTranRID AND pitd.RecStatus='A'

		  UPDATE  @vDataSet_SetPokerInsuranceTranDtl SET RowID=@sRowID,RecordState='U'
	  END

	--UPDATE @vDataSet_SetPokerInsuranceTranDtl SET PokerInsTranRID=@sPokerInsTranRID
	
	SET @sPokerInsuranceTranDtl =
				(SELECT dspta.RowID,
                        @sPokerInsTranRID AS PokerInsTranRID,
                        dspta.AgentCodeIn,
                        dspta.RecType,
                        dspta.InsuranceAmt,
                        dspta.InsuranceRate,
                        dspta.Outs,
                        dspta.RecStatus,
                        dspta.RecStage,
                        dspta.Amount,
                        dspta.UpdBy,
                        dspta.UpdDT,
                        dspta.CardDetail,
                        dspta.CrtBy,
                        dspta.CrtTimestamp,
                        dspta.RecordState
					FROM @vDataSet_SetPokerInsuranceTranDtl AS dspta
				    FOR XML RAW('Record'), ROOT('DataSet')	
				)
		
		EXEC spa.SetPokerInsuranceTranDtl @pXML = @sPokerInsuranceTranDtl,                 -- xml
			                                  @pMainCompNo = @pMainCompNo,             -- int
			                                  @pTestMode = @pTestMode,               -- int
			                                  @pNonceToken = @pNonceToken,            -- varchar(64)
			                                  @pErrCode = @pErrCode OUTPUT, -- int
			                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)


		

		;WITH ctePokerInsuranceTran AS(
		SELECT pit.RowID,
               pit.PokerTranRID,
               pit.PokerTranRefNo,
               pit.SeqNo,
               pit.CapitalChipAmt,
               pit.SysBalChipAmt,
               pit.BalChipAmt,
               pit.WinLossAmt,
               pit.StartDT,
               pit.EndDT,
               pit.RecStatus,
               pit.UpdBy,
               pit.UpdDT,
               pit.CrtBy,
               pit.CrtTimestamp
		FROM dbo.PokerInsuranceTran pit
		WHERE RowID=@sPokerInsTranRID	
	),cteSysBalChipAmt AS (
		SELECT pit.RowID,SUM(pitd.Amount) AS amt FROM  dbo.PokerInsuranceTranDtl pitd 
		INNER JOIN dbo.PokerInsuranceTran pit  ON pitd.PokerInsTranRID=pit.RowID
		WHERE pit.RowID=@sPokerInsTranRID
		GROUP BY pit.RowID	
	)
	INSERT INTO @vDataSet_SetPokerInsuranceTran
	(
	    RowID,
	    PokerTranRID,
	    PokerTranRefNo,
	    SeqNo,
	    CapitalChipAmt,
	    SysBalChipAmt,
	    BalChipAmt,
	    WinLossAmt,
	    StartDT,
	    EndDT,
	    RecStatus,
	    UpdBy,
	    UpdDT,
	    CrtBy,
	    CrtTimestamp,
	    RecordState
	)	
	SELECT ctepit.RowID,
           ctepit.PokerTranRID,
           ctepit.PokerTranRefNo,
           ctepit.SeqNo,
           ctepit.CapitalChipAmt,
           ctepit.CapitalChipAmt +  ISNULL(ctesbca.amt,0) AS SysBalChipAmt ,
           ctepit.BalChipAmt,
           ctepit.WinLossAmt,
           ctepit.StartDT,
           ctepit.EndDT,
           ctepit.RecStatus,
           ctepit.UpdBy,
           ctepit.UpdDT,
           ctepit.CrtBy,
           ctepit.CrtTimestamp,
		   'U' AS RecordState	FROM ctePokerInsuranceTran	 ctepit
		   LEFT JOIN cteSysBalChipAmt ctesbca ON ctesbca.RowID = ctepit.RowID

		   	SET @sPokerInsuranceTran =
				(SELECT dspit.RowID,
                        dspit.PokerTranRID,
                        dspit.PokerTranRefNo,
                        dspit.SeqNo,
                        dspit.CapitalChipAmt,
                        dspit.SysBalChipAmt,
                        dspit.BalChipAmt,
                        dspit.WinLossAmt,
                        dspit.StartDT,
                        dspit.EndDT,
                        dspit.RecStatus,
                        dspit.UpdBy,
                        dspit.UpdDT,
                        dspit.CrtBy,
                        dspit.CrtTimestamp,
                        dspit.RecordState
					FROM @vDataSet_SetPokerInsuranceTran AS dspit
				    FOR XML RAW('Record'), ROOT('DataSet')	
				)


		EXEC spa.SetPokerInsuranceTran @pXML = @sPokerInsuranceTran,                 -- xml
		                               @pMainCompNo = 0,             -- int
		                               @pTestMode = 0,               -- int
		                               @pNonceToken = '',            -- varchar(64)
		                               @pErrCode = @pErrCode OUTPUT, -- int
		                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
			
        -- Return RowID affected
      /*  SELECT
              	RowID = RowID
        FROM
              	@vDataSet_SetPokerInsuranceTranDtl
				*/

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
