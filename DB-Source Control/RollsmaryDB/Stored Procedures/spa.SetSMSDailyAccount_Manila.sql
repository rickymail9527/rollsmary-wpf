SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSDailyAccount_Manila] (
    @pDate	  DATE,
    @pMainCompNo INT,
    @pUpdby	  BIGINT,
    @pSMSType	  VARCHAR(50),
    @pSMSGrp	  VARCHAR(50),
    @pUserType	  VARCHAR(10),
    @pLang	  VARCHAR(10),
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
	   @sTotDailyWL	   NUMERIC(18, 4) = 0,
	   @sTotMonthlyWL	   NUMERIC(18, 4) = 0,
	   @sTotDailyRolling   NUMERIC(18, 4) = 0,
	   @sTotMonthlyRolling NUMERIC(18, 4) = 0;

    DECLARE
	   @sRateComparedToLastMonth NUMERIC(18, 2) = 0,
	   @sWinLossRollingRatio	    NUMERIC(18, 2) = 0;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    DECLARE @pLastMonth DATE;

    SET @pDate = ISNULL(@pDate, DATEADD(DAY, -1, GETDATE()));
    SET @pLastMonth = DATEADD(MONTH, -1, @pDate);

    SELECT @sUpdbyID = mu.wUsrId FROM dbo.mUsr mu WHERE mu.RowID = @pUpdby;

    DECLARE @sAmtBase NUMERIC = CASE WHEN @pLang = 'zh-TW' THEN 10000 WHEN @pLang = 'en-US' THEN 1000 ELSE 10000 END;

    /*
	老闆:4月17日太陽城菲律賓上下數如下:
	新濠(1+2廳)A數日上671月上13,166日轉10,973月轉466,835;
	新濠(1+2廳)B數日下358月上7,354日轉15,356月轉448,522;
	晨麗(1+2+3廳)A數日上1,711月上8,317日轉10,455月轉263,400;
	晨麗(1+2+3廳)B數日上1,017月上5,887日轉11,490月轉175,830;
	索菲特A數日上14月上90日轉836月轉3,166;
	索菲特B數日上20月上191日轉278月轉4,285;
	卡卡灣A數日下12月上184日轉0月轉17,100;
	卡卡灣B數日上1月上155日轉0月轉15,500;
	晨麗撲克王 日上4月上76;
	菲律賓日總上3,068月總上35,419日總轉49,393月總轉1,394,640;(對比上月同期增長6.00%)
	菲律賓貴賓廳殺數比例為2.54%…會計L
	(以上數據均以人民幣結算)
	*/

    /*
    Boss:10-06-2017Suncity Philippines win loss as following:
    COD(1+2) type A dailywin0 month to date loss887 daily rolling0 month to date rolling152,833;
    COD(1+2) type B dailywin0 month to date win15,718 daily rolling0 month to date rolling225,544;
    Solarie(1+2+3) type A dailywin0 month to date win719 daily rolling0 month to date rolling157,647;
    Solarie(1+2+3) type B dailywin0 month to date win3,793 daily rolling0 month to date rolling82,378;
    Sofitel type A dailywin0 month to date loss184 daily rolling0 month to date rolling5,954;
    Sofitel type B dailywin0 month to date loss598 daily rolling0 month to date rolling12,851;
    Cagayan type A dailywin27 month to date win430 daily rolling0 month to date rolling8,600;
    Cagayan type B dailywin126 month to date win380 daily rolling0 month to date rolling6,200;
    Solarie Poker Daily win0 month to date win26;
    Philippines Gaming daily total win0 month to date total win19,395,daily total rolling0 month to date total rolling652,010;(compare with last month has-16.00%growth)
    Philippines Gaming win loss rate is2.97%…AccountantR
    (All above data is settled in CNY)
	*/
    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   SELECT *
	   INTO #sCompWLData
	   FROM dbo.fnGetCompWLDataForSpecialSMS('36,37,33,34,39,41,30,38', '', @pDate, 'COMP', 'CNY', '', 'Y', @sAmtBase) AS fgcwdfss;

	   SELECT *
	   INTO #sLastCompWLData
	   FROM dbo.fnGetCompWLDataForSpecialSMS('36,37,33,34,39,41,30,38', '', @pLastMonth, 'COMP', 'CNY', '', 'Y', @sAmtBase) AS fgcwdfss;

	   /**************************************************************************************Message zh-TW*****************************************************************************************/
	   IF @pLang = 'zh-TW'
	   BEGIN

		  SET @sMessage = N'老闆:' + CAST(MONTH(@pDate) AS NVARCHAR(2)) + N'月' + CAST(DAY(@pDate) AS NVARCHAR(2)) + N'日太陽城菲律賓上下數如下:' + CHAR(13);

		  -- 新濠(1+2廳)
		  SELECT
			 @sCompCName = N'新濠(1+2廳)',
			 @sADailyWL = SUM(scwd.wADailyWL),
			 @sAMonthlyWL = SUM(scwd.wAMonthlyWL),
			 @sADailyRolling = SUM(scwd.wADailyRolling),
			 @sAMonthlyRolling = SUM(scwd.wAMonthlyRolling),
			 @sBDailyWL = SUM(scwd.wBDailyWL),
			 @sBMonthlyWL = SUM(scwd.wBMonthlyWL),
			 @sBDailyRolling = SUM(scwd.wBDailyRolling),
			 @sBMonthlyRolling = SUM(scwd.wBMonthlyRolling)
		  FROM #sCompWLData AS scwd
		  WHERE scwd.wCompCode IN ('36', '37');

		  SET @sMessage
			 = @sMessage + @sCompCName + N'A日' + (dbo.fnGetWinLossTemplate(@sADailyWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sAMonthlyWL, DEFAULT)) + N'日轉'
			   + dbo.FormatNumber(@sADailyRolling, 0, 1) + N'月轉' + dbo.FormatNumber(@sAMonthlyRolling, 0, 1) + N';' + CHAR(13) + @sCompCName + N'B日'
			   + (dbo.fnGetWinLossTemplate(@sBDailyWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sBMonthlyWL, DEFAULT)) + N'日轉' + dbo.FormatNumber(@sBDailyRolling, 0, 1) + N'月轉'
			   + dbo.FormatNumber(@sBMonthlyRolling, 0, 1) + N';' + CHAR(13);

		  -- 晨麗(1+2+3廳)
		  SELECT
			 @sCompCName = N'晨麗(1+2+3廳)',
			 @sADailyWL = SUM(scwd.wADailyWL),
			 @sAMonthlyWL = SUM(scwd.wAMonthlyWL),
			 @sADailyRolling = SUM(scwd.wADailyRolling),
			 @sAMonthlyRolling = SUM(scwd.wAMonthlyRolling),
			 @sBDailyWL = SUM(scwd.wBDailyWL),
			 @sBMonthlyWL = SUM(scwd.wBMonthlyWL),
			 @sBDailyRolling = SUM(scwd.wBDailyRolling),
			 @sBMonthlyRolling = SUM(scwd.wBMonthlyRolling)
		  FROM #sCompWLData AS scwd
		  WHERE scwd.wCompCode IN ('33', '34', '39');

		  SET @sMessage
			 = @sMessage + @sCompCName + N'A日' + (dbo.fnGetWinLossTemplate(@sADailyWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sAMonthlyWL, DEFAULT)) + N'日轉'
			   + dbo.FormatNumber(@sADailyRolling, 0, 1) + N'月轉' + dbo.FormatNumber(@sAMonthlyRolling, 0, 1) + N';' + CHAR(13) + @sCompCName + N'B日'
			   + (dbo.fnGetWinLossTemplate(@sBDailyWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sBMonthlyWL, DEFAULT)) + N'日轉' + dbo.FormatNumber(@sBDailyRolling, 0, 1) + N'月轉'
			   + dbo.FormatNumber(@sBMonthlyRolling, 0, 1) + N';' + CHAR(13);

		  -- LoopStart from 索菲特, end at 卡卡灣
		  SET @sLoopStart = 6;
		  WHILE (@sLoopStart < (SELECT COUNT(*)FROM #sCompWLData))
		  BEGIN
			 SELECT
				@sCompCName = scwd.wCompCName,
				@sADailyWL = scwd.wADailyWL,
				@sAMonthlyWL = scwd.wAMonthlyWL,
				@sADailyRolling = scwd.wADailyRolling,
				@sAMonthlyRolling = scwd.wAMonthlyRolling,
				@sBDailyWL = scwd.wBDailyWL,
				@sBMonthlyWL = scwd.wBMonthlyWL,
				@sBDailyRolling = scwd.wBDailyRolling,
				@sBMonthlyRolling = scwd.wBMonthlyRolling
			 FROM #sCompWLData AS scwd
			 WHERE @sLoopStart = scwd.wSort;

			 SET @sMessage
				= @sMessage + @sCompCName + N'A日' + (dbo.fnGetWinLossTemplate(@sADailyWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sAMonthlyWL, DEFAULT)) + N'日轉'
				  + dbo.FormatNumber(@sADailyRolling, 0, 1) + N'月轉' + dbo.FormatNumber(@sAMonthlyRolling, 0, 1) + N';' + CHAR(13) + @sCompCName + N'B日'
				  + (dbo.fnGetWinLossTemplate(@sBDailyWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sBMonthlyWL, DEFAULT)) + N'日轉' + dbo.FormatNumber(@sBDailyRolling, 0, 1) + N'月轉'
				  + dbo.FormatNumber(@sBMonthlyRolling, 0, 1) + N';' + CHAR(13);

			 SET @sLoopStart = @sLoopStart + 1;

		  END;

		  -- Special handle for 晨麗撲克王
		  DECLARE
			 @sDailyWL   NUMERIC(18, 4) = 0,
			 @sMonthlyWL NUMERIC(18, 4) = 0;

		  SELECT
			 @sCompCName = scwd.wCompCName,
			 @sDailyWL = scwd.wDailyWL,
			 @sMonthlyWL = scwd.wMonthlyWL
		  FROM #sCompWLData AS scwd
		  WHERE scwd.wCompCode IN ('38');

		  SET @sMessage = @sMessage + @sCompCName + N' 日' + (dbo.fnGetWinLossTemplate(@sDailyWL, DEFAULT)) + N'月' + (dbo.fnGetWinLossTemplate(@sMonthlyWL, DEFAULT)) + N';' + CHAR(13);

		  SELECT
			 @sTotDailyWL = SUM(scwd.wDailyWL),
			 @sTotMonthlyWL = SUM(scwd.wMonthlyWL),
			 @sTotDailyRolling = SUM(scwd.wDailyRolling),
			 @sTotMonthlyRolling = SUM(scwd.wMonthlyRolling),
			 @sWinLossRollingRatio = CASE WHEN @sTotMonthlyRolling = 0 THEN 0 ELSE (@sTotMonthlyWL / @sTotMonthlyRolling) * 100 END
		  FROM #sCompWLData AS scwd;

		  SELECT @sRateComparedToLastMonth = CASE WHEN SUM(scwd.wMonthlyRolling) <> 0 THEN ((@sTotMonthlyRolling - SUM(scwd.wMonthlyRolling)) / SUM(scwd.wMonthlyRolling) * 100) ELSE 0 END
		  FROM #sLastCompWLData AS scwd;

		  SET @sMessage
			 = @sMessage + N'菲律賓日總' + (dbo.fnGetWinLossTemplate(@sTotDailyWL, DEFAULT)) + N'月總' + (dbo.fnGetWinLossTemplate(@sTotMonthlyWL, DEFAULT)) + N'日總轉'
			   + dbo.FormatNumber(@sTotDailyRolling, 0, 1) + N'月總轉' + dbo.FormatNumber(@sTotMonthlyRolling, 0, 1) + N';(對比上月同期增長' + dbo.FormatNumber(@sRateComparedToLastMonth, 2, 0) + N'%)'
			   + CHAR(13) + N'菲律賓貴賓廳殺數比例為' + dbo.FormatNumber(@sWinLossRollingRatio, 2, 0) + N'%…會計' + @sUpdbyID + CHAR(13) + N'(以上數據均以人民幣結算)';

	   END;
	   /**************************************************************************************Message zh-TW*****************************************************************************************/

	   /**************************************************************************************Message en-US*****************************************************************************************/

	   ELSE IF @pLang = 'en-US'
	   BEGIN

		  DECLARE @sCompENameLst TABLE (
			 wCompNo	  INT,
			 wCompEName VARCHAR(100)
		  );

		  INSERT INTO @sCompENameLst (wCompNo, wCompEName) VALUES (41, 'Sofitel'), (30, 'Cagayan');												 

		  SET @sMessage = N'Boss:' + CAST(FORMAT(@pDate, 'dd-MM-yyyy') AS NVARCHAR(10)) + N'Suncity Philippines win loss as following:' + CHAR(13);

		  -- 新濠(1+2廳)
		  SELECT
			 @sCompCName = N'COD(1+2)',
			 @sADailyWL = SUM(scwd.wADailyWL),
			 @sAMonthlyWL = SUM(scwd.wAMonthlyWL),
			 @sADailyRolling = SUM(scwd.wADailyRolling),
			 @sAMonthlyRolling = SUM(scwd.wAMonthlyRolling),
			 @sBDailyWL = SUM(scwd.wBDailyWL),
			 @sBMonthlyWL = SUM(scwd.wBMonthlyWL),
			 @sBDailyRolling = SUM(scwd.wBDailyRolling),
			 @sBMonthlyRolling = SUM(scwd.wBMonthlyRolling)
		  FROM #sCompWLData AS scwd
		  WHERE scwd.wCompCode IN ('36', '37');

		  SET @sMessage
			 = @sMessage + @sCompCName + N' type A daily' + (dbo.fnGetWinLossTemplate(@sADailyWL, 'en-US')) + N' month to date ' + (dbo.fnGetWinLossTemplate(@sAMonthlyWL, 'en-US'))
			   + N' daily rolling' + dbo.FormatNumber(@sADailyRolling, 0, 1) + N' month to date rolling' + dbo.FormatNumber(@sAMonthlyRolling, 0, 1) + N';' + CHAR(13) + @sCompCName
			   + N'type B daily' + (dbo.fnGetWinLossTemplate(@sBDailyWL, 'en-US')) + N' month to date ' + (dbo.fnGetWinLossTemplate(@sBMonthlyWL, 'en-US')) + N' daily rolling'
			   + dbo.FormatNumber(@sBDailyRolling, 0, 1) + N' month to date rolling' + dbo.FormatNumber(@sBMonthlyRolling, 0, 1) + N';' + CHAR(13);

		  -- 晨麗(1+2+3廳)
		  SELECT
			 @sCompCName = N'Solarie(1+2+3)',
			 @sADailyWL = SUM(scwd.wADailyWL),
			 @sAMonthlyWL = SUM(scwd.wAMonthlyWL),
			 @sADailyRolling = SUM(scwd.wADailyRolling),
			 @sAMonthlyRolling = SUM(scwd.wAMonthlyRolling),
			 @sBDailyWL = SUM(scwd.wBDailyWL),
			 @sBMonthlyWL = SUM(scwd.wBMonthlyWL),
			 @sBDailyRolling = SUM(scwd.wBDailyRolling),
			 @sBMonthlyRolling = SUM(scwd.wBMonthlyRolling)
		  FROM #sCompWLData AS scwd
		  WHERE scwd.wCompCode IN ('33', '34', '39');

		  SET @sMessage
			 = @sMessage + @sCompCName + N' type A daily' + (dbo.fnGetWinLossTemplate(@sADailyWL, 'en-US')) + N' month to date ' + (dbo.fnGetWinLossTemplate(@sAMonthlyWL, 'en-US'))
			   + N' daily rolling' + dbo.FormatNumber(@sADailyRolling, 0, 1) + N' month to date rolling' + dbo.FormatNumber(@sAMonthlyRolling, 0, 1) + N';' + CHAR(13) + 
			   @sCompCName + N' type B daily' + (dbo.fnGetWinLossTemplate(@sBDailyWL, 'en-US')) + N' month to date ' + (dbo.fnGetWinLossTemplate(@sBMonthlyWL, 'en-US')) + N' daily rolling'
			   + dbo.FormatNumber(@sBDailyRolling, 0, 1) + N' month to date rolling' + dbo.FormatNumber(@sBMonthlyRolling, 0, 1) + N';' + CHAR(13);

		  -- LoopStart from 索菲特, end at 卡卡灣
		  SET @sLoopStart = 6;
		  WHILE (@sLoopStart < (SELECT COUNT(*)FROM #sCompWLData))
		  BEGIN
			 SELECT
				@sCompCName = scenl.wCompEName,
				@sADailyWL = scwd.wADailyWL,
				@sAMonthlyWL = scwd.wAMonthlyWL,
				@sADailyRolling = scwd.wADailyRolling,
				@sAMonthlyRolling = scwd.wAMonthlyRolling,
				@sBDailyWL = scwd.wBDailyWL,
				@sBMonthlyWL = scwd.wBMonthlyWL,
				@sBDailyRolling = scwd.wBDailyRolling,
				@sBMonthlyRolling = scwd.wBMonthlyRolling
			 FROM #sCompWLData AS scwd
			 LEFT JOIN @sCompENameLst AS scenl ON scenl.wCompNo = scwd.wCompCode
			 WHERE @sLoopStart = scwd.wSort;

			 SET @sMessage
				= @sMessage + @sCompCName + N' type A daily' + (dbo.fnGetWinLossTemplate(@sADailyWL, 'en-US')) + N' month to date ' + (dbo.fnGetWinLossTemplate(@sAMonthlyWL, 'en-US'))
				  + N' daily rolling' + dbo.FormatNumber(@sADailyRolling, 0, 1) + N' month to date rolling' + dbo.FormatNumber(@sAMonthlyRolling, 0, 1) + N';' + CHAR(13) + @sCompCName
				  + N'type B daily' + (dbo.fnGetWinLossTemplate(@sBDailyWL, 'en-US')) + N' month to date ' + (dbo.fnGetWinLossTemplate(@sBMonthlyWL, 'en-US')) + N' daily rolling'
				  + dbo.FormatNumber(@sBDailyRolling, 0, 1) + N' month to date rolling' + dbo.FormatNumber(@sBMonthlyRolling, 0, 1) + N';' + CHAR(13);

			 SET @sLoopStart = @sLoopStart + 1;

		  END;

		  -- Special handle for 晨麗撲克王
		  --DECLARE
		  --@sDailyWL   NUMERIC(18, 4) = 0,
		  --@sMonthlyWL NUMERIC(18, 4) = 0;

		  SELECT
			 @sCompCName = 'Solarie Poker',
			 @sDailyWL = scwd.wDailyWL,
			 @sMonthlyWL = scwd.wMonthlyWL
		  FROM #sCompWLData AS scwd
		  WHERE scwd.wCompCode IN ('38');

		  SET @sMessage
			 = @sMessage + @sCompCName + N' Daily' + (dbo.fnGetWinLossTemplate(@sDailyWL, 'en-US')) + N' month to date ' + (dbo.fnGetWinLossTemplate(@sMonthlyWL, 'en-US')) + N';' + CHAR(13);

		  SELECT
			 @sTotDailyWL = SUM(scwd.wDailyWL),
			 @sTotMonthlyWL = SUM(scwd.wMonthlyWL),
			 @sTotDailyRolling = SUM(scwd.wDailyRolling),
			 @sTotMonthlyRolling = SUM(scwd.wMonthlyRolling),
			 @sWinLossRollingRatio = CASE WHEN @sTotMonthlyRolling = 0 THEN 0 ELSE (@sTotMonthlyWL / @sTotMonthlyRolling) * 100 END
		  FROM #sCompWLData AS scwd;

		  SELECT @sRateComparedToLastMonth = CASE WHEN SUM(scwd.wMonthlyRolling) <> 0 THEN ((@sTotMonthlyRolling - SUM(scwd.wMonthlyRolling)) / SUM(scwd.wMonthlyRolling) * 100) ELSE 0 END
		  FROM #sLastCompWLData AS scwd;

		  SET @sMessage
			 = @sMessage + N'Philippines Gaming daily total ' + (dbo.fnGetWinLossTemplate(@sTotDailyWL, 'en-US')) + N' month to date total ' + (dbo.fnGetWinLossTemplate(@sTotMonthlyWL, 'en-US'))
			   + N',daily total rolling' + dbo.FormatNumber(@sTotDailyRolling, 0, 1) + N' month to date total rolling' + dbo.FormatNumber(@sTotMonthlyRolling, 0, 1)
			   + N';(compare with last month has' + dbo.FormatNumber(@sRateComparedToLastMonth, 2, 0) + N'%growth)' + CHAR(13) + N'Philippines Gaming win loss rate is'
			   + dbo.FormatNumber(@sWinLossRollingRatio, 2, 0) + N'%…Accountant ' + @sUpdbyID + CHAR(13) + N'(All above data is settled in CNY)';

	   END;
	   /**************************************************************************************Message en-US*****************************************************************************************/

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

	   IF @sBeginTranCount = 0 AND @@trancount > 0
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

	   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1)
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

    IF OBJECT_ID('#sLastCompWLData', 'U') IS NOT NULL
	   DROP TABLE #sLastCompWLData;

    RETURN 0;


GO
