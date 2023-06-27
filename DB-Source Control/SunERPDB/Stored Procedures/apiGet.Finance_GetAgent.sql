SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgent]
(
	/*
		Finance App
		版面：當Rollsmary 新增/修改/刪除 某一個戶口/戶口資料時, 會直接經下面API射data去一熊後台
		Remark:新版太陽城apps 將取代現有的API - https://sunapps.suncity-group.com/account.php?r=CustomerData/CustomerInformation ;
			   將以Rollsmary主動傳數據, 使一熊能實時取得戶口數據

		EXEC [apiGet].[Finance_GetAgent] '',N'001組 1',null
		EXEC [apiGet].[Finance_GetAgent] '',N'AA1',null
		EXEC [apiGet].[Finance_GetAgent] '1000010180',N'',null
		EXEC [apiGet].[Finance_GetAgent] '',N'','2016/01/01'

		--2019-10-10 R#63448,OP#33889,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份
		--2019-10-12 OP#34339,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份API新增内容（欠M 100 天的label、新查數易的會籍日期、新查數易的級別日期、大額、高額、巨額）
		--2019-10-24 如果同會籍就拿現時會籍，如果不同會籍就拿當月一開始的身份,如果有null情況存在，則股東戶口為S01,不是股東戶口為N01
		--2019-11-11 OP#34700, FEATURE [新會籍] apiSUN/V1 API 需要update
		--2019-11-22 OP#34871,[新會籍] 欠M label 問題更新，参考sp:GetSMSAgentCreditLabel call fnGetDirectCreditAccAgentList
		--2019-11-25 OP#34700, FEATURE [新會籍] apiSUN/V1 API 去掉MD和VIP 主-跟進人,因為一個戶口可能對應多個跟進人,所以獲取跟進人sp轉[apiGet].[SUN_GetAgentFollower]
		--2019-11-28 OP#34846,OP#32175,取最後等級用新錶SUNERP.dbo.AgentAccType
		--2019-12-26 欠M100天包括壞賬和停M戶口
		--2020-01-03 OP#35685,壞賬或停M戶口Sync "arrears_100_days":"Y" 
		--2020-01-23_16:50:02 OP#36540.P3. arrears_100_days更新 扣除個人借貸
	*/

	@pAgentCodeIn	  VARCHAR(14)='',
	@pAgentCode		  NVARCHAR(20)='',
	@pStartDatetime		  DATETIME2 = NULL,			-- Check Update date
	@pAppType VARCHAR(20)=''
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
	   wTelStatus	VARCHAR(1000),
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
	   wIsActivatePoker CHAR(1),
	   wMthEnd_AccountTypeName NVARCHAR(50),
	   wMthEnd_AccountSubTypeName NVARCHAR(50),
	   wMthEnd_AccountTypeCode VARCHAR(10),
	   wArrears_100_days CHAR(1),
	   wmembership_due_dateTime DATETIME2(7),
	   wmembership_level_dueDateTime DATETIME2(7),
	   wBigPlayer_1000 CHAR(1),
	   wBigPlayer_3000 CHAR(1),
	   wBigPlayer_5000 CHAR(1)
    );

    --SELECT * FROM @sRtn AS sr; RETURN;


	--
	DECLARE @sCurDateTime DATETIME2(7) = dbo.fnUTC8Now(),
		    @sCurPeriod VARCHAR(6),
		    @sLastUpdateAccountTypeFromDateTime DATETIME2(7), 
			@sLastUpdateAccountTypeToDateTime DATETIME2(7),
			@sMainCompNo INT = 95

	--CREATE TABLE #sMDAgentLst (
	--	wAgentCodeIn VARCHAR(14),
	--	wUpdDt	  DATETIME2(7)
	--);

	   --用於算欠M, 查沒有壞賬的戶口List
	CREATE TABLE #sNonBadDebtLst(
	   	wAgentCodeIn		VARCHAR(14),
	 );
	   
	   --用於算欠M不超過xx天
	CREATE TABLE #sMarkerDownLineAgent(
	   	wAgentCodeIn		VARCHAR(14),
	   	wLvlAgentCodeIn		VARCHAR(14)
	);
	   
	   --欠M多少天, 用於查是否"欠M大於等於100天"
	CREATE TABLE #sIOUOverdue100DaysLst (
	   	wAgentCodeIn	VARCHAR(14)
	);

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

	CREATE TABLE #sTmpAgentAccountType(
		wAgentCodeIn VARCHAR(14),
		wAgentAccountType VARCHAR(10),
		wSnapShotAccountType VARCHAR(10),
		wLastUpdateAccountType VARCHAR(10),
		wMthEndAccountType VARCHAR(10)
	)
	CREATE INDEX index_AgentCodeIn ON #sTmpAgentAccountType(wAgentCodeIn)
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

	--因為SUNERP.dbo.AgentAccTypeSnapshot是跟mSettlePeriod一樣的,在月底早上8點run
	SELECT @sCurPeriod = CONCAT(msp.wYear,msp.wMonth), @sLastUpdateAccountTypeFromDateTime = msp.wStartDateTime, @sLastUpdateAccountTypeToDateTime=msp.wEndDateTime
	FROM RollsMary.dbo.mSettlePeriod msp
	WHERE msp.wCompNo = @sMainCompNo AND
			@sCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime

	SELECT a.wAgentCodeIn, a.wType, a.wAgentCode_Old, a.wAgentCode,
			   a.wCName, a.wEName, a.wSex, a.wAccountType, a.wNationality,
			   a.wBirthDate, a.wIDNo, a.wIDType, a.wWrittenLang, a.wStatus, a.wMemberCardNo,
			   mc.wCompNo, mc.wCName AS wCompCName, mc.wLocation, pa.IsActivatePoker AS wIsActivatePoker
	INTO #sAgentList
	FROM RollsMary.dbo.mAgent a
	LEFT JOIN SUNERP.dbo.PokerAgent AS pa ON a.wAgentCodeIn = pa.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = a.wCompNo
	WHERE --a.wStatus = 'A' AND	
			(a.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')
			AND (((a.wAgentCode = @pAgentCode
					OR a.wAgentCode_Old = @pAgentCode
					OR a.wAgentCode_Src = @pAgentCode) 				
					AND a.wType IN ('AGENT','AUTH') -- OP#30539
					)
				  OR ISNULL(@pAgentCode, '') = ''
				)		
			AND (a.wUpdDt >= @pStartDatetime OR @pStartDatetime IS NULL)		
			AND ISNULL(a.wAuthIdentity,'') <> 'MDBOSS'	

	--SELECT eust.RowID, eust.wAgentCodeIn, eust.wDialCode, eust.wTel, eust.wSunBinding 
	--INTO #sUsrSMSTel
	--FROM #sAgentList a
	--INNER JOIN dbo.eUsrSMSTel AS eust ON eust.wAgentCodeIn = a.wAgentCodeIn
	--WHERE eust.wSMSGrp = 'TEL_GRP_TEL' AND eust.wStatus <> 'T'

	SELECT eust.wAgentCodeIn,eust.wDialCode,eust.wTel,IIF(SUM(CASE WHEN  eust.wSMSGrp = 'TEL_GRP_APP' THEN 1 ELSE 0 END)>0,'Y','N') AS wSunBinding,
						       IIF(SUM(CASE WHEN  eust.wStatus = 'A' AND eust.wSMSGrp = 'TEL_GRP_APP' THEN 1 ELSE 0 END)>0,'A','T') AS wStatus
    INTO #sUsrSMSTel
	FROM #sAgentList a
	INNER JOIN RollsMary.dbo.eUsrSMSTel AS eust ON eust.wAgentCodeIn = a.wAgentCodeIn
	WHERE eust.wSMSGrp IN ('TEL_GRP_TEL','TEL_GRP_APP','TEL_GRP_OTHERS') 
	GROUP BY  eust.wAgentCodeIn,eust.wDialCode,eust.wTel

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
	--2019-10-12 OP#34339,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份API新增内容
	--;WITH cteAgentMembership AS (
	--	SELECT ea.wMemberDate,  ea.wLevelDate, ea.wUpdDt ,ea.wAgentCodeIn  
	--	       FROM dbo.eAgentAccountTypeTranV2 ea 
	--		   INNER JOIN #sAgentList a ON a.wAgentCodeIn = ea.wAgentCodeIn
	--	UNION  ALL
	--	SELECT NULL AS wMemberDate, NULL AS wLevelDate ,vaatt.wUpdDt ,vaatt.wAgentCodeIn
	--	       FROM  arch.vwAgentAccountTypeTran AS vaatt 
	--		   INNER JOIN #sAgentList a ON a.wAgentCodeIn = vaatt.wAgentCodeIn
	--	UNION  ALL
	--	SELECT NULL AS wMemberDate, NULL AS wLevelDate ,eaatt.wUpdDt ,eaatt.wAgentCodeIn 
	--	       FROM  dbo.eAgentAccountTypeTran  AS eaatt 	
	--		   INNER JOIN #sAgentList a ON a.wAgentCodeIn = eaatt.wAgentCodeIn
	--)
	--SELECT ams.wMemberDate,  ams.wLevelDate, ams.wUpdDt ,ams.wAgentCodeIn
	--INTO #sAgentMembership_level_dueDateTime
	--FROM cteAgentMembership ams 

	INSERT INTO #sTmpAgentAccountType
	(
	    wAgentCodeIn,
	    wAgentAccountType,
	    wSnapShotAccountType,
		wLastUpdateAccountType,
	    wMthEndAccountType
	)
	SELECT sal.wAgentCodeIn,sal.wAccountType,aats.AccountType,NULL,NULL
	FROM #sAgentList sal
	LEFT JOIN SUNERP.dbo.AgentAccTypeSnapshot aats ON aats.AgentCodeIn = sal.wAgentCodeIn AND aats.YearMth = @sCurPeriod 
	--LEFT JOIN RollsMary.dbo.eAgentAccountTypeTranV2 eaatt ON eaatt.wAgentCodeIn = sal.wAgentCodeIn AND eaatt.

	--OP#34902,[新會籍] 一熊API 優化
	;WITH cteAgentAccountTypeV2 AS(
		SELECT taat.wAgentCodeIn,eaatt.wAccountTypeTo AS wAccountType,ROW_NUMBER() OVER(PARTITION BY taat.wAgentCodeIn ORDER BY eaatt.wUpdDt DESC) AS wRowNum
		FROM #sTmpAgentAccountType taat
		INNER JOIN RollsMary.dbo.eAgentAccountTypeTranV2 eaatt ON eaatt.wAgentCodeIn = taat.wAgentCodeIn AND 
													              eaatt.wUpdDt >= @sLastUpdateAccountTypeFromDateTime AND 
																  eaatt.wUpdDt < @sLastUpdateAccountTypeToDateTime AND
																  (LEFT(eaatt.wAccountTypeTo,1) = LEFT(taat.wSnapShotAccountType,1)) AND
																  taat.wSnapShotAccountType IS NOT NULL
																  AND eaatt.wRecStatus = 'A' --2019-11-28 加上过滤wRecStatus = 'A'
	)
	UPDATE taat
	SET taat.wLastUpdateAccountType = caat.wAccountType
	FROM #sTmpAgentAccountType taat
	INNER JOIN cteAgentAccountTypeV2 caat ON caat.wAgentCodeIn = taat.wAgentCodeIn AND caat.wRowNum = 1
	          
	UPDATE taat
	SET taat.wMthEndAccountType = IIF(taat.wAgentAccountType IN ('N01','S01','S02') OR taat.wSnapShotAccountType IS NULL,taat.wAgentAccountType,ISNULL(wLastUpdateAccountType,taat.wAgentAccountType))
	FROM #sTmpAgentAccountType taat

	--2019-12-26 欠M100天包括壞賬和停M戶口
    --;WITH cteDirectCreditAccLst AS (
		-- SELECT ma.wAgentCodeIn
		--	 FROM #sTmpAgentAccountType saat
		--	 INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = saat.wAgentCodeIn
		--	 WHERE  ma.wIsDirectCreditAcc = 'Y'
	 --),
	 --cteBadDebtLst AS (
		-- SELECT mae.wAgentCodeIn
		--	 FROM dbo.mAgentExt AS mae
		--	 INNER JOIN cteDirectCreditAccLst cdca ON mae.wAgentCodeIn =  cdca.wAgentCodeIn
		--	 WHERE ISNULL(mae.wCreditBlackList, '') = 'Y'
	 --)
	 --INSERT INTO #sNonBadDebtLst(wAgentCodeIn)
	 --SELECT cdca.wAgentCodeIn 
		-- FROM cteDirectCreditAccLst AS cdca
		-- LEFT JOIN cteBadDebtLst cbd ON cdca.wAgentCodeIn = cbd.wAgentCodeIn
		-- WHERE cbd.wAgentCodeIn IS  NULL  --股東-- 除了信貸黑名單的股東

	 ;WITH cteDirectLevel AS (
		 SELECT mal.wAgentCodeIn, saat.wAgentCodeIn AS wLvlAgentCodeIn, MAX(mal2.wAgentLevel) AS wDirectLevel
			 FROM RollsMary.dbo.mAgentLevel mal
			 INNER JOIN #sTmpAgentAccountType saat ON saat.wAgentCodeIn = mal.wLvlAgentCodeIn
			 INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = saat.wAgentCodeIn AND  ma.wIsDirectCreditAcc = 'Y'
			 INNER JOIN RollsMary.dbo.mAgentLevel mal2 ON mal.wAgentCodeIn = mal2.wAgentCodeIn AND ISNULL(mal2.wExpireYearMth,'') = ''
			 INNER JOIN RollsMary.dbo.mAgent ma2 ON mal2.wLvlAgentCodeIn = ma2.wAgentCodeIn AND (ISNULL(ma2.wIsDirectCreditAcc,'N') = 'Y' OR ma2.wAgentLevel = 1)
			 WHERE ISNULL(mal.wExpireYearMth,'') = ''
			 GROUP BY mal.wAgentCodeIn, saat.wAgentCodeIn
		)		
	 --直接授信Agent的下線,排除其他直接授信或其下線...
	 --2019-11-22 OP#34871,[新會籍] 欠M label 問題更新，参考sp:GetSMSAgentCreditLabel call fnGetDirectCreditAccAgentList
	 INSERT INTO #sMarkerDownLineAgent(wAgentCodeIn, wLvlAgentCodeIn)
	 SELECT dl.wAgentCodeIn, dl.wLvlAgentCodeIn
		 FROM cteDirectLevel dl	
		 INNER JOIN RollsMary.dbo.mAgentLevel mal ON dl.wAgentCodeIn = mal.wAgentCodeIn AND ISNULL(mal.wExpireYearMth,'') = '' AND (dl.wDirectLevel <= mal.wAgentLevel AND mal.wLvlAgentCodeIn = dl.wLvlAgentCodeIn)

	 --欠M天數大於等於100
	 ;WITH cteAgent100DayLst AS (
	 SELECT dla.wLvlAgentCodeIn AS wAgentCodeIn
		 FROM RollsMary.dbo.mAgentIOU iou
		 INNER JOIN #sMarkerDownLineAgent dla ON iou.wAgentCodeIn = dla.wAgentCodeIn
		 WHERE (iou.wOutstanding - iou.wFreezeAmt > 0) AND iou.wOverdue = 'Y'
		 	AND iou.wMType <> 'CH' --OP#36540.P3. arrears_100_days 扣除個人借貸(參考[spq].[GetAgentCreditLabel])
		 GROUP BY dla.wLvlAgentCodeIn
		 HAVING MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sCurDateTime) - ISNULL(iou.wCreditDay, 0) + 1) >= 100
	 UNION ALL 
	 SELECT  saat.wAgentCodeIn 
		FROM   #sTmpAgentAccountType saat
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = saat.wAgentCodeIn
		INNER JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn = saat.wAgentCodeIn 
		     AND  (( ISNULL(mae.wCreditBlackList,'') = 'Y' AND ma.wIsDirectCreditAcc = 'Y') OR  ISNULL(mae.wStopM,'') = 'Y' ) 
	  )
	   INSERT INTO #sIOUOverdue100DaysLst(wAgentCodeIn)
	    SELECT DISTINCT wAgentCodeIn  FROM cteAgent100DayLst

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
			) AS  wSunBinding,
			(SELECT  t.wStatus  + ',' 
				FROM 
					(SELECT e.wStatus FROM #sUsrSMSTel e WHERE e.wAgentCodeIn = a.wAgentCodeIn) AS t FOR XML PATH('')
			) AS  wTelStatus
		FROM #sAgentList a
		GROUP BY a.wAgentCodeIn
	),cteAgentAccountTypeList AS(
		SELECT DISTINCT aat.wAgentCodeIn AS wAgentCodeIn,
				 CASE WHEN CHARINDEX('-',mlu.wTitle) = 0 THEN ISNULL(mlu.wTitle,'') ELSE LEFT(mlu.wTitle,CHARINDEX('-',mlu.wTitle) - 1) END AS wMthEnd_AccountTypeName,
				 CASE WHEN  CHARINDEX('-',mlu.wTitle) = 0 THEN '' ELSE RIGHT(mlu.wTitle, LEN(mlu.wTitle) - CHARINDEX('-',mlu.wTitle)) END AS wMthEnd_AccountSubTypeName,
				 aat.wMthEndAccountType AS wMthEnd_AccountTypeCode
				FROM #sTmpAgentAccountType aat
		           LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wCode = aat.wMthEndAccountType
	),cteAgentIOU AS (
	   SELECT  MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), dbo.fnUTC8Now()) - ISNULL(iou.wCreditDay, 0) + 1)   AS Arrears_100_days,iou.wAgentCodeIn
	           FROM  RollsMary.dbo.mAgentIOU iou  
			   INNER JOIN #sAgentList a ON a.wAgentCodeIn = iou.wAgentCodeIn
			   WHERE iou.wOutstanding - iou.wFreezeAmt > 0 AND iou.wOverdue = 'Y'	
			   GROUP BY iou.wAgentCodeIn
	)
	--,cteAgentFollower AS (
	--  SELECT 
	--		mt.wName +'-'+mu.wCName + N'(主)'AS mainFollower,
	--		maf.wAgentCodeIn,
	--	    wDeptCode_CRM
	--   FROM dbo.mAgentFollow maf
	--        INNER JOIN  #sAgentList a ON a.wAgentCodeIn = maf.wAgentCodeIn
	--		INNER JOIN mAgentFollowDtl mafd
	--			ON maf.RowID = mafd.wAgentFollowRid
	--			   AND mafd.wStatus = 'A'
	--			   AND mafd.wYearMth = ''
	--		INNER JOIN dbo.mDepartment md
	--			ON maf.wDeptRid = md.RowID
	--			   AND md.wActive = 'A'
	--		INNER JOIN dbo.mTeam mt
	--			ON maf.wTeamRid = mt.RowID
	--			   AND mt.wStatus = 'A'
	--		INNER JOIN dbo.mUsr mu
	--			ON mafd.wUsrRid = mu.RowID
	--			   AND mu.wStatus = 'ACTIVE'
	--	WHERE  maf.wStatus = 'A'
	--		  AND maf.wYearMth = ''
	--		  AND wDeptCode_CRM IN ('MD','VIP')
	--		  AND mafd.wIsMainInCharge = 'Y'
	--)
	SELECT a.wAgentCodeIn, a.wType, a.wAgentCode_Old, a.wAgentCode,
	       a.wCName, a.wEName, a.wSex, a.wAccountType AS wAccountType, a.wNationality,
		   a.wBirthDate, a.wIDNo, a.wIDType,ISNULL(ust.wTel, '') AS wTel, ISNULL(ust.wDialCode, '') AS wDialCode,ISNULL(ust.wSunBinding, '') AS wSunBinding,ISNULL(ust.wTelStatus, '') AS wTelStatus, a.wWrittenLang, --a.wTel
		   a.wStatus, a.wMemberCardNo, a.wCompNo, a.wCompCName, a.wLocation, a.wAccountType AS wAgentTiers,
		   CASE WHEN  charindex('-',p.wTitle) = 0 THEN p.wTitle ELSE left(p.wTitle,charindex('-',p.wTitle)-1) end as wAccountTypeName,
		   CASE WHEN  charindex('-',p.wTitle) = 0 THEN NULL ELSE right(p.wTitle, len(p.wTitle)-charindex('-',p.wTitle)) end as wAccountSubTypeName,
		   ISNULL(i.wValue, 'N') AS wHighlyValued,
		   ISNULL(mac.wCardNo,'') AS wCardNo,
		   a.wIsActivatePoker,
		   aatl.wMthEnd_AccountTypeName,
		   aatl.wMthEnd_AccountSubTypeName,
		   aatl.wMthEnd_AccountTypeCode,
		   IIF(iou.wAgentCodeIn IS NULL,'N','Y') AS wArrears_100_days,
		   --amsp.wMemberDate AS wmembership_due_dateTime,
		   --amsp.wLevelDate AS wmembership_level_dueDateTime,
		   aat.MemberDate AS wmembership_due_dateTime,
		   aat.LevelDate AS wmembership_level_dueDateTime,
		   null AS wBigPlayer_1000,
		   null AS wBigPlayer_3000,
		   null AS wBigPlayer_5000
		   --af.wDeptCode_CRM AS  wMainFollowerGroup,
		   --af.mainFollower  AS wMainFollower
	FROM #sAgentList a
		--LEFT JOIN cteUstView AS ust ON a.wAgentCodeIn = ust.wAgentCodeIn
		LEFT JOIN cteUsrTel AS ust ON a.wAgentCodeIn = ust.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.mlookup p on p.wType = 'AGENT_ACCT_TYPE' And p.wCode = a.wAccountType
		LEFT JOIN RollsMary.dbo.mAgentIdentity AS i ON i.wAgentCodeIn = a.wAgentCodeIn AND i.wType = 'HIGHLY_VALUED'
		LEFT JOIN cteAgentAccountTypeList aatl ON aatl.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN #sIOUOverdue100DaysLst iou  on iou.wAgentCodeIn = a.wAgentCodeIn 
		--LEFT JOIN cteAgentFollower  af ON af.wAgentCodeIn = a.wAgentCodeIn  --2019-11-25 OP#34700, FEATURE [新會籍] apiSUN/V1 API 去掉MD和VIP 主-跟進人,因為跟進人一個Agent戶口可能對應多個跟進人,獲取跟進人sp轉[apiGet].[SUN_GetAgentFollower]
		--OUTER APPLY (SELECT TOP 1 * FROM #sAgentMembership_level_dueDateTime AS ams WHERE ams.wAgentCodeIn = a.wAgentCodeIn ORDER BY ams.wUpdDt DESC) AS amsp
		LEFT JOIN SUNERP.dbo.AgentAccType aat ON aat.AgentCodeIn = a.wAgentCodeIn  --2019-11-28 取最後等級用新錶SUNERP.dbo.AgentAccType
		OUTER APPLY (SELECT TOP 1 * FROM RollsMary.dbo.mAgentCard AS ac WHERE ac.wAgentCodeIn = a.wAgentCodeIn AND ac.wStatus = 'A' AND ac.wType = '3' AND a.wType = 'AGENT' ORDER BY ac.wUpdDt DESC) AS mac
	ORDER BY wAgentCode;	 


	IF object_id('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList	 
	IF OBJECT_ID('tempdb..#sTmpSyncBindingTel') IS NOT NULL
		DROP TABLE #sTmpSyncBindingTel	
	IF OBJECT_ID('tempdb..#TmpSyncSunAppTel') IS NOT NULL
		DROP TABLE #TmpSyncSunAppTel
	IF OBJECT_ID('tempdb..#sUsrSMSTel') IS NOT NULL
		DROP TABLE #sUsrSMSTel
	IF OBJECT_ID('tempdb..#sAgentMembership_level_dueDateTime') IS NOT NULL
		DROP TABLE #sAgentMembership_level_dueDateTime
	IF OBJECT_ID('tempdb..#sTmpAgentAccountType') IS NOT NULL
	    DROP TABLE #sTmpAgentAccountType; 
	IF OBJECT_ID('tempdb..#sNonBadDebtLst') IS NOT NULL
		DROP TABLE #sNonBadDebtLst;
	IF OBJECT_ID('tempdb..#sMarkerDownLineAgent') IS NOT NULL
		DROP TABLE #sMarkerDownLineAgent;
	IF OBJECT_ID('tempdb..#sIOUOverdue100DaysLst') IS NOT NULL
		DROP TABLE #sIOUOverdue100DaysLst;
END






GO
