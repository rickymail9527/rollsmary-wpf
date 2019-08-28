SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSDailyAccount_Galaxy] (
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
	   @sDailyWL		NUMERIC(18, 4) = 0,
	   @sMonthlyWL		NUMERIC(18, 4) = 0,
	   @sDailyRolling	NUMERIC(18, 4) = 0,
	   @sMonthlyRolling NUMERIC(18, 4) = 0;

    DECLARE
	   @sTotDailyCWL	   NUMERIC(18, 4) = 0,
	   @sTotMonthlyCWL	   NUMERIC(18, 4) = 0,
	   @sTotDailyRolling   NUMERIC(18, 4) = 0,
	   @sTotMonthlyRolling NUMERIC(18, 4) = 0;

	DECLARE @sTourLst VARCHAR(MAX)='';

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    SET @pDate = ISNULL(@pDate, DATEADD(DAY, -1, GETDATE()));
    SELECT @sUpdbyID = mu.wUsrId FROM dbo.mUsr mu WHERE mu.RowID = @pUpdby;

	-- Get 團名 List By Date ------------------------------
    WITH    cteTourList
              AS ( SELECT DISTINCT
                            l.wCode ,
                            l.wSeqNo
                   FROM     dbo.eCompWinLossTran wl WITH ( NOLOCK )
                            INNER JOIN dbo.eCompWinLossTranDtl wld WITH ( NOLOCK ) ON wld.wCompWLTranRowID = wl.RowID
                            INNER JOIN dbo.mLookUp l WITH ( NOLOCK ) ON l.wCode = wld.wCompName
                                                                        AND l.wType = 'ACCT_WL_COMP'
                                                                        AND l.wActive = 'Y'
                   WHERE    wDate = @pDate
                            AND wCompNo = 21
                 )
        SELECT  @sTourLst = STUFF(( SELECT  ',' + l.wCode
                                    FROM    cteTourList l
                                    ORDER BY ( CASE WHEN l.wSeqNo IS NULL THEN 99999
                                                    ELSE l.wSeqNo
                                               END )
                                  FOR
                                    XML PATH('')
                                  ), 1, 1, ''); 		 

    SET @sTourLst = ISNULL(@sTourLst, 'SUNCITY');
	-----------------------------------------------------------------------------------------------

    /*
	高姐:4月17日銀河各團上下數如下:
	(太陽城)日上1,568月上25,583日轉27,600月轉560,099;
	(利昇)日上144月上3,732日轉1,300月轉79,200;
	兩團公務數日上1,529月上27,745日轉28,900月轉639,299…會計L
	*/
    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   SELECT *
	   INTO #sCompWLData
	   FROM dbo.fnGetCompWLDataForSpecialSMS('21', @sTourLst, @pDate, 'COMPWLCOMP', 'HKD', '', 'N', 10000) AS fgcwdfss;

	   /**************************************************************************************Message*****************************************************************************************/
	   SET @sMessage = N'高姐:' + CAST(MONTH(@pDate) AS NVARCHAR(2)) + N'月' + CAST(DAY(@pDate) AS NVARCHAR(2)) + N'日銀河各團上下數如下:' + CHAR(13);

	   WHILE (@sLoopStart <= (SELECT COUNT(*)FROM #sCompWLData))
	   BEGIN
		  SELECT
			 @sCompCName = scwd.wCompCName,
			 @sDailyWL = scwd.wDailyWL,
			 @sMonthlyWL = scwd.wMonthlyWL,
			 @sDailyRolling = scwd.wDailyRolling,
			 @sMonthlyRolling = scwd.wMonthlyRolling
		  FROM #sCompWLData AS scwd
		  WHERE @sLoopStart = scwd.wSort;

		  SET @sMessage
			 = @sMessage + N'(' + @sCompCName + N')日' + (dbo.fnGetWinLossTemplate(@sDailyWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sMonthlyWL, DEFAULT)) + N'日轉'
			   + dbo.FormatNumber(@sDailyRolling, 0, 1) + N'月轉' + dbo.FormatNumber(@sMonthlyRolling, 0, 1) + N';' + CHAR(13);

		  SET @sLoopStart = @sLoopStart + 1;

	   END;

	   SELECT
		  @sTotDailyCWL = SUM(scwd.wDailyCasinoWL),
		  @sTotMonthlyCWL = SUM(scwd.wMonthlyCasinoWL),
		  @sTotDailyRolling = SUM(scwd.wDailyRolling),
		  @sTotMonthlyRolling = SUM(scwd.wMonthlyRolling)
	   FROM #sCompWLData AS scwd;

	   SET @sMessage
		  = @sMessage + N'兩團公務數日' + (dbo.fnGetWinLossTemplate(@sTotDailyCWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sTotMonthlyCWL, DEFAULT)) + N'日轉'
		    + dbo.FormatNumber(@sTotDailyRolling, 0, 1) + N'月轉' + dbo.FormatNumber(@sTotMonthlyRolling, 0, 1) + N'…會計' + @sUpdbyID;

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
