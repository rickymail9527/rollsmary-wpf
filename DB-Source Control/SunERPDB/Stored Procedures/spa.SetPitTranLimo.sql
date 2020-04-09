SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranLimo]
	@pXML			XML,
    @pActionType	CHAR(1), -- I/U/D
    @pMainCompNo	INT,
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pIsReturnRID	CHAR(1) = 'Y',
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'PitTranLimo', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetPitTranLimo TABLE(
        wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		LimoTranNo			VARCHAR(20), 
		BookingAgentCodeIn	VARCHAR(14), 
		CustType			VARCHAR(10), 
		ReferRID			BIGINT, 
		CustName			NVARCHAR(50), 
		BookingCustName		NVARCHAR(50), 
		BookingTelNo		VARCHAR(30), 
		BookingDT			DATETIME2(7), 
		RequestUsrRID		BIGINT, 
		Remark				NVARCHAR(500), 
		RecStatus			CHAR(1), 
		UUID				VARCHAR(30), 
		OrderRID			BIGINT, 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitTranLimo
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    LimoTranNo,
	    BookingAgentCodeIn,
	    CustType,
	    ReferRID,
	    CustName,
	    BookingCustName,
	    BookingTelNo,
	    BookingDT,
	    RequestUsrRID,
	    Remark,
	    RecStatus,
	    UUID,
	    OrderRID,
	    UpdBy,
	    UpdDT
	)
	SELECT
		RowID					= T.tmp.value('@RowID',					'BIGINT'), 
		CompNo					= T.tmp.value('@CompNo',				'INT'), 
		CageCodeIn				= T.tmp.value('@CageCodeIn',			'VARCHAR(14)'), 
		LimoTranNo				= T.tmp.value('@LimoTranNo',			'VARCHAR(20)'), 
		BookingAgentCodeIn		= T.tmp.value('@BookingAgentCodeIn',	'VARCHAR(14)'), 
		CustType				= T.tmp.value('@CustType',				'VARCHAR(10)'), 
		ReferRID				= T.tmp.value('@ReferRID',				'BIGINT'), 
		CustName				= T.tmp.value('@CustName',				'NVARCHAR(50)'), 
		BookingCustName			= T.tmp.value('@BookingCustName',		'NVARCHAR(50)'), 
		BookingTelNo			= T.tmp.value('@BookingTelNo',			'VARCHAR(30)'), 
		BookingDT				= T.tmp.value('@BookingDT',				'DATETIME2(7)'), 
		RequestUsrRID			= T.tmp.value('@RequestUsrRID',			'BIGINT'), 
		Remark					= T.tmp.value('@Remark',				'NVARCHAR(500)'), 
		RecStatus				= T.tmp.value('@RecStatus',				'CHAR(1)'), 
		UUID					= T.tmp.value('@UUID',					'VARCHAR(30)'), 
		OrderRID				= T.tmp.value('@OrderRID',				'BIGINT'), 
		UpdBy					= T.tmp.value('@UpdBy',					'BIGINT'), 
		UpdDT					= T.tmp.value('@UpdDT',					'DATETIME2(7)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
        
        IF @pActionType = 'I' BEGIN
			-- Set RowID by Sequence
			UPDATE @vDataSet_SetPitTranLimo SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM @vDataSet_SetPitTranLimo
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
				
				UPDATE @vDataSet_SetPitTranLimo SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
                SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
			
			-- MAIN Logic here, example here is inserting dataset to eChipTran
			INSERT INTO dbo.PitTranLimo
			(
			    RowID,
			    CompNo,
			    CageCodeIn,
			    LimoTranNo,
			    CrtTimestamp,
			    BookingAgentCodeIn,
			    CustType,
			    ReferRID,
			    CustName,
			    BookingCustName,
			    BookingTelNo,
			    BookingDT,
			    RequestUsrRID,
			    Remark,
			    RecStatus,
			    UUID,
			    OrderRID,
			    UpdBy,
			    UpdDT
			)
			SELECT
                RowID,
                CompNo,
                CageCodeIn,
                LimoTranNo,
                dbo.fnUTC8Now(),
                BookingAgentCodeIn,
                CustType,
                ReferRID,
                CustName,
                BookingCustName,
                BookingTelNo,
                BookingDT,
                RequestUsrRID,
                Remark,
                RecStatus,
                UUID,
                OrderRID,
                UpdBy,
                @sUpdDt
			FROM
				@vDataSet_SetPitTranLimo
        END
        ELSE IF @pActionType = 'U' BEGIN
        	-- Comment field(s) not allow to update
        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				ptl
            SET
				BookingAgentCodeIn = tmp.BookingAgentCodeIn, 
				CustType = tmp.CustType, 
				ReferRID = tmp.ReferRID, 
				CustName = tmp.CustName, 
				BookingCustName = tmp.BookingCustName, 
				BookingTelNo = tmp.BookingTelNo, 
				BookingDT = tmp.BookingDT, 
				RequestUsrRID = tmp.RequestUsrRID, 
				Remark = tmp.Remark, 
				RecStatus = tmp.RecStatus, 
				UUID = tmp.UUID, 
				OrderRID = tmp.OrderRID, 
				UpdBy = tmp.UpdBy, 
				UpdDT = @sUpdDt
            FROM
            	dbo.PitTranLimo ptl
            INNER JOIN
            	@vDataSet_SetPitTranLimo tmp ON ptl.RowID = tmp.RowID
        END
        ELSE IF @pActionType = 'D' BEGIN

            SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
        END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID = RowID
			FROM
        		@vDataSet_SetPitTranLimo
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

		   

END


GO
