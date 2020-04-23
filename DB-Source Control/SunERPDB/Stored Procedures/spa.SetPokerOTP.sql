SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerOTP]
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

    DECLARE @sThisTableName VARCHAR(50) = 'PokerOTP', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sBatchGuid VARCHAR(30);

	
    DECLARE @vDataSet_SetPokerOTP  TABLE
    (
        RowNum   BIGINT,
		RowID   BIGINT,
		PokerAgentRID BIGINT,
		DialCode VARCHAR(5),
		Tel   VARCHAR(20),
		OTP   INT,
		FailCount INT,  
        RecStatus CHAR(1),
		RecStage VARCHAR(10),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		CrtBy BIGINT,
		CrtTimestamp DATETIME2(7),
		Captcha VARCHAR(10),
		RecordState VARCHAR(1)
    );

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';



    INSERT INTO @vDataSet_SetPokerOTP
    (
        RowNum,
        RowID,
        PokerAgentRID,
		DialCode,
		Tel,
        OTP,
		FailCount,
		RecStatus,
		RecStage,
		UpdBy,
		UpdDT,
		CrtBy,
		CrtTimestamp,
		Captcha,
        RecordState
    )   
    SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@RowID', 'bigint')) AS RowNum, 
	  	   T.tmp.value('@RowID', 'bigint')                  AS RowID, 
		   T.tmp.value('@PokerAgentRID', 'BIGINT')          AS PokerAgentRID,    
		   T.tmp.value('@DialCode',   'VARCHAR(5)')			AS DialCode,
		   T.tmp.value('@Tel',   'VARCHAR(20)')			    AS Tel,
           T.tmp.value('@OTP','INT')		                AS OTP,
		   T.tmp.value('@FailCount','INT')		            AS FailCount,
		   T.tmp.value('@RecStatus', 'char(1)')		        AS RecStatus,		
		   T.tmp.value('@RecStage','VARCHAR(10)')		    AS RecStage,
		   T.tmp.value('@UpdBy','BIGINT')		            AS UpdBy,
		   T.tmp.value('@UpdDT','DATETIME2(7)')		        AS UpdDT,
		   T.tmp.value('@CrtBy','BIGINT')		            AS CrtBy,
		   T.tmp.value('@CrtTimestamp','DATETIME2(7)')	    AS CrtTimestamp,
		   T.tmp.value('@Captcha','VARCHAR(10)')		    AS Captcha,
		   T.tmp.value('@RecordState', 'VARCHAR(1)')	    AS RecordState
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp);

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerOTP))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerOTP
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN

				SELECT @sRowID = RowID
                FROM @vDataSet_SetPokerOTP
                WHERE RowNum = @sLoopStart

				IF(ISNULL(@sRowID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;  
					   UPDATE @vDataSet_SetPokerOTP SET RowID =@sRowID WHERE RowNum = @sLoopStart                     
				END

				INSERT INTO dbo.PokerOTP
				(
				    RowID,
					PokerAgentRID,
					DialCode,
					Tel,
					OTP,
					FailCount,
					RecStatus,
					RecStage,
					UpdBy,
					UpdDT,
					CrtBy,
					CrtTimestamp,
					Captcha
				)
				SELECT @sRowID,
					PokerAgentRID,
					DialCode,
					Tel,
					OTP,
					FailCount,
					RecStatus,
					RecStage,
					UpdBy,
					UpdDT,
					CrtBy,
					CrtTimestamp,
					Captcha
				FROM  @vDataSet_SetPokerOTP vdspu
				 WHERE RowNum=@sLoopStart
                
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerOTP
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN		


              UPDATE po SET po.FailCount = dspo.FailCount,
					po.RecStatus = dspo.RecStatus,
					po.RecStage = dspo.RecStage,
					po.Captcha = ISNULL(dspo.Captcha,po.Captcha)
			  FROM @vDataSet_SetPokerOTP dspo 
			  INNER JOIN PokerOTP po ON po.RowID = dspo.RowID



            END;

            SET @sLoopStart = @sLoopStart + 1;

        END;

	

				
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
