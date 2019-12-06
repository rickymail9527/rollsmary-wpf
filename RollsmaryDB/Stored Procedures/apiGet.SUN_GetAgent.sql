SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgent]
(
	/*
		版面：當Rollsmary 新增/修改/刪除 某一個戶口/戶口資料時, 會直接經下面API射data去一熊後台
		Remark:新版太陽城apps 將取代現有的API - https://sunapps.suncity-group.com/account.php?r=CustomerData/CustomerInformation ;
			   將以Rollsmary主動傳數據, 使一熊能實時取得戶口數據

		EXEC [apiGet].[SUN_GetAgent] '',N'001組 1',null
		EXEC [apiGet].[SUN_GetAgent] '',N'AA1',null
		EXEC [apiGet].[SUN_GetAgent] '1000010180',N'',null
		EXEC [apiGet].[SUN_GetAgent] '',N'','2016/01/01'
	*/

	@pAgentCodeIn	  VARCHAR(14)='',
	@pAgentCode		  NVARCHAR(20)='',
	@pStartDatetime		  DATETIME2 = NULL			-- Check Update date
)
AS
--DECLARE @pAgentCodeIn	  VARCHAR(14)='1000049270',
--	@pAgentCode		  NVARCHAR(20)='',
--	@pStartDatetime		  DATETIME2 = NULL			-- Check Update date
BEGIN
    DECLARE @sRtn TABLE (
	   wAgentCodeIn   VARCHAR(14),
	   wType		    VARCHAR(50),
	   wAgentCode_Old NVARCHAR(20),
	   wAgentCode	    NVARCHAR(20),
	   wCName	    NVARCHAR(50),
	   wEName	    NVARCHAR(40),
	   wSex		    CHAR(1),
	   wAccountType   VARCHAR(10),
	   wNationality   VARCHAR(3),
	   wBirthDate	    DATE,
	   wIDNo		    VARCHAR(50),
	   wIDType	    VARCHAR(50),
	   wTel		    NVARCHAR(MAX),
	   wDialCode	    NVARCHAR(MAX),
	   wSunBinding	VARCHAR(1000),
	   wWrittenLang   VARCHAR(50),
	   wStatus	    CHAR(1),
	   wMemberCardNo VARCHAR(50),
	   wCompNo int, 
	   wCompCName NVARCHAR(30), 
	   wLocation VARCHAR(50),
	   wAgentTiers VARCHAR(10),
	   wAccountTypeName NVARCHAR(50),
	   wAccountSubTypeName NVARCHAR(50),
	   wHighlyValued CHAR(1),
	   wCardNo nvarchar(50),
	   wIsActivatePoker CHAR(1)
    );

    --SELECT * FROM @sRtn AS sr; RETURN;

	--
	CREATE TABLE #TmpSyncSunAppTel(
		wRowID INT IDENTITY(1,1),
		wAgentCodeIn VARCHAR(14),
		wTel VARCHAR(500)
	)  
	CREATE NONCLUSTERED INDEX PI_Temp ON #TmpSyncSunAppTel (wAgentCodeIn, wTel)

	CREATE TABLE #sTmpSyncBindingTel  (
		wRowID INT IDENTITY(1,1),
		wRefRowID INT DEFAULT 0,
		wItem NVARCHAR(100),
		wDailCode INT DEFAULT 0,
		wTel VARCHAR(200),
	)
	--

	--DECLARE @sTmpTelDialCode VARCHAR(500), @sTmpTel VARCHAR(500), @sTmpBindingSunAppTel NVARCHAR(300)
	--DECLARE @cuTmpSunAppTel_RID INT, @cuTmpSunAppTel_Tel VARCHAR(500)
	--SET @sTmpTelDialCode = ''
	--SET @sTmpTel = ''
	--SET @sTmpBindingSunAppTel = ISNULL((SELECT wBindingSunAppTel FROM mAgentExt WHERE wBindingSunAppTel != '' AND wAgentCodeIn = @pAgentCodeIn AND wBindingSunAppTel LIKE '%[^a-zA-z]%'), '')
	--IF @sTmpBindingSunAppTel != '' BEGIN
		
	--	INSERT INTO #TmpSyncSunAppTel (wAgentCodeIn, wTel)
	--	VALUES(@pAgentCodeIn, @sTmpBindingSunAppTel)
							
	--	INSERT INTO #sTmpSyncBindingTel (wRefRowID, wItem)
	--	SELECT a.wRowID, a.wTel 
	--		FROM #TmpSyncSunAppTel a 
	--		WHERE a.wTel Not LIKE '%,%' 

	--	-- loop and records containing comma							
	--	DECLARE curAgent CURSOR FOR 
	--		SELECT a.wRowID, a.wTel 
	--		FROM #TmpSyncSunAppTel a 
	--		WHERE a.wTel LIKE '%,%' 
	--		ORDER BY a.wRowID
	--	OPEN curAgent
	--	FETCH NEXT FROM curAgent 
	--	INTO @cuTmpSunAppTel_RID, @cuTmpSunAppTel_Tel

	--	WHILE @@FETCH_STATUS = 0
	--	BEGIN
	--		INSERT INTO #sTmpSyncBindingTel (wRefRowID, wItem)
	--		SELECT @cuTmpSunAppTel_RID, b.item FROM dbo.fnSplit(@cuTmpSunAppTel_Tel, ',') AS b WHERE b.item != '' GROUP BY b.item
    
	--		FETCH NEXT FROM curAgent 
	--		INTO @cuTmpSunAppTel_RID, @cuTmpSunAppTel_Tel
	--	END
	--	CLOSE curAgent
	--	DEALLOCATE curAgent
	--	--
	--	UPDATE
	--		tel
	--	SET
	--		wDailCode = c.wDialCode
	--		,wTel = REPLACE(tel.wItem, CONCAT('+' , c.wDialCode),'')
	--	FROM 
	--		#sTmpSyncBindingTel tel
	--	LEFT JOIN
	--		dbo.mCountry c ON RIGHT(LEFT(wItem, LEN(c.wdialCode)+1), LEN(c.wdialCode)) = CAST(c.wDialCode AS VARCHAR(10))
	--	WHERE
	--		c.wCountryCode IS NOT NULL AND wItem NOT LIKE '%[^0-9/+]%'
	--END 

	-- Get Agent List
	SELECT a.wAgentCodeIn, a.wType, a.wAgentCode_Old, a.wAgentCode,
			   a.wCName, a.wEName, a.wSex, a.wAccountType, a.wNationality,
			   a.wBirthDate, a.wIDNo, a.wIDType, a.wWrittenLang, a.wStatus, a.wMemberCardNo,
			   mc.wCompNo, mc.wCName AS wCompCName, mc.wLocation, pa.IsActivatePoker AS wIsActivatePoker
	INTO #sAgentList
	FROM dbo.mAgent a
	LEFT JOIN SUNERP.dbo.PokerAgent AS pa ON a.wAgentCodeIn = pa.AgentCodeIn
	LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = a.wCompNo
	WHERE --a.wStatus = 'A' AND	
			(a.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')
			AND (((a.wAgentCode = @pAgentCode
					OR a.wAgentCode_Old = @pAgentCode
					OR a.wAgentCode_Src = @pAgentCode) 				
					--AND a.wType = 'AGENT' -- OP#30539
					)
				  OR ISNULL(@pAgentCode, '') = ''
				)		
			AND (a.wUpdDt >= @pStartDatetime OR @pStartDatetime IS NULL)		
			AND ISNULL(a.wAuthIdentity,'') <> 'MDBOSS'	

	SELECT eust.RowID, eust.wAgentCodeIn, eust.wDialCode, eust.wTel, eust.wSunBinding 
	INTO #sUsrSMSTel
	FROM #sAgentList a
	INNER JOIN dbo.eUsrSMSTel AS eust ON eust.wAgentCodeIn = a.wAgentCodeIn
	WHERE eust.wSMSGrp = 'TEL_GRP_TEL'

	-- Get Relate Tel Info
	--;WITH cteTel AS (
	--		SELECT @pAgentCodeIn as wAgentCodeIn, wDailCode AS wDialCode,tel.wTel AS wTel
	--		FROM 
	--			#sTmpSyncBindingTel tel 
	--		--	#TmpSyncSunAppTel a 
	--		--INNER JOIN
	--		--	#sTmpSyncBindingTel tel ON a.wRowID = tel.wRefRowID 
	--		WHERE  wDailCode != 0
	--			AND LEN(tel.wTel) < 14

	--), cteUstView AS 
	--(
	--	 SELECT eust.wAgentCodeIn, 
	--		(SELECT  CAST(t.wDialCode as varchar(10)) + ',' 
	--			FROM 
	--				(SELECT e.wDialCode FROM cteTel e WHERE e.wAgentCodeIn = eust.wAgentCodeIn) AS t FOR XML PATH('') 
	--		) AS  wDialCode,
	--		(SELECT  t.wTel  + ',' 
	--			FROM 
	--				(SELECT e.wTel FROM cteTel e WHERE e.wAgentCodeIn = eust.wAgentCodeIn) AS t FOR XML PATH('')
	--		) AS  wTel
	--	FROM dbo.eUsrSMSTel eust
	--	INNER JOIN #sAgentList a on a.wAgentCodeIn=eust.wAgentCodeIn
	--	WHERE eust.wSMSGrp IN ('TEL_GRP_OTHERS','TEL_GRP_TEL')
	--	GROUP BY eust.wAgentCodeIn
	--), 
	;WITH cteUsrTel AS 
	(
		SELECT a.wAgentCodeIn, 
			(SELECT  CAST(t.wDialCode as varchar(10)) + ',' 
				FROM 
					(SELECT e.wDialCode FROM #sUsrSMSTel e WHERE e.wAgentCodeIn = a.wAgentCodeIn) AS t FOR XML PATH('') 
			) AS  wDialCode,
			(SELECT  t.wTel  + ',' 
				FROM 
					(SELECT e.wTel FROM #sUsrSMSTel e WHERE e.wAgentCodeIn = a.wAgentCodeIn) AS t FOR XML PATH('')
			) AS  wTel,
			(SELECT  t.wSunBinding  + ',' 
				FROM 
					(SELECT e.wSunBinding FROM #sUsrSMSTel e WHERE e.wAgentCodeIn = a.wAgentCodeIn) AS t FOR XML PATH('')
			) AS  wSunBinding
		FROM #sAgentList a
		GROUP BY a.wAgentCodeIn
	)
	SELECT a.wAgentCodeIn, a.wType, a.wAgentCode_Old, a.wAgentCode,
	       a.wCName, a.wEName, a.wSex, '1' AS wAccountType, a.wNationality,
		   a.wBirthDate, a.wIDNo, a.wIDType,ISNULL(ust.wTel, '') AS wTel, ISNULL(ust.wDialCode, '') AS wDialCode,ISNULL(ust.wSunBinding, '') AS wSunBinding, a.wWrittenLang, --a.wTel
		   a.wStatus, a.wMemberCardNo, a.wCompNo, a.wCompCName, a.wLocation, a.wAccountType AS wAgentTiers,
		   CASE WHEN  charindex('-',p.wTitle) = 0 THEN p.wTitle ELSE left(p.wTitle,charindex('-',p.wTitle)-1) end as wAccountTypeName,
		   CASE WHEN  charindex('-',p.wTitle) = 0 THEN NULL ELSE right(p.wTitle, len(p.wTitle)-charindex('-',p.wTitle)) end as wAccountSubTypeName,
		   ISNULL(i.wValue, 'N') AS wHighlyValued,
		   ISNULL(mac.wCardNo,'') AS wCardNo,
		   a.wIsActivatePoker
	FROM #sAgentList a
		--LEFT JOIN cteUstView AS ust ON a.wAgentCodeIn = ust.wAgentCodeIn
		LEFT JOIN cteUsrTel AS ust ON a.wAgentCodeIn = ust.wAgentCodeIn
		LEFT JOIN mlookup p on p.wType = 'AGENT_ACCT_TYPE' And p.wCode = a.wAccountType
		LEFT JOIN mAgentIdentity AS i ON i.wAgentCodeIn = a.wAgentCodeIn AND i.wType = 'HIGHLY_VALUED'
		OUTER APPLY (SELECT TOP 1 * FROM dbo.mAgentCard AS ac WHERE ac.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' AND a.wType = '3' ORDER BY ac.wUpdDt DESC) AS mac
	ORDER BY wAgentCode;	 


	IF object_id('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList	 
	IF OBJECT_ID('tempdb..#sTmpSyncBindingTel') IS NOT NULL
		DROP TABLE #sTmpSyncBindingTel	
	IF OBJECT_ID('tempdb..#TmpSyncSunAppTel') IS NOT NULL
		DROP TABLE #TmpSyncSunAppTel
	IF OBJECT_ID('tempdb..#sUsrSMSTel') IS NOT NULL
		DROP TABLE #sUsrSMSTel
  
END



GO
