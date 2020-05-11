SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessTeleBetApprovalFundInComplete_Begin] (
/*
	版面：E城出碼確認電投部分做完綜合理財或者借貸單之後要處理的動作

	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200);

	EXEC spa.SetProcessTeleBetApprovalFundInComplete_Begin @pTelebetTranDtlRID = 34000000010038,      -- bigint
													 @pTelebetTranDtlFundInRefXML = N'<DataSet><Record RowID="0" AdmissionID="1001" TelebetTranDtlRID="34000000010038" ActionType="CHIPB" UUID="20181207091350879_3400_STC" UpdBy="100000000" UpdDT="2017-8-28 10:00" RecordState="I"/></DataSet>',
												     @pChipTranMappingXML = NULL,
													 @pIsFundInComplete = 'Y',		--varchar(1)
													 @pMainCompNo = 34,             -- int
													 @pUpdBy = 100000000,			-- bigint
													 @pTestMode = 0,               -- int
													 @pNonceToken = '',            -- varchar(64)
													 @pErrCode = @pErrCode OUTPUT, -- int
													 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	SELECT @pErrCode, @pErrMsg

*/
	@pTelebetTranDtlRID BIGINT,
	@pTelebetTranDtlFundInRefXML XML,
	@pChipTranMappingXML XML,
	@pIsFundInComplete VARCHAR(1) = 'N',
	@pUpdBy			BIGINT,
    @pMainCompNo	INT,
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@sTelebetTranDtlFundInRefXML XML,
		@sChipTranMappingXML XML

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	DECLARE @vDataSet_TelebetTranDtlFundInRef TABLE(
		wRowNum  BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID BIGINT, 
		AdmissionID BIGINT, 
		TelebetTranDtlRID BIGINT, 
		ActionType VARCHAR(20), 
		UUID VARCHAR(30), 
		UpdBy BIGINT, 
		UpdDT DATETIME2(7), 
		RecordState VARCHAR(1)
	)

	DECLARE @vDataSet_ChipTranMapping TABLE(
		wRowNum  BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID BIGINT, 
		ChipTranRid BIGINT, 
		RecType VARCHAR(10), 
		RefRid BIGINT, 
		RefNo VARCHAR(20), 
		RecordState VARCHAR(1)
	)

	INSERT INTO @vDataSet_TelebetTranDtlFundInRef(
		RowID, 
		AdmissionID, 
		TelebetTranDtlRID, 
		ActionType, 
		UUID, 
		UpdBy, 
		UpdDT,
		RecordState 
	)
	SELECT RowID = T.tmp.value('@RowID', 'BIGINT'), 
		AdmissionID = T.tmp.value('@AdmissionID', 'BIGINT'), 
		TelebetTranDtlRID = T.tmp.value('@TelebetTranDtlRID', 'BIGINT'), 
		ActionType = T.tmp.value('@ActionType', 'VARCHAR(20)'), 
		UUID = T.tmp.value('@UUID', 'VARCHAR(30)'), 
		UpdBy = T.tmp.value('@UpdBy', 'BIGINT'), 
		UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
		RecordState = T.tmp.value('@RecordState',	'VARCHAR(1)')
	FROM @pTelebetTranDtlFundInRefXML.nodes('/DataSet/Record') T (tmp)

	INSERT INTO @vDataSet_ChipTranMapping
	(
	    RowID,
	    ChipTranRid,
	    RecType,
	    RefRid,
	    RefNo,
	    RecordState
	)
	SELECT RowID = T.tmp.value('@RowID', 'BIGINT'), 
		ChipTranRid	 = T.tmp.value('@ChipTranRid', 'BIGINT'), 
		RecType	 = T.tmp.value('@RecType', 'VARCHAR(10)'), 
		RefRid	 = T.tmp.value('@RefRid', 'BIGINT'), 
		RefNo	 = T.tmp.value('@RefNo', 'VARCHAR(20)'),
		RecordState  = T.tmp.value('@RecordState',	'VARCHAR(1)')
	FROM @pChipTranMappingXML.nodes('/DataSet/Record') T (tmp)
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		IF EXISTS(SELECT 1 FROM @vDataSet_TelebetTranDtlFundInRef)
		BEGIN
			SET @sTelebetTranDtlFundInRefXML = (
				SELECT  ds.RowID,
						ttd.AdmissionID,
						ds.TelebetTranDtlRID,
						ds.ActionType,
						ds.UUID,
						ds.UpdBy,
						@sUpdDt AS UpdDT,
						ds.RecordState
				FROM @vDataSet_TelebetTranDtlFundInRef ds
				INNER JOIN dbo.TelebetTranDtl ttd ON ttd.RowID = ds.TelebetTranDtlRID
				FOR XML RAW ('Record'), ROOT ('DataSet'));	 

			EXEC spa.SetProcessTelebetTranDtlFundInRef @pXML = @sTelebetTranDtlFundInRefXML,                 -- xml
			                                           @pMainCompNo = @pMainCompNo,             -- int
			                                           @pTestMode = @pTestMode,               -- int
			                                           @pNonceToken = @pNonceToken,            -- varchar(64)
			                                           @pReturnResultSet = 'N',       -- char(1)
			                                           @pErrCode = @pErrCode OUTPUT, -- int
			                                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
		END

		IF EXISTS(SELECT 1 FROM @vDataSet_ChipTranMapping)
		BEGIN
			SET @sChipTranMappingXML = (
				SELECT  ds.RowID,
						ds.ChipTranRid AS wChipTranRid,
						ds.RecType AS wType,
						ds.RefRid AS wRefRid,
						ds.RefNo AS wRefNo,
						ds.RecordState
				FROM @vDataSet_ChipTranMapping ds
				FOR XML RAW ('Record'), ROOT ('DataSet'));	 

			EXEC RollsMary.spa.SetChipTranMapping @pXML = @sChipTranMappingXML,                 -- xml
			                                      @pMainCompNo = @pMainCompNo,             -- int
			                                      @pNonceToken = @pNonceToken,            -- varchar(64)
			                                      @pRtnTable = 'N',              -- char(1)
			                                      @pErrCode = @pErrCode OUTPUT, -- int
			                                      @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
			
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
		END

		IF(@pTelebetTranDtlRID > 0 AND @pIsFundInComplete = 'Y')
		BEGIN
			EXEC spa.SetProcessTeleBetApprovalFundInComplete @pTelebetTranDtlRID = @pTelebetTranDtlRID,      -- bigint
			                                                 @pUpdBy = @pUpdBy,                  -- bigint
			                                                 @pMainCompNo = @pMainCompNo,             -- int
			                                                 @pTestMode = @pTestMode,               -- int
			                                                 @pNonceToken = @pNonceToken,            -- varchar(64)
			                                                 @pErrCode = @pErrCode OUTPUT, -- int
			                                                 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			

			IF @pErrCode > 0 BEGIN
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

		   

END


GO
