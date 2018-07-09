SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSDailyAccount_All] (
    @pDate	  DATE,
    @pMainCompNo INT,
    @pUpdby	  BIGINT,
    @pSMSType	  VARCHAR(50),
    @pSMSGrp	  VARCHAR(50),
    @pUserType	  VARCHAR(10),
    @pNoOp	  CHAR(1)		 = 'N',
    @pNonceToken VARCHAR(64),
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT
)
AS
    --DECLARE 
    --@pDate	  DATE = '2015-10-05',
    --@pMainCompNo INT = 10,
    --@pUpdby	  BIGINT = 1000000000,
    --@pSMSType	  VARCHAR(50) = 'SMS_DAILY_ACCOUNT_ALL_NOOP',
    --@pSMSGrp	  VARCHAR(50) = '',
    --@pUserType	  VARCHAR(10) = '',
    --@pNoOp	  CHAR(1)		 = 'N',
    --@pNonceToken VARCHAR(64),
    --@pErrCode	  INT		 = 0,
    --@pErrMsg	  NVARCHAR(200);

    SET NOCOUNT ON;

    DECLARE @sSpecialCompLst TABLE (
	   wCompCode	    VARCHAR(3),
	   wSpecialCName   NVARCHAR(50),
	   wSpecialContent NVARCHAR(200)
    );

    INSERT INTO @sSpecialCompLst (	  wCompCode,
							  wSpecialCName,
							  wSpecialContent
						   )
    VALUES
    (
	   '61', N'永利', N''
    ),
    (
	   '25', N'凱旋門', N''
    ),
    (
	   '26', N'凱旋門', N''
    ),
    (
	   '40', N'葡京', N''
    ),
    (
	   '18', N'吉利', N''
    ),
    (
	   '21', N'', N''
    ),
    (
	   '62', N'', N''
    );

    SELECT
	   ecwltr.wType,
	   ecwltr.wCode,
	   ecwltr.wRatio,
	   ecwltr.wYearMth,
	   N'(佔' + CAST(ecwltr.wRatio AS NVARCHAR(30)) + '%)' AS wContent
    INTO #sRatio
    FROM dbo.eCompWinLossTranRatio AS ecwltr
    WHERE ecwltr.wStatus = 'A'
		AND ecwltr.wYearMth = FORMAT(@pDate, 'yyyyMM');

    DECLARE
	   @sBeginTranCount INT = 0,
	   @sLoopStart		INT = 1;

    DECLARE @sLastMonth DATE;
    DECLARE @sFirstDate DATETIME;
    DECLARE @sLastDate DATETIME;
    DECLARE @sLastDateOfMonth DATETIME;
    DECLARE @sSpecialCompNo NVARCHAR(100);
    SET @sFirstDate = DATEADD(DAY, -1, DATEADD(MONTH, DATEDIFF(MONTH, 0, @pDate), 0));
    SET @sLastDate = DATEADD(DAY, 1, @pDate);
    SET @sLastDateOfMonth = DATEADD(d, -1, DATEADD(m, DATEDIFF(m, 0, @pDate) + 1, 0));
    SET @sLastMonth = DATEADD(MONTH, -1, @pDate);

    DECLARE
	   @sDay	 INT,
	   @sMonth INT;
    DECLARE @sMessage NVARCHAR(4000) = '';
    DECLARE @sUpdbyID VARCHAR(15);

    DECLARE
	   @sCompCName		NVARCHAR(30),
	   @sSpecialContent NVARCHAR(200);

    DECLARE
	   @sLocationCName	 NVARCHAR(30),
	   @sDailyCasinoWL	 NUMERIC(18, 4) = 0,
	   @sMonthlyCasinoWL NUMERIC(18, 4) = 0,
	   @sDailyRolling	 NUMERIC(18, 4) = 0,
	   @sMonthlyRolling	 NUMERIC(18, 4) = 0;

    DECLARE
	   @sTotDailyCasinoWL	    NUMERIC(18, 4) = 0,
	   @sTotMonthlyCasinoWL	    NUMERIC(18, 4) = 0,
	   @sTotDailyRolling	    NUMERIC(18, 4) = 0,
	   @sTotMonthlyRolling	    NUMERIC(18, 4) = 0,
	   @sRateComparedToLastMonth NUMERIC(18, 2) = 0,
	   @sWinLossRollingRatio	    NUMERIC(18, 2) = 0,
	   @sLastTotMonthlyRolling   NUMERIC(18, 4) = 0;

    DECLARE
	   @sMacTotDailyCasinoWL		  NUMERIC(18, 4) = 0,
	   @sMacTotMonthlyCasinoWL	  NUMERIC(18, 4) = 0,
	   @sMacTotDailyRolling		  NUMERIC(18, 4) = 0,
	   @sMacTotMonthlyRolling	  NUMERIC(18, 4) = 0,
	   @sMacRateComparedToLastMonth NUMERIC(18, 2) = 0,
	   @sMacWinLossRollingRatio	  NUMERIC(18, 2) = 0,
	   @sMacLastTotMonthlyRolling	  NUMERIC(18, 4) = 0,
	   @sMacTotARealMonthlyRolling  NUMERIC(18, 4) = 0,
	   
	   @sActualRatio			  NUMERIC(18, 4) = 0;

    DECLARE
	   @sForeignTotDailyCasinoWL		 NUMERIC(18, 4) = 0,
	   @sForeignTotMonthlyCasinoWL	 NUMERIC(18, 4) = 0,
	   @sForeignTotDailyRolling		 NUMERIC(18, 4) = 0,
	   @sForeignTotMonthlyRolling		 NUMERIC(18, 4) = 0,
	   @sForeignRateComparedToLastMonth NUMERIC(18, 2) = 0,
	   @sForeignWinLossRollingRatio	 NUMERIC(18, 2) = 0,
	   @sForeignLastTotMonthlyRolling	 NUMERIC(18, 4) = 0;

    DECLARE
	   @sMonthVisit			    NUMERIC	    = 0,
	   @sLastMonthVisit			    NUMERIC	    = 0,
	   @sTotVisit				    NUMERIC	    = 0,
	   @sVisitRateComparedToLastMonth NUMERIC(18, 2) = 0;

    CREATE TABLE #sForeignDataSummary (
	   wLocation		   VARCHAR(50),
	   wLocationCName	   NVARCHAR(30),
	   wTotDailyCasinoWL   NUMERIC(18, 4),
	   wTotMonthlyCasinoWL NUMERIC(18, 4),
	   wTotDailyRolling	   NUMERIC(18, 4),
	   wTotMonthlyRolling  NUMERIC(18, 4),
	   wSpecialContent	   NVARCHAR(2000)
    );

    DECLARE @sForeignTotARealMonthlyRolling NUMERIC(18, 4) = 0,
		  @sPhilipToTBRealMonthlyRolling NUMERIC(18, 4) = 0;


    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    DECLARE @pLastMonth DATE;

    SET @pDate = ISNULL(@pDate, DATEADD(DAY, -1, GETDATE()));
    SET @pLastMonth = DATEADD(MONTH, -1, @pDate);

    SELECT @sUpdbyID = mu.wUsrId FROM dbo.mUsr mu WHERE mu.RowID = @pUpdby;

    /*
	SMS_DAILY_ACCOUNT_ALL

	老闆: 4月17日太陽城集團上下數如下:
	銀河1 日上1,529全月上27,745月轉639,299;(佔92.98%)
	永利 日上3,648全月上16,951月轉614,130;
	星際 日下786全月上10,597月轉585,558;
	凱旋門 日上170全月上10,410月轉553,380;(佔78.43%)
	銀河2 日下270全月上13,272月轉528,420;
	皇冠 日下8全月上21,690月轉481,600;
	永利皇宮 日下375全月下6,311月轉460,900;
	葡京 日上58全月上14,817月轉422,200;(佔78.93%)
	新濠影滙 日上968全月上8,098月轉347,590;
	金沙城 日上260全月上18,255月轉284,500;
	威尼斯人 日下301全月上4,067月轉259,920;
	巴黎人 日上571全月上11,438月轉243,100;
	MGM1 日上940全月上5,030月轉238,750;
	新濠鋒 日上214全月上6,850月轉157,200;
	MGM2 日上733全月上6,648月轉147,200;
	四季 日上706全月上2,647月轉136,300;
	吉利 日上65全月上3,553月轉73,900;(佔85.63%)
	撲克王 日上20全月上457月轉0;(佔30.00%)
	澳門貴賓廳總數日上8,142全月上176,214;
	澳門貴賓廳日總轉碼328,690;
	澳門貴賓廳全月總轉碼6,173,947;(對比上月同期增長-4%)
	澳門貴賓廳殺數比例為2.85%;(依據實際佔成為2.76%)
	菲律賓 日上3,401全月上39,262月轉1,546,160(佔16.00%)
	墨爾本日下42全月上6,030月轉91,941;
	越南 日上66全月上1,136月轉48,950;
	韓國華克日上5全月下532月轉16,890;
	海外貴賓廳總數日上3,430全月上45,896;
	海外貴賓廳日總轉碼58,860;
	海外貴賓廳全月總轉碼1,703,941;(對比上月同期增長11%)
	海外貴賓廳殺數比例為2.69%;
	太陽城集團總數日上11,572全月上222,110;
	太陽城集團總數日總轉碼387,550;
	太陽城集團全月總轉碼7,877,888;(對比上月同期增長-1%)
	太陽城集團總殺數比例為2.82%;
	太陽城集團本日總到訪人次1,043,累計總到訪人次19,003;(對比上月同期增長-1%)
	(以上數據均以港幣結算)…會計L
	*/

    /*
	SMS_DAILY_ACCOUNT_ALL_NOOP
	
	老闆: 4月17日太陽城集團上下數如下:
	銀河1 日上1,529全月上27,745月轉639,299;(佔92.98%)
	永利 日上3,648全月上16,951月轉614,130;
	星際 日下786全月上10,597月轉585,558;
	凱旋門 日上170全月上10,410月轉553,380;(佔78.43%)
	銀河2 日下270全月上13,272月轉528,420;
	皇冠 日下8全月上21,690月轉481,600;
	永利皇宮 日下375全月下6,311月轉460,900;
	葡京 日上58全月上14,817月轉422,200;(佔78.93%)
	新濠影滙 日上968全月上8,098月轉347,590;
	金沙城 日上260全月上18,255月轉284,500;
	威尼斯人 日下301全月上4,067月轉259,920;
	巴黎人 日上571全月上11,438月轉243,100;
	MGM1 日上940全月上5,030月轉238,750;
	新濠鋒 日上214全月上6,850月轉157,200;
	MGM2 日上733全月上6,648月轉147,200;
	四季 日上706全月上2,647月轉136,300;
	吉利 日上65全月上3,553月轉73,900;(佔85.63%)
	撲克王 日上20全月上457月轉0;(佔30.00%)
	澳門貴賓廳總數日上8,142全月上176,214;
	澳門貴賓廳日總轉碼328,690;
	澳門貴賓廳全月總轉碼6,173,947;(對比上月同期增長-4%)
	澳門貴賓廳殺數比例為2.85%;(依據實際佔成為2.76%)
	菲律賓 日上3,401全月上39,262月轉1,546,160(佔16.00%)
	墨爾本日下42全月上6,030月轉91,941;
	越南 日上66全月上1,136月轉48,950;
	韓國華克日上5全月下532月轉16,890;
	(以上數據均以港幣結算)…會計L
	*/

    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   -- 澳門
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
		  fgcwdfss.wARealDailyRolling,
		  fgcwdfss.wBRealDailyRolling,
		  fgcwdfss.wRealDailyRolling,
		  fgcwdfss.wARealMonthlyRolling,
		  fgcwdfss.wBRealMonthlyRolling,
		  fgcwdfss.wRealMonthlyRolling,

		  fgcwdfss.wARealDailyWinLoss,
		  fgcwdfss.wBRealDailyWinLoss,
		  fgcwdfss.wRealDailyWinLoss,
		  fgcwdfss.wARealMonthlyWinLoss,
		  fgcwdfss.wBRealMonthlyWinLoss,
		  fgcwdfss.wRealMonthlyWinLoss,

		  wIsDisplayed = 'N',
		  wSort = ROW_NUMBER() OVER (ORDER BY fgcwdfss.wMonthlyRolling DESC)
	   INTO #sCompWLData
	   FROM dbo.fnGetCompWLDataForSpecialSMS('21,61,10,25,26,29,90,70,40,27,28,50,80,16,85,86,23,18,62', '', @pDate, 'COMP', 'HKD', '', 'N', 10000) AS fgcwdfss;

	   -- 澳門 (上月)
	   SELECT *
	   INTO #sLastCompWLData
	   FROM dbo.fnGetCompWLDataForSpecialSMS('21,61,10,25,26,29,90,70,40,27,28,50,80,16,85,86,23,18,62', '', @pLastMonth, 'COMP', 'HKD', '', 'N', 10000) AS fgcwdfss;

	   -- 菲律賓
	   SELECT *
	   INTO #sPhilipCompWLData
	   FROM dbo.fnGetCompWLDataForSpecialSMS('36,37,33,34,39,41,30,38', '', @pDate, 'COMP', 'HKD', '', 'N', 10000) AS fgcwdfss;

	   INSERT INTO #sForeignDataSummary
	   SELECT
		  'philippines',
		  N'菲律賓',
		  SUM(spcwd.wRealDailyWinLoss),
		  SUM(spcwd.wRealMonthlyWinLoss),
		  SUM(spcwd.wDailyRolling),
		  SUM(spcwd.wMonthlyRolling),
		  ISNULL(MAX(sr.wContent), '')
	   FROM #sPhilipCompWLData AS spcwd
	   LEFT JOIN #sRatio AS sr ON sr.wCode = 'philippines'
							AND sr.wType = 'LOCATIONGRP';

	   -- 墨爾本
	   SELECT *
	   INTO #sAustCompWLData
	   FROM dbo.fnGetCompWLDataForSpecialSMS('31', '', @pDate, 'COMP', 'HKD', '', 'N', 10000) AS fgcwdfss;

	   INSERT INTO #sForeignDataSummary
	   SELECT
		  'australia',
		  N'墨爾本',
		  SUM(sacwd.wDailyCasinoWL),
		  SUM(sacwd.wMonthlyCasinoWL),
		  SUM(sacwd.wDailyRolling),
		  SUM(sacwd.wMonthlyRolling),
		  ISNULL(MAX(sr.wContent), '')
	   FROM #sAustCompWLData AS sacwd
	   LEFT JOIN #sRatio AS sr ON sr.wCode = 'australia'
							AND sr.wType = 'LOCATIONGRP';

	   -- 越南
	   SELECT *
	   INTO #sVietCompWLData
	   FROM dbo.fnGetCompWLDataForSpecialSMS('51', '', @pDate, 'COMP', 'HKD', '', 'N', 10000) AS fgcwdfss;

	   INSERT INTO #sForeignDataSummary
	   SELECT
		  'vietnam',
		  N'越南',
		  SUM(svcwd.wDailyCasinoWL),
		  SUM(svcwd.wMonthlyCasinoWL),
		  SUM(svcwd.wDailyRolling),
		  SUM(svcwd.wMonthlyRolling),
		  ISNULL(MAX(sr.wContent), '')
	   FROM #sVietCompWLData AS svcwd
	   LEFT JOIN #sRatio AS sr ON sr.wCode = 'vietnam'
							AND sr.wType = 'LOCATIONGRP';

	   -- 柬埔寨
	   SELECT *
	   INTO #sCambCompWLData
	   FROM dbo.fnGetCompWLDataForSpecialSMS('52', '', @pDate, 'COMP', 'HKD', '', 'N', 10000) AS fgcwdfss;

	   INSERT INTO #sForeignDataSummary
	   SELECT
		  'cambodia',
		  N'柬埔寨',
		  SUM(svcwd.wDailyCasinoWL),
		  SUM(svcwd.wMonthlyCasinoWL),
		  SUM(svcwd.wDailyRolling),
		  SUM(svcwd.wMonthlyRolling),
		  ISNULL(MAX(sr.wContent), '')
	   FROM #sCambCompWLData AS svcwd
	   LEFT JOIN #sRatio AS sr ON sr.wCode = 'cambodia'
							AND sr.wType = 'LOCATIONGRP';

	   -- 韓國華克
	   SELECT *
	   INTO #sKorCompWLData
	   FROM dbo.fnGetCompWLDataForSpecialSMS('35', '', @pDate, 'COMP', 'HKD', '', 'N', 10000) AS fgcwdfss;

	   INSERT INTO #sForeignDataSummary
	   SELECT
		  'korea',
		  N'韓國華克',
		  SUM(skcwd.wDailyCasinoWL),
		  SUM(skcwd.wMonthlyCasinoWL),
		  SUM(skcwd.wDailyRolling),
		  SUM(skcwd.wMonthlyRolling),
		  ISNULL(MAX(sr.wContent), '')
	   FROM #sKorCompWLData AS skcwd
	   LEFT JOIN #sRatio AS sr ON sr.wCode = 'korea'
							AND sr.wType = 'LOCATIONGRP';

	   SELECT
		  wSort = ROW_NUMBER() OVER (ORDER BY sfds.wTotMonthlyRolling DESC),
		  *
	   INTO #sForeignCompWLData
	   FROM #sForeignDataSummary AS sfds;

	   -- 海外 (上月)
	   SELECT *
	   INTO #sLastForeignCompWLData
	   FROM dbo.fnGetCompWLDataForSpecialSMS('36,37,33,34,39,41,30,38,31,51,35', '', @pLastMonth, 'COMP', 'HKD', '', 'N', 10000) AS fgcwdfss;

	   /**************************************************************************************Message*****************************************************************************************/
	   SET @sMessage = N'老闆: ' + CAST(MONTH(@pDate) AS NVARCHAR(2)) + N'月' + CAST(DAY(@pDate) AS NVARCHAR(2)) + N'日太陽城集團上下數如下:' + CHAR(13);

	   WHILE (@sLoopStart <= (SELECT COUNT(*)FROM #sCompWLData))
	   BEGIN
		  --IF (SELECT scwd.wCompCode FROM #sCompWLData AS scwd WHERE @sLoopStart = scwd.wSort) = '25' -- Special handling for 凱旋門1, 2
		  --BEGIN
		  --SELECT
		  --@sCompCName = N'凱旋門',
		  --@sDailyCasinoWL = SUM(scwd.wDailyCasinoWL),
		  --@sMonthlyCasinoWL = SUM(scwd.wMonthlyCasinoWL),
		  --@sDailyRolling = SUM(scwd.wDailyRolling),
		  --@sMonthlyRolling = SUM(scwd.wMonthlyRolling),
		  --@sSpecialContent = ISNULL(MAX(sr.wContent), '')
		  --FROM #sCompWLData AS scwd
		  --LEFT JOIN #sRatio AS sr ON sr.wCode = scwd.wCompCode
		  --				   AND sr.wType = 'COMP'
		  --WHERE scwd.wCompCode IN ('25', '26');

		  --SET @sLoopStart = @sLoopStart + 1; -- total will be +2, CompNo 26 will be skipped
		  --END;
		  --ELSE
		  --BEGIN
		  --SELECT
		  --@sCompCName = CASE WHEN ISNULL(sscnl.wSpecialCName, '') = '' THEN scwd.wCompCName ELSE sscnl.wSpecialCName END,
		  --@sDailyCasinoWL = scwd.wDailyCasinoWL,
		  --@sMonthlyCasinoWL = scwd.wMonthlyCasinoWL,
		  --@sDailyRolling = scwd.wDailyRolling,
		  --@sMonthlyRolling = scwd.wMonthlyRolling,
		  --@sSpecialContent = ISNULL(sr.wContent, '')
		  --FROM #sCompWLData AS scwd
		  --LEFT JOIN @sSpecialCompLst AS sscnl ON sscnl.wCompCode = scwd.wCompCode
		  --LEFT JOIN #sRatio AS sr ON sr.wCode = scwd.wCompCode
		  --				   AND sr.wType = 'COMP'
		  --WHERE @sLoopStart = scwd.wSort;
		  --END;

		  SELECT
			 @sCompCName = CASE WHEN ISNULL(sscnl.wSpecialCName, '') = '' THEN scwd.wCompCName ELSE sscnl.wSpecialCName END,
			 @sDailyCasinoWL = scwd.wDailyCasinoWL,
			 @sMonthlyCasinoWL = scwd.wMonthlyCasinoWL,
			 @sDailyRolling = scwd.wDailyRolling,
			 @sMonthlyRolling = scwd.wMonthlyRolling,
			 @sSpecialContent = ISNULL(sr.wContent, '')
		  FROM #sCompWLData AS scwd
		  LEFT JOIN @sSpecialCompLst AS sscnl ON sscnl.wCompCode = scwd.wCompCode
		  LEFT JOIN #sRatio AS sr ON sr.wCode = scwd.wCompCode
							    AND sr.wType = 'COMP'
		  WHERE @sLoopStart = scwd.wSort
			   AND scwd.wIsDisplayed = 'N';

		  IF ISNULL(@sCompCName, '') <> ''
		  BEGIN
			 SET @sMessage
				= @sMessage + @sCompCName + N' 日' + (dbo.fnGetWinLossTemplate(@sDailyCasinoWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sMonthlyCasinoWL, DEFAULT)) + N'月轉'
				  + dbo.FormatNumber(@sMonthlyRolling, 0, 1) + N';' + @sSpecialContent + CHAR(13);

			 UPDATE scwd SET scwd.wIsDisplayed = 'Y' FROM #sCompWLData AS scwd WHERE @sLoopStart = scwd.wSort;
		  END;

		  /**********************************************Special handling for 凱旋門1, 2*******************************************************/
		  IF (SELECT scwd.wCompCode FROM #sCompWLData AS scwd WHERE @sLoopStart = scwd.wSort) = '25'
		  BEGIN
			 UPDATE scwd SET scwd.wIsDisplayed = 'Y' FROM #sCompWLData AS scwd WHERE wCompCode = '26';
		  END;

		  IF (SELECT scwd.wCompCode FROM #sCompWLData AS scwd WHERE @sLoopStart = scwd.wSort) = '26'
		  BEGIN
			 UPDATE scwd SET scwd.wIsDisplayed = 'Y' FROM #sCompWLData AS scwd WHERE wCompCode = '25';
		  END;
		  /**********************************************Special handling for 凱旋門1, 2*******************************************************/

		  SELECT
			 @sCompCName = '',
			 @sDailyCasinoWL = 0,
			 @sMonthlyCasinoWL = 0,
			 @sDailyRolling = 0,
			 @sMonthlyRolling = 0,
			 @sSpecialContent = 0;

		  SET @sLoopStart = @sLoopStart + 1;

	   END;

	   -- 澳門Summary
	   SELECT
		  @sMacTotDailyCasinoWL = SUM(scwd.wDailyCasinoWL),
		  @sMacTotMonthlyCasinoWL = SUM(ROUND(scwd.wMonthlyCasinoWL, 0, 1)),
		  @sMacTotDailyRolling = SUM(scwd.wDailyRolling),
		  @sMacTotMonthlyRolling = SUM(scwd.wMonthlyRolling),
		  @sMacTotARealMonthlyRolling = SUM(scwd.wARealMonthlyRolling),
		  @sMacWinLossRollingRatio = CASE WHEN @sMacTotARealMonthlyRolling <> 0 THEN (@sMacTotMonthlyCasinoWL / @sMacTotARealMonthlyRolling) * 100 ELSE 0 END,
		  @sActualRatio = CASE WHEN ISNULL(MAX(sr.wRatio), 0) <> 0 THEN ((@sMacTotMonthlyCasinoWL - SUM(scwd.wBMonthlyWL)) * MAX(sr.wRatio) / @sMacTotARealMonthlyRolling) * 100 ELSE 0 END,
		  @sSpecialContent = CASE WHEN ISNULL(@sActualRatio, 0) <> 0 THEN N'(依據實際佔成為' + CAST(@sActualRatio AS VARCHAR(30)) + '%)' ELSE '' END
	   FROM #sCompWLData AS scwd
	   LEFT JOIN #sRatio AS sr ON sr.wCode = 'macau'
							AND sr.wType = 'LOCATIONGRP';

	   SELECT
		  @sMacLastTotMonthlyRolling = SUM(scwd.wMonthlyRolling),
		  @sMacRateComparedToLastMonth = CASE WHEN @sMacLastTotMonthlyRolling <> 0 THEN ((@sMacTotMonthlyRolling - @sMacLastTotMonthlyRolling) / @sMacLastTotMonthlyRolling * 100) ELSE 0 END
	   FROM #sLastCompWLData AS scwd;

	   SET @sMessage
		  = @sMessage + N'澳門貴賓廳總數日' + (dbo.fnGetWinLossTemplate(@sMacTotDailyCasinoWL, DEFAULT)) + N'全月' + (dbo.fnGetWinLossTemplate(@sMacTotMonthlyCasinoWL, DEFAULT)) + N';' + CHAR(13)
		    + N'澳門貴賓廳日總轉碼' + dbo.FormatNumber(@sMacTotDailyRolling, 0, 1) + N';' + CHAR(13) + N'澳門貴賓廳全月總轉碼' + dbo.FormatNumber(@sMacTotMonthlyRolling, 0, 1) + N';(對比上月同期增長'
		    + dbo.FormatNumber(@sMacRateComparedToLastMonth, 2, 0) + N'%)' + CHAR(13) + N'澳門貴賓廳殺數比例為' + dbo.FormatNumber(@sMacWinLossRollingRatio, 2, 0) + N'%;' + @sSpecialContent + CHAR(13);

	   SET @sLoopStart = 1;

	   WHILE (@sLoopStart <= (SELECT COUNT(*)FROM #sForeignDataSummary AS sfds))
	   BEGIN
		  SELECT
			 @sLocationCName = sfcwd.wLocationCName,
			 @sTotDailyCasinoWL = sfcwd.wTotDailyCasinoWL,
			 @sTotMonthlyCasinoWL = sfcwd.wTotMonthlyCasinoWL,
			 @sTotDailyRolling = sfcwd.wTotDailyRolling,
			 @sTotMonthlyRolling = sfcwd.wTotMonthlyRolling,
			 @sSpecialContent = sfcwd.wSpecialContent
		  FROM #sForeignCompWLData AS sfcwd
		  WHERE @sLoopStart = sfcwd.wSort;

		  SET @sMessage
			 = @sMessage + @sLocationCName + N' 日' + (dbo.fnGetWinLossTemplate(@sTotDailyCasinoWL, DEFAULT)) + N'全月' + (dbo.fnGetWinLossTemplate(@sTotMonthlyCasinoWL, DEFAULT)) + N'月轉'
			   + dbo.FormatNumber(@sTotMonthlyRolling, 0, 1) + N';' + @sSpecialContent + CHAR(13);

		  SET @sForeignTotDailyCasinoWL = @sForeignTotDailyCasinoWL + @sTotDailyCasinoWL;
		  SET @sForeignTotMonthlyCasinoWL = @sForeignTotMonthlyCasinoWL + @sTotMonthlyCasinoWL;
		  SET @sForeignTotDailyRolling = @sForeignTotDailyRolling + @sTotDailyRolling;
		  SET @sForeignTotMonthlyRolling = @sForeignTotMonthlyRolling + @sTotMonthlyRolling;

		  SET @sLoopStart = @sLoopStart + 1;
	   END;

	   ---- 菲律賓
	   --SELECT
	   --@sTotDailyCasinoWL = SUM(spcwd.wDailyCasinoWL),
	   --@sTotMonthlyCasinoWL = SUM(spcwd.wMonthlyCasinoWL),
	   --@sTotDailyRolling = SUM(spcwd.wDailyRolling),
	   --@sTotMonthlyRolling = SUM(spcwd.wMonthlyRolling),
	   --@sSpecialContent = ISNULL(MAX(sr.wContent), '')
	   --FROM #sPhilipCompWLData AS spcwd
	   --LEFT JOIN #sRatio AS sr ON sr.wCode = 'philippines'
	   --			AND sr.wType = 'LOCATIONGRP';

	   --SET @sMessage
	   --= @sMessage + N'菲律賓 日' + (dbo.fnGetWinLossTemplate(@sTotDailyCasinoWL, DEFAULT)) + N'全月' + (dbo.fnGetWinLossTemplate(@sTotMonthlyCasinoWL, DEFAULT)) + N'月轉'
	   --  + dbo.FormatNumber(@sTotMonthlyRolling, 0, 1) + N';' + @sSpecialContent + CHAR(13);

	   --SET @sForeignTotDailyCasinoWL = @sForeignTotDailyCasinoWL + @sTotDailyCasinoWL;
	   --SET @sForeignTotMonthlyCasinoWL = @sForeignTotMonthlyCasinoWL + @sTotMonthlyCasinoWL;
	   --SET @sForeignTotDailyRolling = @sForeignTotDailyRolling + @sTotDailyRolling;
	   --SET @sForeignTotMonthlyRolling = @sForeignTotMonthlyRolling + @sTotMonthlyRolling;

	   ---- 墨爾本
	   --SELECT
	   --@sTotDailyCasinoWL = SUM(sacwd.wDailyCasinoWL),
	   --@sTotMonthlyCasinoWL = SUM(sacwd.wMonthlyCasinoWL),
	   --@sTotDailyRolling = SUM(sacwd.wDailyRolling),
	   --@sTotMonthlyRolling = SUM(sacwd.wMonthlyRolling),
	   --@sSpecialContent = ISNULL(MAX(sr.wContent), '')
	   --FROM #sAustCompWLData AS sacwd
	   --LEFT JOIN #sRatio AS sr ON sr.wCode = 'australia'
	   --			AND sr.wType = 'LOCATIONGRP';

	   --SET @sMessage
	   --= @sMessage + N'墨爾本 日' + (dbo.fnGetWinLossTemplate(@sTotDailyCasinoWL, DEFAULT)) + N'全月' + (dbo.fnGetWinLossTemplate(@sTotMonthlyCasinoWL, DEFAULT)) + N'月轉'
	   --  + dbo.FormatNumber(@sTotMonthlyRolling, 0, 1) + N';' + @sSpecialContent + CHAR(13);

	   --SET @sForeignTotDailyCasinoWL = @sForeignTotDailyCasinoWL + @sTotDailyCasinoWL;
	   --SET @sForeignTotMonthlyCasinoWL = @sForeignTotMonthlyCasinoWL + @sTotMonthlyCasinoWL;
	   --SET @sForeignTotDailyRolling = @sForeignTotDailyRolling + @sTotDailyRolling;
	   --SET @sForeignTotMonthlyRolling = @sForeignTotMonthlyRolling + @sTotMonthlyRolling;

	   ---- 越南
	   --SELECT
	   --@sTotDailyCasinoWL = SUM(svcwd.wDailyCasinoWL),
	   --@sTotMonthlyCasinoWL = SUM(svcwd.wMonthlyCasinoWL),
	   --@sTotDailyRolling = SUM(svcwd.wDailyRolling),
	   --@sTotMonthlyRolling = SUM(svcwd.wMonthlyRolling),
	   --@sSpecialContent = ISNULL(MAX(sr.wContent), '')
	   --FROM #sVietCompWLData AS svcwd
	   --LEFT JOIN #sRatio AS sr ON sr.wCode = 'vietnam'
	   --			AND sr.wType = 'LOCATIONGRP';

	   --SET @sMessage
	   --= @sMessage + N'越南 日' + (dbo.fnGetWinLossTemplate(@sTotDailyCasinoWL, DEFAULT)) + N'全月' + (dbo.fnGetWinLossTemplate(@sTotMonthlyCasinoWL, DEFAULT)) + N'月轉'
	   --  + dbo.FormatNumber(@sTotMonthlyRolling, 0, 1) + N';' + @sSpecialContent + CHAR(13);

	   --SET @sForeignTotDailyCasinoWL = @sForeignTotDailyCasinoWL + @sTotDailyCasinoWL;
	   --SET @sForeignTotMonthlyCasinoWL = @sForeignTotMonthlyCasinoWL + @sTotMonthlyCasinoWL;
	   --SET @sForeignTotDailyRolling = @sForeignTotDailyRolling + @sTotDailyRolling;
	   --SET @sForeignTotMonthlyRolling = @sForeignTotMonthlyRolling + @sTotMonthlyRolling;

	   ---- 韓國華克
	   --SELECT
	   --@sTotDailyCasinoWL = SUM(skcwd.wDailyCasinoWL),
	   --@sTotMonthlyCasinoWL = SUM(skcwd.wMonthlyCasinoWL),
	   --@sTotDailyRolling = SUM(skcwd.wDailyRolling),
	   --@sTotMonthlyRolling = SUM(skcwd.wMonthlyRolling),
	   --@sSpecialContent = ISNULL(MAX(sr.wContent), '')
	   --FROM #sKorCompWLData AS skcwd
	   --LEFT JOIN #sRatio AS sr ON sr.wCode = 'korea'
	   --			AND sr.wType = 'LOCATIONGRP';

	   --SET @sMessage
	   --= @sMessage + N'韓國華克 日' + (dbo.fnGetWinLossTemplate(@sTotDailyCasinoWL, DEFAULT)) + N'全月' + (dbo.fnGetWinLossTemplate(@sTotMonthlyCasinoWL, DEFAULT)) + N'月轉'
	   --  + dbo.FormatNumber(@sTotMonthlyRolling, 0, 1) + N';' + @sSpecialContent + CHAR(13);

	   --SET @sForeignTotDailyCasinoWL = @sForeignTotDailyCasinoWL + @sTotDailyCasinoWL;
	   --SET @sForeignTotMonthlyCasinoWL = @sForeignTotMonthlyCasinoWL + @sTotMonthlyCasinoWL;
	   --SET @sForeignTotDailyRolling = @sForeignTotDailyRolling + @sTotDailyRolling;
	   --SET @sForeignTotMonthlyRolling = @sForeignTotMonthlyRolling + @sTotMonthlyRolling;


	   -- (6)集團
	   IF @pNoOp = 'N'
	   BEGIN
		  SELECT @sForeignTotARealMonthlyRolling = SUM(arr.wARealMonthlyRolling)
		  FROM
		  (   SELECT sacwd.wARealMonthlyRolling
			 FROM #sAustCompWLData AS sacwd
			 UNION
			 SELECT skcwd.wARealMonthlyRolling
			 FROM #sKorCompWLData AS skcwd
			 UNION
			 SELECT spcwd.wARealMonthlyRolling
			 FROM #sPhilipCompWLData AS spcwd
			 UNION
			 SELECT svcwd.wARealMonthlyRolling
			 FROM #sVietCompWLData AS svcwd
		  ) AS arr;

		  SELECT @sPhilipToTBRealMonthlyRolling = SUM(spcwd.wBRealMonthlyRolling) FROM #sPhilipCompWLData AS spcwd;

		  SET @sForeignWinLossRollingRatio = CASE
										  WHEN @sForeignTotMonthlyRolling <> 0 THEN (@sForeignTotMonthlyCasinoWL / (@sForeignTotARealMonthlyRolling + @sPhilipToTBRealMonthlyRolling)) * 100
										  ELSE 0
									  END;

		  SELECT
			 @sForeignLastTotMonthlyRolling = SUM(scwd.wMonthlyRolling),
			 @sForeignRateComparedToLastMonth
				= CASE
					  WHEN @sForeignLastTotMonthlyRolling <> 0 THEN ((@sForeignTotMonthlyRolling - @sForeignLastTotMonthlyRolling) / @sForeignLastTotMonthlyRolling * 100)
					  ELSE 0
				  END
		  FROM #sLastCompWLData AS scwd;

		  SET @sMessage
			 = @sMessage + N'海外貴賓廳總數日' + (dbo.fnGetWinLossTemplate(@sForeignTotDailyCasinoWL, DEFAULT)) + N'全月' + (dbo.fnGetWinLossTemplate(@sForeignTotMonthlyCasinoWL, DEFAULT)) + N';' + CHAR(13)
			   + N'海外貴賓廳日總轉碼' + dbo.FormatNumber(@sForeignTotDailyRolling, 0, 1) + N';' + CHAR(13) + N'海外貴賓廳全月總轉碼' + dbo.FormatNumber(@sForeignTotMonthlyRolling, 0, 1) + N';(對比上月同期增長'
			   + dbo.FormatNumber(@sForeignRateComparedToLastMonth, 2, 0) + N'%)' + CHAR(13) + N'海外貴賓廳殺數比例為' + dbo.FormatNumber(@sForeignWinLossRollingRatio, 2, 0) + N'%;' + CHAR(13);

		  SET @sTotDailyCasinoWL = @sForeignTotDailyCasinoWL + @sMacTotDailyCasinoWL;
		  SET @sTotMonthlyCasinoWL = @sForeignTotMonthlyCasinoWL + @sMacTotMonthlyCasinoWL;
		  SET @sTotDailyRolling = @sForeignTotDailyRolling + @sMacTotDailyRolling;
		  SET @sTotMonthlyRolling = @sForeignTotMonthlyRolling + @sMacTotMonthlyRolling;
		  SET @sWinLossRollingRatio = CASE WHEN @sTotMonthlyRolling <> 0 THEN (@sTotMonthlyCasinoWL / @sTotMonthlyRolling) * 100 ELSE 0 END;

		  SET @sLastTotMonthlyRolling = @sMacLastTotMonthlyRolling + @sForeignLastTotMonthlyRolling;
		  SET @sRateComparedToLastMonth = CASE WHEN @sLastTotMonthlyRolling <> 0 THEN ((@sTotMonthlyRolling - @sLastTotMonthlyRolling) / @sLastTotMonthlyRolling * 100) ELSE 0 END;

		  SET @sMessage
			 = @sMessage + N'太陽城集團總數日' + (dbo.fnGetWinLossTemplate(@sTotDailyCasinoWL, DEFAULT)) + N'全月' + (dbo.fnGetWinLossTemplate(@sTotMonthlyCasinoWL, DEFAULT)) + N';' + CHAR(13)
			   + N'太陽城集團日總轉碼' + dbo.FormatNumber(@sTotDailyRolling, 0, 1) + N';' + CHAR(13) + N'太陽城集團全月總轉碼' + dbo.FormatNumber(@sTotMonthlyRolling, 0, 1) + N';(對比上月同期增長'
			   + dbo.FormatNumber(@sRateComparedToLastMonth, 2, 0) + N'%)' + CHAR(13) + N'太陽城集團總殺數比例為' + dbo.FormatNumber(@sWinLossRollingRatio, 0, 1) + N'%;' + CHAR(13);

		  -- 本日總到訪人次
		  SELECT DISTINCT
			 @sMonthVisit = COUNT(*) OVER ()
		  FROM dbo.eRollTranDtl rd WITH (NOLOCK)
		  INNER JOIN dbo.eRollTranDtlRatio rr WITH (NOLOCK) ON rd.RowID = rr.wReferRID AND rr.wRollRatio <> 0
		  INNER JOIN dbo.eRollTran rt WITH (NOLOCK) ON rt.wTranNo = rd.wTranNo
		  --INNER JOIN mAgent a WITH ( NOLOCK ) ON a.wAgentCodeIn = rd.wAgentCodeIn
		  --INNER JOIN dbo.mCompany AS mc ON mc.wCompNo = rd.wCompNo
		  WHERE rd.wDate = @pDate
		  GROUP BY rt.wAgentCodeIn;

		  -- 上月同日總到訪人次
		  SELECT DISTINCT
			 @sLastMonthVisit = COUNT(*) OVER ()
		  FROM dbo.eRollTranDtl rd WITH (NOLOCK)
		  INNER JOIN dbo.eRollTranDtlRatio rr WITH (NOLOCK) ON rd.RowID = rr.wReferRID AND rr.wRollRatio <> 0
		  INNER JOIN dbo.eRollTran rt WITH (NOLOCK) ON rt.wTranNo = rd.wTranNo
		  --INNER JOIN mAgent a WITH ( NOLOCK ) ON a.wAgentCodeIn = rd.wAgentCodeIn
		  --INNER JOIN dbo.mCompany AS mc ON mc.wCompNo = rd.wCompNo
		  WHERE rd.wDate = @sLastMonth
		  GROUP BY rt.wAgentCodeIn;

		  SET @sVisitRateComparedToLastMonth = CASE WHEN @sLastMonthVisit <> 0 THEN ((@sMonthVisit - @sLastMonthVisit) / @sLastMonthVisit) * 100 ELSE 0 END;

		  -- 累計總到訪人次
		  SELECT DISTINCT
			 @sTotVisit = COUNT(*) OVER ()
		  FROM dbo.eRollTranDtl rd WITH (NOLOCK)
		  INNER JOIN dbo.eRollTranDtlRatio rr WITH (NOLOCK) ON rd.RowID = rr.wReferRID AND rr.wRollRatio <> 0
		  INNER JOIN dbo.eRollTran rt WITH (NOLOCK) ON rt.wTranNo = rd.wTranNo
		  --INNER JOIN mAgent a WITH ( NOLOCK ) ON a.wAgentCodeIn = rd.wAgentCodeIn
		  --INNER JOIN dbo.mCompany AS mc ON mc.wCompNo = rd.wCompNo
		  GROUP BY rt.wAgentCodeIn;

		  SET @sMessage
			 = @sMessage + N'太陽城集團本日總到訪人次' + CAST(@sMonthVisit AS VARCHAR(30)) + N',累計總到訪人次' + CAST(@sTotVisit AS VARCHAR(30)) + N';(對比上月同期增長'
			   + dbo.FormatNumber(@sVisitRateComparedToLastMonth, 2, 0) + N'%)' + CHAR(13);
	   END;

	   SET @sMessage = @sMessage + N'(以上數據均以港幣結算)…會計' + @sUpdbyID;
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

	   EXEC spa.SetSpecialSMS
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

    --/***************To Del*******************/
    --SELECT @pErrMsg, @pErrCode;

    --PRINT @sMessage;
    --/***************To Del*******************/

    IF OBJECT_ID('tempdb..#sRatio') IS NOT NULL
	   DROP TABLE #sRatio;
    IF OBJECT_ID('tempdb..#sCompWLData') IS NOT NULL
	   DROP TABLE #sCompWLData;
    IF OBJECT_ID('tempdb..#sPhilipCompWLData') IS NOT NULL
	   DROP TABLE #sPhilipCompWLData;
    IF OBJECT_ID('tempdb..#sAustCompWLData') IS NOT NULL
	   DROP TABLE #sAustCompWLData;
    IF OBJECT_ID('tempdb..#sVietCompWLData') IS NOT NULL
	   DROP TABLE #sVietCompWLData;
    IF OBJECT_ID('tempdb..#sKorCompWLData') IS NOT NULL
	   DROP TABLE #sKorCompWLData;
    IF OBJECT_ID('tempdb..#sLastCompWLData') IS NOT NULL
	   DROP TABLE #sLastCompWLData;
    IF OBJECT_ID('tempdb..#sLastForeignCompWLData') IS NOT NULL
	   DROP TABLE #sLastForeignCompWLData;
    IF OBJECT_ID('tempdb..#sForeignDataSummary') IS NOT NULL
	   DROP TABLE #sForeignDataSummary
    IF OBJECT_ID('tempdb..#sForeignCompWLData') IS NOT NULL
	   DROP TABLE #sForeignCompWLData


    


GO
