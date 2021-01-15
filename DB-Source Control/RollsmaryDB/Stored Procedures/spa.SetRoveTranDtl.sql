SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetRoveTranDtl] (
    @pXML		  XML,
    @pMainCompNo INT,
    @pTranNo	  BIGINT,
    @pUpdBy	  BIGINT,
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT,
    @pRtnTable	  CHAR(1)		 = 'Y'
)
AS
BEGIN
	RETURN -- Off by jacky confirm by LUIS 2018-03-20
    /*
		版面：戶口 > 巨額報表管理
	*/
    SET NOCOUNT ON;
    DECLARE
	   @sThisTableName	VARCHAR(50) = 'eRoveTranDtl', -- For RowID
	   @sBeginTranCount INT		  = 0,
	   @sRecCount		INT		  = 0,
	   @sRuningIndex	INT		  = 1,
	   @sRowID		BIGINT	  = 0,
	   @sDocHandle		INT,
	   @sLoopStart		INT		  = 1,
	   @sUpdDt		DATETIME2	  = dbo.fnUTC8Now();

    DECLARE @sReturnRowID TABLE (RowID BIGINT);
    --SELECT
    --    *
    --FROM
    --    @sReturnRowID;

    DECLARE @sNow DATETIME2(7);
    DECLARE @sUpdBy BIGINT;

    SET @sNow = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet_SetRoveTranDtl
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wCompNo INT,
			  wDate DATE,
			  wAgentCodeIn VARCHAR(14),
			  wTranNo VARCHAR(14),
			  wTranType VARCHAR(5),
			  wTenderType VARCHAR(10),
			  wAmountHKD NUMERIC(18, 4),
			  wCurrCode VARCHAR(3),
			  wFxRate NUMERIC(18, 4),
			  wAmount NUMERIC(18, 4),
			  wCountry NVARCHAR(20),
			  wBankConc VARCHAR(10),
			  wTicketRefNo VARCHAR(30),
			  wRelName NVARCHAR(30),
			  wXBR CHAR(1),
			  wRefTable VARCHAR(50),
			  wRefRIDs VARCHAR(100),
			  wCurDateTime DATETIME2,
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2,
			  wAuthBy BIGINT,
			  wIsVoid CHAR(1),
			  wRemark NVARCHAR(200),
			  RecordState VARCHAR(1)
		   );

    BEGIN TRY

	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   SET @sLoopStart = 1;
	   WHILE (@sLoopStart <= (SELECT COUNT(*)FROM #sDataSet_SetRoveTranDtl))
	   BEGIN

		  IF (SELECT RecordState FROM #sDataSet_SetRoveTranDtl WHERE wRowNum = @sLoopStart) = 'I'
		  BEGIN

			 EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

			 UPDATE #sDataSet_SetRoveTranDtl
			 SET
				RowID = @sRowID,
				wTranNo = @pTranNo,
				wCurDateTime = @sNow,
				wUpdDt = @sNow
			 FROM #sDataSet_SetRoveTranDtl AS sdssrtd
			 WHERE sdssrtd.wRowNum = @sLoopStart;

			 INSERT INTO dbo.eRoveTranDtl (   RowID,
									    wCompNo,
									    wDate,
									    wAgentCodeIn,
									    wTranNo,
									    wTranType,
									    wTenderType,
									    wAmountHKD,
									    wCurrCode,
									    wFxRate,
									    wAmount,
									    wCountry,
									    wBankConc,
									    wTicketRefNo,
									    wRelName,
									    wXBR,
									    wRefTable,
									    wRefRIDs,
									    wCurDateTime,
									    wUpdBy,
									    wUpdDt,
									    wAuthBy,
									    wIsVoid,
									    wRemark
									)
			 SELECT
				-- Can use SELECT dbo.fnGetAllFieldNameInTable('eRoveTranDtl','','N','N','N','') to get below string
				cwlt.RowID,
				cwlt.wCompNo,
				cwlt.wDate,
				cwlt.wAgentCodeIn,
				cwlt.wTranNo,
				cwlt.wTranType,
				cwlt.wTenderType,
				cwlt.wAmountHKD,
				cwlt.wCurrCode,
				cwlt.wFxRate,
				cwlt.wAmount,
				cwlt.wCountry,
				cwlt.wBankConc,
				cwlt.wTicketRefNo,
				cwlt.wRelName,
				cwlt.wXBR,
				cwlt.wRefTable,
				cwlt.wRefRIDs,
				cwlt.wCurDateTime,
				cwlt.wUpdBy,
				cwlt.wUpdDt,
				cwlt.wAuthBy,
				cwlt.wIsVoid,
				cwlt.wRemark
			 FROM #sDataSet_SetRoveTranDtl cwlt
			 WHERE cwlt.wRowNum = @sLoopStart;

		  END;
		  ELSE IF (SELECT RecordState FROM #sDataSet_SetRoveTranDtl WHERE wRowNum = @sLoopStart) = 'U'
		  BEGIN

			 UPDATE ertd
			 SET
				ertd.wCompNo = tmp.wCompNo,
				ertd.wDate = tmp.wDate,
				ertd.wAgentCodeIn = tmp.wAgentCodeIn,
				ertd.wTranNo = tmp.wTranNo,
				ertd.wTranType = tmp.wTranType,
				ertd.wTenderType = tmp.wTenderType,
				ertd.wAmountHKD = tmp.wAmountHKD,
				ertd.wCurrCode = tmp.wCurrCode,
				ertd.wFxRate = tmp.wFxRate,
				ertd.wAmount = tmp.wAmount,
				ertd.wCountry = tmp.wCountry,
				ertd.wBankConc = tmp.wBankConc,
				ertd.wTicketRefNo = tmp.wTicketRefNo,
				ertd.wRelName = tmp.wRelName,
				ertd.wXBR = tmp.wXBR,
				ertd.wRefTable = tmp.wRefTable,
				ertd.wRefRIDs = tmp.wRefRIDs,
				ertd.wCurDateTime = tmp.wCurDateTime,
				ertd.wUpdBy = tmp.wUpdBy,
				ertd.wUpdDt = tmp.wUpdDt,
				ertd.wAuthBy = tmp.wAuthBy,
				ertd.wIsVoid = tmp.wIsVoid,
				ertd.wRemark = tmp.wRemark
			 FROM dbo.eRoveTranDtl ertd
			 INNER JOIN #sDataSet_SetRoveTranDtl tmp ON ertd.RowID = tmp.RowID
			 WHERE tmp.wRowNum = @sLoopStart;


		  END;
		  ELSE IF (SELECT RecordState FROM #sDataSet_SetRoveTranDtl WHERE wRowNum = @sLoopStart) = 'D'
		  BEGIN

			 UPDATE dbo.eRoveTranDtl
			 SET wIsVoid = 'Y'
			 FROM dbo.eRoveTranDtl ct
			 INNER JOIN #sDataSet_SetRoveTranDtl tmp ON ct.RowID = tmp.RowID
			 WHERE tmp.wRowNum = @sLoopStart;

		  END;

		  SET @sLoopStart = @sLoopStart + 1;

	   END;

	   -- Return RowID affected
	   IF (@pRtnTable = 'Y')
	   BEGIN
		  SELECT RowID = RowID FROM #sDataSet_SetRoveTranDtl;
	   END;

	   IF @sBeginTranCount = 0
		 AND @@trancount > 0
	   BEGIN
		  COMMIT;
	   END;

    END TRY
    BEGIN CATCH
	   DECLARE
		  @sErrorNum		  INT,
		  @sCatchErrorMessage NVARCHAR(4000),
		  @xstate			  INT,
		  @sProcedureName	  VARCHAR(100),
		  @sRtnCodeLog		  INT,
		  @sErrMessageLog	  NVARCHAR(4000);

	   SELECT
		  @sErrorNum = ERROR_NUMBER(),
		  @sCatchErrorMessage = ERROR_MESSAGE(),
		  @xstate = XACT_STATE(),
		  @sProcedureName = OBJECT_NAME(@@PROCID);

	   IF ISNULL(@pErrCode, 0) = 0
	   BEGIN
		  SET @pErrCode = 999;
	   END;
	   SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	   IF @sBeginTranCount = 0
		 AND (   @xstate = 1
			    OR @xstate = -1
			)
	   BEGIN
		  -- transaction created within this sp
		  ROLLBACK;
	   END;

	   -- Write Log
	   EXEC spa.WriteErrorLog
		  @pMainCompNo,
		  @pMainCompNo,
		  @sProcedureName,
		  @pErrMsg,
		  @sRtnCodeLog OUTPUT,
		  @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sys.sp_xml_removedocument @sDocHandle;
END;





GO
