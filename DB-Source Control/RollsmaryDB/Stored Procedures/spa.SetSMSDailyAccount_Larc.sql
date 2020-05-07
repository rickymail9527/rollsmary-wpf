SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSDailyAccount_Larc] (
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
    DECLARE @sTourLst VARCHAR(MAX)='';
	SET @sFirstDate = DATEADD(DAY, -1, DATEADD(MONTH, DATEDIFF(MONTH, 0, @pDate), 0));
    SET @sLastDate = DATEADD(DAY, 1, @pDate);
    SET @sLastDateOfMonth = DATEADD(d, -1, DATEADD(m, DATEDIFF(m, 0, @pDate) + 1, 0));
    SELECT @sSpecialCompNo = wValue FROM mSysTable WHERE wItemCode = 'ACCSUM_SPECIALDATE_COMP';
	
	
	   

    DECLARE
	   @sDay	 INT,
	   @sMonth INT;
    DECLARE @sMessage NVARCHAR(4000) = '';
    DECLARE @sUpdbyID VARCHAR(15);

    DECLARE @sCompCName NVARCHAR(30);
    DECLARE
	   @sADailyWL		 NUMERIC(18, 4) = 0,
	   @sAMonthlyWL	 NUMERIC(18, 4) = 0,
	   @sADailyRolling	 NUMERIC(18, 4) = 0,
	   @sAMonthlyRolling NUMERIC(18, 4) = 0;
    DECLARE
	   @sBDailyWL		 NUMERIC(18, 4) = 0,
	   @sBMonthlyWL	 NUMERIC(18, 4) = 0,
	   @sBDailyRolling	 NUMERIC(18, 4) = 0,
	   @sBMonthlyRolling NUMERIC(18, 4) = 0;

    DECLARE
	   @sTotADailyWL	    NUMERIC(18, 4) = 0,
	   @sTotAMonthlyWL	    NUMERIC(18, 4) = 0,
	   @sTotADailyRolling   NUMERIC(18, 4) = 0,
	   @sTotAMonthlyRolling NUMERIC(18, 4) = 0;
    DECLARE
	   @sTotBDailyWL	    NUMERIC(18, 4) = 0,
	   @sTotBMonthlyWL	    NUMERIC(18, 4) = 0,
	   @sTotBDailyRolling   NUMERIC(18, 4) = 0,
	   @sTotBMonthlyRolling NUMERIC(18, 4) = 0;

    DECLARE
	   @sTotDailyCWL	   NUMERIC(18, 4) = 0,
	   @sTotMonthlyCWL	   NUMERIC(18, 4) = 0,
	   @sTotDailyRolling   NUMERIC(18, 4) = 0,
	   @sTotMonthlyRolling NUMERIC(18, 4) = 0;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    SET @pDate = ISNULL(@pDate, DATEADD(DAY, -1, GETDATE()));

    SELECT
	   wCurr AS wCurrCode,
	   wToCurr AS wToCurrCode,
	   wFxRate,
	   'D' AS wRateType
    INTO #sCurrRate
    FROM dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now());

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
                            AND wCompNo IN ( 25, 56 )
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
	老闆:4月17日 凱旋門上下數如下:
	(太陽城)A日上353月上5,398月轉193,500;B日下373月上4,116月轉187,800;
	(勵揚)A日下5月下242月轉3,940;B日上104月上295月轉111,360;
	(堅恒)A日上0月上9月轉200;B日下69月上251月轉3,960;
	(洲際)A日上19月下121月轉1,600;B日上147月上1,117月轉22,070;
	(世利)A日上5月上250月轉4,540;B日下3月下86月轉24,410;
	五團A數日上373月上5,294總轉碼:203,780;B數日下194月上5,694總轉碼:349,600;
	五團A+B公務數：日上170月上10,410日轉23,990月轉553,380…會計L

	*/
    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	

	   SELECT
		  fgcwdfss.wCompCode,
		  fgcwdfss.wCompCName,
		  fgcwdfss.wCurrCode,
		  fgcwdfss.wADailyWL,
		  fgcwdfss.wBDailyWL,
		  fgcwdfss.wDailyWL,
		  fgcwdfss.wAMonthlyWL,
		  fgcwdfss.wBMonthlyWL,
		  fgcwdfss.wMonthlyWL,
		  fgcwdfss.wADailyRolling,
		  fgcwdfss.wBDailyRolling,
		  fgcwdfss.wDailyRolling,
		  fgcwdfss.wAMonthlyRolling,
		  fgcwdfss.wBMonthlyRolling,
		  fgcwdfss.wMonthlyRolling,
		  fgcwdfss.wADailyCasinoWL,
		  fgcwdfss.wBDailyCasinoWL,
		  fgcwdfss.wDailyCasinoWL,
		  fgcwdfss.wAMonthlyCasinoWL,
		  fgcwdfss.wBMonthlyCasinoWL,
		  fgcwdfss.wMonthlyCasinoWL,
		  fgcwdfss.wSort
	   INTO #sCompWLData
	   FROM dbo.fnGetCompWLDataForSpecialSMS('25,26', @sTourLst, @pDate, 'COMPWLCOMP', 'HKD', '', 'N', 10000) AS fgcwdfss;

	   SELECT @sUpdbyID = mu.wUsrId FROM dbo.mUsr mu WHERE mu.RowID = @pUpdby;
	   SET @sUpdbyID = ISNULL(@sUpdbyID, '');

	   SET @sMessage = N'老闆:' + CAST(MONTH(@pDate) AS NVARCHAR(2)) + N'月' + CAST(DAY(@pDate) AS NVARCHAR(2)) + N'日 凱旋門上下數如下:' + CHAR(13);

	   WHILE (@sLoopStart <= (SELECT COUNT(*)FROM #sCompWLData))
	   BEGIN
		  SELECT
			 @sCompCName = scwd.wCompCName,
			 @sADailyWL = scwd.wADailyWL,
			 @sAMonthlyWL = scwd.wAMonthlyWL,
			 @sAMonthlyRolling = scwd.wAMonthlyRolling,
			 @sBDailyWL = scwd.wBDailyWL,
			 @sBMonthlyWL = scwd.wBMonthlyWL,
			 @sBMonthlyRolling = scwd.wBMonthlyRolling
		  FROM #sCompWLData AS scwd
		  WHERE @sLoopStart = scwd.wSort;

		  SET @sMessage
			 = @sMessage + N'(' + @sCompCName + N')' + N'A日' + (dbo.fnGetWinLossTemplate(@sADailyWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sAMonthlyWL, DEFAULT)) + N'月轉'
			   + dbo.FormatNumber(@sAMonthlyRolling, 0, 1) + N';' + N'B日' + (dbo.fnGetWinLossTemplate(@sBDailyWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sBMonthlyWL, DEFAULT)) + N'月轉'
			   + dbo.FormatNumber(@sBMonthlyRolling, 0, 1) + N';' + CHAR(13);

		  SET @sLoopStart = @sLoopStart + 1;

	   END;

	   SELECT
		  @sTotADailyWL = SUM(scwd.wADailyWL),
		  @sTotAMonthlyWL = SUM(scwd.wAMonthlyWL),
		  @sTotAMonthlyRolling = SUM(scwd.wAMonthlyRolling),
		  @sTotBDailyWL = SUM(scwd.wBDailyWL),
		  @sTotBMonthlyWL = SUM(scwd.wBMonthlyWL),
		  @sTotBMonthlyRolling = SUM(scwd.wBMonthlyRolling)
	   FROM #sCompWLData AS scwd;

	   SET @sMessage
		  = @sMessage + N'五團' + N'A數日' + (dbo.fnGetWinLossTemplate(@sTotADailyWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sTotAMonthlyWL, DEFAULT)) + N'月轉'
		    + dbo.FormatNumber(@sTotAMonthlyRolling, 0, 1) + N';' + N'B數日' + (dbo.fnGetWinLossTemplate(@sTotBDailyWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sTotBMonthlyWL, DEFAULT)) + N'月轉'
		    + dbo.FormatNumber(@sTotBMonthlyRolling, 0, 1) + N';' + CHAR(13);

	   SELECT
		  @sTotDailyCWL = SUM(scwd.wDailyCasinoWL),
		  @sTotMonthlyCWL = SUM(scwd.wMonthlyCasinoWL),
		  @sTotDailyRolling = SUM(scwd.wDailyRolling),
		  @sTotMonthlyRolling = SUM(scwd.wMonthlyRolling)
	   FROM #sCompWLData AS scwd;

	   SET @sMessage
		  = @sMessage + N'五團A+B公務數：日' + (dbo.fnGetWinLossTemplate(@sTotDailyCWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sTotMonthlyCWL, DEFAULT)) + N'日轉'
		    + dbo.FormatNumber(@sTotDailyRolling, 0, 1) + N'月轉' + dbo.FormatNumber(@sTotMonthlyRolling, 0, 1) + N'…會計' + @sUpdbyID;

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
		  @pMainCompNo = 10,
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
    RETURN 0;

GO
