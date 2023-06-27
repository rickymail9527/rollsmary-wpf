SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
		  
CREATE PROCEDURE [spa].[SetProcessEditPitReuestDtl]
	@pBaseJson		NVARCHAR(MAX)=N'{"TestMode":"1","NonceToken":"","LastUpdDT":null,"UpdDataSource":null,"UpdDataAction":null,"SysRemark":null,"UpdBy":0,"ReturnResultSet":null}',
	@pJson			NVARCHAR(MAX)=N'[{"RowID":10000000010052,"TicketNumber":"A0026","TickType":"A","ReferTable":"","ReferRID":0,"AgentCodeIn":"1000039557","AuthAgentCodeIn":"1000039557","AgentCode":"001組 9991","AgentCodeInDisplay":"(AA) 001組 9991","AuthAgentCodeInDisplay":"(AA) 001組 9991","AgentCName":"AA9991","CustType":"OWNER","CustName":"AA9991","CustReferRID":9500025680,"CustTel":"","IsIVR":"N","TicketRecStatus":"I","RecStatus":"I","TranType":"CHECKIN","CurrCode":"HKD","ReferNo":"","ATARefNo":"","Amt":700000.0000,"RequestRemark":"Fff","ResponseRemark":"","RollTranNo":"","RollType":"IOU","FollowBy":1000000124,"FollowByStaffName":"ACS.IT Admin","UpdBy":1000000124,"UpdByStaffName":"ACS.IT Admin","UUID":"20201110180020057_1000_PTR","SettleUUID":"","UpdDT":"2020-12-30T10:48:34.2102694","AUCOMM":"Y","AUIOU":"Y","AUSTORE":"Y","AUOTHER":"Y","LabelCashSecretPlay":"Y","LabelCreditSecretPlay":"Y","ShowType":"B","SeqNo":1,"IVRPwd":"","CardCode":"","BTARefNo":"","ToAgentCodeIn":"","ToAgentCodeInDisplay":"","SourceType":"PITPAD","IsTransferCentre":"N","TransferCentreGUID":"","ToAgentCode":"","ToAgentCName":"","PitTranRequestDtlRID":10000000010087,"wIsSelected":false,"IsShowRequestDtl":false,"IsPriority":"N","IsCashSecretPlay":"Y","IsCreditSecretPlay":"Y","IsSecretPlay":"Y","IsARolling":"Y","IsBRolling":null,"StatusStr":"跟進動作","IsAccessAgentSummary":false,"CanConfirmIVR":true,"ATARefNoWithCardCode":"","OperateRemark":"存單: \n備註: Fff","RollingCard":null,"IsExistedRefNo":"\u0000","FollowUpTogether":"N","IsEnableFollowUpTogether":"Y","IsBPlayCompany":"Y","RecordState":null}]',
    @pMainCompNo	INT=10,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200)OUTPUT
AS
			  /*
DECLARE 	@pBaseJson		NVARCHAR(MAX)=N'{"TestMode":"1","NonceToken":"","LastUpdDT":null,"UpdDataSource":null,"UpdDataAction":null,"SysRemark":null,"UpdBy":0,"ReturnResultSet":null}',
	@pJson			NVARCHAR(MAX)=N'[{"RowID":10000000010052,"TicketNumber":null,"TickType":null,"ReferTable":null,"ReferRID":null,"AgentCodeIn":null,"AuthAgentCodeIn":null,"AgentCode":null,"AgentCodeInDisplay":null,"AuthAgentCodeInDisplay":null,"AgentCName":null,"CustType":null,"CustName":null,"CustReferRID":null,"CustTel":null,"IsIVR":null,"TicketRecStatus":null,"RecStatus":null,"TranType":"CHECKIN","CurrCode":"CNY","ReferNo":"","ATARefNo":null,"Amt":1110000.0,"RequestRemark":null,"ResponseRemark":"111","RollTranNo":"","RollType":"CASH","FollowBy":null,"FollowByStaffName":null,"UpdBy":null,"UpdByStaffName":null,"UUID":null,"SettleUUID":"","UpdDT":null,"AUCOMM":null,"AUIOU":null,"AUSTORE":null,"AUOTHER":null,"LabelCashSecretPlay":null,"LabelCreditSecretPlay":null,"ShowType":"A","SeqNo":null,"IVRPwd":null,"CardCode":null,"BTARefNo":null,"ToAgentCodeIn":null,"ToAgentCodeInDisplay":null,"SourceType":null,"IsTransferCentre":null,"TransferCentreGUID":null,"ToAgentCode":null,"ToAgentCName":null,"PitTranRequestDtlRID":null,"wIsSelected":false,"IsShowRequestDtl":false,"IsPriority":"N","IsCashSecretPlay":"N","IsCreditSecretPlay":"N","IsSecretPlay":"N","IsARolling":"Y","IsBRolling":null,"StatusStr":"處理中","IsAccessAgentSummary":false,"CanConfirmIVR":true,"ATARefNoWithCardCode":"","OperateRemark":"存單: \n備註: ","RollingCard":null,"IsExistedRefNo":"\u0000","FollowUpTogether":"N","IsEnableFollowUpTogether":"Y","IsBPlayCompany":"Y","RecordState":null}]',
	@pMainCompNo	INT=10,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 ,
    @pErrMsg		NVARCHAR(200)
					 */
