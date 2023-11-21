SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCiscoActionHistory_Enquiry]
    /*
	版面：電話記錄查詢
	EXEC [spq].[GetCiscoActionHistory_Enquiry] '','','','2019-03-01 19:53:50.1292194','2021-03-13 19:53:50.1292194','','','','','',1,1000
	EXEC [spq].[GetCiscoActionHistory_Enquiry] '','','',NULL,NULL,'3','','','','',1,100
	EXEC [spq].[GetCiscoActionHistory_Enquiry] '','','','2017-03-01 19:53:50.1292194','2017-03-13 19:53:50.1292194','3','','',1,100,20,1
	EXEC [spq].[GetCiscoActionHistory_Enquiry] '1000049257','','',NULL,NULL,'3','CLICK_TO_DIAL','','','',1,100

	-- UAT EXEC , added on 05/02/2021
	EXEC [spq].[GetCiscoActionHistory_Enquiry] '','8537101','','2021-01-10 19:53:50.1292194','2021-02-09 19:53:50.1292194','','','','','',1,1000
	EXEC [spq].[GetCiscoActionHistory_Enquiry] '','','','2019-10-10 19:53:50.1292194','2020-02-17 19:53:50.1292194','','','','','',1,1000
	EXEC [spq].[GetCiscoActionHistory_Enquiry] '1000010317','','','2019-10-10 19:53:50.1292194','2020-02-17 19:53:50.1292194','','','','','',1,1000

	remarks:
	OP# 42126 
	IVR 認證時間
	舊LOGIC SHOW SUCCESS 認證時間 ONLY
	PITPAD SHOW SUCCESS/FAIL  認證時間

*/
    @pAgentCodeIn VARCHAR(14), --戶口
    @pTelExt_In AS VARCHAR(10),
    @pIsSuccess AS VARCHAR(1),
    @pDateFrom AS DATE,        --時間段開始
    @pDateTo AS DATE,          ---時間段結束
    @pTelNo AS VARCHAR(50),    --電話
    @pType AS VARCHAR(50),     -- 狀態,wType = 'CLICK_TO_DIAL' <-- Call out(撥出),wType = 'CALLER_DISPLAY' <-- Call in (撥入)
    @pGuid AS VARCHAR(200),
    @pLineGrp AS VARCHAR(14),
    @pSort AS VARCHAR(200),
    @pPageNum AS INT,
    @pPageSize AS INT
WITH RECOMPILE
AS
SET NOCOUNT ON;
SET XACT_ABORT ON;

