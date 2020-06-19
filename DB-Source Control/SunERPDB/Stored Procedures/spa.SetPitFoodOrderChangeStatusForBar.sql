SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitFoodOrderChangeStatusForBar]
	@pPitTranFoodOrderDtlRIDJson NVARCHAR(MAX),
	@pRecStatus		CHAR(1),
	@pUpdBy			BIGINT,
	@pMainCompNo	INT,
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pIsReturnRID	CHAR(1) = 'Y',-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
--	/*
--	頁面:
--	Pitpad上, 給bar 台或店舖的介面
--	ACTION:完成
--  需check 要否update pittranfoodorder, 如果pittranfoodorderdtl 全部完成 --> update pittranfoodorder
--	分printLocation 出prepareList
--	已取消 --T
--	已完成 --C

	
--	*/

AS
BEGIN
	SET NOCOUNT ON;


	DECLARE	
		@sRequest				XML,	
		@sRequestDtl			XML,
		@sPitTranFoodOrderRID	BIGINT,
		@sBeginTranCount		INT = 0,
		@sUpdDT					DATETIME2 = dbo.fnUTC8Now();
	SET @sBeginTranCount = @@trancount;

	CREATE TABLE #sPitTranFoodOrderDtlData(
		RowID  BIGINT,
		PitTranFoodOrderRID  bigint,
		RecStatus  char(1)
	)
	
	CREATE TABLE #sPitTranFoodOrderDtlRowIDList(
		RowID  BIGINT
	)


	INSERT INTO #sPitTranFoodOrderDtlRowIDList (RowID)
	SELECT  
		    RowID		
	FROM
	OPENJSON(@pPitTranFoodOrderDtlRIDJson)
	WITH (
		RowID	BIGINT	'$.RowID' 				
		);

		



	SELECT TOP 1 @sPitTranFoodOrderRID = ptfod.PitTranFoodOrderRID 
	FROM dbo.PitTranFoodOrderDtl AS ptfod
	INNER JOIN #sPitTranFoodOrderDtlRowIDList AS sptfodril
	ON sptfodril.RowID = ptfod.RowID
	
	INSERT INTO #sPitTranFoodOrderDtlData
	(
	    RowID,
	    PitTranFoodOrderRID,
	    RecStatus
	)
	SELECT 
		RowID,
	    PitTranFoodOrderRID,
	    RecStatus
	FROM dbo.PitTranFoodOrderDtl AS ptfod	
	WHERE ptfod.PitTranFoodOrderRID = @sPitTranFoodOrderRID

	IF (SELECT COUNT(sptfodd.RowID) FROM #sPitTranFoodOrderDtlData AS sptfodd 
	INNER JOIN #sPitTranFoodOrderDtlRowIDList AS sptfodril
	ON sptfodril.RowID = sptfodd.RowID
	WHERE sptfodd.RecStatus = 'P'
	) = 0 
	BEGIN
		SET @pErrCode = 1
		SET @pErrMsg = N'操作已完成，不能更改狀態'
		RAISERROR (@pErrMsg, 16, 1);
	END

	
	UPDATE sptfodd
	SET RecStatus = @pRecStatus
	FROM #sPitTranFoodOrderDtlData sptfodd	
	INNER JOIN #sPitTranFoodOrderDtlRowIDList sptfodrl
	ON sptfodrl.RowID = sptfodd.RowID


	BEGIN TRY
	-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		
			SET @sRequestDtl = ''
			SELECT @sRequestDtl = (
				SELECT 
				ptfod.RowID,
                ptfod.PitTranFoodOrderRID,
                ptfod.OrderItemRID,
                ptfod.Qty,
                ptfod.Amt,
                ptfod.Remark,
				@pRecStatus AS RecStatus,
				@pUpdBy AS UpdBy,
				@sUpdDT AS UpdDT,
				'U' AS RecordState 
				FROM dbo.PitTranFoodOrderDtl AS ptfod 
				INNER JOIN #sPitTranFoodOrderDtlRowIDList sptfodrl
				ON sptfodrl.RowID = ptfod.RowID
				FOR XML RAW('Record'),
				ROOT('DataSet')
				);

			
			EXEC spa.SetPitTranFoodOrderDtl @pXML = @sRequestDtl,                 -- xml
			                                @pMainCompNo = @pMainCompNo,             -- int
			                                @pTestMode = @pTestMode,               -- int
			                                @pIsReturnRID = @pIsReturnRID,           -- char(1)
			                                @pNonceToken = '',            -- varchar(64)
			                                @pErrCode = @pErrCode OUTPUT, -- int
			                                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			IF @pErrCode > 0 BEGIN
				SET @pErrCode = 1;
				RAISERROR (@pErrMsg, 16, 1);
			END

			IF (SELECT COUNT(1) FROM #sPitTranFoodOrderDtlData AS sptfodd
			WHERE sptfodd.RecStatus = 'P') = 0 BEGIN
			
		
			SET @sRequest = ''
			SELECT @sRequest = (
				SELECT 
				ptfo.RowID,
				ptfo.CompNo,
				ptfo.CageCodeIn,
				ptfo.OrderTranNo,
				ptfo.AgentCodeIn,
				ptfo.CustType,
				ptfo.CustReferRID,
				ptfo.CustName,
				ptfo.LocationName, -- updated on 16/04/2020
				'C' AS RecStatus,
				@pUpdBy AS UpdBy,
				@sUpdDT AS UpdDT
				FROM dbo.PitTranFoodOrder ptfo
				WHERE ptfo.RowID = @sPitTranFoodOrderRID
				FOR XML RAW('Record'),
				ROOT('DataSet')
				);

			EXEC spa.SetPitTranFoodOrder @pXML = @sRequest,                 -- xml
										 @pActionType = 'U',            -- char(1)
										 @pMainCompNo = @pMainCompNo,             -- int
										 @pTestMode = @pTestMode,               -- int
										 @pIsReturnRID = 'N',           -- char(1)
										 @pNonceToken = '',            -- varchar(64)
										 @pErrCode = @pErrCode OUTPUT, -- int
										 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF @pErrCode > 0 BEGIN
				SET @pErrCode = 1;
				RAISERROR (@pErrMsg, 16, 1);
			END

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
			@sErrorMessage		NVARCHAR(4000);
        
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

	
	IF OBJECT_ID('tempdb..#sPitTranFoodOrderDtlData') IS NOT NULL
        DROP TABLE #sPitTranFoodOrderDtlData;	
END

GO
