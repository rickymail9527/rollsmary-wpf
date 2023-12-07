SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitFoodOrder]
	@pXMLOrder			XML,
	@pXMLOrderDtl		XML,
	@pActionType		CHAR(1), -- I/U/D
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
		@sXML_FoodOrder			XML,
		@sXML_FoodOrderDtl		XML,
		@sOrderNo				VARCHAR(20),
		@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now(),
		@sLoopStart				INT = 1,
		@sLoopCount				INT = 1,
		@sCurrSeqNo				INT,
		@sOrderCompNo			INT
		

	DECLARE @vDataSet_PitTranFoodOrder TABLE
	(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT,
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		AgentCodeIn			VARCHAR(14),
		CustType			VARCHAR(10),
		CustReferRID		BIGINT,
		CustName			NVARCHAR(50),
		LocationName		NVARCHAR(500), 
		RecStatus			CHAR(1),
		UpdBy				BIGINT,
		UpdDT				DATETIME2(7),
		SeqNo				INT,
		OrderTranNo			VARCHAR(20)
	);

	DECLARE @vDataSet_PitTranFoodOrderDtl TABLE
	(
		RowID					BIGINT,
		PitTranFoodOrderRID		BIGINT,
		OrderItemRID			BIGINT,
		Qty						INT,
		Amt						NUMERIC(18, 4),
		Remark					NVARCHAR(50),
		RecStatus				CHAR(1),
		UpdBy					BIGINT,
		UpdDT					DATETIME2(7),
		SeqNo					INT,
		RecordState				VARCHAR(1)
	);
	
	CREATE TABLE #sRowID (
		RowID BIGINT
	)

	CREATE TABLE #sRtnRowID (
		RowID BIGINT
	)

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
		LocationName, -- updated on 16/04/2020
		RecStatus,
		UpdBy,
		UpdDT,
		SeqNo,
		OrderTranNo
	)
	SELECT 
		RowID			= T.tmp.value('@RowID',			'BIGINT'),
		CompNo			= T.tmp.value('@CompNo',		'INT'),
		CageCodeIn		= T.tmp.value('@CageCodeIn',	'VARCHAR(14)'),
		AgentCodeIn		= T.tmp.value('@AgentCodeIn',	'VARCHAR(14)'),
		CustType		= T.tmp.value('@CustType',		'VARCHAR(10)'),
		CustReferRID	= T.tmp.value('@CustReferRID',	'BIGINT'),
		CustName		= T.tmp.value('@CustName',		'NVARCHAR(50)'),
		LocationName	= T.tmp.value('@LocationName',	'NVARCHAR(500)'), -- updated on 16/04/2020
		RecStatus		= T.tmp.value('@RecStatus',		'CHAR(1)'),
		UpdBy			= T.tmp.value('@UpdBy',			'BIGINT'),
		UpdDT			= T.tmp.value('@UpdDT',			'DATETIME2(7)'),
		SeqNo			= T.tmp.value('@SeqNo',			'INT'),
		OrderTranNo		= T.tmp.value('@OrderTranNo',	'VARCHAR(20)')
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
		RecStatus,
		UpdBy,
		UpdDT,
		SeqNo,
		RecordState
	)
	SELECT 
		RowID					= T.tmp.value('@RowID',					'BIGINT'),
		PitTranFoodOrderRID		= T.tmp.value('@PitTranFoodOrderRID',	'BIGINT'),
		OrderItemRID			= T.tmp.value('@OrderItemRID',			'BIGINT'),
		Qty						= T.tmp.value('@Qty',					'INT'),
		Amt						= T.tmp.value('@Amt',					'NUMERIC(18, 4)'),
		Remark					= T.tmp.value('@Remark',				'NVARCHAR(50)'),
		RecStatus				= T.tmp.value('@RecStatus',				'CHAR(1)'),
		UpdBy					= T.tmp.value('@UpdBy',					'BIGINT'),
		UpdDT					= T.tmp.value('@UpdDT',					'DATETIME2(7)'),
		SeqNo					= T.tmp.value('@SeqNo',					'INT'),
		RecordState				= T.tmp.value('@RecordState',			'NVARCHAR(1)')
	FROM @pXMLOrderDtl.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0 BEGIN
			 BEGIN TRAN
		END

		SET @sLoopStart = 1
		SELECT @sLoopCount = COUNT(*) FROM @vDataSet_PitTranFoodOrder vdsptfo

		WHILE (@sLoopStart <= @sLoopCount)
		BEGIN
	
			SET @sOrderNo = ''
			SELECT 
				@sCurrSeqNo = vdsptfo.SeqNo,
				@sOrderCompNo = vdsptfo.CompNo,
				@sOrderNo = ISNULL(vdsptfo.OrderTranNo, '')
			FROM @vDataSet_PitTranFoodOrder vdsptfo
			WHERE vdsptfo.wRowNum = @sLoopStart

			IF (@sOrderNo = '')
			BEGIN
				EXEC [spa].[GetAutoGenRefNo] @sOrderCompNo, '', '', 'FO', @sOrderNo output;
			END

			SET @sXML_FoodOrder = ''
			SELECT @sXML_FoodOrder = (
				SELECT 
					vdsptfo.RowID,
					vdsptfo.CompNo,
					vdsptfo.CageCodeIn,
					CASE WHEN ISNULL(vdsptfo.OrderTranNo, '') = '' THEN @sOrderNo ELSE vdsptfo.OrderTranNo END AS OrderTranNo,
					vdsptfo.AgentCodeIn,
					vdsptfo.CustType,
					vdsptfo.CustReferRID,
					vdsptfo.CustName,
					vdsptfo.LocationName,
					dbo.fnUTC8Now() AS CrtTimestamp,
					vdsptfo.RecStatus,
					vdsptfo.UpdBy,
					@sUpdDT AS UpdDT
				FROM @vDataSet_PitTranFoodOrder vdsptfo
				WHERE vdsptfo.wRowNum = @sLoopStart
				FOR XML RAW('Record'), ROOT('DataSet')
				);

			TRUNCATE TABLE #sRowID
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

			INSERT INTO #sRtnRowID
			(
			    RowID
			)
			SELECT * FROM #sRowID sri

			UPDATE vdsptfod 
			SET vdsptfod.PitTranFoodOrderRID = sr.RowID  
			FROM @vDataSet_PitTranFoodOrderDtl vdsptfod, #sRowID sr
			WHERE vdsptfod.SeqNo = @sCurrSeqNo

			SET @sXML_FoodOrderDtl = ''
			SELECT @sXML_FoodOrderDtl = (
				SELECT 
					vdsptfod.RowID,
                    vdsptfod.PitTranFoodOrderRID,
                    vdsptfod.OrderItemRID,
                    vdsptfod.Qty,
                    vdsptfod.Amt,
                    vdsptfod.Remark,
					vdsptfod.RecStatus,
                    vdsptfod.UpdBy,
                    @sUpdDT AS UpdDT,
                    vdsptfod.RecordState 
				FROM @vDataSet_PitTranFoodOrderDtl vdsptfod
				WHERE vdsptfod.SeqNo = @sCurrSeqNo
				FOR XML RAW('Record'),	ROOT('DataSet')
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

			SET @sLoopStart = @sLoopStart + 1	
		END

		SELECT srri.RowID FROM #sRtnRowID srri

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
			   
		SELECT @sErrorMessage

        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
			THROW
    END CATCH

	IF OBJECT_ID('tempdb..#sRowID') IS NOT NULL 
		DROP TABLE #sRowID

	IF OBJECT_ID('tempdb..#sRtnRowID') IS NOT NULL 
		DROP TABLE #sRtnRowID

END
GO
