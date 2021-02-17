SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SetAgentBenefitsAction]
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


--DECLARE
--	@pXML			XML = 
--	N'<DataSet>
--	<Record AgentCodeIn="4000029819" ImportRid="73143" ConditionValue="G02" BenefitCategory="Gift" BenefitTypeName="尊貴升級禮品" BenefitTypeIconUrl="http://cdn.lawyer5.cn/benefitGiftNew.png" 
--	CountTotal="1" CountUnused="0" CountExchanging="0" CountExchanged="2"></Record>
--	<Record AgentCodeIn="4000029818" ImportRid="73145" ConditionValue="G02" BenefitCategory="Gift" BenefitTypeName="尊貴升級禮品" BenefitTypeIconUrl="http://cdn.lawyer5.cn/benefitGiftNew.png" 
--	CountTotal="1" CountUnused="1" CountExchanging="1" CountExchanged="2"></Record>
--	<Record AgentCodeIn="4000029818" ImportRid="5249" ConditionValue="G03" BenefitCategory="Booking" BenefitTypeName="酒店客房住宿一晚" BenefitTypeIconUrl="http://cdn.lawyer5.cn/benefitHotelNew.png" 
--	CountTotal="1" CountUnused="0" CountExchanging="1" CountExchanged="1"></Record>
--	</DataSet>',
--    @pMainCompNo	INT = 10,
--	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
--	@pRtnRowID		CHAR(1) = 'Y',
--    @pNonceToken	VARCHAR(64) = '', 
--    @pErrCode		INT = 0 ,
--    @pErrMsg		NVARCHAR(200) = ''

	DECLARE
    	@sBeginTranCount		INT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now();
	DECLARE @vDataSet_SetAgentBenefits TABLE
		(
			wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY ,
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
			UsedTime DATETIME2(7)
		);

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetAgentBenefits 
	(
	AgentCodeIn ,
	ImportRid ,
	ConditionValue ,
	BenefitCategory ,
	BenefitTypeName ,
	BenefitTypeIconUrl ,
	CountTotal ,
	CountUnused ,
	CountExchanging ,
	CountExchanged,
	UsedTime 
	)
	SELECT 
	AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)') ,
	ImportRid = T.tmp.value('@ImportRid', 'BIGINT') ,
	ConditionValue = T.tmp.value('@ConditionValue', 'VARCHAR(50)') ,
	BenefitCategory = T.tmp.value('@BenefitCategory', 'VARCHAR(50)') ,
	BenefitTypeName = T.tmp.value('@BenefitTypeName', 'NVARCHAR(100)') ,
	BenefitTypeIconUrl = T.tmp.value('@BenefitTypeIconUrl', 'VARCHAR(500)') ,
	CountTotal = T.tmp.value('@CountTotal', 'INT') ,
	CountUnused = T.tmp.value('@CountUnused', 'INT') ,
	CountExchanging = T.tmp.value('@CountExchanging', 'INT') ,
	CountExchanged = T.tmp.value('@CountExchanged', 'INT'),
	UsedTime= T.tmp.value('@UsedTime', 'DATETIME2(7)')
	FROM   @pXML.nodes('/DataSet/Record') T(tmp)
	WHERE  T.tmp.value('@AgentCodeIn', 'VARCHAR(14)') IS NOT NULL;

	UPDATE @vDataSet_SetAgentBenefits SET UsedTime = null WHERE UsedTime = '1900-01-01'  --默認時間清空

	CREATE TABLE #sTmpUpdatedDataSetRecord (
		RowID		BIGINT,
		ImportRid	BIGINT,
		RecordState CHAR(1)
	)
	CREATE TABLE #sTmpSetAgentBenefits (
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
	)

	CREATE TABLE #sRtnRowID (
		RowID		BIGINT
	)
	
	;WITH cteInsertRecord AS (
	SELECT 0 AS RowID , tmp.ImportRid 
           FROM @vDataSet_SetAgentBenefits tmp
		   LEFT JOIN SUNERP_Warehouse.dbo.AgentBenefits ab
		   ON tmp.ImportRid = ab.ImportRid
		   WHERE ab.ImportRid IS NULL
	),
	cteImportRidMatchList AS (
	SELECT ab.RowID, tmp.ImportRid , ab.RecStatus
    FROM @vDataSet_SetAgentBenefits tmp
	inner JOIN SUNERP_Warehouse.dbo.AgentBenefits ab
	ON tmp.ImportRid = ab.ImportRid 
	AND tmp.AgentCodeIn = ab.AgentCodeIn
	),
	cteRevertStatusChecking AS ( --對家T左條record又A返
	SELECT cirmal.ImportRid FROM cteImportRidMatchList cirmal
	WHERE cirmal.RecStatus = 'A' 
	),
	cteRevertStatusList AS ( --對家T左條record又A返
	SELECT cirml.RowID AS RowID , cirml.ImportRid  FROM cteImportRidMatchList cirml
	LEFT JOIN cteRevertStatusChecking crsc
	ON crsc.ImportRid = cirml.ImportRid
	WHERE crsc.ImportRid IS NULL
	),
	cteUpdateRecord AS (
	SELECT ab. RowID, tmp.ImportRid 
        FROM @vDataSet_SetAgentBenefits tmp
		inner JOIN SUNERP_Warehouse.dbo.AgentBenefits ab
		ON tmp.ImportRid = ab.ImportRid 
		AND tmp.AgentCodeIn = ab.AgentCodeIn
		AND ab.RecStatus = 'A' 
		WHERE 
		ab.ConditionValue != tmp.ConditionValue
		OR ab.BenefitCategory != tmp.BenefitCategory
		OR ab.BenefitTypeName != tmp.BenefitTypeName
		OR ab.BenefitTypeIconUrl != tmp.BenefitTypeIconUrl
		OR ab.CountTotal != tmp.CountTotal
		OR ab.CountUnused != tmp.CountUnused
		OR ab.CountExchanging != tmp.CountExchanging
		OR ab.CountExchanged != tmp.CountExchanged		
	),
	cteDeleteRecord AS (
	SELECT ab.RowID AS RowID , ab.ImportRid 
		FROM SUNERP_Warehouse.dbo.AgentBenefits ab
		LEFT JOIN @vDataSet_SetAgentBenefits tmp
		ON tmp.ImportRid = ab.ImportRid
		WHERE tmp.ImportRid IS NULL AND ab.RecStatus = 'A'
	)
	INSERT INTO #sTmpUpdatedDataSetRecord ( RowID ,
	                                        ImportRid,
											RecordState )
	SELECT RowID ,
           ImportRid, 
		   'I' AS RecordState FROM cteInsertRecord
	UNION 
	SELECT RowID ,
           ImportRid,
		   'U' AS RecordState FROM cteUpdateRecord
	UNION 
	SELECT RowID ,
           ImportRid,
		   'D' AS RecordState FROM cteDeleteRecord
	UNION 
	SELECT RowID ,
           ImportRid,
		   'U' AS RecordState FROM cteRevertStatusList


	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
        
		INSERT INTO #sTmpSetAgentBenefits ( RowID ,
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
		                                    UpdDT ,
											UsedTime,
		                                    RecordState )
		
		SELECT 0 ,
               vdssab.AgentCodeIn ,
		       vdssab.ImportRid ,
		       vdssab.ConditionValue ,
		       vdssab.BenefitCategory ,
		       vdssab.BenefitTypeName ,
		       vdssab.BenefitTypeIconUrl ,
		       vdssab.CountTotal ,
		       vdssab.CountUnused ,
		       vdssab.CountExchanging ,
		       vdssab.CountExchanged ,
		       'A' ,
		       @sUpdDt,
			   vdssab.UsedTime,
			   'I' 	   
			   FROM #sTmpUpdatedDataSetRecord tmp
			   INNER JOIN @vDataSet_SetAgentBenefits vdssab
			   ON tmp.ImportRid = vdssab.ImportRid
			   WHERE tmp.RowID = 0	AND tmp.RecordState = 'I'

		INSERT INTO #sTmpSetAgentBenefits ( RowID ,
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
		                                    UpdDT ,
											UsedTime,
		                                    RecordState )
		SELECT tmp.RowID ,
               vdssab.AgentCodeIn ,
		       vdssab.ImportRid ,
		       vdssab.ConditionValue ,
		       vdssab.BenefitCategory ,
		       vdssab.BenefitTypeName ,
		       vdssab.BenefitTypeIconUrl ,
		       vdssab.CountTotal ,
		       vdssab.CountUnused ,
		       vdssab.CountExchanging ,
		       vdssab.CountExchanged ,
		       'A' ,
		       @sUpdDt,
			   vdssab.UsedTime,
			   'U' 	   
			   FROM #sTmpUpdatedDataSetRecord tmp
			   INNER JOIN @vDataSet_SetAgentBenefits vdssab
			   ON tmp.ImportRid = vdssab.ImportRid
			   WHERE tmp.RowID <> 0 AND tmp.RecordState = 'U'

		INSERT INTO #sTmpSetAgentBenefits ( RowID ,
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
		                                    UpdDT ,
											UsedTime,
		                                RecordState )
		SELECT ab.RowID ,
        ab.AgentCodeIn ,
		ab.ImportRid ,
		ab.ConditionValue ,
		ab.BenefitCategory ,
		ab.BenefitTypeName ,
		ab.BenefitTypeIconUrl ,
		ab.CountTotal ,
		ab.CountUnused ,
		ab.CountExchanging ,
		ab.CountExchanged ,
		'T' ,
		@sUpdDt,
		ab.UsedTime,
		'D' 	   
		FROM #sTmpUpdatedDataSetRecord tmp
		INNER JOIN SUNERP_Warehouse.dbo.AgentBenefits ab
		ON tmp.ImportRid = ab.ImportRid
		WHERE tmp.RowID <> 0 AND tmp.RecordState = 'D'

		DECLARE @sXML XML = ''
			SELECT @sXML = (
				SELECT
					RowID ,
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
                    UpdDT ,
					UsedTime ,
                    RecordState FROM #sTmpSetAgentBenefits
				FOR XML RAW('Record'), ROOT('DataSet')
			);
		INSERT INTO #sRtnRowID ( RowID )   
		EXEC apiSet.SetAgentBenefits @pXML = @sXML ,                 -- xml
		                          @pMainCompNo = @pMainCompNo ,             -- int
		                          @pTestMode = @pTestMode ,               -- int
		                          @pRtnRowID = @pRtnRowID ,              -- char(1)
		                          @pNonceToken = '' ,            -- varchar(64)
		                          @pErrCode = @pErrCode OUTPUT , -- int
		                          @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
		IF @pErrCode > 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;


       IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;
		
		IF @pRtnRowID = 'Y' BEGIN
		SELECT RowID FROM #sRtnRowID
		END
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

	IF OBJECT_ID('tempdb..#sTmpUpdatedDataSetRecord') IS NOT NULL
    DROP TABLE #sTmpUpdatedDataSetRecord
	IF OBJECT_ID('tempdb..#sTmpSetAgentBenefits') IS NOT NULL
    DROP TABLE #sTmpSetAgentBenefits;	
	IF OBJECT_ID('tempdb..#sRtnRowID') IS NOT NULL
    DROP TABLE #sRtnRowID;	
	
	
END;
GO
