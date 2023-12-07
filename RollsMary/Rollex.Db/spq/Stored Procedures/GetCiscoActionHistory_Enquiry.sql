CREATE  PROCEDURE [spq].[GetCiscoActionHistory_Enquiry]
/*
	版面：電話記錄查詢
	EXEC [spq].[GetCiscoActionHistory_Enquiry] '','','',NULL,NULL,'','','',1,100
	EXEC [spq].[GetCiscoActionHistory_Enquiry] '','','',NULL,NULL,'3','','',1,100
	EXEC [spq].[GetCiscoActionHistory_Enquiry] '','','','2017-03-01 19:53:50.1292194','2017-03-13 19:53:50.1292194','3','','',1,100
	EXEC [spq].[GetCiscoActionHistory_Enquiry] '1000049257','','',NULL,NULL,'3','CLICK_TO_DIAL','','',1,100
*/
    @pAgentCodeIn VARCHAR(14) ,--戶口
    @pTelExt_In AS VARCHAR(10),
    @pIsSuccess AS VARCHAR(1),
    @pDateFrom AS DATE, --時間段開始 
    @pDateTo AS DATE,  ---時間段結束
	@pTelNo  AS  VARCHAR(50),--電話
	@pType   AS  VARCHAR(50), -- 狀態,wType = 'CLICK_TO_DIAL' <-- Call out(撥出),wType = 'CALLER_DISPLAY' <-- Call in (撥入)
	@pLineGrp AS VARCHAR(14),
    @pSort AS VARCHAR(200),
    @pPageNum AS INT,
    @pPageSize AS INT
