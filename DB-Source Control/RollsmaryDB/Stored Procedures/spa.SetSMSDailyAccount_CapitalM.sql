SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSDailyAccount_CapitalM] (
    @pDate	  DATE,
    @pMainCompNo INT,
    @pUpdby	  BIGINT,
    @pSMSType	  VARCHAR(50),
    @pSMSGrp	  VARCHAR(50),
    @pUserType	  VARCHAR(10),
    @pCurrCode	  VARCHAR(3),
    @pNonceToken VARCHAR(64),
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT
)
AS
    SET NOCOUNT ON;

    DECLARE
	   @sBeginTranCount INT = 0,
	   @sLoopStart		INT = 1;

    DECLARE
	   @sDay	 INT,
	   @sMonth INT;
    DECLARE @sMessage NVARCHAR(MAX) = '';
    DECLARE @sUpdbyID VARCHAR(15);

    DECLARE
	   @sTotCapitalM NUMERIC(18, 4) = 0,
	   @sMonthlyCS	  NUMERIC(18, 4) = 0,
	   @sMonthlyCR	  NUMERIC(18, 4) = 0;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    SET @pDate = ISNULL(@pDate, DATEADD(DAY, -1, GETDATE()));
    SELECT @sUpdbyID = mu.wUsrId FROM dbo.mUsr mu WHERE mu.RowID = @pUpdby;

    /*
	(8)月息HKD
	華哥:太陽城4月17日息概況如下:
	(ZZ) 678組 7366關鳳榮(關姐)入月息500萬;
	全日總存月息500萬,總退月息0萬;
	截至今天總存月息數983,500萬...(太陽城會計L)

	(9) 月息CNY
	華哥:太陽城4月17日**人民幣**月息概況如下:
	全日總存月息0萬,總退月息0萬;
	截至今天總存月息數62,200萬...(太陽城會計L)
	*/
    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   SELECT
		  ROW_NUMBER() OVER (ORDER BY ect.wCurDateTime) AS wRowNum,
		  ma.wAgentCode_Display,
		  ma.wCName,
		  ect.wTranType,
		  CAST(ect.wAmount / 10000 AS NUMERIC(18, 4)) AS wAmount,
		  ect.wCurrCode,
		  ect.wDate,
		  ect.wCurDateTime
	   INTO #sCapitalData
	   FROM dbo.eCapitalTran AS ect
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ect.wAgentCodeIn
	   INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = ect.wPeriodCodeIn
	   WHERE ect.wType = 'M'
		    AND ect.wCurrCode = @pCurrCode
		    AND msp.wYear = CAST(YEAR(@pDate) AS VARCHAR(4))
		    AND msp.wMonth = CAST(MONTH(@pDate) AS VARCHAR(4))
	   ORDER BY ect.wCurDateTime;

	   SELECT @sTotCapitalM = (SUM(CASE WHEN ect.wTranType = 'CS' THEN 1 ELSE -1 END * ect.wAmount)) / 10000
	   FROM dbo.eCapitalTran AS ect
	   WHERE ect.wType = 'M'
		    AND ect.wDate <= @pDate
		    AND ect.wCurrCode = @pCurrCode;

	   /**************************************************************************************Message*****************************************************************************************/
	   SET @sMessage
		  = N'華哥:太陽城' + CAST(MONTH(@pDate) AS NVARCHAR(2)) + N'月' + CAST(DAY(@pDate) AS NVARCHAR(2)) + N'日' + (CASE WHEN @pCurrCode = 'CNY' THEN N'**人民幣**' ELSE N'' END) + N'月息概況如下:' + CHAR(13);

	   WHILE (@sLoopStart <= (SELECT COUNT(*)FROM #sCapitalData))
	   BEGIN
		  SELECT
			 @sMessage = @sMessage + scd.wAgentCode_Display + scd.wCName + (CASE WHEN scd.wTranType = 'CS' THEN N'入' ELSE N'退' END) + N'月息' + dbo.FormatNumber(scd.wAmount, 0, 1) + N'萬;' + CHAR(13)
		  FROM #sCapitalData AS scd
		  WHERE scd.wDate = @pDate
			   AND @sLoopStart = scd.wRowNum;

		  SET @sLoopStart = @sLoopStart + 1;

	   END;

	   SELECT
		  @sMonthlyCS = ISNULL(SUM(CASE WHEN scd.wTranType = 'CS' THEN scd.wAmount ELSE 0 END), 0),
		  @sMonthlyCR = ISNULL(SUM(CASE WHEN scd.wTranType = 'CR' THEN scd.wAmount ELSE 0 END), 0),
		  @sMessage = @sMessage + N'全日總存月息' + dbo.FormatNumber(@sMonthlyCS, 0, 1) + N'萬,總退月息' + dbo.FormatNumber(@sMonthlyCR, 0, 1) + N'萬;' + CHAR(13)
	   FROM #sCapitalData AS scd
	   WHERE scd.wDate = @pDate;

	   SET @sMessage = @sMessage + N'截至今天總存月息數' + dbo.FormatNumber(@sTotCapitalM, 0, 1) + N'萬' + N'...(太陽城會計' + @sUpdbyID + N')';

	   /**************************************************************************************Message*****************************************************************************************/

	   DECLARE @sInsertXml XML;

	   SET @sInsertXml = (	SELECT
						    0 AS RowID,
						    'I' AS RecordState,
						    @pDate AS wDate,
						    @pSMSType AS wSMSType,
						    @pSMSGrp AS wSMSGrp,
						    @pUserType AS wUserType,
						    '' AS wAgentCodeIn,
						    @sMessage AS wMessage,
						    NULL AS wSendDateTime,
						    'A' AS wStatus,
						    @pUpdby AS wUpdBy,
						    GETDATE() AS wUpdDt
						FOR XML RAW('Record'), ROOT('DataSet')
					 );

	   EXEC [spa].[SetSpecialSMS]
		  @pXML = @sInsertXml,
		  @pMainCompNo = @pMainCompNo,
		  @pNonceToken = NULL,
		  @pErrCode = @pErrCode OUT,
		  @pErrMsg = @pErrMsg OUT;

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

    IF OBJECT_ID('#sCapitalData', 'U') IS NOT NULL
	   DROP TABLE #sCapitalData;

    RETURN 0;


GO
