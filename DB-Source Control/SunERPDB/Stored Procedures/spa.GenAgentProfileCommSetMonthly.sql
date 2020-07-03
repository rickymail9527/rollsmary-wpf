SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GenAgentProfileCommSetMonthly]
(
	/*
		版面:job 跳月份的時候(暫定是每個月的月尾12點，譬如:8月31號)，需要Gen出下個月的佣金設定，譬如現在是8月31號12點，賬房是9月，就會Gen出10月份的佣金設定

		2019-08-12 11:18 暫時不需要log住AgentProfileCommSetLog和TableLog

		DECLARE @pErrCode INT,
				@pErrMsg NVARCHAR(200);
		EXEC SUNERP.spa.GenAgentProfileCommSetMonthly @pDate = '2019-08-31',        -- date
													  @pAgentCodeIn = '',      -- varchar(14)
													  @pTestMode = 1,               -- int
													  @pErrCode = @pErrCode OUTPUT, -- int
													  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		SELECT @pErrCode, @pErrMsg
	*/
      @pDate DATE, 
	  @pAgentCodeIn VARCHAR(14), --股東
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED; 

	DECLARE @sThisTableName			VARCHAR(50) = 'AgentProfileCommSet', -- For RowID
			@sBeginTranCount	INT = 0,
			@sMainCompNo		INT = 95,
			@sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sUpdBy				BIGINT = 1000000000,
			@sBaseJson			NVARCHAR(MAX),
			@sJson				NVARCHAR(MAX),
			@sCageYear			VARCHAR(4),
			@sCageMonth			VARCHAR(2),
			@sCageYearNext		VARCHAR(4),
			@sCageMonthNext		VARCHAR(2),
			@sXML				XML,
			@sRowID				BIGINT = 0,
			@sRecCount			INT = 0,
			@sStartRID			BIGINT,
			@sRecKey			VARCHAR(36) = CONVERT(VARCHAR(36),NEWID()),
			@sUpdDataSource	    VARCHAR(50) = 'MARY_JOB_GEN_AGENTPROFILCOMMSET_MONTHLY',
			@sUpdDataAction		INT = 0,
			@sUpdUUID			VARCHAR(30)

	SET @sUpdUUID = RollsMary.dbo.fnGetGuid(@sMainCompNo,'APC')		

	CREATE TABLE #sGenAgentProfileCommSetMonthly_AgentProfileCommSet
	(
		RowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID BIGINT, 
		CrtTimestamp DATETIME2(7), 
		AgentCodeIn VARCHAR(14) , 
		ProfileTranType VARCHAR(5) , 
		CageYear VARCHAR(4), 
		CageMonth VARCHAR(2),
		BaseLevel INT, 
		RollTypeGroup VARCHAR(10), 
		LocationGrp VARCHAR(15) , 
		CompNo INT, 
		CageCodeIn VARCHAR(14), 
		CurrCode VARCHAR(3), 
		UseAdvanced VARCHAR(1) ,
		CommRate NUMERIC(18,4), 
		HavePoint VARCHAR(1), 
		RecStatus CHAR(1), 
		RecKey VARCHAR(36), 
		UpdDataSource VARCHAR(50), 
		UpdDataAction INT,
		UpdUUID VARCHAR(30),
		UpdBy BIGINT, 
		UpdDT DATETIME2(7), 
		RecordState VARCHAR(1)
	);

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
        IF @sBeginTranCount = 0 
		BEGIN
        	BEGIN TRAN
        END

		IF @pDate IS NULL
		BEGIN
			SET @pDate = GETDATE()
		END

		SELECT @sCageYear =  msp.wYear, @sCageMonth = msp.wMonth
		FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
		WHERE msp.wCompNo = @sMainCompNo AND @pDate BETWEEN msp.wStartDate AND msp.wEndDate;

		IF @sCageYear <> '' AND @sCageMonth <> ''
		BEGIN
			IF @sCageMonth = '12'
			BEGIN 
				SET @sCageYearNext = CONVERT(VARCHAR(4), CONVERT(INT,@sCageYear) - 1); 
				SET @sCageMonthNext = '01'
			END
			ELSE
			BEGIN
				SET @sCageYearNext = @sCageYear;
    			SET @sCageMonthNext = RIGHT('0'+CONVERT(VARCHAR, CONVERT(INT,@sCageMonth) + 1),2) ;
			END

			;WITH cteAgentProfileCommSetCurMonth AS(
				--萬一下个月已經有戶口設定了，不要覆蓋
				SELECT apcs.AgentCodeIn, apcs.ProfileTranType, apcs.RollTypeGroup
				FROM dbo.AgentProfileCommSet apcs
				WHERE apcs.CageYear = @sCageYearNext AND
					  apcs.CageMonth = @sCageMonthNext AND
					  apcs.RecStatus = 'A' AND
					  (apcs.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
				GROUP BY apcs.AgentCodeIn, apcs.ProfileTranType, apcs.RollTypeGroup
			)

			INSERT INTO #sGenAgentProfileCommSetMonthly_AgentProfileCommSet
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    ProfileTranType,
			    CageYear,
			    CageMonth,
			    BaseLevel,
			    RollTypeGroup,
			    LocationGrp,
			    CompNo,
			    CageCodeIn,
			    CurrCode,
			    UseAdvanced,
			    CommRate,
			    HavePoint,
			    RecStatus,
				RecKey, 
				UpdDataSource, 
				UpdDataAction,
				UpdUUID,
			    UpdBy,
			    UpdDT,
			    RecordState
			)
			SELECT 
			   0,             -- RowID - bigint
			   @sNow, -- CrtTimestamp - datetime2(7)
			   apcs.AgentCodeIn,            -- AgentCodeIn - varchar(14)
			   apcs.ProfileTranType,            -- ProfileTranType - varchar(5)
			   @sCageYearNext,            -- CageYear - varchar(4)
			   @sCageMonthNext,            -- CageMonth - varchar(2)
			   apcs.BaseLevel,             -- BaseLevel - int
			   apcs.RollTypeGroup,            -- RollTypeGroup - varchar(10)
			   apcs.LocationGrp,            -- LocationGrp - varchar(15)
			   apcs.CompNo,             -- CompNo - int
			   apcs.CageCodeIn,            -- CageCodeIn - varchar(14)
			   apcs.CurrCode,            -- CurrCode - varchar(3)
			   apcs.UseAdvanced,            -- UseAdvanced - varchar(1)
			   apcs.CommRate,          -- CommRate - numeric(18, 4)
			   apcs.HavePoint,            -- HavePoint - varchar(1)
			   apcs.RecStatus,            -- RecStatus - char(1)
			   @sRecKey,				--RecKey - varchar(36)
			   @sUpdDataSource,			--UpdDataSource, - varchar(50)
			   @sUpdDataAction,			--UpdDataAction - int
			   @sUpdUUID,				--UpdUUID - varchar(30)
			   @sUpdBy,             -- UpdBy - bigint
			   @sNow, -- UpdDT - datetime2(7)
			   'I'             -- RecordState - varchar(1)
			FROM dbo.AgentProfileCommSet apcs
			LEFT JOIN cteAgentProfileCommSetCurMonth capcscm ON capcscm.AgentCodeIn = apcs.AgentCodeIn AND capcscm.ProfileTranType = apcs.ProfileTranType AND capcscm.RollTypeGroup = apcs.RollTypeGroup
			WHERE apcs.CageYear = @sCageYear AND
				  apcs.CageMonth = @sCageMonth AND
				  apcs.RecStatus = 'A' AND
				  capcscm.AgentCodeIn IS NULL AND
				  (apcs.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')

			SELECT @sRecCount = COUNT(*) FROM #sGenAgentProfileCommSetMonthly_AgentProfileCommSet

			EXEC spa.GetRowID_MutV2
				  @pCompNo = @sMainCompNo,   -- int
				  @pTableName = @sThisTableName, -- varchar(50)
				  @pRecNum = @sRecCount,	    -- bigint
				  @pReturnRID = @sRowID OUTPUT; -- bigint

			SET @sStartRID = @sRowID - (@sRecCount);

			UPDATE #sGenAgentProfileCommSetMonthly_AgentProfileCommSet SET RowID = @sStartRID + RowNum;
				  
			IF @sRecCount > 0
			BEGIN
				ALTER TABLE [dbo].[AgentProfileCommSet] DISABLE TRIGGER ALL

				INSERT INTO dbo.AgentProfileCommSet
				(
				    RowID,
				    CrtTimestamp,
				    AgentCodeIn,
				    ProfileTranType,
				    CageYear,
				    CageMonth,
				    BaseLevel,
				    RollTypeGroup,
				    LocationGrp,
				    CompNo,
				    CageCodeIn,
				    CurrCode,
				    UseAdvanced,
				    CommRate,
				    HavePoint,
				    RecStatus,
				    RecKey,
				    UpdDataSource,
				    UpdDataAction,
				    UpdUUID,
				    UpdBy,
				    UpdDT
				)
				SELECT apcs.RowID,
				    apcs.CrtTimestamp,
				    apcs.AgentCodeIn,
				    apcs.ProfileTranType,
				    apcs.CageYear,
				    apcs.CageMonth,
				    apcs.BaseLevel,
				    apcs.RollTypeGroup,
				    apcs.LocationGrp,
				    apcs.CompNo,
				    apcs.CageCodeIn,
				    apcs.CurrCode,
				    apcs.UseAdvanced,
				    apcs.CommRate,
				    apcs.HavePoint,
				    apcs.RecStatus,
				    apcs.RecKey,
				    apcs.UpdDataSource,
				    apcs.UpdDataAction,
				    apcs.UpdUUID,
				    apcs.UpdBy,
				    apcs.UpdDT
				FROM #sGenAgentProfileCommSetMonthly_AgentProfileCommSet apcs

				ALTER TABLE [dbo].[AgentProfileCommSet] ENABLE TRIGGER ALL
			END	
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 
		BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END

	END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT ,
            @sCatchErrorMessage NVARCHAR(4000) ,
            @xstate INT ,
            @sProcedureName VARCHAR(100) ,
            @sRtnCodeLog INT ,
            @sErrMessageLog NVARCHAR(4000);
        
        SET @sErrorNum = ERROR_NUMBER();
		SET @pErrCode = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 70001;
            END;

        SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
            BEGIN
                IF @xstate <> 0
                    ROLLBACK;

                -- Write Log	
					EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
				
            END;
        ELSE
            THROW;             			
                              
    END CATCH;
        
	IF OBJECT_ID('tempdb..#sGenAgentProfileCommSetMonthly_AgentProfileCommSet') IS NOT NULL
		DROP TABLE #sGenAgentProfileCommSetMonthly_AgentProfileCommSet;
END

GO