WITH RECOMPILE
AS
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

	/*for Demo

	DECLARE @rtnTable TABLE  (	
		wStatus_Datetime	datetime2 ,
		wAgentCodeIn	varchar(14) ,
		wAgentCode	nvarchar(40) ,
		wAgentCode_Display	nvarchar(60) ,
		wAgentCName	nvarchar(30) ,
		wTelNo	varchar(50) ,
		wType	varchar(50) ,
		wDuration	int ,
		wAnswerDt	datetime2 ,
		wTelExt_In	varchar(10) ,
		wTelExt_Out	varchar(10) ,
		wStatusCode	VARCHAR(50) ,
		wIs_Success	varchar(1) ,
		wLang	varchar(50) ,
		wAction_Name	varchar(50) ,
		wRequest_Guid	varchar(200) ,
		wHasIVR	char(1) ,
		wRequest_Data	 NVARCHAR(2000) ,
		record_count	int 
	)
	SELECT * FROM @rtnTable ;RETURN ;
	 */


    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
    SET @pTelExt_In = ISNULL(@pTelExt_In, '');
    SET @pIsSuccess = ISNULL(@pIsSuccess, '');
    SET @pDateFrom = ISNULL(@pDateFrom, CAST('1900-01-01' AS DATE));
    SET @pDateTo = ISNULL(@pDateTo, CAST('1900-01-01' AS DATE));  
	SET @pTelNo = ISNULL(@pTelNo,'');
	SET @pType = ISNULL(@pType,'');
    
    SET @pSort = ISNULL(@pSort, 'DEFAULT');
    SET @pPageSize = ISNULL(@pPageSize, 0);
    SET @pPageNum = ISNULL(@pPageNum, 1);    

    IF @pPageSize <= 0
        SET @pPageSize = 0;

		
	SELECT tr.wKey, 
		tr.wCrtDt,
		tr.wTelNo, 
		tr.wType, 
		tr.wTelExt_In ,
        tr.wTelExt_Out ,
		tr.wHasIVR,
		tr.wAgentCodeIn,
		tr.wDuration	
	INTO #sTelRequest
	FROM dbo.eTelRequest tr		
		WHERE  ( @pTelExt_In = ''
                        OR tr.wTelExt_In = @pTelExt_In )
                AND ( @pDateFrom = '1900-01-01'
                        OR tr.wCrtDt >= @pDateFrom )
                AND ( @pDateTo = '1900-01-01'
                        OR tr.wCrtDt < DATEADD(DAY, 1, @pDateTo))
				AND ( @pAgentCodeIn = ''
                        OR tr.wAgentCodeIn IN (SELECT a.wAgentCodeIn FROM dbo.mAgent a WHERE a.wAgentCodeIn=@pAgentCodeIn OR a.wUpLvlAgentCodeIn=@pAgentCodeIn))
				AND (@pTelNo = '' OR  tr.wTelNo like '%'+ @pTelNo + '%')
				AND (@pType = '' OR tr.wType = @pType)	 
	
	-- 1200 - 已接通客戶
	;With cteStartCall AS (
		SELECT *
			FROM 
				(SELECT wKey, wUpdDt AS wAnswerCallDateTime, ROW_NUMBER() OVER (PARTITION BY wKey ORDER BY wUpdDt) RN FROM ePushData
					WHERE wStatusCode='1200' AND wKey In (SELECT wKey FROM #sTelRequest)) cp 
			WHERE RN =1
	)
	-- 0005	戶主認証密碼修改成功
	-- 0007	戶主認証密碼核對成功
	-- 0015	更改認証密碼 - 更改成功
	,cteSuccessCase AS (
		SELECT wKey, 'Y' AS wIsSuccess FROM ePushData
			WHERE wStatusCode IN ('0005','0007','0015') AND wKey In (SELECT wKey FROM #sTelRequest)
			GROUP BY wKey HAVING COUNT(*)>1
	)
	,cteData AS (
		SELECT tr.wCrtDt AS wStatus_Datetime, --時間
					a.wAgentCodeIn,        --戶口
					a.wAgentCode,
					a.wAgentCode_Display,
					a.wCName AS wAgentCName, 
					tr.wTelNo , --電話
					tr.wType, --狀態,wType = 'CLICK_TO_DIAL' <-- Call out(撥出),wType = 'CALLER_DISPLAY' <-- Call in (撥入)
					tr.wDuration,
					sc.wAnswerCallDateTime AS wAnswerDt,  --接聽時間
					tr.wTelExt_In ,
					tr.wTelExt_Out ,
					CAST('' AS VARCHAR(50)) AS wStatusCode ,
					(CASE WHEN success.wkey IS NOT NULL THEN 'Y' ELSE 'N' END) wIs_Success,
					a.wLang1 AS wLang,
					'' AS wAction_Name,
					tr.wKey AS wRequest_Guid,
					tr.wHasIVR,
					CAST('' AS NVARCHAR(2000)) AS wRequest_Data
			FROM #sTelRequest tr
				INNER JOIN dbo.mAgent a ON a.wAgentCodeIn = tr.wAgentCodeIn
				--LEFT JOIN dbo.mLookUpLang lul ON lul.wType = 'CISCO_STATUS' AND lul.wCode = pd.wStatusCode
				LEFT JOIN cteStartCall AS sc ON sc.wKey = tr.wKey
				LEFT JOIN cteSuccessCase AS success ON success.wKey = tr.wKey
			WHERE (@pIsSuccess = '' OR ISNULL(success.wIsSuccess,'') = @pIsSuccess) 
					AND (@pLineGrp  = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp) --20170511 R#30577 加上wLineGrp處理
		)
	,cteCnt AS ( 
		SELECT   COUNT(*) AS record_count
			FROM     cteData cd
	)
	SELECT  *
		FROM    cteData cd,
			    cteCnt cc
		ORDER BY cd.wStatus_Datetime DESC
			    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS	

	FETCH NEXT @pPageSize ROWS ONLY;


	IF OBJECT_ID('tempdb..#sTelRequest') IS NOT NULL 
			DROP TABLE #sTelRequest	
	
    RETURN 0;