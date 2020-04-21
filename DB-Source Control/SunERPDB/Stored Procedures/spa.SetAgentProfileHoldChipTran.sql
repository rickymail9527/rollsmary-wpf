SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentProfileHoldChipTran](
/*
	用於Table AgentProfileHoldChipTran 的通用SET, 不處理任何的Logic, Check的Logic的放到spa.SetAgentProfileHoldChipTran
	版面: OP#30231 個人化Phase2 凍結下線存款的Set
	2019-06-24 CrtTimestamp不Update 
	2019-07-08 加上字段FreezeUUID,UnFreezeUUID
	2019-07-10 增加 UpdDataSource , UpdDataAction , UpdUUID,RecKey
	2019-07-25 修改臨時表名，不能和外層一樣
*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  	  
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    ----------result set-----------
    --DECLARE @sResultSet TABLE (
    --  RowID  BIGINT
    --)     fC
    --SELECT * FROM @sResultSet; RETURN
    ---------end result set--------

    DECLARE @sThisTableName  VARCHAR(50) = 'AgentProfileHoldChipTran',
            @sBeginTranCount INT         = 0,
            @sRecCount       INT         = 0,
            @sCurrIndex      INT         = 1,
            @sRowID          BIGINT      = 0,
            @sNow            DATETIME2   = dbo.fnUTC8Now();

	
    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

		SELECT * 
		INTO #sBaseDataSet_SetAgentProfileHoldChipTran
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetAgentProfileHoldChipTran ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_SetAgentProfileHoldChipTran ds
		END
		---------- END Base Param------------------------------------

        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SetAgentProfileHoldChipTran
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), RequestRefNo VARCHAR(20), HoldType VARCHAR(20), ExpiryType VARCHAR(14), 
		 ExpiryDate DATE, CurrCode VARCHAR(3), HoldChipAmt NUMERIC(18,4), ConfirmBy BIGINT, ConfirmCompNo INT,FreezeUUID VARCHAR(30),UnFreezeUUID VARCHAR(30), HoldStatus CHAR(1), RecStatus CHAR(1), RecKey VARCHAR(36),
		 UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30),UpdDT DATETIME2(7), RecordState VARCHAR(1));        

    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        IF EXISTS ( SELECT 1 FROM #sDataSet_SetAgentProfileHoldChipTran WHERE RecordState = 'I' )
        BEGIN
            -- Set RowID by Sequence
            UPDATE #sDataSet_SetAgentProfileHoldChipTran
            SET    RowID = 0
            WHERE  RecordState = 'I';

            SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetAgentProfileHoldChipTran;

            WHILE @sCurrIndex <= @sRecCount
            BEGIN
                IF EXISTS (   SELECT 1
                              FROM   #sDataSet_SetAgentProfileHoldChipTran
                              WHERE  RecordState = 'I'
                                     AND RowNum = @sCurrIndex )
                BEGIN
                    EXEC spa.GetRowID @pMainCompNo,
                                      @sThisTableName,
                                      @sRowID OUTPUT;
                    UPDATE #sDataSet_SetAgentProfileHoldChipTran
                    SET    RowID = @sRowID
                    WHERE  RowNum = @sCurrIndex;
                END;
                SET @sCurrIndex = @sCurrIndex + 1;
            END;

			INSERT INTO dbo.AgentProfileHoldChipTran
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    RequestRefNo,
			    HoldType,
			    ExpiryType,
			    ExpiryDate,
				CurrCode,
			    HoldChipAmt,
			    ConfirmBy,
			    ConfirmCompNo,
				FreezeUUID,
				UnFreezeUUID,
			    HoldStatus,
			    RecStatus,
				RecKey, 
				UpdDataSource, 
				UpdDataAction, 
				UpdUUID,
			    UpdDT
			)
			SELECT 
				RowID,
			    CrtTimestamp = @sNow,
			    AgentCodeIn,
			    RequestRefNo,
			    HoldType,
			    ExpiryType,
			    ExpiryDate,
				CurrCode,
			    HoldChipAmt,
			    ConfirmBy,
			    ConfirmCompNo,
				ISNULL(FreezeUUID,''),
				ISNULL(UnFreezeUUID,''),
			    HoldStatus,
			    RecStatus,
				ISNULL(RecKey,''), 
				ISNULL(UpdDataSource,''), 
				ISNULL(UpdDataAction,1), 
				ISNULL(UpdUUID,''),
			    UpdDT = @sNow
			FROM #sDataSet_SetAgentProfileHoldChipTran
			WHERE  RecordState = 'I';
        END;

        IF EXISTS ( SELECT 1 FROM #sDataSet_SetAgentProfileHoldChipTran WHERE RecordState = 'U' )
        BEGIN
            UPDATE aphct
            SET   
				   --CrtTimestamp = tmp.CrtTimestamp,
                   AgentCodeIn = tmp.AgentCodeIn,
                   RequestRefNo = tmp.RequestRefNo, 
				   HoldType = tmp.HoldType, 
				   ExpiryType = tmp.ExpiryType, 
				   ExpiryDate = tmp.ExpiryDate,
				   CurrCode = tmp.CurrCode, 
				   HoldChipAmt = tmp.HoldChipAmt,
				   ConfirmBy = tmp.ConfirmBy,
				   ConfirmCompNo = tmp.ConfirmCompNo,
				   FreezeUUID= tmp.FreezeUUID,
				   UnFreezeUUID = tmp.UnFreezeUUID,
				   HoldStatus = tmp.HoldStatus,
                   RecStatus = tmp.RecStatus,
				   UpdDataSource = ISNULL(tmp.UpdDataSource,''), 
				   UpdDataAction = ISNULL(tmp.UpdDataAction,1), 
				   UpdUUID = ISNULL(tmp.UpdUUID,''),
                   UpdDT = @sNow
            FROM   dbo.AgentProfileHoldChipTran aphct
            INNER JOIN
                   #sDataSet_SetAgentProfileHoldChipTran tmp ON aphct.RowID = tmp.RowID
            WHERE  tmp.RecordState = 'U';
        END;

        IF EXISTS ( SELECT 1 FROM #sDataSet_SetAgentProfileHoldChipTran WHERE RecordState = 'D' )
        BEGIN
        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
   --         SET @pErrCode = 1;
			--RAISERROR ('Deleted operation is not allowed', 16, 1);
				UPDATE  aphct
                    SET     RecStatus = 'T' ,
                            UpdDT = @sNow
                    FROM    dbo.AgentProfileHoldChipTran aphct
                            INNER JOIN #sDataSet_SetAgentProfileHoldChipTran tmp ON aphct.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'D';

        END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;

        -- Return RowID List
        IF @pReturnResultSet = 'Y'
        BEGIN
            SELECT RowID FROM #sDataSet_SetAgentProfileHoldChipTran;
        END;
    END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

	   IF OBJECT_ID('tempdb..#sBaseDataSet_SetAgentProfileHoldChipTran') IS NOT NULL
            DROP TABLE #sBaseDataSet_SetAgentProfileHoldChipTran;
       IF OBJECT_ID('tempdb..#sDataSet_SetAgentProfileHoldChipTran') IS NOT NULL
            DROP TABLE #sDataSet_SetAgentProfileHoldChipTran;
END;
GO
