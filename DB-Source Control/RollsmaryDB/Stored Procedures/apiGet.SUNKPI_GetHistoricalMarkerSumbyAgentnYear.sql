SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNKPI_GetHistoricalMarkerSumbyAgentnYear](
	@pUsrRid BIGINT,
	@pYear VARCHAR(4) -- Should only return year < current year (Return current year result from [spa].[SetProcessMDKPIComm])

	/*
		EXEC apiGet.SUNKPI_GetHistoricalMarkerSumbyAgentnYear 0, '2015'
	*/
)
AS
--DECLARE @pUsrRid BIGINT = 1000003621,
--		@pYear VARCHAR(4) = '2018'        
BEGIN

	SET NOCOUNT ON;

	DECLARE @pYearMth VARCHAR(6) = dbo.fnGetNowPeriodYearMonth(95);

	DECLARE @sDB_Address varchar(50)
	SELECT @sDB_Address = CAST(CONNECTIONPROPERTY('local_net_address') AS varchar(50))
	IF (@sDB_Address = '192.201.200.20') BEGIN
		SET @pYearMth = '201807';
	END
	/*
	DECLARE @sRtn TABLE
	(
		wAgentCodeIn                VARCHAR(14),    --API Detail
		wAgentCode_Display          NVARCHAR(30),	--API Detail
		wAgentCName                 NVARCHAR(50),	--API Detail
		wAgentNickName              NVARCHAR(40),	--API Detail		
		wMarkerAmtHKD               NUMERIC(22, 4),
		wOutStandingAmtHKD          NUMERIC(22, 4), --未回M (回M)
		wOutStandingComm            NUMERIC(22, 4) --未回M佣 (回M)
	)
	select *
	from @sRtn
	return;
	--*/
	--SET @pYearMth = '201802'

	/*
		Get Usr Team & Role
		--Get Team Leader/Manager
		--GetMDKPI_AgentFollow
		--Missing data follow agent
		Check agent more than 1 follower
		TeamRoles Comm
		GetAgent Rolling -> #sTmpAgentRollTran
		Rolling * 佣率 eKPICommSet
		x回M率
		x回M佣
		xM價值
		x實M佣
		x開發率
		x實出佣
		x實出職級佣 
		xHandle manager & leader
	*/
	
	DECLARE @sRole VARCHAR(30) = 'MEMBER',
			@sHaveHistory CHAR(1) = 'N',
			@sCreditRollingRatioStd INT = 4; -- 批額倍數N倍目標, OP#22126

	DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurDateTime DATETIME2(7) ,
            @sCurMonthStartDateTime DATETIME2(7) ,
            @sCurMonthEndDateTime DATETIME2(7) ,
            @sIsCurrent VARCHAR(1) = 'Y',
			@sDateBeforeThreeMth DATE,
			@sEndDateOfThreeMth DATE;

	SELECT  @sCurYearMth = wCurYearMth ,
            @sCurDateTime = wCurDateTime ,
            @sCurMonthStartDateTime = wCurMonthStartDateTime ,
            @sCurMonthEndDateTime = wCurMonthEndDateTime ,
            @sIsCurrent = wIsCurrent
    FROM    dbo.fnGetMD_MthPeriod(@pYearMth)

	SET @pYearMth = @sCurYearMth

	CREATE TABLE #sRtn
	(		
		wAgentCodeIn                VARCHAR(14),    --API Detail
		wAgentCode_Display          NVARCHAR(30),	--API Detail
		wAgentCName                 NVARCHAR(50),	--API Detail
		wAgentNickName              NVARCHAR(40),	--API Detail		
		wMarkerAmtHKD               NUMERIC(22, 4),
		wOutStandingAmtHKD          NUMERIC(22, 4), --未回M (回M)
		wOutStandingComm            NUMERIC(22, 4) --未回M佣 (回M)
	);

	--跟進戶口連下線
	CREATE TABLE #sTmpAgentFollow
	(
		wTeamRID                  BIGINT,
		wGroupID                  NVARCHAR(100),
		wUsrRiD                   BIGINT,
		wRole                     VARCHAR(30),
		wLvlAgentCodeIn           VARCHAR(14),
		wAgentCodeIn              VARCHAR(14),
		wIsFollow                 VARCHAR(1),
		wKPIDevelopmentRateType   VARCHAR(10),
		wIncludeCreditRatioTarget VARCHAR(1),
		wIsBossSpecial			  VARCHAR(1)
	);

    -- 跟進戶口
    CREATE TABLE #sTmpAgentList (
	   wUsrRiD	 BIGINT,
	   wRole		 VARCHAR(30),
	   wAgentCodeIn VARCHAR(14),
	   wTeamRID	 BIGINT
    );

    --跟進戶口的下線
    CREATE TABLE #sTmpGrpLevelList (
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14),
	   wUsrRiD	    BIGINT,
	   wRole		    VARCHAR(30),
    );

	CREATE TABLE #sTmpAgentMiss(
		wAgentCodeIn VARCHAR(14),
		wUsrRID BIGINT,
		wTeamRID BIGINT,
		wIsNickName CHAR(1),
		wIsNationality CHAR(1),
		wRollAmtHKD NUMERIC(22,4)
	)

	CREATE TABLE #sTmpAgentRollTran(
		wLvlAgentCodeIn varchar(14),
		wCurrCode varchar(3),
		wLocation varchar(50),
		wType char(1),
		wWinLossType char(1),   --W /L
		wRollCashAmt numeric(22,4),
		wRollIOUAmt numeric(22,4),
		wRollCashComm numeric(22,4),
		wRollIOUComm numeric(22,4),
		wRollCashAmtHKD numeric(22,4),
		wRollIOUAmtHKD numeric(22,4),
		wIsMiss CHAR(1)
	)

	CREATE TABLE #sTmpMDCommTranRoll(
		wUsrRID bigint,
		--wTeamRID bigint,
		wCurrCode varchar(3),
		wLocation varchar(50),
		wType char(1),
		wWinLossType char(1),   --W /L
		wRollCashAmt numeric(22,4),
		wRollIOUAmt numeric(22,4),
		wRollCashAmtHKD numeric(22,4),
		wRollIOUAmtHKD numeric(22,4),
		wRollCashComm numeric(22,4),
		wRollIOUComm numeric(22,4),
		wMiss_RollCashAmtHKD numeric(22,4),
		wMiss_RollIOUAmtHKD numeric(22,4)
	)

	CREATE TABLE #sTmpMDCommTran(
		wUsrRID bigint,
		wTeamRID bigint,
		wOrgCashCommAmt numeric(18,4),
		wOrgIOUCommAmt numeric(18,4),
		wOrgCashRoleCommAmt numeric(18,4),
		wOrgIOURoleCommAmt numeric(18,4),
		wMRateIOUCommAmt numeric(18,4),
		wReturnIOUCommAmt numeric(18,4),
		wFinalCashCommAmt numeric(18,4),
		wFinalIOUCommAmt numeric(18,4),
		wFinalRoleCommAmt numeric(18,4),
		wOp_OrgIOUCommAmt numeric(18,4),
		wOp_ReturnIOUCommAmt numeric(18,4),
		wOp_FinalIOUCommAmt numeric(18,4),
		wOp_FinalRoleCommAmt numeric(18,4)
	)

	--本月借/還Marker 
	CREATE TABLE #sTmpIOUTran (
		wAgentCodeIn varchar(14),
		wUsrRid bigint,
		wMType varchar(5),
		wRefNo varchar(15),
		wRefRID bigint,
		wCurrCode char(3),
		wAmount numeric(18,4),
		wAmountHKD numeric(18,4),
		wTotSetAmt numeric(18,4),
		wTotSetAmtHKD numeric(18,4),
		wOrgCommAmt numeric(18,4),
		wIsCurMthIOU char(1),
		wIsCurMthSettle char(1),
		wLastSettleDate date,
		wType varchar(50),
		wTranType varchar(50),
		wOperateRefNo varchar(20),
		wOpRollAmtHKD numeric(22,4),
		wIsMiss CHAR(1)
	)

	CREATE TABLE #sTmpMDCommRateTran(
		wUsrRID bigint,
		wIOUAmtHKD numeric(22,4),
		wNonOP_Miss_IOUAmtHKD NUMERIC(22,4), 
		wOp_IOUAmtHKD numeric(22,4),
		wSettleIOUAmtHKD numeric(22,4),
		wReturnMRate numeric(22,6),
		wReturnMCommRate numeric(12,6),
		wAgentCount int,
		wActiveCount int,
		wLoseCount int,
		wActiveRate numeric(12,6),
		wActiveCommRate numeric(12,6),
		wCreditRatioTargetCount INT,
		wMissAgentCount INT, --(業績 客戶資料)
		wMissAgentRate NUMERIC(12,6), --(業績 客戶資料)
		wMissAgentRollHKD NUMERIC(22,4), --(業績 客戶資料)
		wNonMissAgentCount INT, --(業績 客戶資料)
		wNonMissAgentRate NUMERIC(12,6), --(業績 客戶資料)
		wNonMissAgentRollHKD NUMERIC(22,4), --(業績 客戶資料)
		wPreLost1Count int, -- 30 - 59日流失
		wPreLost2Count INT --60 - 89日流失
	)

	CREATE TABLE #sTmpMDCommRateTranByTeam(
		wUsrRID bigint,
		wTeamRID bigint,
		wActiveCommRate numeric(12,6)
	)

	CREATE TABLE #sExcludedIOU (
		wRefNo VARCHAR(50)
	)

	CREATE TABLE #sTmpOpRollTran(
		wRefNo varchar(20),
		wLvlAgentCodeIn varchar(14),
		wCurrCode varchar(3),
		wLocation varchar(50),
		wType char(1),
		wWinLossType char(1),   --W /L
		wRollAmt numeric(22,4),
		wRollComm numeric(22,4),
		wRollAmtHKD numeric(22,4),
		wIsMiss CHAR(1)
	)

	CREATE TABLE #sTmpLocationColor(
		wSorting INT,
		wLocation VARCHAR(50),
		wTitle NVARCHAR(50),
		wColor VARCHAR(50)
	)
	INSERT INTO #sTmpLocationColor VALUES (1,'macau',N'澳門','rgb(114, 102, 186)')
	INSERT INTO #sTmpLocationColor VALUES (2,'philippines',N'菲律賓','rgb(4, 159, 233)')
	INSERT INTO #sTmpLocationColor VALUES (5,'korea',N'韓國','rgb(23, 180, 152)')
	INSERT INTO #sTmpLocationColor VALUES (4,'australia',N'澳洲','rgb(153, 195, 33)')
	INSERT INTO #sTmpLocationColor VALUES (3,'vietnam',N'越南','rgb(222, 161, 61)')
	INSERT INTO #sTmpLocationColor VALUES (6,'cambodia',N'柬埔寨','rgb(209, 89, 104)')
	INSERT INTO #sTmpLocationColor VALUES (7,'foreign',N'海外團','rgb(18, 100, 193)')

	CREATE TABLE #sTmpTypeColor(
		wSorting INT,
		wType VARCHAR(50),
		wTitle NVARCHAR(50),
		wColor VARCHAR(50)
	)
	INSERT INTO #sTmpTypeColor VALUES (1,'A',N'A數','rgb(114, 102, 186)')
	INSERT INTO #sTmpTypeColor VALUES (2,'B',N'B數','rgb(23, 180, 152)')
	INSERT INTO #sTmpTypeColor VALUES (3,'Y',N'營運','rgb(222, 161, 61)')

	CREATE TABLE #sRecentThreeYearMth
	(
		RN             INT,
		wYearMth       VARCHAR(6),
		wYear          VARCHAR(4),
		wMonth         VARCHAR(2),
		wStartDate     DATE,
		wEndDate       DATE,
		wStartDateTime DATETIME2(7),
		wEndDateTime   DATETIME2(7)
	);
	INSERT INTO #sRecentThreeYearMth
	(
		RN,
		wYearMth,
		wYear,
		wMonth,
		wStartDate,
		wEndDate,
		wStartDateTime,
		wEndDateTime
	)
	SELECT ROW_NUMBER() OVER (ORDER BY msp.wYear + msp.wMonth DESC) - 1,
		   msp.wYear + msp.wMonth,
		   msp.wYear,
		   msp.wMonth,
		   msp.wStartDate,
		   msp.wEndDate,
		   msp.wStartDateTime,
		   msp.wEndDateTime
	FROM dbo.mSettlePeriod AS msp
	WHERE msp.wCompNo = 95
		  AND msp.wYear + msp.wMonth
		  BETWEEN dbo.fnAddYearMth(@pYearMth, -2) AND @pYearMth;

	SELECT @sDateBeforeThreeMth = srtym.wStartDate
	FROM #sRecentThreeYearMth AS srtym
	WHERE srtym.RN = 2;

	SELECT @sEndDateOfThreeMth = CAST(srtym.wEndDateTime AS DATE)
    FROM #sRecentThreeYearMth AS srtym
    WHERE srtym.RN = 0;

	CREATE TABLE #sTmpTotalCommAmtRate(
		wRole varchar(30),
		wMaxCommAmt numeric(18,6)
	)
	INSERT INTO #sTmpTotalCommAmtRate VALUES ('MEMBER', 24000),('LEADER',36000),('MANAGER',70000)

	CREATE TABLE #sTmpCurrRateMth
	(
		wCurrCode VARCHAR(3),
		wFxRate   DECIMAL(18, 6)
	);

	INSERT INTO #sTmpCurrRateMth
	(
		wCurrCode,
		wFxRate
	)
	SELECT wCurrCode,
		   wFxRate
	FROM dbo.fnGetCurrList_All('', 'HKD', @pYearMth, '');

	SELECT wCurrCode,
           wCName,
           wEName,
           wFxRate,
           wFxRateDivide,
           wFxRate_Mth,
           wFxRateDivide_Mth,
           wToCurrCode,
           wCurrCodeAvailable
    INTO #sCurrLst
    FROM dbo.fnGetCurrList_All('', 'HKD', '', '');

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())

	CREATE TABLE #tmpCurrRateOpRoll(
		wCurrCode VARCHAR(3),
		wYearMth  VARCHAR(6),
		wFxRate DECIMAL(18, 6),
		wFxRate_Default DECIMAL(18, 6),
        PRIMARY KEY (wCurrCode, wYearMth)
	);

	INSERT INTO #tmpCurrRateOpRoll
	Select DF.wCurrCode, DF.wYearMth, CU.wFxRate, DF.DefaultFxRate From
	(
		Select distinct srtym.wYearMth AS wYearMth, CP1.wCurrCode, CP1.wToCurrCode, ISNULL(CP1.wFxRate, 1) AS DefaultFxRate  
		From dbo.mCurrencyPeriod CP1
		INNER JOIN #sRecentThreeYearMth AS srtym ON 1 = 1
		Where CP1.wToCurrCode ='HKD' and CP1.wType = 'DEFAULT'
	) AS DF Left Join
	(
		Select wYearMth, wCurrCode, wToCurrCode, wFxRate 
		From  dbo.mCurrencyPeriod
		Where wToCurrCode ='HKD' and wType = 'MONTH'
	) AS CU
	ON DF.wYearMth = CU.wYearMth AND DF.wCurrCode = CU.wCurrCode

	CREATE TABLE #sTmpMCommAdj(
		wTeamName NVARCHAR(40),
		wRate NUMERIC(12,6)
	)
	INSERT INTO #sTmpMCommAdj VALUES (N'A-JJ', 0.27)
	INSERT INTO #sTmpMCommAdj VALUES (N'A-冬', 0.27)
	INSERT INTO #sTmpMCommAdj VALUES (N'A-SUNNY', 0.27)
	INSERT INTO #sTmpMCommAdj VALUES (N'A-HUNK', 0.27)
	INSERT INTO #sTmpMCommAdj VALUES (N'A-BILLY', 0.27)
	INSERT INTO #sTmpMCommAdj VALUES (N'A-YAN', 0.27)
	INSERT INTO #sTmpMCommAdj VALUES (N'P-STEVEN', 0.75)
	INSERT INTO #sTmpMCommAdj VALUES (N'P-桃', 0.75)
	INSERT INTO #sTmpMCommAdj VALUES (N'P-CRYSTAL', 0.75)
	INSERT INTO #sTmpMCommAdj VALUES (N'P-LENG', 0.75)
	INSERT INTO #sTmpMCommAdj VALUES (N'P-EMILY', 0.75)
	INSERT INTO #sTmpMCommAdj VALUES (N'P-光', 0.75)
	INSERT INTO #sTmpMCommAdj VALUES (N'菲-A 李婉琪', 0.5)
	INSERT INTO #sTmpMCommAdj VALUES (N'菲-A 蔣永發', 0.5)
	INSERT INTO #sTmpMCommAdj VALUES (N'菲-P 李國民', 0.75)
	INSERT INTO #sTmpMCommAdj VALUES (N'菲-韓 李旼愛', 0.75)


	--***********Get Usr Team & Role******************************************
	--If member > Following Agent & LevelList
	DECLARE @pLineGrp		NVARCHAR(10) = '',
			@pRole			VARCHAR(10),			--身份 MEMBER | LEADER
			@pIsCurrent		VARCHAR(1),
			@pTeamList		VARCHAR(1000) = ''      --Filter Team

	SELECT @pRole = CASE WHEN etm.wRole LIKE '%MANAGER%' THEN 'MANAGER' ELSE etm.wRole END,
		   @sRole =  CASE WHEN etm.wRole LIKE '%MANAGER%' THEN 'MANAGER' ELSE etm.wRole END
    FROM dbo.eTeamMembers AS etm
    WHERE (etm.wUsrRID = @pUsrRid OR (ISNULL(@pUsrRid, 0) = 0))
          AND etm.wStatus = 'A'
          AND
          (
              (
                  etm.wYearMth = @pYearMth
                  AND @sIsCurrent = 'N'
              )
              OR
              (
                  etm.wYearMth = ''
                  AND @sIsCurrent = 'Y'
              )
          );

	IF (ISNULL(@pUsrRid, 0) = 0)
	BEGIN
		SET @sRole = '';
	    SET @pRole = 'LEADER';
	END

	CREATE TABLE #sAllTeamLeader
	(
		RowID    BIGINT,
		wRole    VARCHAR(30),
		wTeamRID BIGINT,
		wStatus  CHAR(1),
		wYearMth VARCHAR(6),
		wUsrRID  BIGINT
	);

	CREATE TABLE #sTeamStructure
	(
		wTeamRID      BIGINT,
		wGroupID      NVARCHAR(100),
		wLeaderRole   VARCHAR(30),
		wLeaderUsrRID BIGINT,		
		wMemberUsrRID BIGINT,
		wKPIDevelopmentRateType VARCHAR(10)
	);

	CREATE TABLE #sTeamRoleCommRate
	(
		wTeamRID      BIGINT,
		wRole   VARCHAR(30),
		wCommRate numeric(12,6)
	);

	-- Get Team Leader/Manager
	INSERT INTO #sAllTeamLeader
	(
		RowID,
		wRole,
		wTeamRID,
		wStatus,
		wYearMth,
		wUsrRID
	)
	SELECT etm.RowID,
		   etm.wRole,
		   etm.wTeamRID,
		   etm.wStatus,
		   etm.wYearMth,
		   etm.wUsrRID
	FROM dbo.eTeamMembers AS etm WITH (NOLOCK)
	WHERE (
			  (
				  @sIsCurrent = 'Y'
				  AND etm.wYearMth = ''
			  )
			  OR
			  (
				  @sIsCurrent = 'N'
				  AND etm.wYearMth = @sCurYearMth
			  )
		  )
		  AND etm.wStatus = 'A'
		  AND etm.wRole != 'MEMBER'
		  AND (etm.wUsrRID = @pUsrRid OR ISNULL(@pUsrRid, 0) = 0)
	UNION ALL
	SELECT vtm.RowID,
		   vtm.wRole,
		   vtm.wTeamRID,
		   vtm.wStatus,
		   vtm.wYearMth,
		   vtm.wUsrRID
	FROM arch.vwTeamMembers AS vtm WITH (NOLOCK)
	WHERE @sIsCurrent = 'N'
		  AND vtm.wYearMth = @sCurYearMth
		  AND vtm.wStatus = 'A'
		  AND vtm.wRole != 'MEMBER'
		  AND (vtm.wUsrRID = @pUsrRid OR ISNULL(@pUsrRid, 0) = 0);

		  --SELECT * FROM #sAllTeamLeader AS satl;

	--GetMDKPI_AgentFollow
	DECLARE @pJsonOutput NVARCHAR(MAX);
	EXEC spq.GetMDKPI_AgentFollow @pUsrRid = @pUsrRid,                       
								  @pYearMth = @sCurYearMth,               
								  @pLineGrp = @pLineGrp,                    
								  @pRole = @pRole,                  
								  @pIsCurrent = @sIsCurrent,                  
								  @pTeamList = '',                    
								  @pJsonOutput = @pJsonOutput OUTPUT;

		INSERT INTO #sTmpAgentFollow
		(
		    wTeamRID,
		    wGroupID,
		    wUsrRiD,
		    wRole,
		    wLvlAgentCodeIn,
		    wAgentCodeIn,
		    wIsFollow,
		    wKPIDevelopmentRateType,
			wIncludeCreditRatioTarget,
			wIsBossSpecial	
		)
		SELECT faf.wTeamRID,
			   faf.wGroupID,
			   faf.wUsrRiD,
			   faf.wRole,
			   faf.wLvlAgentCodeIn,
			   faf.wAgentCodeIn,
			   faf.wIsFollow,
			   faf.wKPIDevelopmentRateType,
			   faf.wIncludeCreditRatioTarget,
			   faf.wIsBossSpecial
		--FROM dbo.fnGetMDKPI_AgentFollow(@pUsrRid, @sCurYearMth, @pLineGrp, @pRole, @sIsCurrent, '') as faf
		FROM
		OPENJSON(@pJsonOutput)
		WITH
		(
			wTeamRID BIGINT '$.wTeamRID',
			wGroupID NVARCHAR(100) '$.wGroupID',
			wUsrRiD BIGINT '$.wUsrRiD',
			wRole VARCHAR(10) '$.wRole',
			wLvlAgentCodeIn VARCHAR(14) '$.wLvlAgentCodeIn',
			wAgentCodeIn VARCHAR(14) '$.wAgentCodeIn',
			wIsFollow VARCHAR(1) '$.wIsFollow', -- 'Y' = Follow Agent    
			wKPIDevelopmentRateType VARCHAR(10) '$.wKPIDevelopmentRateType',
			wIncludeCreditRatioTarget VARCHAR(1) '$.wIncludeCreditRatioTarget',
			wIsBossSpecial VARCHAR(1) '$.wIsBossSpecial'
		) AS faf
		WHERE faf.wRole = 'MEMBER'
		;

		--SELECT * FROM #sTmpAgentFollow AS staf WHERE staf.wRole = 'MEMBER';

		--Missing data follow agent
		;WITH cteAgentFollow AS (
			SELECT staf.wAgentCodeIn,staf.wUsrRiD, staf.wTeamRID 
			FROM #sTmpAgentFollow AS staf 
			WHERE staf.wLvlAgentCodeIn = staf.wAgentCodeIn 
			GROUP BY staf.wAgentCodeIn,staf.wUsrRiD, staf.wTeamRID
		), cteAgentRollDayCount AS (
			SELECT caf.wAgentCodeIn, COUNT(DISTINCT mabrd.wDate) AS wRollDayCount
			FROM cteAgentFollow caf 
			LEFT JOIN dbo.mAgentBalRollingDay AS mabrd ON mabrd.wAgentCodeIn = caf.wAgentCodeIn
			GROUP BY caf.wAgentCodeIn
		)
		INSERT INTO #sTmpAgentMiss
		(
		    wAgentCodeIn,
		    wUsrRID,
		    wTeamRID,
		    wIsNickName,
		    wIsNationality,
		    wRollAmtHKD
		)
		SELECT caf.wAgentCodeIn, caf.wUsrRiD, caf.wTeamRID, 
			(CASE WHEN ISNULL(ma.wNickName,'') = '' THEN 'Y' ELSE 'N' END) AS wIsNickName,
			(CASE WHEN (ISNULL(ma.wNationality,'') = '' OR (ISNULL(ma.wNationality,'') = 'CHN' AND ISNULL(mae.wProvinceCode,'') = '')) THEN 'Y' ELSE 'N' END) AS wIsNationality,
			0
		FROM cteAgentFollow caf
		INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = caf.wAgentCodeIn
		INNER JOIN dbo.mAgentExt AS mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
		INNER JOIN cteAgentRollDayCount AS ardc ON ardc.wAgentCodeIn = caf.wAgentCodeIn
		WHERE (ISNULL(ma.wNickName,'') = '' OR (ISNULL(ma.wNationality,'') = '' OR (ISNULL(ma.wNationality,'') = 'CHN' AND ISNULL(mae.wProvinceCode,'') = ''))) AND ardc.wRollDayCount >= 3

		----/*  For Testing
		--INSERT INTO #sTmpAgentMiss
		--(
		--    wAgentCodeIn,
		--    wUsrRID,
		--    wTeamRID,
		--    wIsNickName,
		--    wIsNationality,
		--    wRollAmtHKD
		--)
		--VALUES
		--(   '1000034763',  -- wAgentCodeIn - varchar(14)
		--    1000002390,   -- wUsrRID - bigint
		--    10000000010080,   -- wTeamRID - bigint
		--    'Y',  -- wIsNickName - char(1)
		--    '',  -- wIsNationality - char(1)
		--    10000 -- wRollAmtHKD - numeric(22, 4)
		-- )
		--*/
		--
		INSERT INTO #sTeamStructure
		(
			wTeamRID,
			wGroupID,
			wLeaderRole,
			wLeaderUsrRID,
			wMemberUsrRID,
			wKPIDevelopmentRateType
		)
		SELECT DISTINCT
			   satl.wTeamRID,
			   mt.wGroupID,
			   satl.wRole,
			   satl.wUsrRID,
			   staf.wUsrRiD,
			   mt.wKPIDevelopmentRateType
		FROM #sAllTeamLeader AS satl
		LEFT JOIN #sTmpAgentFollow AS staf
			ON staf.wTeamRID = satl.wTeamRID
		LEFT JOIN dbo.mTeam AS mt ON mt.RowId = satl.wTeamRID;

		UPDATE tmp SET 
			tmp.wLeaderRole = 'MANAGER'
		FROM #sTeamStructure tmp
		WHERE tmp.wLeaderRole LIKE '%MANAGER%';

		WITH cteIsDevelop AS (
			SELECT sts.wLeaderUsrRID FROM #sTeamStructure AS sts WHERE sts.wKPIDevelopmentRateType = 'DEVELOP'
		)
		UPDATE sts SET sts.wKPIDevelopmentRateType = 'DEVELOP'
		FROM #sTeamStructure AS sts
		INNER JOIN cteIsDevelop AS id ON id.wLeaderUsrRID = sts.wLeaderUsrRID;

		--SELECT * FROM #sTeamStructure AS sts;

    INSERT INTO #sTmpAgentList
            ( wUsrRiD,
              wRole,
              wAgentCodeIn,
              wTeamRID
	   )
            SELECT  wUsrRiD ,
                    wRole ,
                    wAgentCodeIn ,
                    wTeamRID
            FROM    #sTmpAgentFollow
            WHERE   wIsFollow = 'Y';

	--取戶口的所有下線
    INSERT  INTO #sTmpGrpLevelList
            ( wAgentCodeIn ,
              wLvlAgentCodeIn ,
              wUsrRiD ,
              wRole
	   )
            SELECT  wAgentCodeIn ,
                    wLvlAgentCodeIn ,
                    wUsrRiD ,
                    wRole
            FROM    #sTmpAgentFollow;

	SELECT DISTINCT
           wAgentCodeIn
    INTO #sAgentList
    FROM #sTmpGrpLevelList;	

	/****************************************Return Result********************************************/

	--Marker List
	CREATE TABLE #sAgentAPIMarkerLst(
		wAgentCodeIn VARCHAR(14),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName        NVARCHAR(50),
		wAgentNickName     NVARCHAR(40),
		wAmount NUMERIC(18,4),
		wAmountHKD NUMERIC(18,4),
		wOutStandingAmt NUMERIC(18,4),
		wOutStandingAmtHKD NUMERIC(18,4),
		wCurrCode VARCHAR(3),
		wRefNo VARCHAR(20),
		wStatus CHAR(1),
		wOutStandingComm NUMERIC(18,4),
		wCheckOutDateTime DATETIME2(7),
		wLatestReturnDateTime DATETIME2(7),
		wIsCurMthIOU char(1),
		wIsCurMthRTN char(1)
	)

	INSERT INTO #sAgentAPIMarkerLst
	(
	    wAgentCodeIn,wAgentCode_Display,wAgentCName,wAgentNickName,
	    wAmount, wAmountHKD, wOutStandingAmt, wOutStandingAmtHKD, wCurrCode,wRefNo,wStatus,wOutStandingComm,wCheckOutDateTime,wLatestReturnDateTime,wIsCurMthIOU,wIsCurMthRTN
	)
	SELECT sal.wAgentCodeIn, ma.wAgentCode_Display, ma.wCName, ma.wNickName,
		mai.wAmount, mai.wAmount * (CASE WHEN mai.wRateType = 'D' THEN (1/scr.wFxRate) ELSE mai.wFxRate END), 
		mai.wOutstanding,mai.wOutstanding * (CASE WHEN mai.wRateType = 'D' THEN (1/scr.wFxRate) ELSE mai.wFxRate END),
		mai.wCurrCode, mai.wRefNo, 'O', 0, mai.wCheckOutDateTime, mai.wLastSettleDt, (CASE WHEN mai.wCurDateTime BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime THEN 'Y' ELSE 'N' END), 'N'
	FROM #sAgentList AS sal
	INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = sal.wAgentCodeIn
	INNER JOIN dbo.mAgentIOU AS mai ON mai.wAgentCodeIn = sal.wAgentCodeIn
	LEFT JOIN #sCurrRate scr ON mai.wCurrCode = scr.wToCurrCode
	
	--;WITH cteIOUTran AS (
		--	SELECT stit.wAgentCodeIn, stit.wRefNo, MAX(stit.wLastSettleDate) AS wLastSettleDate, stit.wCurrCode, MAX(stit.wOrgCommAmt) AS wOrgCommAmt, MAX(stit.wIsCurMthSettle) AS wIsCurMthSettle, MAX(stit.wIsCurMthIOU) AS wIsCurMthIOU
		--	FROM #sTmpIOUTran AS stit
		--	LEFT JOIN #sAgentAPIMarkerLst AS saaml ON stit.wAgentCodeIn = saaml.wAgentCodeIn AND saaml.wRefNo = stit.wRefNo
		--	WHERE stit.wIsCurMthSettle = 'Y' AND saaml.wRefNo IS NULL
		--	GROUP BY stit.wAgentCodeIn, stit.wRefNo , stit.wCurrCode
		--)
		--INSERT INTO #sAgentAPIMarkerLst
		--(
		--    wAgentCodeIn,wAgentCode_Display,wAgentCName,wAgentNickName,
		--    wAmount, wAmountHKD, wOutStandingAmt, wOutStandingAmtHKD, wCurrCode,wRefNo,wStatus,wOutStandingComm,wCheckOutDateTime,wLatestReturnDateTime,wIsCurMthIOU,wIsCurMthRTN
		--)
		--SELECT sal.wAgentCodeIn, ma.wAgentCode_Display, ma.wCName, ma.wNickName,
		--	ISNULL(eit.wAmount, esit.wAmount),ISNULL(eit.wAmount, esit.wAmount) * (CASE WHEN ISNULL(eit.wRateType,esit.wRateType) = 'D' THEN (1/scr.wFxRate) ELSE ISNULL(eit.wFxRate,esit.wFxRate) END), 0,0, cit.wCurrCode, cit.wRefNo, 'C', 
		--	cit.wOrgCommAmt, ISNULL(eit.wCheckOutDateTime, esit.wCheckOutDateTime), cit.wLastSettleDate,
		--	cit.wIsCurMthIOU,cit.wIsCurMthSettle
		--FROM #sAgentList AS sal
		--INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = sal.wAgentCodeIn 
		--INNER JOIN cteIOUTran cit ON cit.wAgentCodeIn = ma.wAgentCodeIn
		--LEFT JOIN #sCurrRate scr ON cit.wCurrCode = scr.wToCurrCode
		--LEFT JOIN dbo.eIOUTran AS eit ON eit.wRefNo = cit.wRefNo AND RIGHT(eit.wTranType, 1) = 'O'
		--LEFT JOIN dbo.eSpecialIOUTran AS esit ON esit.wRefNo = cit.wRefNo AND RIGHT(esit.wTranType, 1) = 'O'

	;WITH cteUsrTeam AS (
			SELECT staf.wUsrRiD, MIN(staf.wTeamRID) AS wTeamRID FROM #sTmpAgentFollow AS staf
			GROUP BY staf.wUsrRiD
	),
	cteTmpIOUComm AS (
		SELECT stit.wRefNo, MAX(stit.wOrgCommAmt) AS wOrgCommAmt
		FROM #sTmpIOUTran AS stit
		GROUP BY stit.wRefNo
	)
	UPDATE saaml SET 
		saaml.wOutStandingComm = ISNULL(cioc.wOrgCommAmt, ISNULL(emca.wOrgCommAmt,0) * (CASE WHEN emca.wYear + emca.wMonth < '201901' AND @pYearMth > '201812' THEN ISNULL(stmca.wRate,1) ELSE 1 END))
	FROM #sAgentAPIMarkerLst AS saaml
	INNER JOIN #sTmpGrpLevelList AS stgll ON stgll.wAgentCodeIn = saaml.wAgentCodeIn
	LEFT JOIN cteTmpIOUComm cioc ON cioc.wRefNo = saaml.wRefNo
	LEFT JOIN dbo.eMDIOUCommAmt AS emca ON emca.wRefNo = saaml.wRefNo AND emca.wIsCurMthIOU = 'Y'
	LEFT JOIN cteUsrTeam cut ON cut.wUsrRiD = stgll.wUsrRiD
	LEFT JOIN dbo.mTeam AS mt ON mt.RowId = cut.wTeamRID
	LEFT JOIN #sTmpMCommAdj AS stmca ON stmca.wTeamName = mt.wName;

	DECLARE @sOutStandingAmtHKD NUMERIC(22,4), @sOutStandingComm NUMERIC(22,4)
	SELECT @sOutStandingAmtHKD = SUM(saaml.wOutStandingAmtHKD), @sOutStandingComm = SUM(saaml.wOutStandingComm)
		FROM #sAgentAPIMarkerLst AS saaml
		WHERE saaml.wStatus = 'O'
	--End marker list

	;WITH cteIOUSum AS (
		SELECT eit.wAgentCodeIn,
		SUM(eit.wAmount * (CASE WHEN eit.wRateType = 'D' THEN (1/scr.wFxRate) ELSE eit.wFxRate END)) AS wMarkerAmtHKD
		FROM #sAgentList AS sal
		INNER JOIN dbo.eIOUTran AS eit ON sal.wAgentCodeIn = eit.wAgentCodeIn AND RIGHT(eit.wTranType, 1) = 'O'
		LEFT JOIN dbo.mSettlePeriod AS msp ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
		LEFT JOIN #sCurrRate scr ON eit.wCurrCode = scr.wToCurrCode
		WHERE msp.wYear = @pYear
		GROUP BY eit.wAgentCodeIn
		UNION
		SELECT eit.wAgentCodeIn,
		SUM(eit.wAmount * (CASE WHEN eit.wRateType = 'D' THEN (1/scr.wFxRate) ELSE eit.wFxRate END)) AS wMarkerAmtHKD
		FROM #sAgentList AS sal
		INNER JOIN dbo.eSpecialIOUTran AS eit ON sal.wAgentCodeIn = eit.wAgentCodeIn AND RIGHT(eit.wTranType, 1) = 'O'
		LEFT JOIN dbo.mSettlePeriod AS msp ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
		LEFT JOIN #sCurrRate scr ON eit.wCurrCode = scr.wToCurrCode
		WHERE eit.wRollSource NOT IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','MTHINT_M','HOLD_STORE','MTHINT')
		AND msp.wYear = @pYear
		GROUP BY eit.wAgentCodeIn
	),
	cteTotalIOUSum AS (
		SELECT stgll.wLvlAgentCodeIn,
			   SUM(cis.wMarkerAmtHKD)    AS wMarkerAmtHKD
		FROM #sTmpGrpLevelList AS stgll
		INNER JOIN cteIOUSum AS cis ON cis.wAgentCodeIn = stgll.wAgentCodeIn
		GROUP BY stgll.wLvlAgentCodeIn
	),
	cteOutstandingIOU AS (
		SELECT * FROM #sAgentAPIMarkerLst AS saaml
		LEFT JOIN dbo.mSettlePeriod AS msp ON saaml.wCheckOutDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
		WHERE msp.wYear = @pYear
	)
	INSERT INTO #sRtn
	(
		wAgentCodeIn, wAgentCode_Display, wAgentCName, wAgentNickName, wOutStandingAmtHKD, wOutStandingComm, wMarkerAmtHKD
	)
	SELECT stgll.wLvlAgentCodeIn,
		   ma.wAgentCode_Display,
		   ma.wCName,
		   ma.wNickName,
		   ROUND(ISNULL(SUM(saaml.wOutStandingAmtHKD), 0) / 10000, 0, 1) AS wOutStandingAmtHKD,
		   ROUND(ISNULL(SUM(saaml.wOutStandingComm), 0), 0, 1)           AS wOutStandingComm,
		   ROUND(ISNULL(MAX(cis.wMarkerAmtHKD), 0) / 10000, 0, 1)        AS wMarkerAmtHKD
	FROM #sTmpGrpLevelList        AS stgll
	INNER JOIN dbo.mAgent AS ma 
		ON ma.wAgentCodeIn = stgll.wLvlAgentCodeIn
	LEFT JOIN cteOutstandingIOU AS saaml
		ON stgll.wAgentCodeIn = saaml.wAgentCodeIn
	LEFT JOIN cteTotalIOUSum      AS cis
		ON cis.wLvlAgentCodeIn = stgll.wLvlAgentCodeIn
	GROUP BY stgll.wLvlAgentCodeIn,
                ma.wAgentCode_Display,
                ma.wCName,
                ma.wNickName;

	SELECT * FROM #sRtn AS sr;

	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
        DROP TABLE #sAgentList;
    IF OBJECT_ID('tempdb..#sTeamRoleCommRate') IS NOT NULL
        DROP TABLE #sTeamRoleCommRate;
    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
        DROP TABLE #sTmpAgentFollow;
    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
        DROP TABLE #sTmpAgentList;
    IF OBJECT_ID('tempdb..#sTmpAgentRollTran') IS NOT NULL
        DROP TABLE #sTmpAgentRollTran;
    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
        DROP TABLE #sTmpGrpLevelList;
    IF OBJECT_ID('tempdb..#sTmpMDCommTran') IS NOT NULL
        DROP TABLE #sTmpMDCommTran;
	IF OBJECT_ID('tempdb..#sTmpIOUTran') IS NOT NULL
        DROP TABLE #sTmpIOUTran;
	IF OBJECT_ID('tempdb..#sTmpMDCommTranRoll') IS NOT NULL
        DROP TABLE #sTmpMDCommTranRoll;
	IF OBJECT_ID('tempdb..#sTmpMDCommRateTran') IS NOT NULL
        DROP TABLE #sTmpMDCommRateTran;
	IF OBJECT_ID('tempdb..#sTmpMDCommRateRoll') IS NOT NULL
        DROP TABLE #sTmpMDCommRateRoll;
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
	IF OBJECT_ID('tempdb..#sTmpTotalCommAmtRate') IS NOT NULL
		DROP TABLE #sTmpTotalCommAmtRate;
	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn;
	IF OBJECT_ID('tempdb..#sTmpLocationColor') IS NOT NULL
		DROP TABLE #sTmpLocationColor;
	IF OBJECT_ID('tempdb..#sTmpTypeColor') IS NOT NULL
		DROP TABLE #sTmpTypeColor;
	IF OBJECT_ID('tempdb..#sAllTeamLeader') IS NOT NULL
		DROP TABLE #sAllTeamLeader;
	IF OBJECT_ID('tempdb..#sTeamStructure') IS NOT NULL
		DROP TABLE #sTeamStructure;
	IF OBJECT_ID('tempdb..#sTeamMember') IS NOT NULL
		DROP TABLE #sTeamMember;
	IF OBJECT_ID('tempdb..#sReturnRowID') IS NOT NULL
		DROP TABLE #sReturnRowID;
	IF OBJECT_ID('tempdb..#sExcludedIOU') IS NOT NULL
		DROP TABLE #sExcludedIOU;
	IF OBJECT_ID('tempdb..#tmpCurrRateOpRoll') IS NOT NULL
		DROP TABLE #tmpCurrRateOpRoll;
	IF OBJECT_ID('tempdb..#sTmpMDCommRateTranByTeam') IS NOT NULL
		DROP TABLE #sTmpMDCommRateTranByTeam;
	IF OBJECT_ID('tempdb..#sRecentThreeYearMth') IS NOT NULL
		DROP TABLE #sRecentThreeYearMth;
	IF OBJECT_ID('tempdb..#sAllThreeMthRolling') IS NOT NULL
		DROP TABLE #sAllThreeMthRolling;
	IF OBJECT_ID('tempdb..#sAllThreeMthCreditTran') IS NOT NULL
		DROP TABLE #sAllThreeMthCreditTran;
	IF OBJECT_ID('tempdb..#sRollingIn90Days') IS NOT NULL
		DROP TABLE #sRollingIn90Days;
	IF OBJECT_ID('tempdb..#sLostAgent') IS NOT NULL
		DROP TABLE #sLostAgent;
	IF OBJECT_ID('tempdb..#sCreditRollingRatio') IS NOT NULL
		DROP TABLE #sCreditRollingRatio;
	IF OBJECT_ID('tempdb..#sTmpOpRollTran') IS NOT NULL
		DROP TABLE #sTmpOpRollTran;
	IF OBJECT_ID('tempdb..#sTmpCreditTranResult') IS NOT NULL
		DROP TABLE #sTmpCreditTranResult;
	IF OBJECT_ID('tempdb..#sToDoLst') IS NOT NULL
		DROP TABLE #sToDoLst;
	IF OBJECT_ID('tempdb..#sTmpCurrRateMth') IS NOT NULL
		DROP TABLE #sTmpCurrRateMth;
	IF OBJECT_ID('tempdb..#sTempAllCreditTran') IS NOT NULL
		DROP TABLE #sTempAllCreditTran;
	IF OBJECT_ID('tempdb..#sCurrLst') IS NOT NULL
		DROP TABLE #sCurrLst;
	IF OBJECT_ID('tempdb..#tmpCreditTran') IS NOT NULL
		DROP TABLE #tmpCreditTran
	IF OBJECT_ID('tempdb..#tmpCreditTranPreset') IS NOT NULL
		DROP TABLE #tmpCreditTranPreset
	IF OBJECT_ID('tempdb..#sTmpAgentMiss')IS NOT NULL
		DROP TABLE #sTmpAgentMiss
	IF OBJECT_ID('tempdb..#sCreditTran')IS NOT NULL
		DROP TABLE #sCreditTran
	IF OBJECT_ID('tempdb..#sAgentAPIMarkerLst')IS NOT NULL
		DROP TABLE #sAgentAPIMarkerLst
	IF OBJECT_ID('tempdb..#sTeamRoleCommRate')IS NOT NULL
		DROP TABLE #sTeamRoleCommRate
	IF OBJECT_ID('tempdb..#sTmpOpCommUser')IS NOT NULL
		DROP TABLE #sTmpOpCommUser
	IF OBJECT_ID('tempdb..#sTmpMCommAdj')IS NOT NULL
		DROP TABLE #sTmpMCommAdj;
	IF OBJECT_ID('tempdb..#sYTACNYAgentCnt') IS NOT NULL
		DROP TABLE #sYTACNYAgentCnt;
	IF OBJECT_ID('tempdb..#sLastRolling') IS NOT NULL
		DROP TABLE #sLastRolling;
	IF OBJECT_ID('tempdb..#sTmpOptCNYRolling') IS NOT NULL
		DROP TABLE #sTmpOptCNYRolling;

END











GO
