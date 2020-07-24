SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[SUN_GetAgent]
(
	/*
		版面：當Rollsmary 新增/修改/刪除 某一個戶口/戶口資料時, 會直接經下面API射data去一熊後台
		Remark:新版太陽城apps 將取代現有的API - https://sunapps.suncity-group.com/account.php?r=CustomerData/CustomerInformation ;
			   將以Rollsmary主動傳數據, 使一熊能實時取得戶口數據

		EXEC [apiGet].[SUN_GetAgent] '',N'001組 1',null
		EXEC [apiGet].[SUN_GetAgent] '',N'AA1',null
		EXEC [apiGet].[SUN_GetAgent] '1000049476',N'',null
		EXEC [apiGet].[SUN_GetAgent] '',N'','2016/01/01'
	*/

	@pAgentCodeIn	  VARCHAR(14)='',
	@pAgentCode		  NVARCHAR(20)='',
	@pStartDatetime		  DATETIME2 = NULL			-- Check Update date
)
AS
BEGIN
	-- Get Agent List
	SELECT a.wAgentCodeIn, a.wType, a.wAgentCode_Old, a.wAgentCode,
			   a.wCName, a.wEName, a.wSex, a.wAccountType, a.wNationality,
			   a.wBirthDate, a.wIDNo, a.wIDType, a.wWrittenLang
	INTO #sAgentList
	FROM dbo.mAgent a
	WHERE a.wStatus = 'A'
			AND	(a.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')
			AND (((a.wAgentCode = @pAgentCode
					OR a.wAgentCode_Old = @pAgentCode
					OR a.wAgentCode_Src = @pAgentCode) AND a.wType = 'AGENT')
				  OR ISNULL(@pAgentCode, '') = ''
				)		
			AND (wUpdDt >= @pStartDatetime OR @pStartDatetime IS NULL)			

	-- Get Relate Tel Info
	;WITH cteUstView AS 
	(
		 SELECT eust.wAgentCodeIn, 
			(SELECT  t.wDialCode + ',' 
				FROM 
					(SELECT DISTINCT e.wDialCode FROM dbo.eUsrSMSTel e 
						WHERE e.wSMSGrp IN ('TEL_GRP_OTHERS','TEL_GRP_TEL')
						AND e.wAgentCodeIn = eust.wAgentCodeIn) AS t FOR XML PATH('') 
			) AS  wDialCode,
			(SELECT  t.wTel  + ',' 
				FROM 
					(SELECT DISTINCT e.wTel FROM dbo.eUsrSMSTel e 
						WHERE e.wSMSGrp IN ('TEL_GRP_OTHERS','TEL_GRP_TEL')
						AND e.wAgentCodeIn = eust.wAgentCodeIn) AS t FOR XML PATH('')
			) AS  wTel
		FROM dbo.eUsrSMSTel eust
		INNER JOIN #sAgentList a on a.wAgentCodeIn=eust.wAgentCodeIn
		WHERE eust.wSMSGrp IN ('TEL_GRP_OTHERS','TEL_GRP_TEL')
		GROUP BY eust.wAgentCodeIn
	)
	SELECT a.wAgentCodeIn, a.wType, a.wAgentCode_Old, a.wAgentCode,
	       a.wCName, a.wEName, a.wSex, a.wAccountType, a.wNationality,
		   a.wBirthDate, a.wIDNo, a.wIDType,ust.wTel, ust.wDialCode, a.wWrittenLang --a.wTel
	FROM #sAgentList a
		LEFT JOIN cteUstView AS ust ON a.wAgentCodeIn = ust.wAgentCodeIn	
	ORDER BY wAgentCode;	 

exitsp:	
IF object_id('tempdb..#sAgentList') IS NOT NULL
	DROP TABLE #sAgentList	 

END
GO
