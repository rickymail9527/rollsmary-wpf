SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSDailyAccount_Korea] (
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

    DECLARE
	   @sCompCName		NVARCHAR(30),
	   @sDailyCWL		NUMERIC(18, 4) = 0,
	   @sMonthlyCWL	NUMERIC(18, 4) = 0,
	   @sDailyRolling	NUMERIC(18, 4) = 0,
	   @sMonthlyRolling NUMERIC(18, 4) = 0;

    DECLARE
	   @sTotDailyCWL	   NUMERIC(18, 4) = 0,
	   @sTotMonthlyCWL	   NUMERIC(18, 4) = 0,
	   @sTotDailyRolling   NUMERIC(18, 4) = 0,
	   @sTotMonthlyRolling NUMERIC(18, 4) = 0;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    SET @pDate = ISNULL(@pDate, DATEADD(DAY, -1, GETDATE()));
    SELECT @sUpdbyID = mu.wUsrId FROM dbo.mUsr mu WHERE mu.RowID = @pUpdby;

    /*
	   老闆:6月10日韓國各場公務數如下:
	   華克 日上0月下802日轉0月轉998,000;(WON)
	   仁川 日上0月下62,223日轉0月轉1,440,000;(WON)…會計R
	*/
    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   SELECT *
	   INTO #sCompWLData
	   FROM dbo.fnGetCompWLDataForSpecialSMS('35,42', '', @pDate, 'COMP', 'KRW', 'KRW', 'N', 10000) AS fgcwdfss;

	   /**************************************************************************************Message*****************************************************************************************/
	   SET @sMessage = N'老闆:' + CAST(MONTH(@pDate) AS NVARCHAR(2)) + N'月' + CAST(DAY(@pDate) AS NVARCHAR(2)) + N'日韓國各場公務數如下:' + CHAR(13);

	   SELECT
		  @sCompCName = N'華克',
		  @sDailyCWL = scwd.wDailyCasinoWL,
		  @sMonthlyCWL = scwd.wMonthlyCasinoWL,
		  @sDailyRolling = scwd.wDailyRolling,
		  @sMonthlyRolling = scwd.wMonthlyRolling
	   FROM #sCompWLData AS scwd
	   WHERE scwd.wCompCode = '35';

	   SET @sMessage
		  = @sMessage + @sCompCName + N' 日' + (dbo.fnGetWinLossTemplate(@sDailyCWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sMonthlyCWL, DEFAULT)) + N'日轉'
		    + dbo.FormatNumber(@sDailyRolling, 0, 1) + N'月轉' + dbo.FormatNumber(@sMonthlyRolling, 0, 1) + N';(WON)' + CHAR(13);

	   SELECT
		  @sCompCName = N'仁川',
		  @sDailyCWL = scwd.wDailyCasinoWL,
		  @sMonthlyCWL = scwd.wMonthlyCasinoWL,
		  @sDailyRolling = scwd.wDailyRolling,
		  @sMonthlyRolling = scwd.wMonthlyRolling
	   FROM #sCompWLData AS scwd
	   WHERE scwd.wCompCode = '42';

	   SET @sMessage
		  = @sMessage + @sCompCName + N' 日' + (dbo.fnGetWinLossTemplate(@sDailyCWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sMonthlyCWL, DEFAULT)) + N'日轉'
		    + dbo.FormatNumber(@sDailyRolling, 0, 1) + N'月轉' + dbo.FormatNumber(@sMonthlyRolling, 0, 1) + N';(WON)' + N'…會計' + @sUpdbyID;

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