--For dbml
/*
	DECLARE @sTemp TABLE(
		wStatus_Datetime Datetime,
		wAgentCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(20),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName NVARCHAR(30),
		wTelNo VARCHAR(50),
		wDevice VARCHAR(50),
		wType VARCHAR(50),
		wDuration INT,
		wAnswerDt Datetime,
		wTelExt_In VARCHAR(10),
		wTelExt_Out VARCHAR(10),
		wStatusCode VARCHAR(50),
		wIs_Success VARCHAR(1),
		wLang VARCHAR(50),
		wAction_Name NVARCHAR(50),
		wRequest_Guid VARCHAR(200),
		wHasIVR Char(1),
		wRequest_Data NVARCHAR(2000),
		wVerificationDT DATETIME2(7), -- null
		record_count INT
	)
	SELECT * FROM @sTemp


	RETURN;
*/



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
	SET @sDateTime = @pDateFrom;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime, -- varchar(20)
						@pUseArch = @sUseArcheTelRequest OUTPUT;

	;WITH cteAllTelRequest	AS (
		SELECT 
		RowID,
		wKey,
		wCrtDt,
		wTelNo,
		wTelExt_In,
		wTelExt_Out,
		wHasIVR,
		wAgentCodeIn,
		wDuration,
		wType
		FROM dbo.eTelRequest AS etr WITH (NOLOCK)
		UNION ALL
		SELECT 
		RowID,
		wKey,
		wCrtDt,
		wTelNo,
		wTelExt_In,
		wTelExt_Out,
		wHasIVR,
		wAgentCodeIn,
		wDuration,
		wType
		FROM arch.vwTelRequest AS vtr WITH (NOLOCK)
		WHERE @sUseArcheTelRequest = 'Y'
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
	CASE
		WHEN tr.wType = 'IVR_PARTIAL' THEN
			0
		ELSE
			tr.wDuration
	END AS wDuration,
	CASE
		WHEN tr.wType IN ('CLICK_TO_DIAL','CALLER_DISPLAY') THEN
			'TEL'
		WHEN tr.wType = 'IVR_PARTIAL'
			AND ISNULL(tr.wTelNo, '') = '' THEN
			'IPAD3BO'
		ELSE
			'SUN'
	END AS wDevice
	INTO #sTelRequest
	FROM cteAllTelRequest tr
	WHERE 
	(
		@pTelExt_In = ''
		OR tr.wTelExt_In = @pTelExt_In
	)
	AND
	(
		@pDateFrom = '1900-01-01'
		OR tr.wCrtDt >= @pDateFrom
	)
	AND
	(
		@pDateTo = '1900-01-01'
		OR tr.wCrtDt < DATEADD(DAY, 1, @pDateTo)
	)
	AND
	(
		@pAgentCodeIn = ''
		OR tr.wAgentCodeIn IN
			(
				SELECT a.wAgentCodeIn
				FROM dbo.mAgent a
				WHERE a.wAgentCodeIn = @pAgentCodeIn
					OR a.wUpLvlAgentCodeIn = @pAgentCodeIn
			)
	)
	AND
	(
		@pTelNo = ''
		OR tr.wTelNo LIKE '%' + @pTelNo + '%'
	)
	AND
	(
		@pType = ''
		OR tr.wType = @pType
	)
	AND
	(
		@pGuid = ''
		OR tr.wKey = @pGuid
	);


-- 1200 - 已接通客戶    
-- 0005	戶主認証密碼修改成功
-- 0007	戶主認証密碼核對成功
-- 0015	更改認証密碼 - 更改成功

	;WITH cteAllPushData AS (
		SELECT epd.wStatusCode,
			   epd.wUpdDt,
			   epd.wKey
		FROM dbo.ePushData AS epd
		UNION ALL
		SELECT vpd.wStatusCode,
			   vpd.wUpdDt,
			   vpd.wKey
		FROM arch.vwPushData AS vpd
	),
    cteStartCall AS (
		SELECT * 
		FROM
		(
			SELECT 
			ad.wKey,
			ad.wUpdDt AS wAnswerCallDateTime,
			ROW_NUMBER() OVER (PARTITION BY ad.wKey ORDER BY ad.wUpdDt) RN
			FROM cteAllPushData ad
				INNER JOIN #sTelRequest tr
					ON ad.wKey = tr.wKey
			WHERE ad.wStatusCode = '1200'
		) cp
		WHERE RN = 1
	),
    cteLastSuccess AS (
	SELECT ad.wKey,
           MAX(ad.wUpdDt) AS wUpdDt
    FROM cteAllPushData ad
        INNER JOIN #sTelRequest tr
            ON ad.wKey = tr.wKey
               AND tr.wDevice = 'TEL'
    WHERE ad.wStatusCode = '0007'
    GROUP BY ad.wKey
	),
    cteLastFail AS (
		SELECT 
		ad.wKey,
		MAX(ad.wUpdDt) AS wUpdDt
		FROM cteAllPushData ad
			INNER JOIN #sTelRequest tr
				ON ad.wKey = tr.wKey
				   AND tr.wDevice = 'TEL'
		WHERE ad.wStatusCode = '0006'
		GROUP BY ad.wKey
	),
    cteIsSuccessAuth AS (
		SELECT 
		tr.wKey,
        ISNULL(   CASE
                        WHEN tr.wHasIVR = 'N' THEN
                            ''
                        ELSE
                    (CASE
                        WHEN ISNULL(ls.wUpdDt, '') = ''
                            OR lf.wUpdDt > ls.wUpdDt THEN
                            'N'
                        ELSE
                            'Y'
                    END
                    )
                    END,
                    ''
                ) AS wIs_Success,
		CASE
            WHEN ISNULL(ls.wUpdDt, '') = '' OR lf.wUpdDt > ls.wUpdDt THEN
                NULL -- show succuss time only
            ELSE
                ls.wUpdDt
        END AS wVerificationDT -- added on 05/02/2021
		FROM #sTelRequest tr
        LEFT JOIN cteLastSuccess AS ls
            ON ls.wKey = tr.wKey
               AND tr.wDevice = 'TEL'
        LEFT JOIN cteLastFail AS lf
            ON lf.wKey = tr.wKey
               AND tr.wDevice = 'TEL'
		WHERE tr.wDevice = 'TEL'
	),
	cteAppsSuccess	AS (
		SELECT DISTINCT
		tr.wKey,
        tr.wDevice,
        'Y' AS wIs_Success,
		-- added on 05/02/2021
		eaatd.wStartDateTime AS wVerificationDT
    FROM #sTelRequest tr
    INNER JOIN dbo.eApiAuthTran eaat
        ON tr.wKey = eaat.wReferGuid
            AND tr.wDevice = eaat.wType
    INNER JOIN dbo.eApiAuthTranDtl eaatd
        ON eaat.RowID = eaatd.wRefRowID
            AND eaatd.wProcessID = 'RESPONSE_CHECKING_PASS'
	),
	cteApiAuthTran AS (
		SELECT 
		ROW_NUMBER() OVER (PARTITION BY eaat.RowID ORDER BY eaatd.wStartDateTime DESC) AS RowNum,
		eaat.wCurDateTime,
		eaat.wAgentCodeIn,
		eaat.wType,
		eaat.wProcessType,
		eaatd.wProcessID,
		eaat.wReferGuid,
		eaatd.wStartDateTime
		FROM dbo.eApiAuthTran eaat 
		INNER JOIN dbo.eApiAuthTranDtl AS eaatd 
			ON eaat.RowID = eaatd.wRefRowID
		WHERE 
		eaat.wType = 'PITPAD' 
		AND (eaatd.wProcessID IN ('RESPONSE_CHECKING_PASS', 'RESPONSE_FAIL','RESPONSE_FAIL_IVR') OR eaatd.wProcessID = 'RESPONSE_ERROR' AND eaatd.wQueryStr <> N'序號已成功')
		AND
		(
			@pDateFrom = '1900-01-01'
			OR eaat.wCurDateTime >= @pDateFrom
		)
		AND
		(
			@pDateTo = '1900-01-01'
			OR eaat.wCurDateTime < DATEADD(DAY, 1, @pDateTo)
		)
		AND
        (
		@pAgentCodeIn = ''
		OR eaat.wAgentCodeIn IN
			(
				SELECT a.wAgentCodeIn
				FROM dbo.mAgent a
				WHERE a.wAgentCodeIn = @pAgentCodeIn
					OR a.wUpLvlAgentCodeIn = @pAgentCodeIn
			)
		)
		AND
        (
		@pGuid = ''
		OR eaat.wReferGuid = @pGuid
		)
	),
    cteData AS (
		SELECT 
		tr.wCrtDt AS wStatus_Datetime,       --時間
		a.wAgentCodeIn,                      --戶口
		a.wAgentCode,
		a.wAgentCode_Display,
		a.wCName AS wAgentCName,
		tr.wTelNo,                           --電話
		tr.wDevice,                          --TEL IPAD3BO APPS
		tr.wType,                            --狀態,wType = 'CLICK_TO_DIAL' <-- Call out(撥出),wType = 'CALLER_DISPLAY' <-- Call in (撥入)
		tr.wDuration,
		sc.wAnswerCallDateTime AS wAnswerDt, --接聽時間
		tr.wTelExt_In,
		tr.wTelExt_Out,
		CAST('' AS VARCHAR(50)) AS wStatusCode,
		--(CASE WHEN success.wKey IS NOT NULL THEN 'Y' ELSE 'N' END) wIs_Success,
		ISNULL(isa.wIs_Success, ISNULL(ass.wIs_Success,'N')) AS wIs_Success,
		a.wLang1 AS wLang,
		'' AS wAction_Name,
		tr.wKey AS wRequest_Guid,
		CASE
			WHEN ISNULL(ass.wIs_Success, 'N') = 'Y' THEN
				'Y'
			ELSE
				tr.wHasIVR
		END AS wHasIVR,
		ISNULL(isa.wVerificationDT, ass.wVerificationDT) AS wVerificationDT, -- added on 05/02/2021
		CAST('' AS NVARCHAR(2000)) AS wRequest_Data
		FROM #sTelRequest tr
		INNER JOIN dbo.mAgent a
			ON a.wAgentCodeIn = tr.wAgentCodeIn
		LEFT JOIN cteStartCall AS sc
			ON sc.wKey = tr.wKey
		LEFT JOIN cteIsSuccessAuth AS isa
			ON isa.wKey = tr.wKey
				AND tr.wDevice = 'TEL'
		LEFT JOIN cteAppsSuccess AS ass
			ON ass.wKey = tr.wKey
				AND ass.wDevice = tr.wDevice
		WHERE (
				  @pIsSuccess = ''
				  OR isa.wIs_Success = @pIsSuccess
			  )
			  AND
			  (
				  @pLineGrp = ''
				  OR a.wLineGrp = @pLineGrp
				  OR a.wViewGrp = @pLineGrp
			  ) --20170511 R#30577 加上wLineGrp處理
		-- add PITPAD IVR Data
		UNION ALL
		SELECT 
		eaat.wCurDateTime AS  wStatus_Datetime,
		a.wAgentCodeIn,
		a.wAgentCode,
		a.wAgentCode_Display,
		a.wCName AS wAgentCName,
		'' AS wTelNo,
		eaat.wType AS wDevice,
		eaat.wProcessType AS wType,
		0 AS wDuration,
		NULL AS wAnswerDt,
		'' AS wTelExt_In,
		'' AS wTelExt_Out,
		CAST('' AS VARCHAR(50)) AS wStatusCode,
		CASE	WHEN eaat.wProcessID = 'RESPONSE_CHECKING_PASS' THEN 
				'Y'
				ELSE
				'N'
		END AS wIs_Success,
		a.wLang1 AS wLang,
		'' AS wAction_Name,
		eaat.wReferGuid AS wRequest_Guid,
		'Y' AS wHasIVR,
		eaat.wStartDateTime AS wVerificationDT,
		CAST('' AS NVARCHAR(2000)) AS wRequest_Data
		FROM cteApiAuthTran eaat
		INNER JOIN dbo.mAgent a
			ON a.wAgentCodeIn = eaat.wAgentCodeIn
		WHERE 
		eaat.RowNum = 1
		AND
		(
			@pIsSuccess = '' -- 跟舊FLOW, SEARCH ALL 先出
		)
		AND
		(
			@pLineGrp = ''
			OR a.wLineGrp = @pLineGrp
			OR a.wViewGrp = @pLineGrp
		)
		AND
		(@pTelExt_In = '') -- EMPTY PARAM 先出
		AND
		(@pTelNo = '') -- EMPTY PARAM 先出
		AND 
        ( @pType = '' ) -- EMPTY PARAM 先出
     ),
    cteCnt	AS (
		SELECT 
		COUNT(*) AS record_count
		FROM cteData cd
	)
	SELECT 
	cd.wStatus_Datetime,
    cd.wAgentCodeIn,
    cd.wAgentCode,
    cd.wAgentCode_Display,
    cd.wAgentCName,
    cd.wTelNo,
    cd.wDevice,
    cd.wType,
    cd.wDuration,
    cd.wAnswerDt,
    cd.wTelExt_In,
    cd.wTelExt_Out,
    cd.wStatusCode,
    cd.wIs_Success,
    cd.wLang,
    cd.wAction_Name,
    cd.wRequest_Guid,
    cd.wHasIVR,
    cd.wRequest_Data,
	cd.wVerificationDT, -- added on 05/02/2021
    cc.record_count
	FROM cteData cd, cteCnt cc
	ORDER BY cd.wStatus_Datetime DESC 
	OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY;


IF OBJECT_ID('tempdb..#sTelRequest') IS NOT NULL
    DROP TABLE #sTelRequest;

RETURN 0;










GO
