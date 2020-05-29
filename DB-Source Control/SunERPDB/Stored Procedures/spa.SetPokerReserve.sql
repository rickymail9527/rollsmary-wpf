SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetPokerReserve]
    @pXML        XML,
    @pMainCompNo INT,
    @pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
AS
BEGIN
    -- for dbml
	--SELECT 0 AS RowID
	--RETURN;

    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
    DECLARE @sThisTableName VARCHAR(50) = 'PokerReserve', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now();

   	 DECLARE @sPokerTranRID BIGINT,
			 @sActivePlayer INT,
			 @sPendingPlayer INT,
			 @sCageCodeIn VARCHAR(14),
			 @sGameType VARCHAR(15)

    DECLARE @vDataSet_SetPokerReserve  TABLE
    (
        RowNum            BIGINT ,
        RowID             BIGINT,     
        GameType          VARCHAR(15),
		PokerAgentRollRID BIGINT,
		AgentCodeIn		  VARCHAR(14),
		CompNo		      INT,
		CageCodeIn        VARCHAR(14),
		PokaiAppRID	      VARCHAR(36),
		PokerTranRID	  BIGINT,
        PokerDate         DATE,
        ReservedDT        DATETIME2(7),
        ReservedCount     INT,
        RecStage          VARCHAR(10),
        CrtTimestamp      DATETIME2(7),
		CrtBy             BIGINT,
		UpdBy             BIGINT,
		UpdDT             DATETIME2(7),
        RecordState       VARCHAR(1),
		IsInsertInvite    VARCHAR(1),
		CustPhoto         VARCHAR(50),
		CustNickName      NVARCHAR(50),
		CustName          NVARCHAR(50),
		CustID            VARCHAR(64),
		PokerCentreRID    BIGINT
    );
	

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetPokerReserve
    (	RowNum,
        RowID,     
        GameType,
		PokerAgentRollRID,
		AgentCodeIn,
		CompNo,
		CageCodeIn,
		PokaiAppRID,
		PokerTranRID,
        PokerDate,
        ReservedDT,
        ReservedCount,
        RecStage ,
        CrtTimestamp,
		CrtBy,
		UpdBy, 
		UpdDT,
        RecordState,
		IsInsertInvite,
		CustPhoto,
		CustNickName,
		CustName,
		CustID,
		PokerCentreRID 
    )
    SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@PokerReserveRID', 'BIGINT')) AS RowNum,   
		   T.tmp.value('@PokerReserveRID', 'BIGINT')        AS RowID,      
           T.tmp.value('@GameType', 'VARCHAR(15)')          AS GameType,
		   T.tmp.value('@PokerAgentRollRID', 'BIGINT')      AS PokerAgentRollRID,
		   T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')       AS AgentCodeIn,
		   T.tmp.value('@CompNo', 'INT')                    AS CompNo,
		   T.tmp.value('@CageCodeIn', 'VARCHAR(14)')        AS CageCodeIn,
           T.tmp.value('@PokaiAppRID', 'VARCHAR(36)')       AS PokaiAppRID,
		   T.tmp.value('@PokerTranRID', 'BIGINT')           AS PokerTranRID,
           T.tmp.value('@PokerDate', 'DATE')                AS PokerDate,
           T.tmp.value('@ReservedDT', 'DATETIME2(7)')       AS ReservedDT,
           T.tmp.value('@ReservedCount', 'INT')             AS ReservedCount,
           T.tmp.value('@RecStage', 'VARCHAR(10)')          AS RecStage,
           T.tmp.value('@CrtTimestamp', 'DATETIME2(7)')     AS CrtTimestamp,
		   T.tmp.value('@CrtBy', 'BIGINT')					AS CrtBy,
		   T.tmp.value('@UpdBy', 'BIGINT')					AS UpdBy,
		   T.tmp.value('@UpdDT', 'DATETIME2(7)')            AS UpdDT,
           T.tmp.value('@RecordState', 'VARCHAR(1)')        AS RecordState,
		   T.tmp.value('@IsInsertInvite','VARCHAR(1)')		AS IsInsertInvite,
		   T.tmp.value('@CustPhoto', 'VARCHAR(50)')         AS CustPhone,
		   T.tmp.value('@CustNickName', 'NVARCHAR(50)')     AS CustNickName,
		   T.tmp.value('@CustName', 'NVARCHAR(50)')         AS CustName,
		   T.tmp.value('@CustID', 'VARCHAR(64)')            AS CustID,
		   T.tmp.value('@PokerCentreRID', 'BIGINT')         AS PokerCentreRID

    FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
    WHERE T.tmp.value('@PokerReserveRID', 'BIGINT') IS NOT NULL;



    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerReserve))
        BEGIN
			--UPDATE ds SET
			--	ds.RecordState = 'U', ds.RowID = pr.RowID
			--FROM @vDataSet_SetPokerReserve ds
			--INNER JOIN dbo.PokerReserve pr ON pr.AgentCodeIn = ds.AgentCodeIn AND pr.RecStatus = 'A'
			--INNER JOIN dbo.PokerTran pt ON pt.RowID = pr.PokerTranRID
   --         WHERE RowNum = @sLoopStart AND (pt.RowID = ds.PokerTranRID OR ds.PokaiAppRID = pt.PokaiAppRID) 

   	SELECT @sPokerTranRID = (CASE WHEN ISNULL(spr.PokerTranRID,0) = 0 THEN pt.RowID ELSE spr.PokerTranRID END) ,
							   @sCageCodeIn  =(CASE WHEN ISNULL(spr.CageCodeIn,'') = '' THEN pt.CageCodeIn ELSE spr.CageCodeIn END) ,
							   @sGameType  =(CASE WHEN ISNULL(spr.GameType,'') = '' THEN pt.GameType ELSE spr.GameType END)
						FROM @vDataSet_SetPokerReserve spr
						LEFT JOIN dbo.PokerTran AS pt ON pt.PokaiAppRID = spr.PokaiAppRID


   		
            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerReserve
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN

				SELECT @sRowID = RowID
                FROM @vDataSet_SetPokerReserve
                WHERE RowNum = @sLoopStart

				IF(ISNULL(@sRowID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;                           
				END

			

				SELECT @sActivePlayer = COUNT(1) 
				FROM dbo.PokerTran AS pt
				INNER JOIN dbo.PokerTranAgentRoll AS ptar ON ptar.PokerTranRID = pt.RowID AND ptar.RecStatus = 'A'
				WHERE pt.RowID = @sPokerTranRID

				SELECT @sPendingPlayer = COUNT(1) 
				FROM dbo.PokerTran AS pt
				INNER JOIN dbo.PokerReserve AS pr ON pt.RowID = pr.PokerTranRID AND pr.RecStatus = 'A'
                WHERE( pr.RecStage='PENDING' OR (pr.RecStage='ACTIVE'AND pr.RecStatus='T'))
						AND pt.RowID = @sPokerTranRID

			
                INSERT INTO dbo.PokerReserve
                (
                    RowID,     
					GameType,
					PokerAgentRollRID,
					AgentCodeIn,
					CompNo,
					CageCodeIn,
					PokerTranRID,
					PokerDate,
					ReservedDT,
					ReservedCount,
					RecStatus,
					RecStage ,
					CrtTimestamp,
					CrtBy,
					UpdBy, 
					UpdDT,
				    CustPhoto,
					CustNickName,
					CustName,
					CustID,
					PokerCentreRID 
                )
                SELECT @sRowID,                    
					pt.GameType,
					dsspr.PokerAgentRollRID,
					dsspr.AgentCodeIn,
					pt.CompNo,
					pt.CageCodeIn,
					CASE WHEN ISNULL(dsspr.PokerTranRID,0)=0 then ISNULL(pt.RowID,0) ELSE  dsspr.PokerTranRID END,
					ISNULL(dsspr.PokerDate,pt.PokerDate),
					ISNULL(dsspr.ReservedDT,pt.PokerDate),
					dsspr.ReservedCount,
					CASE WHEN dsspr.RecStage IN ('WAITING','INVITE','PENDING') THEN 'A' ELSE 'T' END,   
					CASE WHEN dsspr.RecStage IN ('WAITING','INVITE','PENDING') AND ISNULL(dsspr.IsInsertInvite,'N')='N' THEN (CASE WHEN pt.MaxPlayer > ISNULL(@sActivePlayer,0) + ISNULL(@sPendingPlayer,0) THEN 'PENDING' ELSE 'WAITING' END) ELSE dsspr.RecStage END,
                    ISNULL(dsspr.CrtTimestamp,@sNow),
					dsspr.CrtBy,
                    dsspr.UpdBy,
                    ISNULL(dsspr.UpdDT,@sNow),
				    CASE WHEN pa.PokerNickName = dsspr.CustNickName THEN 
						pa.ProfilePic
					ELSE 
						ISNULL(dsspr.CustPhoto,'')
					END CustPhoto ,
				    ISNULL(dsspr.CustNickName,''),
					ISNULL(dsspr.CustName,''),
					ISNULL(dsspr.CustID,''),
					ISNULL(PokerCentreRID,0)          
                FROM @vDataSet_SetPokerReserve dsspr
				LEFT JOIN dbo.PokerTran pt ON (dsspr.PokaiAppRID = pt.PokaiAppRID OR dsspr.PokerTranRID = pt.RowID)
				LEFT JOIN RollsMary.dbo.mCage mc ON dsspr.CageCodeIn = mc.wCageCodeIn
				LEFT JOIN dbo.PokerAgent pa ON pa.RowID=dsspr.AgentCodeIn AND pa.AgentCodeIn='' OR pa.AgentCodeIn=dsspr.AgentCodeIn
                WHERE RowNum = @sLoopStart;

                UPDATE @vDataSet_SetPokerReserve
                SET RowID = @sRowID
                WHERE RowNum = @sLoopStart;
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerReserve
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN

                UPDATE pn
                SET 
				      pn.GameType =CASE WHEN tmp.GameType='' THEN ISNULL(@sGameType,'') ELSE  tmp.GameType end,
					  pn.PokerAgentRollRID = ISNULL(tmp.PokerAgentRollRID,pn.PokerAgentRollRID),
					  pn.AgentCodeIn = CASE WHEN tmp.AgentCodeIn='' then pn.AgentCodeIn ELSE  tmp.AgentCodeIn END,
					  pn.CompNo = ISNULL(tmp.CompNo,pn.CompNo),
					  pn.CageCodeIn = CASE WHEN tmp.CageCodeIn='' THEN @sCageCodeIn  ELSE  tmp.CageCodeIn END ,
					  pn.PokerTranRID = ISNULL(tmp.PokerTranRID,pn.PokerTranRID),
					  pn.PokerDate = ISNULL(tmp.PokerDate,pn.PokerDate),
					  pn.ReservedDT =ISNULL( tmp.ReservedDT,pn.ReservedDT),
					  pn.ReservedCount = ISNULL(tmp.ReservedCount,pn.ReservedCount),
				   	  pn.RecStatus = CASE WHEN tmp.RecStage IN ('WAITING','INVITE','PENDING') THEN 'A' ELSE 'T' END,
					  pn.RecStage = CASE WHEN tmp.RecStage ='REJECT'  THEN 'CANCEL' ELSE tmp.RecStage END,
                      pn.CrtTimestamp = ISNULL(tmp.CrtTimestamp,pn.CrtTimestamp),
					  pn.CrtBy = ISNULL(tmp.CrtBy,pn.CrtBy),
                      pn.UpdBy = ISNULL(tmp.UpdBy,0),
                      pn.UpdDT = ISNULL(tmp.UpdDT,@sNow),
				      pn.CustPhoto  =   CASE WHEN pa.PokerNickName = tmp.CustNickName THEN pa.ProfilePic ELSE ISNULL(tmp.CustPhoto,'') END ,
				      pn.CustNickName = CASE WHEN ISNULL(tmp.CustNickName,'')='' THEN  pn.CustNickName  ELSE tmp.CustNickName END , 
					  pn.CustName = CASE WHEN ISNULL(tmp.CustName,'')='' THEN  pn.CustName  ELSE tmp.CustName END ,
					  pn.CustID = ISNULL(tmp.CustID,''),
					  pn.PokerCentreRID = ISNULL(tmp.PokerCentreRID,0) 
                FROM dbo.PokerReserve               AS pn
                INNER JOIN @vDataSet_SetPokerReserve AS tmp ON tmp.RowNum = @sLoopStart AND pn.RowID = tmp.RowID			
				LEFT JOIN RollsMary.dbo.mCage mc ON tmp.CageCodeIn = mc.wCageCodeIn
				LEFT JOIN dbo.PokerAgent pa ON pa.RowID=tmp.AgentCodeIn AND pa.AgentCodeIn='' OR pa.AgentCodeIn=tmp.AgentCodeIn
               

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerReserve
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN
                UPDATE pn
                SET pn.RecStatus = 'T',
                    pn.UpdBy = tmp.UpdBy,
                    pn.UpdDT = @sNow
                FROM dbo.PokerReserve                AS pn
                INNER JOIN @vDataSet_SetPokerReserve AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;
            END;

            SET @sLoopStart = @sLoopStart + 1;

        END;

        -- Return RowID affected
        --SELECT
        --      	RowID = RowID
        --      FROM
        --      	@vDataSet_SetPokerAgentRoll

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
