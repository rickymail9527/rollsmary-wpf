SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetDeviceIdentityMapping]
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

    DECLARE @sThisTableName VARCHAR(50) = 'SetDeviceIdentityMapping', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sBatchGuid VARCHAR(30);

	
    DECLARE @vDataSet_SetDeviceIdentityMapping  TABLE
    (
        RowNum   BIGINT,
		RowID   BIGINT,
		IdentityType VARCHAR(50),
		ReferTable VARCHAR(50),
		ReferRID BIGINT,
		DialCode VARCHAR(5),  
        Tel VARCHAR(20),
		Model VARCHAR(20),
		DeviceID NVARCHAR(200),
		RecStatus CHAR(1),
		UpdBy BIGINT,
		UpdDt DATETIME2(7),
		CrtBy BIGINT,
		CrtTimestamp DATETIME2(7),
		RecordState VARCHAR(1)
    );

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';



    INSERT INTO @vDataSet_SetDeviceIdentityMapping
    (
        RowNum,
		RowID,
		IdentityType,
		ReferTable,
		ReferRID,
		DialCode,  
        Tel,
		Model,
		DeviceID,
		RecStatus,
		UpdBy,
		UpdDt,
		CrtBy,
		CrtTimestamp,
		RecordState
    )   
    SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@RowID', 'bigint')) AS RowNum, 
	  	   T.tmp.value('@RowID', 'bigint')                  AS RowID, 
		   T.tmp.value('@IdentityType', 'VARCHAR(50)')      AS IdentityType,    
		   T.tmp.value('@ReferTable', 'VARCHAR(50)')	    AS ReferTable,
           T.tmp.value('@ReferRID','BIGINT')		        AS ReferRID,
		   T.tmp.value('@DialCode','VARCHAR(5)')		    AS DialCode,
		   T.tmp.value('@Tel', 'VARCHAR(20)')		        AS Tel,		
		   T.tmp.value('@Model','VARCHAR(20)')		        AS Model,
		   T.tmp.value('@DeviceID','NVARCHAR(200)')		    AS DeviceID,
		   T.tmp.value('@RecStatus','CHAR(1)')		        AS RecStatus,
		   T.tmp.value('@UpdBy','BIGINT')		            AS UpdBy,
		   T.tmp.value('@UpdDt','DATETIME2(7)')	            AS UpdDt,
		   T.tmp.value('@CrtBy','BIGINT')		            AS CrtBy,
		   T.tmp.value('@CrtTimestamp','DATETIME2(7)')	    AS CrtTimestamp,
		   T.tmp.value('@RecordState', 'VARCHAR(1)')	    AS RecordState
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp);

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetDeviceIdentityMapping))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetDeviceIdentityMapping
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN

				SELECT @sRowID = RowID
                FROM @vDataSet_SetDeviceIdentityMapping
                WHERE RowNum = @sLoopStart

				IF(ISNULL(@sRowID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;  
					   UPDATE @vDataSet_SetDeviceIdentityMapping SET RowID =@sRowID WHERE RowNum = @sLoopStart                     
				END

				INSERT INTO dbo.DeviceIdentityMapping
				(
		            RowID,
		            IdentityType,
		            ReferTable,
		            ReferRID,
		            DialCode,  
					Tel,
					Model,
					DeviceID,
					RecStatus,
					UpdBy,
					UpdDt,
					CrtBy,
					CrtTimestamp
				)
				SELECT @sRowID,
					IdentityType,
				    ReferTable,
					ReferRID,
					DialCode,
					Tel,
					Model,
					DeviceID,
					RecStatus,
					UpdBy,
					UpdDt,
					CrtBy,
					CrtTimestamp
				FROM  @vDataSet_SetDeviceIdentityMapping
				 WHERE RowNum=@sLoopStart
                
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetDeviceIdentityMapping
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN		


              UPDATE dim SET dim.RecStatus = dssdim.RecStatus,
				             dim.UpdBy = dssdim.UpdBy,
					         dim.UpdDt = dssdim.UpdDt
			  FROM @vDataSet_SetDeviceIdentityMapping dssdim 
			  INNER JOIN dbo.DeviceIdentityMapping dim ON dim.DialCode = dssdim.DialCode AND dim.Tel = dssdim.tel AND dim.DeviceID = dssdim.DeviceID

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
