SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC  [apiSet].[SCM_SetTelebetRequestAccount]
(
/*
 DECLARE   @pErrCode INT = 0 ,
      @pErrMsg NVARCHAR(200);
 exec  [apiSet].[SCM_SetTelebetRequestAccount] N'<DataSet><Record RowID="1" CrtTimestamp="2018-11-15 00:00:00.000000" FirstName="李" LastName="三隆" TelbDisplayName="dgsds" TelbDialCode="020" TelbTel="3523232" Ratio="0.5" CurrCode="HKD" CreditAmount="200" IsReadyRemittance="Y" ContactIM="QQ" IVRPwd="123" TelbPwd="123" ApprovedStatus="I" WorldCheckStatus="I" RecStatus="I" Address="sdfgsdgwset" Remark="sdgdssdfs" UpdBy="1" UpdDT="2018-11-15 00:00:00.000000" RecordState="I" /></DataSet>'
 ,10,0,'','Y', @pErrCode OUTPUT, @pErrMsg OUTPUT
 SELECT @pErrCode, @pErrMsg
--*/
      @pXML XML ,   
	  @pMainCompNo INT ,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  @pNonceToken VARCHAR(64) ,
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
  BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		----------result set-----------
		DECLARE @sResultSet TABLE (
		  RowID  BIGINT
		)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

		 DECLARE  @sThisTableName	VARCHAR(50) = 'TelebetRequestAccount', -- For RowID
            @sBeginTranCount	INT = 0 ,
            @sDocHandle			INT,
            @sRecCount			INT = 0,
	        @sCurrIndex		    INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

        DECLARE @vDataSet_TemDataForSet TABLE(
			wRowNum  BIGINT IDENTITY(1, 1) PRIMARY KEY,
			RowID BIGINT, 
			[CrtTimestamp] DATETIME2(7), 
			[LastName] NVARCHAR(50),
			[FirstName] NVARCHAR(50), 
			[TelbDisplayName] NVARCHAR(50), 
			[TelbDialCode] VARCHAR(5), 
			[TelbTel] VARCHAR(20), 
			[Ratio] NUMERIC(18,4),
			[CurrCode] VARCHAR(3), 
			[CreditAmount]  NUMERIC(18,4),
			[IsReadyRemittance] VARCHAR(1),
			[ContactIM] VARCHAR(20),
			[IVRPwd] VARCHAR(64),
			[TelbPwd] VARCHAR(64),
			[ApprovedStatus] VARCHAR(1),
			[WorldCheckStatus] VARCHAR(1),
			[RecStatus] VARCHAR(1),
			[Address]  NVARCHAR(100),
			[Remark] NVARCHAR(200),
			FrontImageByte VARBINARY(MAX),
			FrontImageByteM VARBINARY(MAX),
			FrontImageByteS VARBINARY(MAX),
			BackImageByte VARBINARY(MAX),
			BackImageByteM VARBINARY(MAX),
			BackImageByteS VARBINARY(MAX),
			UpdBy BIGINT, 
			UpdDT DATETIME2, 
			RecordState VARCHAR(1)
		)
        
		INSERT INTO @vDataSet_TemDataForSet(
		    [RowID] , 
			[CrtTimestamp] , 
			[LastName] ,
			[FirstName] , 
			[TelbDisplayName] , 
			[TelbDialCode] , 
			[TelbTel] , 
			[Ratio] ,
			[CurrCode] , 
			[CreditAmount] ,
			[IsReadyRemittance] ,
			[ContactIM] ,
			[IVRPwd] ,
			[TelbPwd] ,
			[ApprovedStatus] ,
			[WorldCheckStatus] ,
			[RecStatus] ,
			[Address] ,
			[Remark] ,
			FrontImageByte,
			FrontImageByteM,
			FrontImageByteS,
			BackImageByte,
			BackImageByteM,
			BackImageByteS,
			UpdBy , 
			UpdDT , 
			RecordState 
		)
	 SELECT [RowID]             = T.tmp.value('@RowID',			'BIGINT'), 
			[CrtTimestamp]      = T.tmp.value('@CrtTimestamp',  'DATETIME2(7)'),
			[LastName]          = T.tmp.value('@LastName',		'NVARCHAR(50)'),
			[FirstName]         = T.tmp.value('@FirstName',		'NVARCHAR(50)'), 
			[TelbDisplayName]   = T.tmp.value('@TelbDisplayName','NVARCHAR(50)'),
			[TelbDialCode]      = T.tmp.value('@TelbDialCode',  'VARCHAR(5)'),
			[TelbTel]           = T.tmp.value('@TelbTel',		'VARCHAR(20)'), 
			[Ratio]             = T.tmp.value('@Ratio',			'NUMERIC(18,4)'),
			[CurrCode]          = T.tmp.value('@CurrCode',		'VARCHAR(3)'), 
			[CreditAmount]      = T.tmp.value('@CreditAmount',	'NUMERIC(18,4)'),
			[IsReadyRemittance] = T.tmp.value('@IsReadyRemittance','VARCHAR(1)'),
			[ContactIM]         = T.tmp.value('@ContactIM',		'VARCHAR(20)'),
			[IVRPwd]            = T.tmp.value('@IVRPwd',		'VARCHAR(64)'),
			[TelbPwd]           = T.tmp.value('@TelbPwd',		'VARCHAR(64)'),
			[ApprovedStatus]    = T.tmp.value('@ApprovedStatus','VARCHAR(1)'),
			[WorldCheckStatus]  = T.tmp.value('@WorldCheckStatus','VARCHAR(1)'),
			[RecStatus]         = T.tmp.value('@RecStatus',		'VARCHAR(1)'),
			[Address]           = T.tmp.value('@Address',		'NVARCHAR(100)'), 
			[Remark]            = T.tmp.value('@Remark',		'NVARCHAR(200)'),
			FrontImageByte      = T.tmp.value('@FrontImageByte','VARBINARY(MAX)'),
			FrontImageByteM     = T.tmp.value('@FrontImageByteM','VARBINARY(MAX)'), 
			FrontImageByteS     = T.tmp.value('@FrontImageByteS','VARBINARY(MAX)'),  
			BackImageByte       = T.tmp.value('@BackImageByte',	'VARBINARY(MAX)'), 
			BackImageByteM      = T.tmp.value('@BackImageByteM',	'VARBINARY(MAX)'), 
			BackImageByteS      = T.tmp.value('@BackImageByteS',	'VARBINARY(MAX)'), 
			UpdBy               = T.tmp.value('@UpdBy',			'BIGINT'), 
			UpdDT               = T.tmp.value('@UpdDT',			'DATETIME2'), 
			RecordState         = T.tmp.value('@RecordState',	'VARCHAR(1)')
	    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	    
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

             DECLARE @pProcessXML  XML,
			         @sIsReadyRemittance VARCHAR(1),
			         @sApprovedStatus VARCHAR(1),
					 @sWorldCheckStatus VARCHAR(1),
					 @sRecStatus VARCHAR(1);
        	 SELECT @sRecCount = COUNT(*) FROM @vDataSet_TemDataForSet

			WHILE @sCurrIndex <= @sRecCount BEGIN
				 SELECT @sIsReadyRemittance = IsReadyRemittance,@sApprovedStatus = ApprovedStatus,
				        @sWorldCheckStatus = WorldCheckStatus,@sRecStatus = RecStatus 
				 FROM @vDataSet_TemDataForSet 
				 WHERE wRowNum = @sCurrIndex;
				 IF @sIsReadyRemittance NOT IN ('Y','N')
				 BEGIN
				     SET @pErrCode = 1001;
					 SET @pErrMsg = N'isReadyRemittance must be ''Y'' OR ''N'''
					 RAISERROR(@pErrMsg,16,1);
				 END
				 IF @sApprovedStatus NOT IN ('I','S','F')
				 BEGIN
				     SET @pErrCode = 1001;
					 SET @pErrMsg = N'approvedStatus must be ''I'',''S'' OR ''F'''
					 RAISERROR(@pErrMsg,16,1);
				 END
				 IF @sWorldCheckStatus NOT IN ('I','S','F')
				 BEGIN
				     SET @pErrCode = 1001;
					 SET @pErrMsg = N'worldCheckStatus must be ''I'',''S'' OR ''F'''
					 RAISERROR(@pErrMsg,16,1);
				 END
				 IF @sRecStatus NOT IN ('I','S','F')
				 BEGIN
				     SET @pErrCode = 1001;
					 SET @pErrMsg = N'recStatus must be ''I'',''S'' OR ''F'''
					 RAISERROR(@pErrMsg,16,1);
				 END
				 SET @sCurrIndex = @sCurrIndex + 1;
			END	

			SELECT @pProcessXML = 
					(SELECT RowID, CrtTimestamp, LastName, FirstName, TelbDisplayName, TelbDialCode, TelbTel, Ratio, CurrCode, CreditAmount, IsReadyRemittance, 
					ContactIM, IVRPwd, TelbPwd, ApprovedStatus, WorldCheckStatus, RecStatus, [Address], Remark, UpdBy, UpdDT,RecordState  FROM @vDataSet_TemDataForSet FOR XML RAW('Record'), ROOT('DataSet'));

            INSERT INTO @sResultSet
            EXEC [spq].[SetTelebetRequestAccount] @pProcessXML, @pMainCompNo ,@pTestMode, @pNonceToken ,'Y',@pErrCode OUTPUT,@pErrMsg OUTPUT;

			--保存證件圖片
			DECLARE @sImgFront VARBINARY(MAX),
			        @sImgFrontM VARBINARY(MAX),
					@sImgFrontS VARBINARY(MAX),
			        @sImgBack VARBINARY(MAX),
					@sImgBackM VARBINARY(MAX),
					@sImgBackS VARBINARY(MAX);
			SELECT @sRowID = RowID FROM @sResultSet;
			SELECT @sImgFront = FrontImageByte,@sImgBack = BackImageByte,@sImgFrontM = FrontImageByteM,@sImgFrontS = FrontImageByteS,
			       @sImgBackM = BackImageByteM,@sImgBackS = BackImageByteS  
			FROM @vDataSet_TemDataForSet

			IF @sImgFront IS NOT NULL BEGIN
				SELECT @pProcessXML = 
						(SELECT RowID = 0, CompNo = @pMainCompNo, CageCodeIn = '', RefTable = 'TelebetRequestAccount', RefRID = @sRowID, 
						FileDataStreamID = NULL, DocName = N'正面', DocExt = '.jpg', DocType = 'ID', Category = 'TELEBET_REQ_ACCOUNT', 
						DocDesc = '', RecStatus = 'A', UpdBy, UpdDT, SysRemark = FirstName + LastName, UUID = NULL, SizeType = 'O' 
						FROM @vDataSet_TemDataForSet FOR XML RAW('Record'), ROOT('DataSet'));
				EXEC [spa].[SetDocument] @pProcessXML, 'I', @pMainCompNo, @sImgFront,'N',@pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT;

				SELECT @pProcessXML = 
						(SELECT RowID = 0, CompNo = @pMainCompNo, CageCodeIn = '', RefTable = 'TelebetRequestAccount', RefRID = @sRowID, 
						FileDataStreamID = NULL, DocName = N'正面', DocExt = '.jpg', DocType = 'ID_M', Category = 'TELEBET_REQ_ACCOUNT', 
						DocDesc = '', RecStatus = 'A', UpdBy, UpdDT, SysRemark = FirstName + LastName, UUID = NULL, SizeType = 'M' 
						FROM @vDataSet_TemDataForSet FOR XML RAW('Record'), ROOT('DataSet'));
				EXEC [spa].[SetDocument] @pProcessXML, 'I', @pMainCompNo, @sImgFrontM,'N',@pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT;

				SELECT @pProcessXML = 
						(SELECT RowID = 0, CompNo = @pMainCompNo, CageCodeIn = '', RefTable = 'TelebetRequestAccount', RefRID = @sRowID, 
						FileDataStreamID = NULL, DocName = N'正面', DocExt = '.jpg', DocType = 'ID_S', Category = 'TELEBET_REQ_ACCOUNT', 
						DocDesc = '', RecStatus = 'A', UpdBy, UpdDT, SysRemark = FirstName + LastName, UUID = NULL, SizeType = 'S' 
						FROM @vDataSet_TemDataForSet FOR XML RAW('Record'), ROOT('DataSet'));
				EXEC [spa].[SetDocument] @pProcessXML, 'I', @pMainCompNo, @sImgFrontS,'N',@pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT;
			END

			IF @sImgBack IS NOT NULL BEGIN
				SELECT @pProcessXML = 
						(SELECT RowID = 0, CompNo = @pMainCompNo, CageCodeIn = '', RefTable = 'TelebetRequestAccount', RefRID = @sRowID, 
						FileDataStreamID = NULL, DocName = N'反面', DocExt = '.jpg', DocType = 'ID2', Category = 'TELEBET_REQ_ACCOUNT', 
						DocDesc = '', RecStatus = 'A', UpdBy, UpdDT, SysRemark = FirstName + LastName, UUID = NULL, SizeType = 'O' 
						FROM @vDataSet_TemDataForSet FOR XML RAW('Record'), ROOT('DataSet'));
				EXEC [spa].[SetDocument] @pProcessXML, 'I', @pMainCompNo, @sImgBack,'N',@pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT;

				SELECT @pProcessXML = 
						(SELECT RowID = 0, CompNo = @pMainCompNo, CageCodeIn = '', RefTable = 'TelebetRequestAccount', RefRID = @sRowID, 
						FileDataStreamID = NULL, DocName = N'反面', DocExt = '.jpg', DocType = 'ID2_M', Category = 'TELEBET_REQ_ACCOUNT', 
						DocDesc = '', RecStatus = 'A', UpdBy, UpdDT, SysRemark = FirstName + LastName, UUID = NULL, SizeType = 'M' 
						FROM @vDataSet_TemDataForSet FOR XML RAW('Record'), ROOT('DataSet'));
				EXEC [spa].[SetDocument] @pProcessXML, 'I', @pMainCompNo, @sImgBackM,'N',@pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT;

				SELECT @pProcessXML = 
						(SELECT RowID = 0, CompNo = @pMainCompNo, CageCodeIn = '', RefTable = 'TelebetRequestAccount', RefRID = @sRowID, 
						FileDataStreamID = NULL, DocName = N'反面', DocExt = '.jpg', DocType = 'ID2_S', Category = 'TELEBET_REQ_ACCOUNT', 
						DocDesc = '', RecStatus = 'A', UpdBy, UpdDT, SysRemark = FirstName + LastName, UUID = NULL, SizeType = 'S' 
						FROM @vDataSet_TemDataForSet FOR XML RAW('Record'), ROOT('DataSet'));
				EXEC [spa].[SetDocument] @pProcessXML, 'I', @pMainCompNo, @sImgBackS,'N',@pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT;
			END

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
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
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;

                    -- Write Log
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	    END CATCH
END


GO
