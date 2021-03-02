SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerProvisionalAgentToPokerTran]
	@pXML XML,
    @pMainCompNo INT=0,
    @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64)='',
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
AS
BEGIN

    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    DECLARE @sBeginTranCount  INT         = 0,
			@sLoopStart INT = 1;
            
	DECLARE @sSetPokerReserve XML,
            @sPokerReserveRID BIGINT         = 0,
            @sReserveTableName       VARCHAR(50) = 'PokerReserve';

	CREATE TABLE #tmp_SetData (
		RowNum BIGINT,
		PokerReserveRID BIGINT,
		PokerProvisionalAgentRID BIGINT,
		PokerTranRID BIGINT
	)

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

	INSERT INTO #tmp_SetData
	(
	    RowNum,
	    PokerProvisionalAgentRID,
	    PokerTranRID
	)
	SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@PokerProvisionalAgentRID', 'BIGINT')) AS RowNum, 
		   T.tmp.value('@PokerProvisionalAgentRID', 'BIGINT')                    AS PokerProvisionalAgentRID,    
		   T.tmp.value('@PokerTranRID', 'BIGINT')         AS PokerTranRID      
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
    WHERE T.tmp.value('@PokerProvisionalAgentRID', 'BIGINT') IS NOT NULL;



    BEGIN TRY;
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

		SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #tmp_SetData))
        BEGIN

			IF
			(
				SELECT COUNT(1)
				FROM dbo.PokerTran pt
				INNER JOIN #tmp_SetData tmp ON tmp.PokerTranRID = pt.RowID
				WHERE tmp.RowNum = @sLoopStart
			) = 0
			BEGIN
				SET @pErrCode = 2200;
				SET @pErrMsg = 'PokerTran is not exist.';
				RETURN;
			END;

			IF
			(
				SELECT COUNT(1)
				FROM dbo.PokerProvisionalAgent ppa
				INNER JOIN #tmp_SetData tmp ON tmp.PokerProvisionalAgentRID = ppa.RowID
				WHERE tmp.RowNum = @sLoopStart
			) = 0
			BEGIN
				SET @pErrCode = 2003;
				SET @pErrMsg = 'Record not found.';
				RETURN;
			END;

			IF
			(
				SELECT COUNT(1)
				FROM #tmp_SetData tmp
				INNER JOIN dbo.PokerProvisionalAgent ppa ON tmp.PokerProvisionalAgentRID = ppa.RowID
				LEFT JOIN dbo.PokerReserve pr ON pr.AgentCodeIn = ppa.AgentCodeIn AND pr.PokerTranRID = tmp.PokerTranRID
				WHERE pr.RecStatus <> 'T' AND pr.RecStage <> 'REJECT' AND tmp.RowNum = @sLoopStart
			)> 0
			BEGIN
				SET @pErrCode = 2002;
				SET @pErrMsg = 'Record already exist.';
				RETURN;
			END;

			EXEC spa.GetRowID @pMainCompNo, @sReserveTableName, @sPokerReserveRID OUTPUT;

			UPDATE tmp
			SET tmp.PokerReserveRID = @sPokerReserveRID
			FROM #tmp_SetData tmp
			WHERE tmp.RowNum = @sLoopStart

			-- update PokerProvisionalAgent
			UPDATE ppa
			SET ppa.RecStatus = 'T'
			FROM dbo.PokerProvisionalAgent ppa
			INNER JOIN #tmp_SetData tmp ON tmp.PokerProvisionalAgentRID = ppa.RowID
			WHERE tmp.RowNum = @sLoopStart

			SET @sLoopStart = @sLoopStart + 1;
		END;

        SET @sSetPokerReserve =
        (
            SELECT tmp.PokerReserveRID          AS PokerReserveRID,
                   pt.GameType                AS GameType,
                   0                          AS PokerAgentRollRID,
                   ppa.AgentCodeIn            AS AgentCodeIn,
                   pt.CompNo                  AS CompNo,
                   pt.CageCodeIn              AS CageCodeIn,
                   ISNULL(pt.PokaiAppRID, '') AS PokaiAppRID,
                   tmp.PokerTranRID             AS PokerTranRID,
                   pt.PokerDate               AS PokerDate,
                   SYSDATETIME()              AS ReservedDT,
                   1                          AS ReservedCount,
                   'INVITE'                   AS RecStage,
                   SYSDATETIME()              AS CrtTimestamp,
                   0                          AS CrtBy,
                   0                          AS UpdBy,
                   SYSDATETIME()              AS UpdDT,
                   'I'                        AS RecordState,
                   'Y'                        AS IsInsertInvite,
                   pa.ProfilePic              AS CustPhoto,
                   pa.PokerNickName           AS CustNickName,
                   ''                         AS CustName,
                   ''                         AS CustID,
                   ''                         AS PokerCentreRID
            FROM #tmp_SetData tmp
			INNER JOIN dbo.PokerProvisionalAgent ppa ON ppa.RowID = tmp.PokerProvisionalAgentRID
            INNER JOIN dbo.PokerAgent pa ON pa.AgentCodeIn = ppa.AgentCodeIn
                                                 OR ppa.AgentCodeIn = CAST(pa.RowID AS VARCHAR(MAX))
            LEFT JOIN dbo.PokerTran pt ON pt.RowID = tmp.PokerTranRID
			FOR XML RAW('Record'), ROOT('DataSet')
        );


        EXEC spa.SetPokerReserve @pXML = @sSetPokerReserve,    -- xml
                                 @pMainCompNo = @pMainCompNo,  -- int
                                 @pTestMode = 0,               -- int
                                 @pNonceToken = '',            -- varchar(64)
                                 @pErrCode = @pErrCode OUTPUT, -- int
                                 @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

        SELECT pr.RowID,
               pr.AgentCodeIn,
               pr.RecStage,
               pr.UpdBy,
               pr.UpdDT
        FROM dbo.PokerReserve pr
		LEFT JOIN #tmp_SetData tmp ON pr.RowID = tmp.PokerReserveRID

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            --ROLLBACK	
            COMMIT;
        END;
    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum          INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate             INT,
                @sProcedureName     VARCHAR(100),
                @sRtnCodeLog        INT,
                @sErrMessageLog     NVARCHAR(4000);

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
