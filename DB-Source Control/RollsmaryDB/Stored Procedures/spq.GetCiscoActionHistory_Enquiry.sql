SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCiscoActionHistory_Enquiry]
    /*
	版面：電話記錄查詢
	EXEC [spq].[GetCiscoActionHistory_Enquiry] '','','',NULL,NULL,'','','','',1,100
	EXEC [spq].[GetCiscoActionHistory_Enquiry] '','','',NULL,NULL,'3','','',1,100,1,20
	EXEC [spq].[GetCiscoActionHistory_Enquiry] '','','','2017-03-01 19:53:50.1292194','2017-03-13 19:53:50.1292194','3','','',1,100,20,1
	EXEC [spq].[GetCiscoActionHistory_Enquiry] '1000049257','','',NULL,NULL,'3','CLICK_TO_DIAL','',1,100, 1, 20
*/
    @pAgentCodeIn  VARCHAR(14), --戶口
    @pTelExt_In AS VARCHAR(10),
    @pIsSuccess AS VARCHAR(1),
    @pDateFrom AS  DATE,		  --時間段開始
    @pDateTo AS    DATE,		  ---時間段結束
	--@pCompNo AS INT,
    @pTelNo AS	    VARCHAR(50), --電話
    @pType AS	    VARCHAR(50), -- 狀態,wType = 'CLICK_TO_DIAL' <-- Call out(撥出),wType = 'CALLER_DISPLAY' <-- Call in (撥入)
    @pGuid AS	    VARCHAR(200),
    @pLineGrp AS   VARCHAR(14),
    @pSort AS	    VARCHAR(200),
    @pPageNum AS   INT,
    @pPageSize AS  INT
