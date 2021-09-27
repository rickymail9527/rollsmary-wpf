SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerAgentRollCapital]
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
	--DBML
    SET NOCOUNT ON;
	/*DECLARE @result TABLE(
			RowID BIGINT
		)
		 SELECT * FROM @result 
		 RETURN;--*/
  DECLARE @sThisTableName VARCHAR(50) = 'PokerAgentRollCapital', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now();



		



	DECLARE @vDataSet_SetPokerAgentRollCapital TABLE
	(
		RowNum            BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID	bigint,
		PokerAgentRollRID	bigint,	
		PokerTranAgentRollRID BIGINT,
		SeqNo	int,
		CrtTimestamp	datetime2(7),
		RecType	varchar(10),
		LeaveAction	varchar(10),
		Amt	numeric(18, 4),
		AmtType	varchar(10),
		IsAddCapital	char(1),
		RecStatus	char(1),
		UpdBy	bigint,
		UpdDT	datetime2(7),
		VoidBy	bigint,
		VoidDT	datetime2(7),
		RecordState    VARCHAR(1)
	);

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';




	INSERT INTO @vDataSet_SetPokerAgentRollCapital
	(
	    RowID,
	    PokerAgentRollRID,
		PokerTranAgentRollRID,
	    SeqNo,
	    CrtTimestamp,
	    RecType,
	    LeaveAction,
	    Amt,
	    AmtType,
	    IsAddCapital,
	    RecStatus,
	    UpdBy,
	    UpdDT,
	    VoidBy,
	    VoidDT,
	    RecordState
	)	
	SELECT T.tmp.value('@RowID', 'BIGINT')                  AS RowID,
		   T.tmp.value('@PokerAgentRollRID', 'BIGINT')           AS PokerAgentRollRID,	
		   T.tmp.value('@PokerTranAgentRollRID', 'BIGINT')           AS PokerTranAgentRollRID,	
		   T.tmp.value('@SeqNo', 'INT')                     AS SeqNo,
		   T.tmp.value('@CrtTimestamp', 'DATETIME2(7)') AS CrtTimestamp,
		   T.tmp.value('@RecType', 'varchar(10)') AS RecType,
		   T.tmp.value('@LeaveAction', 'varchar(10)')     AS LeaveAction,
		   T.tmp.value('@Amt', 'numeric(18, 4)')     AS Amt,
		   T.tmp.value('@AmtType', 'varchar(10)')    AS AmtType,
		   T.tmp.value('@IsAddCapital', 'char(1)')      AS IsAddCapital,
		   T.tmp.value('@RecStatus', 'char(1)')         AS RecStatus,
		   T.tmp.value('@UpdBy', 'BIGINT')                  AS UpdBy,
		   T.tmp.value('@UpdDT', 'DATETIME2(7)')            AS UpdDT,
		   T.tmp.value('@VoidBy', 'BIGINT')                  AS VoidBy,
		   T.tmp.value('@VoidDT', 'DATETIME2(7)')			AS VoidDT,
		   T.tmp.value('@RecordState', 'VARCHAR(1)')        AS RecordState
	FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
	--WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;



    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerAgentRollCapital))
        BEGIN

            IF
            (
                SELECT RecordState FROM @vDataSet_SetPokerAgentRollCapital WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN

                EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

             
                INSERT INTO dbo.PokerAgentRollCapital
                (
                    RowID,
                    PokerAgentRollRID,
					PokerTranAgentRollRID,
                    SeqNo,
                    CrtTimestamp,
                    RecType,
                    LeaveAction,
                    Amt,
                    AmtType,
                    IsAddCapital,
                    RecStatus,
                    UpdBy,
                    UpdDT,
                    VoidBy,
                    VoidDT
                )                     
                SELECT @sRowID,                       
                       PokerAgentRollRID,
					   PokerTranAgentRollRID,
                       SeqNo,
                       CrtTimestamp,
					   RecType,
                       LeaveAction,
                       Amt,
                       AmtType,
                       IsAddCapital,
                       RecStatus,
                       UpdBy,
                       UpdDT AS UpdDT,
					   VoidBy,                    
					   VoidDT AS VoidDT
                FROM @vDataSet_SetPokerAgentRollCapital
                WHERE RowNum = @sLoopStart;

				UPDATE @vDataSet_SetPokerAgentRollCapital SET RowID = @sRowID WHERE RowNum = @sLoopStart;
            END;
            ELSE IF
            (
                SELECT RecordState FROM @vDataSet_SetPokerAgentRollCapital WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN

                UPDATE ptc
                SET PokerAgentRollRID = tmp.PokerAgentRollRID,
					PokerTranAgentRollRID=tmp.PokerTranAgentRollRID,
					SeqNo = tmp.SeqNo,
					CrtTimestamp = tmp.CrtTimestamp,
					RecType=tmp.RecType,
					LeaveAction = tmp.LeaveAction,
					Amt = tmp.Amt,
					AmtType = tmp.AmtType,
					IsAddCapital = tmp.IsAddCapital,
					RecStatus = tmp.RecStatus,
					UpdBy = tmp.UpdBy,
					UpdDT = @sNow,
					VoidBy= tmp.VoidBy,
                    VoidDT= tmp.VoidDT
                FROM dbo.PokerAgentRollCapital              AS ptc
                INNER JOIN @vDataSet_SetPokerAgentRollCapital AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND ptc.RowID = tmp.RowID;

            END;
            ELSE IF
            (
                SELECT RecordState FROM @vDataSet_SetPokerAgentRollCapital WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN
				
				  UPDATE ptc
                SET RecStatus = 'T',
					VoidBy= tmp.VoidBy,
                    VoidDT= tmp.VoidDT,
					UpdBy = tmp.UpdBy,
					UpdDT = @sNow					
                FROM dbo.PokerAgentRollCapital                AS ptc
                INNER JOIN @vDataSet_SetPokerAgentRollCapital AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND ptc.RowID = tmp.RowID;


            END;

            SET @sLoopStart = @sLoopStart + 1;

        END;

        -- Return RowID affected
        --SELECT
        --      	RowID = RowID
        --      FROM
        --      	@vDataSet_SetPokerInsuranceTran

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
