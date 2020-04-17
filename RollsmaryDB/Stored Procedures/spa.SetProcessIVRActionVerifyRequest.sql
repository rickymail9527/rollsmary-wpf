SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessIVRActionVerifyRequest]
(
	/*
		版面: 查數易 --> 認證 --> IVR認證
		Remark: 

		DECLARE @sXml XML, @sDtlXml XML, @pErrMsg nvarchar(200);
		SET @sXml = CONVERT(XML,N'<DataSet><Record RowID="0" wCurDateTime="2018-06-26 00:00:02.0000000" wAgentCodeIn="1000049898" wTelExt_In = "001" 
									wGuid = "7f4149d5-c740-4818-903f-4b8046b315eb" wLang ="MD" wStatus="I" wUpdBy="1" wUpdDt="2017-8-28 10:00" RecordState="I"/></DataSet>')

		SET @sDtlXml = CONVERT(XML,N'<DataSet><Record RowID="0" wIVRActionVerifyRequestRid="0" wSeqNo="1" wAgentCodeIn="" wActionType="WITHDRAW" wCurrCode="HKD" 
									wAmount="10000" wRatio="0" wTranGuid="" wSourceCurrCode="" wSourceAmount="0" RecordState="I"/></DataSet>') 


		EXEC [spa].[SetProcessIVRActionVerifyRequest] @sXml,@sDtlXml,10,0,'','N','',@pErrMsg output
		SELECT @pErrMsg wMsg;
	*/
      @pXML XML,
	  @pDtlXML XML,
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

	DECLARE  
		@sRtnXML							XML,
		@sRtnDocHandle						INT,
		@sBeginTranCount					INT,
		@sDocHandle							INT,
		@sDtlDocHandle							INT,
		@sRecCount							INT,
		@sRuningIndex						INT = 0,
		@sRowID								BIGINT,
		@sThisTableName						VARCHAR(200) = 'eIVRActionVerifyRequest',

		@sIVRActionVerifyRequestXMLStr      NVARCHAR(MAX),
		@sIVRActionVerifyRequestDtlXMLStr   NVARCHAR(MAX)

	DECLARE @IVRActionVerifyRequestRidTable AS TABLE(
		RowID  BIGINT
	);

	DECLARE @IVRActionVerifyRequestDtlRidTable AS TABLE(
		RowID  BIGINT
	);

	/* dbml
	   SELECT RowID FROM @IVRActionVerifyRequestRidTable
	*/

	SET @sBeginTranCount = @@trancount
	SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	EXEC sp_xml_preparedocument @sDtlDocHandle OUTPUT, @pDtlXML;

	SELECT
		wRowNum = ROW_NUMBER() OVER(ORDER BY wUpdDt), 
		*
	INTO
		#sDataSet_SetProcessIVRActionVerifyRequest
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (RowID BIGINT, wCurDateTime DATETIME2(7),wAgentCodeIn VARCHAR(14), wTelExt_In VARCHAR(10), wGuid VARCHAR(200), 
		  wLang VARCHAR(10), wIsTeleBet VARCHAR(1), wStatus VARCHAR(1), wUpdBy BIGINT, wUpdDt DATETIME2(7), RecordState VARCHAR(1));
			
	SELECT
		wRowNum = ROW_NUMBER() OVER(ORDER BY wSeqNo), 
		*
	INTO
		#sDataSet_SetProcessIVRActionVerifyRequestDtl
	FROM OPENXML (@sDtlDocHandle, 'DataSet/Record', 1)
	WITH (RowID BIGINT, wIVRActionVerifyRequestRid BIGINT, wSeqNo INT, wAgentCodeIn VARCHAR(14), wActionType VARCHAR(20), 
		  wCurrCode VARCHAR(3), wAmount NUMERIC(18,4), wRatio NUMERIC(18,4), wTranGuid VARCHAR(30), wSourceCurrCode VARCHAR(3), wSourceAmount NUMERIC(18,4), RecordState VARCHAR(1));      

	BEGIN TRY	   	                
			IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END;

			IF EXISTS (SELECT COUNT(1) FROM #sDataSet_SetProcessIVRActionVerifyRequest)
			BEGIN
				IF (SELECT COUNT(1) FROM #sDataSet_SetProcessIVRActionVerifyRequest) > 1
				BEGIN
					SET @pErrMsg = N'一次只可以Set一個eIVRActionVerifyRequest';
					SET @pErrCode = 10001;
					RAISERROR(@pErrMsg,11,1)
				END
				ELSE
				BEGIN
					SET @sIVRActionVerifyRequestXMLStr = (SELECT iavr.RowID, SYSDATETIME() AS wCurDateTime, iavr.wAgentCodeIn, iavr.wTelExt_In,
																	 iavr.wGuid, iavr.wLang, iavr.wIsTeleBet, iavr.wStatus, iavr.wUpdBy, iavr.wUpdDt, iavr.RecordState AS  RecordState  
															FROM #sDataSet_SetProcessIVRActionVerifyRequest iavr
														FOR XML RAW('Record'),ROOT('DataSet'));

					INSERT INTO @IVRActionVerifyRequestRidTable(RowID)		
					EXEC [spa].[SetIVRActionVerifyRequest]  @sIVRActionVerifyRequestXMLStr,@pMainCompNo,0,@pNonceToken,'Y', @pErrCode OUTPUT,@pErrMsg OUTPUT
					
					IF ISNULL(@pErrMsg,'') <> ''
					BEGIN
						RAISERROR(@pErrMsg, 11, 1);
					END	
				END

				IF EXISTS (SELECT 1 FROM @IVRActionVerifyRequestRidTable)
				BEGIN
					SET @sIVRActionVerifyRequestDtlXMLStr = (SELECT iavrd.RowID, rtn.RowID AS wIVRActionVerifyRequestRid, iavrd.wSeqNo, iavrd.wAgentCodeIn, iavrd.wActionType, 
																	iavrd.wCurrCode, iavrd.wAmount, iavrd.wRatio, iavrd.wTranGuid, iavrd.wSourceCurrCode, iavrd.wSourceAmount, iavrd.RecordState
															FROM #sDataSet_SetProcessIVRActionVerifyRequestDtl iavrd
															INNER JOIN @IVRActionVerifyRequestRidTable rtn ON 1 = 1 
														FOR XML RAW('Record'),ROOT('DataSet'));
					
					INSERT INTO @IVRActionVerifyRequestDtlRidTable (RowID)
					EXEC [spa].[SetIVRActionVerifyRequestDtl]  @sIVRActionVerifyRequestDtlXMLStr,@pMainCompNo,0,@pNonceToken,'Y', @pErrCode OUTPUT,@pErrMsg OUTPUT
					
					IF ISNULL(@pErrMsg,'') <> ''
					BEGIN
						RAISERROR(@pErrMsg, 11, 1);
					END	
					
				END

			END

			IF @sBeginTranCount = 0
				AND @@trancount > 0
				BEGIN
					IF @pTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
				END;

			-- Return RowID List
			IF @pReturnResultSet = 'Y'
			BEGIN
				SELECT RowID
				FROM @IVRActionVerifyRequestRidTable;
			END;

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
            IF @xstate != 0
                ROLLBACK;
            -- Write Log
			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
				@pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END;
    ELSE
	BEGIN
		RAISERROR(@pErrMsg,16,1);
	END          			
                              
END CATCH;

	EXEC sp_xml_removedocument @sDocHandle;
	EXEC sp_xml_removedocument @sDtlDocHandle;

	IF OBJECT_ID('tempdb..#sDataSet_SetProcessIVRActionVerifyRequest') IS NOT NULL
		DROP TABLE #sDataSet_SetProcessIVRActionVerifyRequest;

	IF OBJECT_ID('tempdb..#sDataSet_SetProcessIVRActionVerifyRequestDtl') IS NOT NULL
		DROP TABLE #sDataSet_SetProcessIVRActionVerifyRequestDtl;

END
GO
