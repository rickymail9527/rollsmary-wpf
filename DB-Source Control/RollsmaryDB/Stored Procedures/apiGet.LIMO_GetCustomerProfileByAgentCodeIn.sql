SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [apiGet].[LIMO_GetCustomerProfileByAgentCodeIn]
    @pAgentCodeIn varchar(14),
    @pAgentCode NVARCHAR(20)
	--2019-10-18 加月結身份、欠M 100 天、新查數易的會籍日期、新查數易的級別日期、大額、高額、巨額
	--2019-10-24 如果同會籍就拿現時會籍，如果不同會籍就拿當月一開始的身份,如果有null情況存在，則股東戶口為S01,不是股東戶口為N01
	--2019-10-26 只查詢股東身份的欠M100天 
	--2019-11-20 OP#35175同步授權人時加入免費車與收費車類型顯示
	--2019-11-22 OP#34871,[新會籍] 欠M label 問題更新，参考sp:GetSMSAgentCreditLabel call fnGetDirectCreditAccAgentList
	--2019-11-28 OP#34846,OP#32175, 取最後等級用新錶SUNERP.dbo.AgentAccType
	--2019-12-23 OP#35970,[新會籍] 更新特批設置到limo API 內
	--2019-12-24 由於mAgent的wUpdDt的問題，有時候LIMO會get漏數據，所以他們加了一個button可以按之後重新get一次，要求傳戶口過來之後需要給他們所有授權人的訊息
	--2019-12-26 OP#35026,欠M100天, 所有會籍都不會派放禮遇
	--2019-12-26 2019-12-26 欠M100天包括壞賬和停M戶口
	--2019-12-27 OP#35026,欠M100天, 所有會籍都不會派放禮遇，2019-12-31生效
	--2020-01-03 OP#35685,壞賬或停M戶口Sync "arrears_100_days":"Y"
	--2020-01-23_16:40:07 OP#36540.P3. arrears_100_days更新Limo 扣除個人借貸 [apiGet].[LIMO_GetCustomerProfile] / [apiGet].[LIMO_GetCustomerProfileByAgentCodeIn]

