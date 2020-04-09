SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitFoodOrder]
	@pXMLOrder			XML,
	@pXMLOrderDtl		XML,
	@pActionType	CHAR(1), -- I/U/D
    @pMainCompNo		INT,     
	@pTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,
		@sXML_FoodOrder				XML,
		@sXML_FoodOrderDtl				XML,
		@sOrderNo				VARCHAR(20),
		@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now()
		

	DECLARE @vDataSet_PitTranFoodOrder TABLE
	(
		RowID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		AgentCodeIn	VARCHAR(14),
		CustType VARCHAR(10),
		CustReferRID BIGINT,
		CustName NVARCHAR(50),
		LocationRID BIGINT,
		RecStatus CHAR(1),
		UpdBy BIGINT,
		UpdDT DATETIME2(7)
	);

	DECLARE @vDataSet_PitTranFoodOrderDtl TABLE
	(
		RowID BIGINT,
		PitTranFoodOrderRID BIGINT,
		OrderItemRID BIGINT,
		Qty INT,
		Amt NUMERIC(18, 4),
		Remark NVARCHAR(50),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		RecordState NVARCHAR(1)
	);

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO @vDataSet_PitTranFoodOrder
	(
		RowID,
		CompNo,
		CageCodeIn,
		AgentCodeIn,
		CustType,
		CustReferRID,
		CustName,
		LocationRID,
		RecStatus,
		UpdBy,
		UpdDT
	)
	SELECT RowID = T.tmp.value('@RowID', 'BIGINT'),
			CompNo = T.tmp.value('@CompNo', 'INT'),
			CageCodeIn = T.tmp.value('@CageCodeIn', 'VARCHAR(14)'),
			AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
			CustType = T.tmp.value('@CustType', 'VARCHAR(10)'),
			CustReferRID = T.tmp.value('@CustReferRID', 'BIGINT'),
			CustName = T.tmp.value('@CustName', 'NVARCHAR(50)'),
			LocationRID = T.tmp.value('@LocationRID', 'BIGINT'),
			RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)'),
			UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
			UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)')
	FROM @pXMLOrder.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;

	INSERT INTO @vDataSet_PitTranFoodOrderDtl
	(
		RowID,
		PitTranFoodOrderRID,
		OrderItemRID,
		Qty,
		Amt,
		Remark,
		UpdBy,
		UpdDT,
		RecordState
	)
	SELECT RowID = T.tmp.value('@RowID', 'BIGINT'),
		   PitTranFoodOrderRID = T.tmp.value('@PitTranFoodOrderRID', 'BIGINT'),
		   OrderItemRID = T.tmp.value('@OrderItemRID', 'BIGINT'),
		   Qty = T.tmp.value('@Qty', 'INT'),
		   Amt = T.tmp.value('@Amt', 'NUMERIC(18, 4)'),
		   Remark = T.tmp.value('@Remark', 'NVARCHAR(50)'),
		   UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
		   UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
		   RecordState = T.tmp.value('@RecordState', 'NVARCHAR(1)')
	FROM @pXMLOrderDtl.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;

	CREATE TABLE #sPitTranFoodOrder (
		RowID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		OrderTranNo VARCHAR(20),
		AgentCodeIn	VARCHAR(14),
		CustType VARCHAR(10),
		CustReferRID BIGINT,
		CustName NVARCHAR(50),
		LocationRID BIGINT,
		CrtTimestamp DATETIME2(7),
		RecStatus CHAR(1),
		UpdBy BIGINT,
		UpdDT DATETIME2(7)
	)

	CREATE TABLE #sPitTranFoodOrderDtl (
		RowID BIGINT,
		PitTranFoodOrderRID BIGINT,
		OrderItemRID BIGINT,
		Qty INT,
		Amt NUMERIC(18, 4),
		Remark NVARCHAR(50),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		RecordState CHAR(1)
	)

	CREATE TABLE #sRowID (
		RowID BIGINT
	)
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

      
				        
	
			SET @sOrderNo = ''
			exec [spa].[GetAutoGenRefNo] 0, '', '', 'FO', @sOrderNo output;

					;WITH ctePitTranFoodOrder AS (
					SELECT 
					0 AS RowID,
				    vsptrfo.CompNo,
					vsptrfo.CageCodeIn,
					@sOrderNo AS OrderTranNo,
					AgentCodeIn,
				    vsptrfo.CustType,
					vsptrfo.CustReferRID,
					vsptrfo.CustName,
					vsptrfo.LocationRID,
					dbo.fnUTC8Now() AS CrtTimestamp,
					vsptrfo.RecStatus,
				    vsptrfo.UpdBy,
				    @sUpdDT AS UpdDT,
					'I' AS RecordState
					FROM @vDataSet_PitTranFoodOrder vsptrfo
					WHERE
					vsptrfo.RowID = 0 AND @pActionType = 'I'
					UNION ALL            
					SELECT 
					vsptrfo.RowID,
					ptfo.CompNo,
					ptfo.CageCodeIn,
					ptfo.OrderTranNo,
					ptfo.AgentCodeIn,
				    vsptrfo.CustType,
					vsptrfo.CustReferRID,
					vsptrfo.CustName,
					vsptrfo.LocationRID,
					ptfo.CrtTimestamp,
					vsptrfo.RecStatus,
				    vsptrfo.UpdBy,
				    @sUpdDT AS UpdDT,
					'U' AS RecordState
					FROM @vDataSet_PitTranFoodOrder vsptrfo
					INNER JOIN dbo.PitTranFoodOrder ptfo
					ON ptfo.RowID = vsptrfo.RowID
					WHERE vsptrfo.RowID > 0 AND @pActionType = 'U'
				)

                INSERT  INTO #sPitTranFoodOrder
                (
                    RowID,
                    CompNo,
                    CageCodeIn,
                    OrderTranNo,
					AgentCodeIn,
                    CustType,
                    CustReferRID,
                    CustName,
                    LocationRID,
                    CrtTimestamp,
                    RecStatus,
                    UpdBy,
                    UpdDT
                   
                )           
                SELECT  
					cptfo.RowID,
                    cptfo.CompNo,
                    cptfo.CageCodeIn,
                    cptfo.OrderTranNo,
					cptfo.AgentCodeIn,
                    cptfo.CustType,
                    cptfo.CustReferRID,
                    cptfo.CustName,
                    cptfo.LocationRID,
                    cptfo.CrtTimestamp,
                    cptfo.RecStatus,
                    cptfo.UpdBy,
                    cptfo.UpdDT
                 
                FROM ctePitTranFoodOrder cptfo



				SET @sXML_FoodOrder = ''
				SELECT @sXML_FoodOrder = (
					SELECT 
 					sptfo.RowID,
                    sptfo.CompNo,
                    sptfo.CageCodeIn,
                    sptfo.OrderTranNo,
					sptfo.AgentCodeIn,
                    sptfo.CustType,
                    sptfo.CustReferRID,
                    sptfo.CustName,
                    sptfo.LocationRID,
                    sptfo.CrtTimestamp,
                    sptfo.RecStatus,
                    sptfo.UpdBy,
                    sptfo.UpdDT
					FROM #sPitTranFoodOrder sptfo
					FOR XML RAW('Record'),
						ROOT('DataSet')
					);	


			 IF @sBeginTranCount = 0 BEGIN
			 BEGIN TRAN
			 END
			
				INSERT INTO #sRowID
				(
				    RowID
				)	
				EXEC spa.SetPitTranFoodOrder @pXML = @sXML_FoodOrder,                 -- xml
				                             @pActionType = @pActionType,            -- char(1)
				                             @pMainCompNo = @pMainCompNo,             -- int
				                             @pTestMode = @pTestMode,               -- int
				                             @pIsReturnRID = 'Y',           -- char(1)
				                             @pNonceToken = '',            -- varchar(64)
				                             @pErrCode = @pErrCode OUTPUT, -- int
				                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
				

				UPDATE vsptrfod 
				SET PitTranFoodOrderRID = sr.RowID  from @vDataSet_PitTranFoodOrderDtl vsptrfod
				INNER JOIN #sRowID sr ON 1 = 1

		
					;WITH ctePitTranFoodOrderDtl AS (
					SELECT 
					0 AS RowID,
					vsptrfod.PitTranFoodOrderRID,
					vsptrfod.OrderItemRID,
					vsptrfod.Qty,
					vsptrfod.Amt,
					vsptrfod.Remark,
					vsptrfod.UpdBy,
					@sUpdDT AS UpdDT,
					'I' AS RecordState
					FROM @vDataSet_PitTranFoodOrderDtl vsptrfod
					INNER JOIN #sRowID sr ON 1 = 1
					WHERE
					vsptrfod.RowID = 0 AND vsptrfod.RecordState = 'I'
					UNION ALL            
					SELECT 
					vsptrfod.RowID,
					ptfod.PitTranFoodOrderRID,
					vsptrfod.OrderItemRID,
					vsptrfod.Qty,
					vsptrfod.Amt,
					vsptrfod.Remark,
					vsptrfod.UpdBy,
				    @sUpdDT AS UpdDT,
					'U' AS RecordState
					FROM @vDataSet_PitTranFoodOrderDtl vsptrfod
					INNER JOIN dbo.PitTranFoodOrderDtl ptfod
					ON ptfod.RowID = vsptrfod.RowID
					WHERE vsptrfod.RowID > 0 AND vsptrfod.PitTranFoodOrderRID > 0 AND vsptrfod.RecordState = 'U'
				)

				INSERT INTO #sPitTranFoodOrderDtl
				(
				    RowID,
				    PitTranFoodOrderRID,
				    OrderItemRID,
				    Qty,
				    Amt,
				    Remark,
				    UpdBy,
				    UpdDT,
				    RecordState
				)
				SELECT 
					RowID,
					PitTranFoodOrderRID,
					OrderItemRID,
					Qty,
					Amt,
					Remark,
					UpdBy,
					UpdDT,
					RecordState
				FROM ctePitTranFoodOrderDtl

	
				SET @sXML_FoodOrderDtl = ''
				SELECT @sXML_FoodOrderDtl = (
					SELECT 
 					sptfod.RowID,
					sptfod.PitTranFoodOrderRID,
					sptfod.OrderItemRID,
					sptfod.Qty,
					sptfod.Amt,
					sptfod.Remark,
					sptfod.UpdBy,
					sptfod.UpdDT,
					sptfod.RecordState
					FROM #sPitTranFoodOrderDtl sptfod
					FOR XML RAW('Record'),
						ROOT('DataSet')
					);	


				EXEC spa.SetPitTranFoodOrderDtl @pXML = @sXML_FoodOrderDtl,                 -- xml
				                                @pMainCompNo = @pMainCompNo,             -- int
				                                @pTestMode = @pTestMode,               -- int
				                                @pIsReturnRID = 'N',           -- char(1)
				                                @pNonceToken = '',            -- varchar(64)
				                                @pErrCode = @pErrCode OUTPUT, -- int
				                                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END



	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
		
    END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage	NVARCHAR(4000);
     
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

	IF OBJECT_ID('tempdb..#sPitTranFoodOrder') IS NOT NULL 
		DROP TABLE #sPitTranFoodOrder

	IF OBJECT_ID('tempdb..#sPitTranFoodOrderDtl') IS NOT NULL 
		DROP TABLE #sPitTranFoodOrderDtl

	IF OBJECT_ID('tempdb..#sRowID') IS NOT NULL 
		DROP TABLE #sRowID

END










GO
