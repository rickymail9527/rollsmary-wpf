SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SetAgentBenefits]
    --2020-06-10 OP#38618,[新會籍] 禮遇清單新增兌換日期
	@pXML			XML,
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pRtnRowID		CHAR(1),
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now();
	DECLARE @vDataSet_SetAgentBenefits TABLE
		(
			wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY ,
			RowID BIGINT,
			AgentCodeIn VARCHAR(14) ,
			ImportRid BIGINT ,
			ConditionValue VARCHAR(50) ,
			BenefitCategory VARCHAR(50) ,
			BenefitTypeName NVARCHAR(100) ,
			BenefitTypeIconUrl VARCHAR(500) ,
			CountTotal INT ,
			CountUnused INT ,
			CountExchanging INT ,
			CountExchanged INT ,
			RecStatus CHAR(1) ,
			UpdDT DATETIME2(7),
			UsedTime DATETIME2(7),
			RecordState CHAR(1)
		);

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetAgentBenefits 
	(
		RowID,
		AgentCodeIn ,
		ImportRid ,
		ConditionValue ,
		BenefitCategory ,
		BenefitTypeName ,
		BenefitTypeIconUrl ,
		CountTotal ,
		CountUnused ,
		CountExchanging ,
		CountExchanged ,
		RecStatus ,
		UpdDT,
		UsedTime,
		RecordState
	)
	SELECT 
		RowID = T.tmp.value('@RowID', 'BIGINT') ,
		AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)') ,
		ImportRid = T.tmp.value('@ImportRid', 'BIGINT') ,
		ConditionValue = T.tmp.value('@ConditionValue', 'VARCHAR(50)') ,
		BenefitCategory = T.tmp.value('@BenefitCategory', 'VARCHAR(50)') ,
		BenefitTypeName = T.tmp.value('@BenefitTypeName', 'NVARCHAR(100)') ,
		BenefitTypeIconUrl = T.tmp.value('@BenefitTypeIconUrl', 'VARCHAR(500)') ,
		CountTotal = T.tmp.value('@CountTotal', 'INT') ,
		CountUnused = T.tmp.value('@CountUnused', 'INT') ,
		CountExchanging = T.tmp.value('@CountExchanging', 'INT') ,
		CountExchanged = T.tmp.value('@CountExchanged', 'INT') ,
		RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)') ,
		UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
		UsedTime = T.tmp.value('@UsedTime', 'DATETIME2(7)'),
		RecordState = T.tmp.value('@RecordState', 'CHAR(1)')
	FROM   @pXML.nodes('/DataSet/Record') T(tmp)
	WHERE  T.tmp.value('@AgentCodeIn', 'VARCHAR(14)') IS NOT NULL;

	UPDATE @vDataSet_SetAgentBenefits SET UsedTime = null WHERE UsedTime = '1900-01-01'  --默認時間清空


	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;

		DECLARE @sImportRid BIGINT 

		SELECT TOP 1 @sImportRid = ImportRid
		FROM @vDataSet_SetAgentBenefits

		--checking
		IF (
		SELECT COUNT(1) 
		FROM @vDataSet_SetAgentBenefits tmp
		INNER JOIN SUNERP_Warehouse.dbo.AgentBenefits ab
		ON tmp.ImportRid = ab.ImportRid
		WHERE ab.RecStatus = 'A' AND tmp.RecordState = 'I') > 0
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'Duplicated ImportRid is not Allowed  (' +  CAST(@sImportRid AS VARCHAR(20))+ ') ';
			RAISERROR(@pErrMsg, 11, 1);
		END;

        --Insert
		INSERT INTO SUNERP_Warehouse.dbo.AgentBenefits ( CrtTimestamp ,
		                            AgentCodeIn ,
		                            ImportRid ,
		                            ConditionValue ,
		                            BenefitCategory ,
		                            BenefitTypeName ,
		                            BenefitTypeIconUrl ,
		                            CountTotal ,
		                            CountUnused ,
		                            CountExchanging ,
		                            CountExchanged ,
		                            RecStatus ,
		                            UpdDT,
									UsedTime)
		SELECT 
			@sUpdDt ,
            AgentCodeIn ,
            ImportRid ,
            ConditionValue ,
            BenefitCategory ,
            BenefitTypeName ,
            BenefitTypeIconUrl ,
            CountTotal ,
            CountUnused ,
            CountExchanging ,
            CountExchanged ,
            'A' ,
            UpdDT,
			UsedTime
		FROM @vDataSet_SetAgentBenefits
		WHERE 
			RecordState = 'I'

		--Update
		UPDATE ab
		SET 
			ConditionValue = tmp.ConditionValue,
			BenefitCategory = tmp.BenefitCategory,
			BenefitTypeName = tmp.BenefitTypeName,
			BenefitTypeIconUrl = tmp.BenefitTypeIconUrl,
			CountTotal = tmp.CountTotal,
			CountUnused = tmp.CountUnused,
			CountExchanging = tmp.CountExchanging,
			CountExchanged = tmp.CountExchanged,
			RecStatus = ISNULL(tmp.RecStatus, 'A'),
			UpdDT = tmp.UpdDT,
            UsedTime = tmp.UsedTime
		FROM SUNERP_Warehouse.dbo.AgentBenefits ab
		INNER JOIN @vDataSet_SetAgentBenefits tmp
			ON ab.ImportRid = tmp.ImportRid
		WHERE 
			tmp.RecordState = 'U'
			AND tmp.ImportRid <> 0

		--Delete
		UPDATE ab
		SET 
			ab.RecStatus = 'T',
			ab.UpdDT = tmp.UpdDT
		FROM SUNERP_Warehouse.dbo.AgentBenefits ab
		INNER JOIN @vDataSet_SetAgentBenefits tmp
			ON ab.ImportRid = tmp.ImportRid
		WHERE 
			tmp.RecordState = 'D'
			AND tmp.ImportRid <> 0
		
		
		-- Return RowID affected
		IF @pRtnRowID = 'Y' BEGIN
			SELECT ab.RowID FROM SUNERP_Warehouse.dbo.AgentBenefits ab
			INNER JOIN @vDataSet_SetAgentBenefits tmp 
			ON tmp.ImportRid = ab.ImportRid 
		END
       IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;
		
    END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END;
        SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END;
		ELSE
				THROW;
    END CATCH;


END;
GO