BEGIN	
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount	INT = 0,
			@sLoopStart			INT = 1,
			@sRefNo				VARCHAR(50) = '',
			@sThisTableName		VARCHAR(50) = 'PitTranRequestDtl', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64),
			@sJson				 NVARCHAR(MAX),
			@sYearMth VARCHAR(6),
			@sPitRequestDtlXML XML,
			@sUpdBy bigint
			   

	   -- 	DROP TABLE #DataSet_SetPitTranRequestDtl


    DECLARE @sReturnRowID TABLE
    (
        RowID BIGINT
		
    );

	--SELECT RowID FROM 	@sReturnRowID 
	--RETURN;
CREATE TABLE #DataSet_SetPitTranRequestDtl(
		RowNum				BIGINT IDENTITY(1, 1),
	    RowID				BIGINT, 
		PitTranRequestRID	BIGINT, 
		ShowType			VARCHAR(5),
		RollTranNo			VARCHAR(14), 
		RollType			VARCHAR(20),
		ReferNo				VARCHAR(30), 
		CurrCode			VARCHAR(3), 
		Amt					NUMERIC(18,4), 
		ToAgentCodeIn		VARCHAR(14),
		SettleUUID			VARCHAR(30), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		IsEdited			VARCHAR(1),
		RecordState			VARCHAR(1)
	) ;

		
	CREATE TABLE #baseInputDatatable(
			TestMode INT, 
			NonceToken VARCHAR(64)	,
			UpdBy bigint 
	)		
	
	INSERT INTO #baseInputDatatable(
			TestMode, 
			NonceToken	,
			UpdBy
	)
	SELECT 
	TestMode,
	NonceToken ,
	UpdBy
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken',
		UpdBy	  bigint	    '$.UpdBy'
	);

	IF EXISTS(SELECT 1 FROM #baseInputDatatable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0),
				@sNonceToken = ISNULL(b.NonceToken, '')	  ,
				@sUpdBy =	ISNULL(b.UpdBy, 0)
			FROM #baseInputDatatable b
		END



		
		INSERT INTO #DataSet_SetPitTranRequestDtl
		(  
		    RowID,
		    PitTranRequestRID,
		    ShowType,
		    RollTranNo,
		    RollType,
		    ReferNo,
		    CurrCode,
		    Amt,
		    ToAgentCodeIn,
		    SettleUUID,
		    UpdBy,
		    UpdDT,
			IsEdited,
		    RecordState
		)						
        SELECT --RowNum = ROW_NUMBER() OVER ( ORDER BY AgentCodeIn ),  
			   RowID,
			   PitTranRequestRID,
			   ShowType,
				RollTranNo,
				RollType,
				ReferNo,
				CurrCode,
				Amt,
				ToAgentCodeIn,
				SettleUUID,
				@sUpdBy UpdBy,
				@sUpdDt UpdDT,
				'N' IsEdited,
				'I' RecordState
        FROM OPENJSON(@pJson) WITH (			
			RowID					BIGINT    '$.PitTranRequestDtlRID',
			-- RowID				BIGINT, 
			PitTranRequestRID	BIGINT   '$.RowID', 
			ShowType			VARCHAR(5)   '$.ShowType',
			RollTranNo			VARCHAR(14)   '$.RollTranNo', 
			RollType			VARCHAR(20)   '$.RollType',
			ReferNo				VARCHAR(30)   '$.ReferNo', 
			CurrCode			VARCHAR(3)   '$.CurrCode', 
			Amt					NUMERIC(18,4)   '$.Amt', 
			ToAgentCodeIn		VARCHAR(14)   '$.ToAgentCodeIn',
			SettleUUID			VARCHAR(30)   '$.SettleUUID', 
			UpdBy				BIGINT   '$.UpdBy',
			UpdDT				DATETIME2(7)    '$.UpdDT',
		--	IsEdited			VARCHAR(1)	    '$.IsEdited',
			RecordState			VARCHAR(1)	    '$.RecordState'
		);

	-- SELECT * FROM #DataSet_SetPitTranRequestDtl
	--UPDATE #DataSet_SetPitTranRequestDtl 
	--SET RecordState=CASE WHEN RowID=0 THEN 'I' ELSE'U' END
	--FROM   #DataSet_SetPitTranRequestDtl


	INSERT INTO  #DataSet_SetPitTranRequestDtl
	(
	    RowID,
	    PitTranRequestRID,
	    ShowType,
	    RollTranNo,
	    RollType,
	    ReferNo,
	    CurrCode,
	    Amt,
	    ToAgentCodeIn,
	    SettleUUID,
	    UpdBy,
	    UpdDT,
	    IsEdited,
	    RecordState
	)
	SELECT ptrd.RowID,
           ptrd.PitTranRequestRID,
           ptrd.ShowType,
           ptrd.RollTranNo,
           ptrd.RollType,
           ptrd.ReferNo,
           ptrd.CurrCode,
           ptrd.Amt,
           ptrd.SettleUUID,
           ptrd.ToAgentCodeIn,
           dssptrd.UpdBy,
           dssptrd.UpdDT,
           'Y' IsEdited,
		   'U' RecordState
	FROM  #DataSet_SetPitTranRequestDtl dssptrd
	INNER JOIN dbo.PitTranRequestDtl ptrd ON   ptrd.RowID=dssptrd.RowID
	WHERE dssptrd.RowID<>0


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #DataSet_SetPitTranRequestDtl))
			BEGIN


			IF (SELECT RecordState FROM #DataSet_SetPitTranRequestDtl WHERE RowNum = @sLoopStart) = 'I' BEGIN			
			  
				
				    SET @sPitRequestDtlXML =
					(
						SELECT  0 RowID,
								sptrd.PitTranRequestRID,
								sptrd.ShowType,
								sptrd.RollTranNo,
								sptrd.RollType,
								sptrd.ReferNo,
								sptrd.CurrCode,
								sptrd.Amt,
								ISNULL(sptrd.ToAgentCodeIn,'') ToAgentCodeIn,
								sptrd.SettleUUID,
								sptrd.UpdBy,
								sptrd.UpdDT,
								sptrd.IsEdited,
							   'I'     AS RecordState
						FROM #DataSet_SetPitTranRequestDtl sptrd
						WHERE  RowNum = @sLoopStart
						FOR XML RAW('Record'), ROOT('DataSet')
					);
				

				INSERT INTO @sReturnRowID
				EXEC spa.SetPitTranRequestDtl @pXML = @sPitRequestDtlXML,                 -- xml
				                              @pMainCompNo = @pMainCompNo,             -- int
				                              @pTestMode = @sTestMode,               -- int
				                              @pIsReturnRID =@pIsReturnRID,           -- char(1)
				                              @pNonceToken = '',            -- varchar(64)
				                              @pErrCode = @pErrCode OUTPUT, -- int
				                              @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				
	
		
											 			  

				END
				ELSE IF (SELECT RecordState FROM #DataSet_SetPitTranRequestDtl where RowNum = @sLoopStart) = 'U' BEGIN			

							
					SET @sPitRequestDtlXML =
						(
							SELECT  sptrd.RowID,
									sptrd.PitTranRequestRID AS PitTranRequestRID,
									sptrd.ShowType,
									sptrd.RollTranNo,
									sptrd.RollType,
									sptrd.ReferNo,
									sptrd.CurrCode,
									sptrd.Amt,
									sptrd.ToAgentCodeIn,
									sptrd.SettleUUID,
									sptrd.UpdBy,
									sptrd.UpdDT,
									sptrd.IsEdited,
								   'U'     AS RecordState
							FROM #DataSet_SetPitTranRequestDtl sptrd
							WHERE  RowNum = @sLoopStart
							FOR XML RAW('Record'), ROOT('DataSet')
						);
					

					INSERT INTO @sReturnRowID
					EXEC spa.SetPitTranRequestDtl @pXML = @sPitRequestDtlXML,                 -- xml
												  @pMainCompNo = @pMainCompNo,             -- int
												  @pTestMode = @sTestMode,               -- int
												  @pIsReturnRID =@pIsReturnRID,           -- char(1)
												  @pNonceToken = '',            -- varchar(64)
												  @pErrCode = @pErrCode OUTPUT, -- int
												  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				

											 

				END
				ELSE IF (SELECT RecordState FROM #DataSet_SetPitTranRequestDtl where RowNum = @sLoopStart) = 'D' BEGIN
				  	SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);		   		   		  
				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;


			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID 
			FROM @sReturnRowID		
		END
		

   
	END TRY
    BEGIN CATCH

        DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
       SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog  @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
    END CATCH;
	
		
	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL
        DROP TABLE #baseInputDatatable;

	IF OBJECT_ID('tempdb..#DataSet_SetPitTranRequestDtl') IS NOT NULL
        DROP TABLE #DataSet_SetPitTranRequestDtl;

																	   		
END
GO