WITH RECOMPILE
AS
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    --For dbml

	--DECLARE @sTemp TABLE(
	--	wStatus_Datetime Datetime,
	--	wAgentCodeIn VARCHAR(14),
	--	wAgentCode NVARCHAR(20),
	--	wAgentCode_Display NVARCHAR(30),
	--	wAgentCName NVARCHAR(30),
	--	wTelNo VARCHAR(50),
	--	wType VARCHAR(50),
	--	wDuration INT,
	--	wAnswerDt Datetime,
	--	wTelExt_In VARCHAR(10),
	--	wTelExt_Out VARCHAR(10),
	--	wStatusCode VARCHAR(50),
	--	wIs_Success VARCHAR(1),
	--	wLang VARCHAR(50),
	--	wAction_Name NVARCHAR(50),
	--	wRequest_Guid VARCHAR(200),
	--	wHasIVR Char(1),
	--	wRequest_Data NVARCHAR(2000),
	--	record_count INT
	--)
	--SELECT * FROM @sTemp


	--RETURN;



    IF @@trancount = 0
	   SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
    SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
    SET @pTelExt_In = ISNULL(@pTelExt_In, '');
    SET @pIsSuccess = ISNULL(@pIsSuccess, '');
    SET @pDateFrom = ISNULL(@pDateFrom, CAST('1900-01-01' AS DATE));
    SET @pDateTo = ISNULL(@pDateTo, CAST('1900-01-01' AS DATE));
    SET @pTelNo = ISNULL(@pTelNo, '');
    SET @pType = ISNULL(@pType, '');

    SET @pSort = ISNULL(@pSort, 'DEFAULT');
    SET @pPageSize = ISNULL(@pPageSize, 0);
    SET @pPageNum = ISNULL(@pPageNum, 1);

    IF @pPageSize <= 0
	   SET @pPageSize = 0;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDateFrom)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheTelRequest VARCHAR(1);

	SET @sTable = 'eTelRequest';
	SET @sDateTime = @pDateFrom ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheTelRequest OUTPUT; 

	;WITH cteAllTelRequest AS (
		SELECT RowID, wKey, wCrtDt, wTelNo, wTelExt_In, wTelExt_Out, wHasIVR, wAgentCodeIn, wDuration, wType FROM dbo.eTelRequest AS etr WITH (nolock)
		UNION ALL
		SELECT RowID, wKey, wCrtDt, wTelNo, wTelExt_In, wTelExt_Out, wHasIVR, wAgentCodeIn, wDuration, wType FROM arch.vwTelRequest AS vtr WITH (nolock) WHERE @sUseArcheTelRequest = 'Y'
	)
    SELECT
	   tr.wKey,
	   tr.wCrtDt,
	   tr.wTelNo,
	   tr.wType,
	   tr.wTelExt_In,
	   tr.wTelExt_Out,
	   tr.wHasIVR,
	   tr.wAgentCodeIn,
	   tr.wDuration
    INTO #sTelRequest
    FROM cteAllTelRequest tr
    WHERE (   @pTelExt_In = ''
		    OR tr.wTelExt_In = @pTelExt_In
		)
		AND (   @pDateFrom = '1900-01-01'
			   OR tr.wCrtDt >= @pDateFrom
		    )
		AND (   @pDateTo = '1900-01-01'
			   OR tr.wCrtDt < DATEADD(DAY, 1, @pDateTo)
		    )
		AND (   @pAgentCodeIn = ''
			   OR tr.wAgentCodeIn IN (SELECT a.wAgentCodeIn FROM dbo.mAgent a WHERE a.wAgentCodeIn = @pAgentCodeIn OR a.wUpLvlAgentCodeIn = @pAgentCodeIn)
		    )
		AND (   @pTelNo = ''
			   OR tr.wTelNo LIKE '%' + @pTelNo + '%'
		    )
		AND (   @pType = ''
			   OR tr.wType = @pType
		    )
		AND (   @pGuid = ''
			   OR tr.wKey = @pGuid
		    )

    -- 1200 - 已接通客戶
    ;
    WITH cteAllPushData AS (
	   SELECT epd.wStatusCode, epd.wUpdDt, epd.wKey FROM dbo.ePushData AS epd
	   UNION ALL
	   SELECT vpd.wStatusCode, vpd.wUpdDt, vpd.wKey FROM arch.vwPushData AS vpd
    ),
    cteStartCall AS
    (
	   SELECT *
	   FROM
	   (	  SELECT
			 wKey,
			 wUpdDt AS wAnswerCallDateTime,
			 ROW_NUMBER() OVER (PARTITION BY wKey ORDER BY wUpdDt) RN
		  FROM cteAllPushData
		  WHERE wStatusCode = '1200'
			   AND wKey IN (SELECT wKey FROM #sTelRequest)
	   ) cp
	   WHERE RN = 1
    )    ,
	    -- 0005	戶主認証密碼修改成功
	    -- 0007	戶主認証密碼核對成功
	    -- 0015	更改認証密碼 - 更改成功
	    cteSuccessCase AS
    (
	   SELECT
		  wKey,
		  'Y' AS wIsSuccess
	   FROM cteAllPushData
	   WHERE wStatusCode IN ('0005', '0007', '0015')
		    AND wKey IN (SELECT wKey FROM #sTelRequest)
	   GROUP BY wKey
	   HAVING COUNT(*) > 1
    ),
    cteLastSuccess AS 
    (
	   SELECT
		  wKey,
		  MAX(wUpdDt) AS wUpdDt
	   FROM cteAllPushData
	   WHERE wStatusCode = '0007'
		    AND wKey IN (SELECT wKey FROM #sTelRequest)
	   GROUP BY wKey
    ),
    cteLastFail AS (
	   SELECT
		  wKey,
		  MAX(wUpdDt) AS wUpdDt
	   FROM cteAllPushData
	   WHERE wStatusCode = '0006'
		    AND wKey IN (SELECT wKey FROM #sTelRequest)
	   GROUP BY wKey
    ),
    cteIsSuccessAuth AS (
	   SELECT
		  tr.wKey,
		  ISNULL(CASE WHEN tr.wHasIVR = 'N' THEN '' ELSE (CASE WHEN ISNULL(ls.wUpdDt, '') = '' OR lf.wUpdDt > ls.wUpdDt THEN 'N' ELSE 'Y' END) END, '') AS wIs_Success
	   FROM #sTelRequest tr
	   LEFT JOIN cteLastSuccess AS ls ON ls.wKey = tr.wKey
	   LEFT JOIN cteLastFail AS lf ON lf.wKey = tr.wKey
    ),
	    cteData AS
    (
	   SELECT
		  tr.wCrtDt AS wStatus_Datetime,	    --時間
		  a.wAgentCodeIn,				    --戶口
		  a.wAgentCode,
		  a.wAgentCode_Display,
		  a.wCName AS wAgentCName,
		  tr.wTelNo,					    --電話
		  tr.wType,					    --狀態,wType = 'CLICK_TO_DIAL' <-- Call out(撥出),wType = 'CALLER_DISPLAY' <-- Call in (撥入)
		  tr.wDuration,
		  sc.wAnswerCallDateTime AS wAnswerDt, --接聽時間
		  tr.wTelExt_In,
		  tr.wTelExt_Out,
		  CAST('' AS VARCHAR(50)) AS wStatusCode,
		  --(CASE WHEN success.wKey IS NOT NULL THEN 'Y' ELSE 'N' END) wIs_Success,
		  isa.wIs_Success AS wIs_Success,
		  a.wLang1 AS wLang,
		  '' AS wAction_Name,
		  tr.wKey AS wRequest_Guid,
		  tr.wHasIVR,
		  CAST('' AS NVARCHAR(2000)) AS wRequest_Data
	   FROM #sTelRequest tr
	   INNER JOIN dbo.mAgent a ON a.wAgentCodeIn = tr.wAgentCodeIn
	   --LEFT JOIN dbo.mLookUpLang lul ON lul.wType = 'CISCO_STATUS' AND lul.wCode = pd.wStatusCode
	   LEFT JOIN cteStartCall AS sc ON sc.wKey = tr.wKey
	   --LEFT JOIN cteSuccessCase AS success ON success.wKey = tr.wKey
	   --LEFT JOIN cteLastSuccess AS ls ON ls.wKey = tr.wKey
	   --LEFT JOIN cteLastFail AS lf ON lf.wKey = tr.wKey
	   LEFT JOIN cteIsSuccessAuth AS isa ON isa.wKey = tr.wKey
	   WHERE (   @pIsSuccess = ''
			   OR isa.wIs_Success = @pIsSuccess
		    )
		    AND (	  @pLineGrp = ''
				  OR a.wLineGrp = @pLineGrp
				  OR a.wViewGrp = @pLineGrp
			   ) --20170511 R#30577 加上wLineGrp處理
    ),
	    cteCnt AS
    (
	   SELECT COUNT(*) AS record_count FROM cteData cd
    )
    SELECT *
    FROM cteData cd,
	    cteCnt cc
    ORDER BY cd.wStatus_Datetime DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY;


    IF OBJECT_ID('tempdb..#sTelRequest') IS NOT NULL
	   DROP TABLE #sTelRequest;

    RETURN 0;










GO
