SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSDailyAccount_Manila_Comp] (
    @pDate	  DATE,
    @pMainCompNo INT,
    @pUpdby	  BIGINT,
    @pSMSType	  VARCHAR(50),
    @pSMSGrp	  VARCHAR(50),
    @pUserType	  VARCHAR(10),
    @pNonceToken VARCHAR(64),
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT
)
AS
    SET NOCOUNT ON;

    DECLARE
	   @sBeginTranCount INT = 0,
	   @sLoopStart		INT = 1;

    DECLARE @sFirstDate DATETIME;
    DECLARE @sLastDate DATETIME;
    DECLARE @sLastDateOfMonth DATETIME;
    DECLARE @sSpecialCompNo NVARCHAR(100);
    SET @sFirstDate = DATEADD(DAY, -1, DATEADD(MONTH, DATEDIFF(MONTH, 0, @pDate), 0));
    SET @sLastDate = DATEADD(DAY, 1, @pDate);
    SET @sLastDateOfMonth = DATEADD(d, -1, DATEADD(m, DATEDIFF(m, 0, @pDate) + 1, 0));

    DECLARE
	   @sDay	 INT,
	   @sMonth INT;
    DECLARE @sMessage NVARCHAR(4000) = '';
    DECLARE @sUpdbyID VARCHAR(15);

    DECLARE @sCompCName NVARCHAR(30);

    DECLARE
	   @sDailyCasinoWL	 NUMERIC(18, 4) = 0,
	   @sMonthlyCasinoWL NUMERIC(18, 4) = 0,
	   @sDailyRolling	 NUMERIC(18, 4) = 0,
	   @sMonthlyRolling	 NUMERIC(18, 4) = 0;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    SET @pDate = ISNULL(@pDate, DATEADD(DAY, -1, GETDATE()));
    SELECT @sUpdbyID = mu.wUsrId FROM dbo.mUsr mu WHERE mu.RowID = @pUpdby;

    /*
	老闆:4月17日太陽城馬尼拉各場公務數如下:
	新濠1 日上668月上15,677日轉17,800月轉666,200;(PHP)
	新濠2 日下674月上11,833日轉11,000月轉597,400;(PHP)
	晨麗1日下1,534月上6,545日轉15,000月轉242,800;(PHP)
	晨麗2 日上3,091月上6,082日轉4,000月轉162,000;(PHP)
	晨麗3 日上7,449月上13,845日轉40,100月轉531,500;(PHP)
	索菲特 日上32月上306日轉0月轉30,000;(PHP)
	晨麗撲克王 日上25月上545;(PHP)…會計L
	*/
    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   SELECT *
	   INTO #sCompWLData
	   FROM dbo.fnGetCompWLDataForSpecialSMS('36,37,33,34,39,41,38', '', @pDate, 'COMP', 'PHP', 'PHP', 'N', 10000) AS fgcwdfss;

	   /**************************************************************************************Message*****************************************************************************************/
	   SET @sMessage = N'老闆:' + CAST(MONTH(@pDate) AS NVARCHAR(2)) + N'月' + CAST(DAY(@pDate) AS NVARCHAR(2)) + N'日太陽城馬尼拉各場公務數如下:' + CHAR(13);

	   -- end loop at 晨麗3
	   WHILE (@sLoopStart < (SELECT COUNT(*)FROM #sCompWLData))
	   BEGIN
		  SELECT
			 @sCompCName = REPLACE(scwd.wCompCName, 'COD', N'新濠'),
			 @sDailyCasinoWL = scwd.wDailyCasinoWL,
			 @sMonthlyCasinoWL = scwd.wDailyCasinoWL,
			 @sDailyRolling = scwd.wDailyRolling,
			 @sMonthlyRolling = scwd.wMonthlyRolling
		  FROM #sCompWLData AS scwd
		  WHERE @sLoopStart = scwd.wSort;

		  SET @sMessage
			 = @sMessage + @sCompCName + N'日' + (dbo.fnGetWinLossTemplate(@sDailyCasinoWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sMonthlyCasinoWL, DEFAULT)) + N'日轉'
			   + dbo.FormatNumber(@sDailyRolling, 0, 1) + N'月轉' + dbo.FormatNumber(@sMonthlyRolling, 0, 1) + N';(PHP)' + CHAR(13);

		  SET @sLoopStart = @sLoopStart + 1;

	   END;

	   -- Special handle for 索菲特(HKD)
	   INSERT INTO #sCompWLData
	   SELECT * FROM dbo.fnGetCompWLDataForSpecialSMS('30', '', @pDate, 'COMP', 'PHP', 'PHP', 'N', 10000) AS fgcwdfss;

	   SELECT
		  @sCompCName = scwd.wCompCName,
		  @sDailyCasinoWL = scwd.wDailyCasinoWL,
		  @sMonthlyCasinoWL = scwd.wDailyCasinoWL,
		  @sDailyRolling = scwd.wDailyRolling,
		  @sMonthlyRolling = scwd.wMonthlyRolling
	   FROM #sCompWLData AS scwd
	   WHERE scwd.wCompCode = '30';

	   SET @sMessage
		  = @sMessage + @sCompCName + N'日' + (dbo.fnGetWinLossTemplate(@sDailyCasinoWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sMonthlyCasinoWL, DEFAULT)) + N'日轉'
		    + dbo.FormatNumber(@sDailyRolling, 0, 1) + N'月轉' + dbo.FormatNumber(@sMonthlyRolling, 0, 1) + N';(PHP)' + CHAR(13);

	   -- Special handle for 晨麗撲克王
	   SELECT
		  @sCompCName = scwd.wCompCName,
		  @sDailyCasinoWL = scwd.wDailyCasinoWL,
		  @sMonthlyCasinoWL = scwd.wMonthlyCasinoWL
	   FROM #sCompWLData AS scwd
	   WHERE scwd.wCompCode IN ('38');

	   SET @sMessage
		  = @sMessage + @sCompCName + N' 日' + (dbo.fnGetWinLossTemplate(@sDailyCasinoWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sMonthlyCasinoWL, DEFAULT)) + N';(PHP)' + N'…會計' + @sUpdbyID;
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

    IF OBJECT_ID('#sCompWLData', 'U') IS NOT NULL
	   DROP TABLE #sCompWLData;

    RETURN 0;

GO