-- Sample Call:
-- Exec apiGet.[LIMO_GetCustomerProfileByAgentCodeIn] @pAgentCodeIn = '1000010180', @pAgentCode = ''
AS
    BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
        SET NOCOUNT ON;

		--DBML
		--Declare @result AS table ( 
		--	[AgentId] varchar(14), 
		--	[AgentCodeOld] nvarchar(20), 
		--	[AgentCode] nvarchar(30), 
		--	[AgentCodeSrc] nvarchar(20), 
		--	[LineGrp] nvarchar(10), 
		--	[Sex] CHAR(1),
		--	[AgentName] nvarchar(30), 
		--	[AgentLevel] int, 
		--	[MarketLevelType] varchar(20), 
		--	[IsShareholder] varchar(1), 
		--	[StopExp] char(1), 
		--	[PhoneNo] nvarchar(150), 
		--	[Status] char(1), 
		--	[UpdDatetime] datetime2(7), 
		--	[DescId] bigint, 
		--	[wAgentCodeIn] varchar(14), 
		--	[DescDetail] nvarchar(2000), 
		--	[DescCreatedOn] datetime2(7), 
		--	[Location] nvarchar(200), 
		--	[ExpireDatetime] datetime2(7), 
		--	[DescOwner] nvarchar(30), 
		--	[DescStatus] varchar(10), 
		--	[wAccountType] varchar(10), 
		--	[wCreateDate] datetime2(7), 
		--	[wType] varchar(50), 
		--	[wUpLvlAgentCodeIn] varchar(14), 
		--	[IsMarketingClient] varchar(1),
		--  [wCountry] varchar(3), 
		--	[wProvince] bigint, 
		--	[wCity] bigint, 
		--	[wCounty] bigint, 
		--	[wStreet] bigint, 
		--	[wIsPatron] char(1), 
		--	[wHiddenBossName] nvarchar(30), 
		--	[wAuthIdentity] varchar(10), 
		--	[wAgentType] varchar(15), 
		--  [wMthendName]  NVARCHAR(50),
		--  [wMthendSubname]  NVARCHAR(50),
		--  [wMthendCode]  VARCHAR(10),
		--  [wArrears100Days] CHAR(1),
		--  [wMembershipDueDateTime]  DATETIME2(7),
		--  [wMembershipLevelDueDateTime]  DATETIME2(7),
		--  [wBigPlayer1000] CHAR(1),
		--  [wBigPlayer3000] CHAR(1),
		--  [wBigPlayer5000] CHAR(1),
		--  [wAccountTypeName]  NVARCHAR(50),
		--  [wAccountTypeSubName]  NVARCHAR(50),
		--  [wIsAuthFreeCar] CHAR(1),
		--  [wIsAuthChargedCar] CHAR(1),
		--  [wDeFreezeGift] CHAR(1),
		--  [wDeFreezeService] CHAR(1),
		--  [wFreezeGift] CHAR(1),
		--  [wFreezeService] CHAR(1)
		--)
		--SELECT * FROM @result; return;
		

		DECLARE @sAgentCodeIn VARCHAR(14) = ''

		IF (@pAgentCode != '' AND (@pAgentCodeIn = '' OR @pAgentCodeIn IS NULL))
		BEGIN
		SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn FROM mAgent 
				WHERE (wAgentCode=@pAgentCode Or wAgentCode_Old=@pAgentCode Or wAgentCode_Src=@pAgentCode) 
						And wType Not In ('AUTH') AND wStatus='A'
		END

		DECLARE @sCurDateTime DATETIME2(7) = dbo.fnUTC8Now(),
		        @sIsPass INT = 0;

		--所有會籍都不會派放禮遇，2019-12-31生效
        IF DATEDIFF(DAY,'2019-12-31',@sCurDateTime) > 0  
		BEGIN
			SET @sIsPass = 1;
		END
		ELSE IF DATEDIFF(DAY,'2019-12-31',@sCurDateTime) = 0 
		BEGIN
			DECLARE @sDailyAllAgentLogUpdDataAction VARCHAR(30) = '';
			SET @sDailyAllAgentLogUpdDataAction = CONCAT('DAILY_ALL_AGENT_DONE_',FORMAT(@sCurDateTime, 'yyyyMMdd'));
			IF EXISTS(SELECT 1 FROM SUNERP.dbo.AgentAccTypeLog AS aatl WHERE aatl.AgentCodeIn = '' AND aatl.UpdDataAction = @sDailyAllAgentLogUpdDataAction)
			BEGIN
				SET @sIsPass = 1;
			END
		END

	    --用於算欠M, 查沒有壞賬的戶口List
	   CREATE TABLE #sAgentList(
	   		wAgentCodeIn  VARCHAR(14),
			wAccountType VARCHAR(10)
	   );
	   CREATE INDEX index_AgentCodeIn ON #sAgentList(wAgentCodeIn)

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

	   CREATE TABLE #sTmpAgentAccountType(
		    wAgentCodeIn VARCHAR(14),
		    wAgentAccountType VARCHAR(10),
		    wSnapShotAccountType VARCHAR(10),
		    wLastUpdateAccountType VARCHAR(10),
		    wMthEndAccountType VARCHAR(10)
	   )
	   CREATE INDEX index_AgentCodeIn ON #sTmpAgentAccountType(wAgentCodeIn)

	   --2019-12-24 由於mAgent的wUpdDt的問題，有時候LIMO會get漏數據，所以他們加了一個button可以按之後重新get一次，要求傳戶口過來之後需要給他們所有授權人的訊息
	   INSERT INTO #sAgentList
	   (
	       wAgentCodeIn,
		   wAccountType
	   )
	   SELECT ma.wAgentCodeIn,ma.wAccountType
	   FROM RollsMary.dbo.mAgent ma
	   WHERE (
			   ((ma.wUpLvlAgentCodeIn = @pAgentCodeIn OR ma.wUpLvlAgentCodeIn = @sAgentCodeIn) AND ma.wType = 'AUTH') OR
			   ma.wAgentCodeIn = @pAgentCodeIn OR 
			   ma.wAgentCodeIn = @sAgentCodeIn
			 ) AND
			 ma.wType IN ('AGENT','AUTH','STORE')
		      

       --2019-10-18 加月結身份、欠M 100 天、新查數易的會籍日期、新查數易的級別日期、大額、高額、巨額
	    DECLARE @sCurPeriod VARCHAR(6),
		        @sLastUpdateAccountTypeFromDateTime DATETIME2(7), 
			    @sLastUpdateAccountTypeToDateTime DATETIME2(7),
				@sMainCompNo INT = 95,
			    @sBigPlayer1000 CHAR(1) = NULL,
			    @sBigPlayer3000 CHAR(1) = NULL,
			    @sBigPlayer5000 CHAR(1) = NULL

	   --因為SUNERP.dbo.AgentAccTypeSnapshot是跟mSettlePeriod一樣的,在月底早上8點run
	   SELECT @sCurPeriod = CONCAT(msp.wYear,msp.wMonth), @sLastUpdateAccountTypeFromDateTime = msp.wStartDateTime, @sLastUpdateAccountTypeToDateTime=msp.wEndDateTime
	   FROM RollsMary.dbo.mSettlePeriod msp
	   WHERE msp.wCompNo = @sMainCompNo AND
		     @sCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime

		INSERT INTO #sTmpAgentAccountType
		(
			wAgentCodeIn,
			wAgentAccountType,
			wSnapShotAccountType,
			wLastUpdateAccountType,
			wMthEndAccountType
		)
		SELECT sal.wAgentCodeIn, sal.wAccountType, aats.AccountType,NULL,NULL
		FROM #sAgentList sal
		LEFT JOIN SUNERP.dbo.AgentAccTypeSnapshot aats ON aats.AgentCodeIn = sal.wAgentCodeIn AND aats.YearMth = @sCurPeriod 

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

		--2019-12-26 2019-12-26 欠M100天包括壞賬和停M戶口
	    --;WITH cteDirectCreditAccLst AS (
		--	SELECT ma.wAgentCodeIn
		--	FROM #sTmpAgentAccountType saat
		--	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = saat.wAgentCodeIn
		--	WHERE  ma.wIsDirectCreditAcc = 'Y'
		--),
		--cteBadDebtLst AS (
		--	SELECT mae.wAgentCodeIn
		--	FROM dbo.mAgentExt AS mae
		--	INNER JOIN cteDirectCreditAccLst cdca ON mae.wAgentCodeIn =  cdca.wAgentCodeIn
		--	WHERE ISNULL(mae.wCreditBlackList, '') = 'Y'
		--)
		--INSERT INTO #sNonBadDebtLst(wAgentCodeIn)
		--SELECT cdca.wAgentCodeIn 
		--FROM cteDirectCreditAccLst AS cdca
		--LEFT JOIN cteBadDebtLst cbd ON cdca.wAgentCodeIn = cbd.wAgentCodeIn
		--WHERE cbd.wAgentCodeIn IS  NULL  --股東-- 除了信貸黑名單的股東

		;WITH cteDirectLevel AS (
			SELECT mal.wAgentCodeIn, saat.wAgentCodeIn AS wLvlAgentCodeIn, MAX(mal2.wAgentLevel) AS wDirectLevel
			FROM dbo.mAgentLevel mal
			INNER JOIN #sTmpAgentAccountType saat ON saat.wAgentCodeIn = mal.wLvlAgentCodeIn
			INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = saat.wAgentCodeIn AND  ma.wIsDirectCreditAcc = 'Y'
			INNER JOIN dbo.mAgentLevel mal2 ON mal.wAgentCodeIn = mal2.wAgentCodeIn AND ISNULL(mal2.wExpireYearMth,'') = ''
			INNER JOIN dbo.mAgent ma2 ON mal2.wLvlAgentCodeIn = ma2.wAgentCodeIn AND (ISNULL(ma2.wIsDirectCreditAcc,'N') = 'Y' OR ma2.wAgentLevel = 1)
			WHERE ISNULL(mal.wExpireYearMth,'') = ''
			GROUP BY mal.wAgentCodeIn, saat.wAgentCodeIn
		)		
		--直接授信Agent的下線,排除其他直接授信或其下線...
		--2019-11-22 OP#34871,[新會籍] 欠M label 問題更新，参考sp:GetSMSAgentCreditLabel call fnGetDirectCreditAccAgentList
		INSERT INTO #sMarkerDownLineAgent(wAgentCodeIn, wLvlAgentCodeIn)
		SELECT dl.wAgentCodeIn, dl.wLvlAgentCodeIn
		FROM cteDirectLevel dl	
		INNER JOIN mAgentLevel mal ON dl.wAgentCodeIn = mal.wAgentCodeIn AND ISNULL(mal.wExpireYearMth,'') = '' AND (dl.wDirectLevel <= mal.wAgentLevel AND mal.wLvlAgentCodeIn = dl.wLvlAgentCodeIn)

		--欠M天數大於等於100
		;WITH cteAgent100DayLst AS (
		SELECT dla.wLvlAgentCodeIn AS wAgentCodeIn
		FROM dbo.mAgentIOU iou
		INNER JOIN #sMarkerDownLineAgent dla ON iou.wAgentCodeIn = dla.wAgentCodeIn
		INNER JOIN dbo.mAgentBal mab ON  mab.wAgentCodeIn = dla.wLvlAgentCodeIn
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = dla.wLvlAgentCodeIn
		WHERE (iou.wOutstanding - iou.wFreezeAmt > 0) AND iou.wOverdue = 'Y'
				AND iou.wMType <> 'CH' --OP#36540.P1. arrears_100_days 扣除個人借貸(參考[spq].[GetAgentCreditLabel])
		      AND ((ISNULL(mab.wCapitalAmt, 0) + ISNULL(mab.wForeignCapitalAmt, 0)) > 0 OR  @sIsPass = 1)  --2019-12-26,OP#35026,欠M100天, 所有會籍都不會派放禮遇
			  AND ma.wStatus IN ('A', 'I')
		GROUP BY dla.wLvlAgentCodeIn
		HAVING MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sCurDateTime) - ISNULL(iou.wCreditDay, 0) + 1) >= 100
		UNION ALL 
		SELECT  stat.wAgentCodeIn 
			FROM  #sTmpAgentAccountType stat 
			INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = stat.wAgentCodeIn
			INNER JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = stat.wAgentCodeIn 
					AND  (( ISNULL(mae.wCreditBlackList,'') = 'Y' AND ma.wIsDirectCreditAcc = 'Y') OR  ISNULL(mae.wStopM,'') = 'Y' ) 
		)
		INSERT INTO #sIOUOverdue100DaysLst(wAgentCodeIn)
	    SELECT DISTINCT wAgentCodeIn  FROM cteAgent100DayLst
	 --  ;WITH cteAgentMembership AS (
		--	SELECT ea.wMemberDate,  ea.wLevelDate ,ea.wUpdDt ,ea.wAgentCodeIn FROM dbo.eAgentAccountTypeTranV2 ea 
		--			LEFT JOIN magent ma ON ma.wAgentCodeIn = ea.wAgentCodeIn 
		--			WHERE ma.wType IN ('AGENT','AUTH','STORE') AND (ea.wAgentCodeIn = @pAgentCodeIn OR  ea.wAgentCodeIn = @sAgentCodeIn)
		--	UNION  ALL
		--	SELECT NULL AS wMemberDate, NULL AS wLevelDate ,vaatt.wUpdDt,vaatt.wAgentCodeIn FROM  arch.vwAgentAccountTypeTran AS vaatt  
		--			LEFT JOIN magent ma ON ma.wAgentCodeIn = vaatt.wAgentCodeIn 
		--			WHERE ma.wType IN ('AGENT','AUTH','STORE') AND  vaatt.wAgentCodeIn = @pAgentCodeIn OR  vaatt.wAgentCodeIn = @sAgentCodeIn
		--	UNION  ALL
		--	SELECT NULL AS wMemberDate, NULL AS wLevelDate ,eaatt.wUpdDt  ,eaatt.wAgentCodeIn FROM  dbo.eAgentAccountTypeTran  AS eaatt 	
		--			LEFT JOIN magent ma ON ma.wAgentCodeIn = eaatt.wAgentCodeIn 
		--			WHERE ma.wType IN ('AGENT','AUTH','STORE') AND  eaatt.wAgentCodeIn = @pAgentCodeIn OR  eaatt.wAgentCodeIn = @sAgentCodeIn 
		--)
		--SELECT ams.wMemberDate,  ams.wLevelDate, ams.wUpdDt ,ams.wAgentCodeIn
		--INTO #sAgentMembership_level_dueDateTime
		--FROM cteAgentMembership ams 

        ;WITH cteCaptial AS(
            SELECT ab.wAgentCodeIn
            FROM dbo.mAgentBal ab
            WHERE ab.wCapitalAmt > 0 OR
                    ab.wForeignCapitalAmt > 0
            GROUP BY ab.wAgentCodeIn
        ),cteAgentAccountTypeList AS(
			SELECT DISTINCT aat.wAgentCodeIn AS wAgentCodeIn,
					CASE WHEN CHARINDEX('-',mlu.wTitle) = 0 THEN ISNULL(mlu.wTitle,'') ELSE LEFT(mlu.wTitle,CHARINDEX('-',mlu.wTitle) - 1) END AS wMthendName,
					CASE WHEN  CHARINDEX('-',mlu.wTitle) = 0 THEN '' ELSE RIGHT(mlu.wTitle, LEN(mlu.wTitle) - CHARINDEX('-',mlu.wTitle)) END AS wMthendSubname,
					aat.wMthEndAccountType AS wMthendCode
			FROM #sTmpAgentAccountType aat
			LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wCode = aat.wMthEndAccountType
		)
        SELECT
            ma.wAgentCodeIn AS AgentId,
            ma.wAgentCode_Old AS AgentCodeOld,
            ma.wAgentCode_Display AS AgentCode,
            ma.wAgentCode_Src AS AgentCodeSrc,
			ma.wLineGrp As LineGrp,
			ma.wSex AS Sex,
            ISNULL(ma.wCName,ma.wAgentCode_Display) AS AgentName,
            ma.wAgentLevel AS AgentLevel,
            (CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) AS MarketLevelType,
            CASE WHEN ( cap.wAgentCodeIn IS NOT NULL ) THEN 'Y'
                    ELSE 'N'
            END AS IsShareholder,
            ISNULL(mae.wStopExp,'N') AS StopExp,
            ma.wTel AS PhoneNo,
            ma.wStatus AS Status,
            CONVERT(DATETIME,ISNULL(ma.wUpdDt,ma.wCreateDate)) AS UpdDatetime,
            marh.RowID AS DescId,
            marh.wAgentCodeIn,
            marh.wRemark AS DescDetail,
            CONVERT(DATETIME,marh.wCurDateTime) AS DescCreatedOn,
            marh.wLocation AS Location,
            CONVERT(DATETIME,ISNULL(marh.wExpireDatetime,DATEADD(YEAR,1000,GETDATE()))) AS ExpireDatetime,
            mu.wCName AS DescOwner,
            mu.wStatus AS DescStatus,
			ma.wAccountType,
			CONVERT(DATETIME,ma.wCreateDate) AS wCreateDate,
			ma.wType,
			ma.wUpLvlAgentCodeIn,
			'N' as IsMarketingClient,
			ma.wNationality AS wCountry,
			mcp.RowID AS wProvince,
			mcc.RowID AS wCity,
			mcy.RowID AS wCounty,
			mcs.RowID AS wStreet,
			mae.wIsPatron,
			ISNULL(ISNULL(ma2.wCName,ma2.wAgentCode_Display),'') AS wHiddenBossName,
			ma.wAuthIdentity,
			ma.wAgentType,
			aatl.wMthendName,
			aatl.wMthendSubname,
			aatl.wMthendCode,
			'N' AS wArrears100Days, --IIF(iou.wAgentCodeIn IS NULL,'N','Y') AS wArrears100Days, OP#40444
			--amsp.wMemberDate AS wMembershipDueDateTime,
			--amsp.wLevelDate  AS wMembershipLevelDueDateTime,
			aat.MemberDate AS wMembershipDueDateTime,
			aat.LevelDate  AS wMembershipLevelDueDateTime,
			@sBigPlayer1000 AS wBigPlayer1000,
			@sBigPlayer3000 AS wBigPlayer3000,
			@sBigPlayer5000 AS wBigPlayer5000,
			CASE WHEN CHARINDEX('-',mlu.wTitle) = 0 THEN ISNULL(mlu.wTitle,'') ELSE LEFT(mlu.wTitle,CHARINDEX('-',mlu.wTitle) - 1) END AS wAccountTypeName,
			CASE WHEN CHARINDEX('-',mlu.wTitle) = 0 THEN '' ELSE RIGHT(mlu.wTitle, LEN(mlu.wTitle) - CHARINDEX('-',mlu.wTitle)) END AS wAccountTypeSubName,
			IIF(macfc.wAgentCodeIn IS NULL,'N','Y') AS wIsAuthFreeCar,    --2019-11-20 OP#35175同步授權人時加入免費車與收費車類型顯示
			IIF(maccc.wAgentCodeIn IS NULL,'N','Y') AS wIsAuthChargedCar,  --2019-11-20 OP#35175同步授權人時加入免費車與收費車類型顯示
			ISNULL(maidfg.wValue,'N') AS wDeFreezeGift,
			ISNULL(maidfs.wValue,'N') AS wDeFreezeService,
			ISNULL(maifg.wValue,'N') AS wFreezeGift ,
			ISNULL(maifs.wValue,'N') AS wFreezeService
        FROM #sAgentList sal
        INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = sal.wAgentCodeIn
        LEFT JOIN dbo.mAgentRemarkHis marh ON marh.wAgentCodeIn = ma.wAgentCodeIn
        LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN dbo.mAgentIdentity mi ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
        LEFT JOIN dbo.mUsr mu ON mu.RowID = marh.wUpdBy
        LEFT JOIN cteCaptial cap ON cap.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN dbo.mCountryDtl mcp ON mcp.wCountryDtlCode = mae.wProvinceCode
		LEFT JOIN dbo.mCountryDtl mcc ON mcc.wCountryDtlCode = mae.wCityCode
		LEFT JOIN dbo.mCountryDtl mcy ON mcy.wCountryDtlCode = mae.wCountyCode
		LEFT JOIN dbo.mCountryDtl mcs ON mcs.wCountryDtlCode = mae.wStreetCode
		LEFT JOIN dbo.mAgent ma2 ON ma2.wUpLvlAgentCodeIn = ma.wAgentCodeIn AND ma2.wAuthIdentity = 'BOSS' AND ma2.wType = 'AUTH'
		LEFT JOIN cteAgentAccountTypeList aatl ON aatl.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN #sIOUOverdue100DaysLst iou  on iou.wAgentCodeIn = ma.wAgentCodeIn 
		LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wCode = ma.wAccountType
		OUTER APPLY (SELECT TOP 1 * FROM dbo.mAgentAuthAccess macf  WHERE macf.wAgentCodeIn = ma.wAgentCodeIn AND  macf.wValue = 'Y' AND  macf.wAuTypeCode = 'AU_FREE_CAR' AND ma.wType = 'AUTH'  ORDER BY macf.wUpdDt DESC) AS macfc
		OUTER APPLY (SELECT TOP 1 * FROM dbo.mAgentAuthAccess macc  WHERE macc.wAgentCodeIn = ma.wAgentCodeIn AND  macc.wValue = 'Y' AND  macc.wAuTypeCode = 'AU_CHARGED_CAR' AND ma.wType = 'AUTH'  ORDER BY macc.wUpdDt DESC) AS maccc
		--OUTER APPLY (SELECT TOP 1 * FROM #sAgentMembership_level_dueDateTime AS ams WHERE ams.wAgentCodeIn = ma.wAgentCodeIn ORDER BY ams.wUpdDt DESC) AS amsp
		LEFT JOIN SUNERP.dbo.AgentAccType aat ON aat.AgentCodeIn = ma.wAgentCodeIn  --2019-11-28 OP#34846,OP#32175, 取最後等級用新錶SUNERP.dbo.AgentAccType
		OUTER APPLY (SELECT TOP 1 aidfg.wValue FROM dbo.mAgentIdentity aidfg  INNER JOIN dbo.mDepartment mddfg ON aidfg.wDeptRid = mddfg.RowID AND mddfg.wCode = 'MEMBER' WHERE  aidfg.wAgentCodeIn = ma.wAgentCodeIn AND aidfg.wType = 'DE_FREEZE_GIFT'  ) AS maidfg
		OUTER APPLY (SELECT TOP 1 aidfs.wValue FROM dbo.mAgentIdentity aidfs  INNER JOIN dbo.mDepartment mddfs ON aidfs.wDeptRid = mddfs.RowID AND mddfs.wCode = 'MEMBER' WHERE  aidfs.wAgentCodeIn = ma.wAgentCodeIn AND aidfs.wType = 'DE_FREEZE_SERVICE'  ) AS maidfs
		OUTER APPLY (SELECT TOP 1 aifg.wValue FROM dbo.mAgentIdentity aifg  INNER JOIN dbo.mDepartment mdfg ON aifg.wDeptRid = mdfg.RowID AND mdfg.wCode = 'MEMBER' WHERE  aifg.wAgentCodeIn = ma.wAgentCodeIn AND aifg.wType = 'FREEZE_GIFT'  ) AS maifg
		OUTER APPLY (SELECT TOP 1 aifs.wValue FROM dbo.mAgentIdentity aifs  INNER JOIN dbo.mDepartment mdfs ON aifs.wDeptRid = mdfs.RowID AND mdfs.wCode = 'MEMBER' WHERE  aifs.wAgentCodeIn = ma.wAgentCodeIn AND aifs.wType = 'FREEZE_SERVICE'  ) AS maifs
        ORDER BY
            ma.wAgentCodeIn,
            marh.wCurDateTime;

		IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
			DROP TABLE #sAgentList;
		IF OBJECT_ID('tempdb..#sAgentMembership_level_dueDateTime') IS NOT NULL
			DROP TABLE #sAgentMembership_level_dueDateTime;
		IF OBJECT_ID('tempdb..#sTmpAgentAccountType') IS NOT NULL
			DROP TABLE #sTmpAgentAccountType;
		IF OBJECT_ID('tempdb..#sNonBadDebtLst') IS NOT NULL
			DROP TABLE #sNonBadDebtLst;
		IF OBJECT_ID('tempdb..#sMarkerDownLineAgent') IS NOT NULL
			DROP TABLE #sMarkerDownLineAgent;
		IF OBJECT_ID('tempdb..#sIOUOverdue100DaysLst') IS NOT NULL
			DROP TABLE #sIOUOverdue100DaysLst;
END;
GO
