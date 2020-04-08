SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetRptMDKPIIOUComm_temp](
	@pUsrRid BIGINT,
	@pYearMth VARCHAR(6),
	@pRptType VARCHAR(1) = ''
)
AS
--DECLARE @pUsrRid BIGINT = 0,
--        @pYearMth VARCHAR(6) = '201811',
--		@pRptType VARCHAR(1) = 'Y'
-- EXEC [spa].[SetProcessMDKPIComm] 1000001414, '201510','Y','API'
BEGIN

	SET NOCOUNT ON;

	DECLARE @sRtn TABLE
	(
		wUsrRid            BIGINT,
		wUsrCName          NVARCHAR(30),
		wTeamRID           BIGINT,
		wTeamName          NVARCHAR(40),
		wAgentCodeIn       VARCHAR(14),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName        NVARCHAR(50),
		wCheckOutDateTime  DATETIME2(7),
		wYearMth           VARCHAR(6),
		wRefNo             VARCHAR(50),
		wAmountHKD         NUMERIC(22, 4),
		wOutStandingAmtHKD NUMERIC(22, 4),
		wOrgCommAmt        NUMERIC(18, 4),
		wCurMthSetAmtHKD   NUMERIC(38, 4),
		wReturnMCommRate   NUMERIC(12, 6),
		wReturnIOUCommAmt  NUMERIC(38, 6)
	);
	--SELECT * FROM @sRtn AS sr;
	--RETURN;

	DECLARE @sRole varchar(30) = 'MEMBER', @sHaveHistory CHAR(1) = 'N';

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

	CREATE TABLE #sRtn
	(
		wUsrRid            BIGINT,
		wUsrCName          NVARCHAR(30),
		wTeamRID           BIGINT,
		wTeamName          NVARCHAR(40),
		wAgentCodeIn       VARCHAR(14),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName        NVARCHAR(50),
		wCheckOutDateTime  DATETIME2(7),
		wYearMth           VARCHAR(6),
		wRefNo             VARCHAR(50),
		wAmountHKD         NUMERIC(22, 4),
		wOutStandingAmtHKD NUMERIC(22, 4),
		wOrgCommAmt        NUMERIC(18, 4),
		wCurMthSetAmtHKD   NUMERIC(38, 4),
		wReturnMCommRate   NUMERIC(12, 6),
		wReturnIOUCommAmt  NUMERIC(38, 6)
	);

	
	--跟進戶口連下線
    CREATE TABLE #sTmpAgentFollow (
		wTeamRID					BIGINT,
		wGroupID					NVARCHAR(100),
		wUsrRiD						BIGINT,
		wRole						VARCHAR(30),
		wLvlAgentCodeIn				VARCHAR(14),
		wAgentCodeIn				VARCHAR(14),
		wIsFollow					VARCHAR(1),
		wKPIDevelopmentRateType		VARCHAR(10),
		wIncludeCreditRatioTarget	VARCHAR(1),
		wIsBossSpecial				VARCHAR(1)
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

	CREATE TABLE #sTmpMDCommRateTranByTeam(
		wUsrRID bigint,
		wTeamRID bigint,
		wActiveCommRate numeric(12,6)
	)

	CREATE TABLE #sTeamReturnMCommSet(
		wTeamRID bigint,
		wRole varchar(30),
		wCommRate numeric(18,4)
	);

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
		wRollIOUAmtHKD numeric(22,4)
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
		wRollIOUComm numeric(22,4)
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
		wOpRollAmtHKD numeric(22,4)
	)

	CREATE TABLE #sTmpMDCommRateTran(
		wUsrRID bigint,
		wIOUAmtHKD numeric(22,4),
		wOp_IOUAmtHKD numeric(22,4),
		wSettleIOUAmtHKD numeric(22,4),
		wReturnMRate numeric(22,6),
		wReturnMCommRate numeric(12,6),
		wAgentCount int,
		wActiveCount int,
		wLoseCount int,
		wActiveRate numeric(12,6),
		wActiveCommRate numeric(12,6),
		wCreditRatioTargetCount INT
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
		wRollAmtHKD numeric(22,4)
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

	INSERT INTO #sTmpTypeColor VALUES (1,'A',N'A','rgb(114, 102, 186)')
	INSERT INTO #sTmpTypeColor VALUES (2,'B',N'B','rgb(23, 180, 152)')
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
		Select distinct @sCurYearMth AS wYearMth, CP1.wCurrCode, CP1.wToCurrCode, ISNULL(CP1.wFxRate, 1) AS DefaultFxRate  
		From dbo.mCurrencyPeriod CP1
		Where CP1.wToCurrCode ='HKD' and CP1.wType = 'DEFAULT'
	) AS DF Left Join
	(
		Select wYearMth, wCurrCode, wToCurrCode, wFxRate 
		From  dbo.mCurrencyPeriod
		Where wToCurrCode ='HKD' and wType = 'MONTH'
	) AS CU
	ON DF.wYearMth = CU.wYearMth AND DF.wCurrCode = CU.wCurrCode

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

	--***********Get Usr Team & Role******************************************
	--If member > Following Agent & LevelList
	DECLARE @pLineGrp		NVARCHAR(10) = '',
			@pRole			VARCHAR(10),			--身份 MEMBER | LEADER
			@pIsCurrent		VARCHAR(1),
			@pTeamList		VARCHAR(1000) = ''      --Filter Team

	SELECT @pRole = etm.wRole,
		   @sRole =  etm.wRole
    FROM dbo.eTeamMembers AS etm
    WHERE etm.wUsrRID = @pUsrRid OR (ISNULL(@pUsrRid, 0) = 0)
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
		FROM dbo.fnGetMDKPI_AgentFollow(@pUsrRid, @sCurYearMth, @pLineGrp, @pRole, @sIsCurrent, '') as faf
		WHERE faf.wRole = 'MEMBER'

		--SELECT * FROM #sTmpAgentFollow AS staf WHERE staf.wRole = 'MEMBER';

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
		LEFT JOIN dbo.mTeam AS mt ON mt.RowID = satl.wTeamRID;

		--SELECT * FROM #sTeamStructure AS sts;

		INSERT INTO #sTmpMDCommRateTran
		(
		    wUsrRID,
		    wIOUAmtHKD,
		    wSettleIOUAmtHKD,
		    wReturnMRate,
			wReturnMCommRate,
		    wAgentCount,
		    wActiveCount,
		    wLoseCount,
		    wActiveRate,
			wActiveCommRate,
			wCreditRatioTargetCount
		)
		SELECT staf.wUsrRiD, 0, 0, 0, 0, COUNT(DISTINCT staf.wLvlAgentCodeIn), 0, 0, 0, 0, 0
		FROM #sTmpAgentFollow AS staf
		GROUP BY staf.wUsrRiD;

		--SELECT * FROM #sTmpMDCommRateTran AS stmcrt ORDER BY stmcrt.wUsrRID;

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

	--獲取戶口的所有下線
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

	--****Check agent more than 1 follower  (Carey)*********************

	--*****TeamRoles Comm (Carey)**********************
	--#sTeamReturnMCommSet , wKPIType = 'RollComm_MD', if m team more than 1 leader / manager(include SR.1,SR.2), commRate = commRate/Count

	--SELECT @sHaveHistory = IIF(COUNT(1) > 0, 'Y', 'N') FROM dbo.eMDCommTran AS emct WHERE emct.wYear + emct.wMonth = @pYearMth;
	IF(SELECT COUNT(1) FROM dbo.eMDIOUCommAmt WHERE wYear=LEFT(@pYearMth,4) AND wMonth=RIGHT(@pYearMth,2))>0
	BEGIN
	SET  @sHaveHistory= 'Y'		  	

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

     DECLARE @ploopNum INT=1;

	 DECLARE @tmpRtn TABLE(
			RowNum  INT,
			wUsrRid BIGINT,
			wRefNo VARCHAR(15),
			wMType VARCHAR(50),
			wOrgCommAmt  NUMERIC(18,4),
			wAmountHKD NUMERIC(18,4),
			wOutStandingAmtHKD  NUMERIC(18,4),
			wCurMthSetAmtHKD NUMERIC(18,4),
			wReturnIOUCommAmt NUMERIC(18,4)
	);
 
 WITH cteAmtData as(
 	 SELECT eica.wFollowUsrRid  AS wUsrRid,	 		
	 eica.wRefNo,
	 eica.wMType,
	MAX(ISNULL(eica.wOrgCommAmt, 0)) AS wOrgCommAmt,
	SUM(eica.wAmountHKD) AS wAmountHKD,	
	SUM(eica.wAmountHKD-eica.wTotSetAmtHKD) AS wOutStandingAmtHKD,
	SUM(eica.wTotSetAmtHKD) AS wCurMthSetAmtHKD,
	SUM(IIF(eica.wIsCurMthIOU='Y',eica.wOrgCommAmt,0)) AS wReturnIOUCommAmt
	FROM eMDIOUCommAmt eica
	WHERE eica.wYear+eica.wMonth=@pYearMth
	GROUP BY eica.wRefNo,
	eica.wYear + eica.wMonth,
	eica.wFollowUsrRiD,
	eica.wMType
	)
	INSERT INTO @tmpRtn	
	SELECT ROW_NUMBER ( )OVER (ORDER BY wUsrRid) AS RowNum,	eica.* FROM cteAmtData eica
	
	
WHILE @ploopNum<=(SELECT COUNT(1) FROM @tmpRtn)
BEGIN
	IF (SELECT wMType FROM @tmpRtn WHERE RowNum=@ploopNum)='SIOU'
	BEGIN
		WITH cteMCommRate AS(
			select DISTINCT eica.wUsrRid AS wUsrRid,		
			ISNULL(MAX(ett.wPoint), 0) AS wReturnMCommRate FROM @tmpRtn eica 
			INNER JOIN #sTeamStructure AS sts ON sts.wMemberUsrRID = eica.wUsrRid 
			LEFT JOIN dbo.eTeamTarget ett ON IIF((eica.wCurMthSetAmtHKD/eica.wAmountHKD*100) < 0,0,(eica.wCurMthSetAmtHKD/eica.wAmountHKD*100)) >= ett.wTarget 
			AND ett.wKPIType = 'RollComm_MD' AND ett.wStatus = 'A' AND ett.wType = 'KPI_RETURNM' AND ett.wGroupID = sts.wGroupID
			WHERE eica.RowNum=@ploopNum   AND ett.wTeamRid = 0  AND  ett.wYearMth = @pYearMth 
			GROUP BY eica.wUsrRid 
		)
	INSERT INTO @sRtn
		SELECT DISTINCT eica.wUsrRid AS wUsrRid,		
				mu.wCName AS wUsrCName,
				sts.wTeamRID AS wTeamRID,
				mt.wName AS wTeamName,			
				esiou.wAgentCodeIn AS wAgentCodeIn,		
				ma.wAgentCode_Display AS wAgentCode_Display,
				ma.wCName AS wAgentCName,	
				esiou.wCurDateTime AS wCheckOutDateTime,
				@pYearMth AS wYearMth,
				eica.wRefNo  AS wRefNo,
				eica.wAmountHKD AS wAmountHKD,
				eica.wOutStandingAmtHKD AS  wOutStandingAmtHKD,
				eica.wOrgCommAmt AS wOrgCommAmt,
				eica.wCurMthSetAmtHKD AS  wCurMthSetAmtHKD,
				cteMcomm.wReturnMCommRate AS wReturnMCommRate,
				eica.wReturnIOUCommAmt AS wReturnIOUCommAmt
		 FROM @tmpRtn  eica
		 INNER JOIN eSpecialIOUTran esiou ON esiou.wRefNo= eica.wRefNo AND esiou.wTranType LIKE '%O'
		 INNER JOIN dbo.mUsr mu ON eica.wUsrRid=mu.RowID	
		 INNER JOIN #sTeamStructure AS sts ON sts.wMemberUsrRID = eica.wUsrRid
	 	 INNER JOIN dbo.mTeam mt ON sts.wTeamRID=mt.RowID
	   	 INNER JOIN dbo.mAgent ma ON esiou.wAgentCodeIn=ma.wAgentCodeIn
		 LEFT JOIN cteMCommRate cteMComm ON cteMcomm.wUsrRid = eica.wUsrRid
		 WHERE eica.RowNum=@ploopNum		
		
			   
	END
	ELSE IF (SELECT wMType FROM @tmpRtn WHERE RowNum=@ploopNum)='IOU'
	BEGIN
	
		WITH cteMCommRate AS(
			select DISTINCT eica.wUsrRid AS wUsrRid,		
			ISNULL(MAX(ett.wPoint), 0) AS wReturnMCommRate FROM @tmpRtn eica 
			INNER JOIN #sTeamStructure AS sts ON sts.wMemberUsrRID = eica.wUsrRid 
			LEFT JOIN dbo.eTeamTarget ett ON IIF((eica.wCurMthSetAmtHKD/eica.wAmountHKD*100) < 0,0,(eica.wCurMthSetAmtHKD/eica.wAmountHKD*100)) >= ett.wTarget 
			AND ett.wKPIType = 'RollComm_MD' AND ett.wStatus = 'A' AND ett.wType = 'KPI_RETURNM' AND ett.wGroupID = sts.wGroupID
			WHERE eica.RowNum=@ploopNum  AND ett.wTeamRid = 0  AND  ett.wYearMth = @pYearMth 
			GROUP BY eica.wUsrRid 
		)
		INSERT INTO @sRtn
	   	SELECT  DISTINCT eica.wUsrRid AS wUsrRid,		
				mu.wCName AS wUsrCNameeiou,
				sts.wTeamRID AS wTeamRID,
				mt.wName AS wTeamName,			
				eiou.wAgentCodeIn AS wAgentCodeIn,		
				ma.wAgentCode_Display AS wAgentCode_Display,
				ma.wCName AS wAgentCName,	
				eiou.wCurDateTime AS wCheckOutDateTime,
				@pYearMth AS wYearMth,
				eica.wRefNo  AS wRefNo,
				eica.wAmountHKD AS wAmountHKD,
				eica.wOutStandingAmtHKD AS  wOutStandingAmtHKD,
				eica.wOrgCommAmt AS wOrgCommAmt,
				eica.wCurMthSetAmtHKD AS  wCurMthSetAmtHKD,
				cteMcomm.wReturnMCommRate AS wReturnMCommRate	,
			    eica.wReturnIOUCommAmt AS wReturnIOUCommAmt
		 FROM @tmpRtn  eica
		 INNER JOIN eIOUTran eiou ON eiou.wRefNo= eica.wRefNo AND eiou.wTranType LIKE '%O'
		 INNER JOIN dbo.mUsr mu ON eica.wUsrRid=mu.RowID	
		 INNER JOIN #sTeamStructure AS sts ON sts.wMemberUsrRID = eica.wUsrRid 
	 	 INNER JOIN dbo.mTeam mt ON sts.wTeamRID=mt.RowID
	     INNER JOIN dbo.mAgent ma ON eiou.wAgentCodeIn=ma.wAgentCodeIn   
		 LEFT JOIN cteMCommRate cteMComm ON cteMcomm.wUsrRid = eica.wUsrRid
	     WHERE eica.RowNum=@ploopNum  
	                                                    
    END

SET @ploopNum=@ploopNum+1;
end
	
	

	SELECT * FROM @sRtn;
	--*/
	

	END


	IF (@sHaveHistory = 'N')
	BEGIN 
	-- Calculation Logic
	    --*****GetAgent Rolling (David)****************************************** 
	    	--INSERT INTO #sTmpAgentRollTran by agent, Type(A,B,Y), wCurr, wLocation(包海外), W/L
	    	--sum rollingCash & RollingM (現金 = (CASH, CAPITAL, MIOU月息) MARKER = (IOU, CIOU))
	    	WITH cteRollingAB AS
	        (
	            SELECT ertd.wAgentCodeIn,
	                   ertd.wTranNo,
	                   ertd.wCurrCode,
	                   mc.wLocation,
	                   IIF(ISNULL(ert.wShowType, '') IN ( '', 'BX', 'E' ), 'A', 'B') AS wShowType,
	                   SUM(IIF(ertdr.wRollTypeCode IN ( 'C', 'MI', 'S' ), ertdr.wRollRatio, 0)) AS wRollingCash,
	                   SUM(IIF(ertdr.wRollTypeCode IN ( 'I', 'CI' ), ertdr.wRollRatio, 0)) AS wRollingIOU,
	                   IIF(ert.wCustWinLoss >= 0, 'W', 'L') AS wWinLossType,
					   SUM(IIF(ertdr.wRollTypeCode IN ( 'C', 'MI', 'S' ), ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip, 0)) AS wRollingCashHKD,
	                   SUM(IIF(ertdr.wRollTypeCode IN ( 'I', 'CI' ), ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip, 0)) AS wRollingIOUHKD
	            FROM dbo.eRollTran AS ert WITH (NOLOCK)
	            INNER JOIN #sAgentList AS sal
	                ON sal.wAgentCodeIn = ert.wAgentCodeIn
	            INNER JOIN dbo.eRollTranDtl AS ertd WITH (NOLOCK)
	                ON ertd.wTranNo = ert.wTranNo
	            INNER JOIN dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
	                ON ertdr.wReferRID = ertd.RowID
	            INNER JOIN dbo.mCompany AS mc
	                ON mc.wCompNo = ertd.wCompNo
	            WHERE ertd.wYear + ertd.wMonth = @pYearMth
	                  --AND ertdr.wRollTypeCode IN ( 'C', 'MI', 'S' )
	                  AND ISNULL(ertd.wSettleInstantTranNo, '') = ''
	            GROUP BY IIF(ISNULL(ert.wShowType, '') IN ( '', 'BX', 'E' ), 'A', 'B'),
	                     IIF(ert.wCustWinLoss >= 0, 'W', 'L'),
	                     ertd.wAgentCodeIn,
	                     ertd.wTranNo,
	                     ertd.wCurrCode,
	                     mc.wLocation
	            UNION ALL
	            SELECT eftd.wAgentCodeIn,
	                   eftd.wRollTranNo AS wTranNo,
	                   eftd.wCustCurrCode AS wCurrCode,
	                   'foreign' AS wLocation,
	                   'A' AS wShowType,
	                   SUM(IIF(eftd.wCapitalType IN ( 'C', 'S' ), eftd.wRolling, 0)) AS wRollingCash,
	                   SUM(IIF(eftd.wCapitalType IN ( 'I', 'CI' ), eftd.wRolling, 0)) AS wRollingIOU,
	                   IIF(eftd.wWinLoss >= 0, 'W', 'L') AS wWinLossType,
					   --SUM(IIF(eftd.wCapitalType IN ( 'C', 'S' ), eftd.wRolling * (eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv) * (mfgs.wCustFxRate / mfgs.wCustFxRateDiv), 0)) AS wRollingCashHKD,
					   --SUM(IIF(eftd.wCapitalType IN ( 'I', 'CI' ), eftd.wRolling * (eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv) * (mfgs.wCustFxRate / mfgs.wCustFxRateDiv), 0)) AS wRollingIOUHKD
					   SUM(IIF(eftd.wCapitalType IN ( 'C', 'S' ), eftd.wRolling * ISNULL(mcp.wFxRateDivide,mcp2.wFxRateDivide * eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv), 0)) AS wRollingCashHKD,
	                   SUM(IIF(eftd.wCapitalType IN ( 'I', 'CI' ), eftd.wRolling * ISNULL(mcp.wFxRateDivide,mcp2.wFxRateDivide * eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv), 0)) AS wRollingIOUHKD
	            FROM dbo.eForeignTranDtl AS eftd WITH (NOLOCK)
	            INNER JOIN #sAgentList AS sal
	                ON sal.wAgentCodeIn = eftd.wAgentCodeIn
	            --INNER JOIN dbo.mForeignGameSite mfgs WITH (NOLOCK)
	            --    ON eftd.wGameSite = mfgs.wGameSiteCode
	            --INNER JOIN dbo.mSettlePeriod AS msp WITH (NOLOCK)
	            --    ON msp.wPeriodCodeIn = eftd.wPeriodCodeIn
				LEFT JOIN dbo.mCurrencyPeriod mcp ON mcp.wCurrCode = 'HKD' AND mcp.wToCurrCode = eftd.wCapitalCurrCode AND mcp.wDate = eftd.wDate
				LEFT JOIN dbo.mCurrencyPeriod mcp2 ON mcp2.wCurrCode = 'HKD' AND mcp2.wToCurrCode = eftd.wCustCurrCode AND mcp2.wDate = eftd.wDate
	            LEFT JOIN dbo.mLookUp mluGameSite ON eftd.wGameSite = mluGameSite.wCode AND mluGameSite.wType = 'F_GAMESITE'
	            WHERE eftd.wCurDateTime BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
	                  AND eftd.wStatusForeign NOT IN ( '4', '9' )
					  AND mluGameSite.wParentCode NOT IN ('USA') AND mluGameSite.wActive = 'Y'
	            GROUP BY IIF(eftd.wWinLoss >= 0, 'W', 'L'),
	                     eftd.wAgentCodeIn,
	                     eftd.wRollTranNo,
	                     eftd.wCustCurrCode
	        )
	        INSERT INTO #sTmpAgentRollTran
	        (
	            wLvlAgentCodeIn,
	            wCurrCode,
	            wLocation,
	            wType,
	            wWinLossType,
	            wRollCashAmt,
	            wRollIOUAmt,
				wRollCashAmtHKD,
				wRollIOUAmtHKD
	        )
	        SELECT stgll.wLvlAgentCodeIn,
	               r.wCurrCode,
	               r.wLocation,
	               r.wShowType,
	               r.wWinLossType,
	               SUM(r.wRollingCash),
	               SUM(r.wRollingIOU),
				   SUM(r.wRollingCashHKD),
	               SUM(r.wRollingIOUHKD)
	        FROM #sTmpGrpLevelList AS stgll
	        INNER JOIN cteRollingAB AS r
	            ON r.wAgentCodeIn = stgll.wAgentCodeIn
	        GROUP BY stgll.wLvlAgentCodeIn,
	                 r.wCurrCode,
	                 r.wLocation,
	                 r.wShowType,
	                 r.wWinLossType;
	    
	        ;WITH cteOperateLocation AS (
				SELECT eods.wRefNo, ISNULL(mc.wLocation, 'foreign') AS wLocation 
				FROM opt.eOPTranDtlSection eods
				LEFT JOIN dbo.eRollTran ert ON eods.wRefNo = ert.wRefNoOperate
				LEFT JOIN dbo.mCompany mc ON ert.wCompNo = mc.wCompNo
				GROUP BY eods.wRefNo, mc.wLocation
			), cteSettleOperateInThisMth AS (
				SELECT eotds.wRefNo
				FROM opt.eOPTranDtlSection AS eotds WITH (NOLOCK)
				WHERE eotds.wStatusOperate = '11'
				AND SUBSTRING(eotds.wPeriodCodeIn, 4, 6) = @pYearMth
				GROUP BY eotds.wRefNo
			), cteSettleOperate AS (
				SELECT sotm.wRefNo
				FROM cteSettleOperateInThisMth AS sotm
				LEFT JOIN opt.eOPTranDtlSection AS eotds WITH (NOLOCK) ON eotds.wRefNo = sotm.wRefNo AND SUBSTRING(eotds.wPeriodCodeIn, 4, 6) > @pYearMth
				WHERE eotds.wRefNo IS NULL
				GROUP BY sotm.wRefNo
			--), cteSettleOperate AS (
			--	SELECT eotds.wRefNo
			--	FROM opt.eOPTranDtlSection AS eotds WITH (NOLOCK)
			--	WHERE eotds.wStatusOperate = '11'
			--	AND SUBSTRING(eotds.wPeriodCodeIn, 4, 6) = @pYearMth
			--	GROUP BY eotds.wRefNo
			), cteOperate AS
	        (
	            SELECT 
					   eotds.wRefNo,
					   eotds.wIntroducer AS wAgentCodeIn,
	                   eotds.wSettleCurrCode AS wCurrCode,
	                   mc.wLocation,
	                   'Y' AS wShowType,
	                   --SUM(IIF(ertdr.wRollTypeCode IN ( 'C', 'MI', 'S' ), ertdr.wRollRatio, 0) * eotds.wMutiplyPercentage / 100) AS wRollingCash,
	                   --SUM(IIF(ertdr.wRollTypeCode IN ( 'I', 'CI' ), ertdr.wRollRatio, 0) * eotds.wMutiplyPercentage / 100) AS wRollingIOU,
					   0 AS wRollingCash,
					   SUM(eotds.wRolling * (eotds.wMutiplyPercentage / 100)) AS wRollingIOU,
	                   IIF(eotds.wWinLoss >= 0, 'W', 'L') AS wWinLossType,
					   --SUM(IIF(ertdr.wRollTypeCode IN ( 'C', 'MI', 'S' ), ertdr.wRollRatio, 0) * ertd.wFxRate * ertd.wFxRateChip * eotds.wMutiplyPercentage / 100) AS wRollingCashHKD,
	       --            SUM(IIF(ertdr.wRollTypeCode IN ( 'I', 'CI' ), ertdr.wRollRatio, 0) * ertd.wFxRate * ertd.wFxRateChip * eotds.wMutiplyPercentage / 100) AS wRollingIOUHKD
						0 AS wRollingCashHKD,
						SUM(eotds.wRolling * (eotds.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotds.wCustFxRate / eotds.wCustFxRateDiv))) AS wRollingIOUHKD
	            FROM opt.eOPTranDtlSection AS eotds WITH (NOLOCK)
				INNER JOIN cteSettleOperate cso ON eotds.wRefNo = cso.wRefNo
				INNER JOIN #sAgentList AS sal
                ON sal.wAgentCodeIn = eotds.wIntroducer
				--INNER JOIN dbo.eRollTran ert ON eotds.wRefNo = ert.wRefNoOperate
				--INNER JOIN dbo.eRollTranDtl AS ertd WITH (NOLOCK)
    --            ON ertd.wTranNo = ert.wTranNo
	   --         INNER JOIN dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
	   --             ON ertdr.wReferRID = ertd.RowID
				LEFT JOIN #tmpCurrRateOpRoll curr
				ON eotds.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = @pYearMth
	            INNER JOIN cteOperateLocation AS mc
	                ON mc.wRefNo = eotds.wRefNo
	            WHERE eotds.wStatusOperate NOT IN ( '4', '9' ) AND SUBSTRING(eotds.wPeriodCodeIn, 4, 6) <> '201808'
	            GROUP BY IIF(eotds.wWinLoss >= 0, 'W', 'L'),
	                     eotds.wIntroducer,
	                     eotds.wSettleCurrCode,
	                     mc.wLocation,
						 eotds.wRefNo
	        )
			INSERT INTO #sTmpOpRollTran
			(
			    wRefNo,
				wLvlAgentCodeIn,
			    wCurrCode,
			    wLocation,
			    wType,
			    wWinLossType,
			    wRollAmt,
			    wRollComm,
			    wRollAmtHKD
			)
			SELECT r.wRefNo,
				   stgll.wLvlAgentCodeIn,
	               r.wCurrCode,
	               r.wLocation,
	               r.wShowType,
	               r.wWinLossType,
	               SUM(r.wRollingIOU),
				   0,
	               SUM(r.wRollingIOUHKD)
	        FROM #sTmpGrpLevelList AS stgll
	        INNER JOIN cteOperate AS r ON r.wAgentCodeIn = stgll.wAgentCodeIn
	        GROUP BY r.wRefNo,
					 stgll.wLvlAgentCodeIn,
					 r.wCurrCode,
	                 r.wLocation,
	                 r.wShowType,
	                 r.wWinLossType;

	        INSERT INTO #sTmpAgentRollTran
	        (
	            wLvlAgentCodeIn,
	            wCurrCode,
	            wLocation,
	            wType,
	            wWinLossType,
	            wRollCashAmt,
	            wRollIOUAmt,
				wRollCashAmtHKD,
				wRollIOUAmtHKD
	        )
	        SELECT r.wLvlAgentCodeIn,
	               r.wCurrCode,
	               r.wLocation,
	               r.wType,
	               r.wWinLossType,
	               0,
	               SUM(r.wRollAmt),
				   0,
	               SUM(r.wRollAmtHKD)
	        FROM #sTmpOpRollTran AS r
	        GROUP BY r.wLvlAgentCodeIn,
	                 r.wCurrCode,
	                 r.wLocation,
	                 r.wType,
	                 r.wWinLossType;
	    
	    	--SELECT *
	     --   FROM #sTmpAgentRollTran AS sard
	    	--ORDER BY sard.wLvlAgentCodeIn, sard.wLocation, sard.wType;
	    
	    	--*****Rolling * 佣率 eKPICommSet (David)********************************************
	    	--#sTmpAgentRollTran > #sTmpMDCommTran wRollCashAmt, wRollIOUAmt, wOrgCashCommAmt, wOrgIOUCommAmt
	    	SELECT ekcs.RowID,
	               ekcs.wYear,
	               ekcs.wMonth,
	               ekcs.wDeptRid,
	               ekcs.wGroupID,
	               ekcs.wCommType,
	               ekcs.wLocation,
	               ekcs.wType,
	               ekcs.wWinLossType,
	               ekcs.wCurrCode,
	               ekcs.wCommRate,
	               ekcs.wStatus,
	               ekcs.wUpdBy,
	               ekcs.wUpdDt INTO #sTmpMDCommRateRoll 
	    	FROM dbo.eKPICommSet AS ekcs 
	    	WHERE ekcs.wYear + ekcs.wMonth = @pYearMth
	    	AND ekcs.wStatus = 'A';
	    
	    	--SELECT * FROM #sTmpMDCommRateRoll AS tmcrr;
	    	
	    	;WITH cteRollCommRate AS
	    	(
	    		SELECT DISTINCT
	    			   staf.wLvlAgentCodeIn,
	    			   staf.wGroupID,
	    			   tart.wCurrCode,
	    			   tart.wLocation,
	    			   tart.wType,
	    			   tart.wWinLossType,
	    			   tart.wRollCashAmt,
	    			   tart.wRollIOUAmt,
	    			   stmcrr.wDeptRid,
	    			   MAX(IIF(ISNULL(stmcrr.wCommType, '') = 'CASH', ISNULL(stmcrr.wCommRate, 0), 0)) AS wCashCommRate,
	    			   MAX(IIF(ISNULL(stmcrr.wCommType, '') = 'IOU', ISNULL(stmcrr.wCommRate, 0), 0)) AS wIOUCommRate
	    		FROM #sTmpAgentFollow AS staf
	    		INNER JOIN #sTmpAgentRollTran AS tart
	    			ON tart.wLvlAgentCodeIn = staf.wLvlAgentCodeIn
	    		LEFT JOIN #sTmpMDCommRateRoll AS stmcrr
	    			ON stmcrr.wCurrCode = IIF(tart.wCurrCode NOT IN ( 'HKD', 'CNY' ), 'HKD', tart.wCurrCode) --OP#21057 Use HKD, IIF(tart.wLocation = 'foreign' AND tart.wCurrCode NOT IN ( 'HKD', 'CNY' ), 'OTHERS', tart.wCurrCode)
	    			   AND stmcrr.wGroupID = staf.wGroupID
	    			   AND stmcrr.wLocation = tart.wLocation
	    			   AND stmcrr.wType = tart.wType
	    			   AND stmcrr.wWinLossType = tart.wWinLossType
	    		GROUP BY staf.wLvlAgentCodeIn,
	    				 staf.wGroupID,
	    				 tart.wCurrCode,
	    				 tart.wLocation,
	    				 tart.wType,
	    				 tart.wWinLossType,
	    				 tart.wRollCashAmt,
	    				 tart.wRollIOUAmt,
	    				 stmcrr.wDeptRid
	    	)
	    	UPDATE tart
	    	SET tart.wRollCashComm = ISNULL(tart.wRollCashAmtHKD / 100000 * cr.wCashCommRate, 0),
	    		tart.wRollIOUComm = ISNULL(tart.wRollIOUAmtHKD / 100000 * cr.wIOUCommRate, 0)
	    	FROM #sTmpAgentRollTran AS tart
	    	INNER JOIN cteRollCommRate AS cr
	    		ON cr.wLvlAgentCodeIn = tart.wLvlAgentCodeIn
	    		   AND cr.wCurrCode = tart.wCurrCode
	    		   AND cr.wLocation = tart.wLocation
	    		   AND cr.wType = tart.wType
	    		   AND cr.wWinLossType = tart.wWinLossType;

			;WITH cteRollCommRate AS
	    	(
	    		SELECT DISTINCT
	    			   staf.wLvlAgentCodeIn,
	    			   staf.wGroupID,
	    			   tart.wCurrCode,
	    			   tart.wLocation,
	    			   tart.wType,
	    			   tart.wWinLossType,
	    			   tart.wRollAmt,
	    			   stmcrr.wDeptRid,
	    			   MAX(IIF(ISNULL(stmcrr.wCommType, '') = 'CASH', ISNULL(stmcrr.wCommRate, 0), 0)) AS wCashCommRate,
	    			   MAX(IIF(ISNULL(stmcrr.wCommType, '') = 'IOU', ISNULL(stmcrr.wCommRate, 0), 0)) AS wIOUCommRate
	    		FROM #sTmpAgentFollow AS staf
	    		INNER JOIN #sTmpOpRollTran AS tart
	    			ON tart.wLvlAgentCodeIn = staf.wLvlAgentCodeIn
	    		LEFT JOIN #sTmpMDCommRateRoll AS stmcrr
	    			ON stmcrr.wCurrCode = IIF(tart.wCurrCode NOT IN ( 'HKD', 'CNY' ), 'HKD', tart.wCurrCode) --OP#21057 Use HKD, IIF(tart.wLocation = 'foreign' AND tart.wCurrCode NOT IN ( 'HKD', 'CNY' ), 'OTHERS', tart.wCurrCode)
	    			   AND stmcrr.wGroupID = staf.wGroupID
	    			   AND stmcrr.wLocation = tart.wLocation
	    			   AND stmcrr.wType = tart.wType
	    			   AND stmcrr.wWinLossType = tart.wWinLossType
	    		GROUP BY staf.wLvlAgentCodeIn,
	    				 staf.wGroupID,
	    				 tart.wCurrCode,
	    				 tart.wLocation,
	    				 tart.wType,
	    				 tart.wWinLossType,
	    				 tart.wRollAmt,
	    				 stmcrr.wDeptRid
	    	)
	    	UPDATE tart
	    	SET tart.wRollComm = ISNULL(tart.wRollAmtHKD / 100000 * cr.wIOUCommRate, 0)
	    	FROM #sTmpOpRollTran AS tart
	    	INNER JOIN cteRollCommRate AS cr
	    		ON cr.wLvlAgentCodeIn = tart.wLvlAgentCodeIn
	    		   AND cr.wCurrCode = tart.wCurrCode
	    		   AND cr.wLocation = tart.wLocation
	    		   AND cr.wType = tart.wType
	    		   AND cr.wWinLossType = tart.wWinLossType;
	    
	    	INSERT INTO #sTmpMDCommTranRoll
	    	(
	    	    wUsrRID,
	    	    --wTeamRID,
	    	    wCurrCode,
	    	    wLocation,
	    	    wType,
	    	    wWinLossType,
	    	    wRollCashAmt,
	    	    wRollIOUAmt,
	    	    wRollCashComm,
	    	    wRollIOUComm,
				wRollCashAmtHKD,
				wRollIOUAmtHKD
	    	)
	    	SELECT stal.wUsrRiD,
	    		   --stal.wTeamRID,
	    		   start.wCurrCode,
	    		   start.wLocation,
	    		   start.wType,
	    		   start.wWinLossType,
	    		   SUM(start.wRollCashAmt),
	    		   SUM(start.wRollIOUAmt),
	    		   SUM(start.wRollCashComm),
	    		   SUM(start.wRollIOUComm),
				   SUM(start.wRollCashAmtHKD),
	    		   SUM(start.wRollIOUAmtHKD)
	    	FROM #sTmpAgentRollTran AS start
	    	INNER JOIN #sTmpAgentList AS stal
	    		ON start.wLvlAgentCodeIn = stal.wAgentCodeIn
	    	GROUP BY stal.wUsrRiD,
	    			 --stal.wTeamRID,
	    			 start.wCurrCode,
	    			 start.wLocation,
	    			 start.wType,
	    			 start.wWinLossType;
	    
	    	--SELECT * FROM #sTmpMDCommTranRoll;
	    
	    	INSERT INTO #sTmpMDCommTran
	    	(
	    	    wUsrRID,
	    	    wTeamRID,
	    	    wOrgCashCommAmt,
	    	    wOrgIOUCommAmt,
				wOrgCashRoleCommAmt,
	    	    wOrgIOURoleCommAmt,
	    	    wMRateIOUCommAmt,
	    	    wReturnIOUCommAmt,
	    	    wFinalCashCommAmt,
	    	    wFinalIOUCommAmt,
				wFinalRoleCommAmt,
				wOp_OrgIOUCommAmt,
				wOp_ReturnIOUCommAmt,
				wOp_FinalIOUCommAmt,
				wOp_FinalRoleCommAmt
	    	)
	    	SELECT DISTINCT stal.wUsrRiD, stal.wTeamRID, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 FROM #sTmpAgentList AS stal;
	    	
	    	WITH cteData AS
	    	(
	    		SELECT stmtr.wUsrRID,
	    			   --stmtr.wTeamRID,
	    			   SUM(stmtr.wRollCashComm) AS wRollCashComm,
	    			   SUM(stmtr.wRollIOUComm) AS wRollIOUComm,
					   SUM(CASE WHEN stmtr.wType = 'Y' THEN stmtr.wRollIOUComm ELSE 0 END) AS wOp_RollIOUComm,
	    			   0 AS wMRateIOUCommAmt,
	    			   0 AS wReturnIOUCommAmt,
	    			   0 AS wFinalCashCommAmt,
	    			   0 AS wFinalIOUCommAmt
	    		FROM #sTmpMDCommTranRoll AS stmtr
	    		GROUP BY stmtr.wUsrRID
	    	)
	    	UPDATE stmtr
	    	SET stmtr.wOrgCashCommAmt = d.wRollCashComm,
	    		stmtr.wOrgIOUCommAmt = d.wRollIOUComm,
				stmtr.wOp_OrgIOUCommAmt = d.wOp_RollIOUComm
	    	FROM #sTmpMDCommTran AS stmtr
	    	INNER JOIN cteData AS d
	    		ON d.wUsrRID = stmtr.wUsrRID;
	    
	    	--SELECT * FROM #sTmpMDCommTran AS stmct ORDER BY stmct.wUsrRID;
	    	

			--********EXCLUDE [無轉碼 & 100% M回M 整張單]既MARKER 單*********************************
			
			WITH cteAllMReturnM AS
			(
				-- 100% M回M 整張單
				SELECT iou.wRefNo
				FROM dbo.eIOUTran AS iou
				INNER JOIN dbo.eIOUTran AS rtn
					ON rtn.wRefNo = iou.wRefNo
					   AND rtn.wTranType IN ( 'SR', 'IR', 'CIR' )
				WHERE iou.wTranType LIKE '%O'
					  AND ISNULL(rtn.wReturnType,'') IN ( 'R', 'M' )
					  AND rtn.wCurDateTime
					  BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
				GROUP BY iou.wRefNo
				HAVING MAX(iou.wAmount) - SUM(rtn.wAmount) = 0
				UNION
				SELECT iou.wRefNo
				FROM dbo.eSpecialIOUTran AS iou
				INNER JOIN dbo.eSpecialIOUTran AS rtn
					ON rtn.wRefNo = iou.wRefNo
					   AND rtn.wTranType IN ( 'SR', 'IR', 'CIR' )
				WHERE iou.wTranType LIKE '%O'
					  AND ISNULL(rtn.wReturnType,'') IN ( 'R', 'M' )
					  AND rtn.wCurDateTime
					  BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
				GROUP BY iou.wRefNo
				HAVING MAX(iou.wAmount) - SUM(rtn.wAmount) = 0
			),
				 cteNoRolling AS
			(
				-- 無轉碼
				SELECT eit.wRefNo
				FROM dbo.eIOUTran AS eit WITH (NOLOCK)
				LEFT JOIN dbo.eRollTranDtl AS ertd WITH (NOLOCK)
					ON ertd.wIOURefNo = eit.wRefNo
				WHERE eit.wTranType LIKE '%O'
					  AND eit.wCurDateTime
					  BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
				GROUP BY eit.wRefNo
				HAVING SUM(ISNULL(ertd.wRolling, 0)) = 0
				UNION
				SELECT esit.wRefNo
				FROM dbo.eSpecialIOUTran AS esit WITH (NOLOCK)
				LEFT JOIN opt.eOPTranDtlSection AS eotds WITH (NOLOCK)
					ON eotds.wRefNo = esit.wOperateRefNo
				WHERE esit.wType = 'Y'
					  AND esit.wTranType LIKE '%O'
					  AND esit.wCurDateTime
					  BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
				GROUP BY esit.wRefNo
				HAVING SUM(ISNULL(eotds.wRolling, 0)) = 0
				UNION
				SELECT esit.wRefNo
				FROM dbo.eSpecialIOUTran AS esit WITH (NOLOCK)
				LEFT JOIN dbo.eForeignTran AS eft WITH (NOLOCK)
					ON eft.wForeignTourNo = eft.wForeignTourNo
				WHERE esit.wType = 'F'
					  AND esit.wTranType LIKE '%O'
					  AND esit.wCurDateTime
					  BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
				GROUP BY esit.wRefNo
				HAVING SUM(ISNULL(eft.wRolling, 0)) = 0
			)
			INSERT INTO #sExcludedIOU
			(
				wRefNo
			)
			SELECT mrm.wRefNo
			FROM cteAllMReturnM AS mrm
			INNER JOIN cteNoRolling AS nor
				ON nor.wRefNo = mrm.wRefNo;
	    
	    	--********回M率 (Carey)*********************************
	    	--Insert into #sTmpIOUTran, 回M率以 HKD 計算
	    	INSERT INTO #sTmpIOUTran
	    	(wAgentCodeIn, wUsrRid, wMType, wRefNo, wRefRID, wCurrCode, wAmount, wAmountHKD, wTotSetAmt, wTotSetAmtHKD, wOrgCommAmt, wIsCurMthIOU, wIsCurMthSettle, wLastSettleDate
			,wType,wTranType,wOperateRefNo, wOpRollAmtHKD)
	    	SELECT sal.wAgentCodeIn, wUsrRid, 'IOU' AS wMType, ei.wRefNo, 
	    		--(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN ei.RowID ELSE 0 END) AS wRefRID,
				ei.RowID,
	    		ei.wCurrCode, 
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN ei.wAmount ELSE 0 END) AS wAmount,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN (ei.wAmount * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ei.wFxRate END)) ELSE 0 END) AS wAmountHKD,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'R' THEN ei.wAmount ELSE 0 END) AS wTotSetAmt,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'R' THEN (ei.wAmount * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ei.wFxRate END)) ELSE 0 END) AS wTotSetAmtHKD,
	    		0,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN 'Y' ELSE 'N' END),
				'N',
				ei.wLastSettleDate,
				'',
				ei.wTranType,
				'',
				0
	    	FROM #sAgentList AS sal
			INNER JOIN #sTmpGrpLevelList stgll ON stgll.wAgentCodeIn = sal.wAgentCodeIn
	    	INNER JOIN dbo.eIOUTran ei ON ei.wAgentCodeIn = sal.wAgentCodeIn
			LEFT JOIN #sExcludedIOU AS sei ON sei.wRefNo = ei.wRefNo
	    	LEFT JOIN #sCurrRate scr ON ei.wCurrCode = scr.wToCurrCode
	    	WHERE ei.wCurDateTime BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
			AND ei.wRollSource NOT IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','MTHINT_M','HOLD_STORE','MTHINT')
			AND sei.wRefNo IS NULL;

	    	INSERT INTO #sTmpIOUTran
	    	(wAgentCodeIn, wUsrRid, wMType, wRefNo, wRefRID, wCurrCode, wAmount, wAmountHKD, wTotSetAmt, wTotSetAmtHKD, wOrgCommAmt, wIsCurMthIOU, wIsCurMthSettle, wLastSettleDate
			,wType,wTranType,wOperateRefNo, wOpRollAmtHKD)
	    	SELECT sal.wAgentCodeIn, stgll.wUsrRiD, 'SIOU' AS wMType, ei.wRefNo, 
	    		--(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN ei.RowID ELSE 0 END) AS wRefRID,
				ei.RowID,
	    		ei.wCurrCode, 
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN ei.wAmount ELSE 0 END) AS wAmount,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN (ei.wAmount * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ei.wFxRate END)) ELSE 0 END) AS wAmountHKD,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'R' THEN ei.wAmount ELSE 0 END) AS wTotSetAmt,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'R' THEN (ei.wAmount * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ei.wFxRate END)) ELSE 0 END) AS wTotSetAmtHKD,
	    		0,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN 'Y' ELSE 'N' END),
				'N',
				ei.wLastSettleDate,
				ei.wType,
				ei.wTranType,
				ei.wOperateRefNo,
				0
	    	FROM #sAgentList AS sal
	    	INNER JOIN #sTmpGrpLevelList stgll ON stgll.wAgentCodeIn = sal.wAgentCodeIn
	    	INNER JOIN dbo.eSpecialIOUTran ei ON ei.wAgentCodeIn = sal.wAgentCodeIn
			LEFT JOIN #sExcludedIOU AS sei ON sei.wRefNo = ei.wRefNo
	    	LEFT JOIN #sCurrRate scr ON ei.wCurrCode = scr.wToCurrCode
	    	WHERE (ei.wCurDateTime BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime)
	    	AND ei.wTranType NOT IN ('CWR','TSO','TSR')  --CWO 營運公司下數 客人未取 當已經還單
			AND (ei.wRollSource NOT IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','MTHINT_M','HOLD_STORE','MTHINT') OR ei.wType = 'Y')  --營運
			AND sei.wRefNo IS NULL
			AND (ei.wType <> 'Y' OR RIGHT(ei.wTranType, 1) <> 'O')

			;WITH cteOpRef AS (
				SELECT stort.wRefNo FROM #sTmpOpRollTran stort
				GROUP BY stort.wRefNo
			)
	    	INSERT INTO #sTmpIOUTran
	    	(wAgentCodeIn, wUsrRid, wMType, wRefNo, wRefRID, wCurrCode, wAmount, wAmountHKD, wTotSetAmt, wTotSetAmtHKD, wOrgCommAmt, wIsCurMthIOU, wIsCurMthSettle, wLastSettleDate
			,wType,wTranType,wOperateRefNo, wOpRollAmtHKD)
	    	SELECT sal.wAgentCodeIn, stgll.wUsrRiD, 'SIOU' AS wMType, ei.wRefNo, 
	    		--(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN ei.RowID ELSE 0 END) AS wRefRID,
				ei.RowID,
	    		ei.wCurrCode, 
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN ei.wAmount ELSE 0 END) AS wAmount,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN (ei.wAmount * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ei.wFxRate END)) ELSE 0 END) AS wAmountHKD,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'R' THEN ei.wAmount ELSE 0 END) AS wTotSetAmt,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'R' THEN (ei.wAmount * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ei.wFxRate END)) ELSE 0 END) AS wTotSetAmtHKD,
	    		0,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN 'Y' ELSE 'N' END),
				'N',
				ei.wLastSettleDate,
				ei.wType,
				ei.wTranType,
				ei.wOperateRefNo,
				0
	    	FROM #sAgentList AS sal
	    	INNER JOIN #sTmpGrpLevelList stgll ON stgll.wAgentCodeIn = sal.wAgentCodeIn
	    	INNER JOIN dbo.eSpecialIOUTran ei ON ei.wAgentCodeIn = sal.wAgentCodeIn
			INNER JOIN cteOpRef cor ON cor.wRefNo = ei.wOperateRefNo
			LEFT JOIN #sExcludedIOU AS sei ON sei.wRefNo = ei.wRefNo
	    	LEFT JOIN #sCurrRate scr ON ei.wCurrCode = scr.wToCurrCode
	    	WHERE ei.wTranType NOT IN ('CWR','TSO','TSR')  --CWO 營運公司下數 客人未取 當已經還單
			AND (ei.wRollSource NOT IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','MTHINT_M','HOLD_STORE','MTHINT') OR ei.wType = 'Y')  --營運
			AND sei.wRefNo IS NULL
			AND ei.wType = 'Y' AND RIGHT(ei.wTranType, 1) = 'O'
	    	
	    	;WITH cteIOUTranByUsr AS (
	    		SELECT sti.wUsrRid,
	    			   SUM(sti.wAmountHKD) AS wIOUAmtHKD,
					   SUM(CASE WHEN sti.wType = 'Y' THEN sti.wAmountHKD ELSE 0 END) AS wOp_IOUAmtHKD,
	    			   SUM(sti.wTotSetAmtHKD) AS wSettleIOUAmtHKD,
	    			   (SUM(sti.wTotSetAmtHKD) / (CASE
	    											 WHEN SUM(sti.wAmountHKD) > 0 THEN
	    												 SUM(sti.wAmountHKD)
	    											 ELSE
	    												 1
	    										 END
	    										)) * 100 AS wReturnMRate
	    		FROM #sTmpIOUTran AS sti
				WHERE sti.wTranType <> 'CWO'   
	    		GROUP BY sti.wUsrRid
	    	)
			UPDATE stmrt
			SET stmrt.wIOUAmtHKD = sti.wIOUAmtHKD,
				stmrt.wOp_IOUAmtHKD = sti.wOp_IOUAmtHKD,
				stmrt.wSettleIOUAmtHKD = sti.wSettleIOUAmtHKD,
				stmrt.wReturnMRate = sti.wReturnMRate
			FROM #sTmpMDCommRateTran AS stmrt
			LEFT JOIN cteIOUTranByUsr AS sti
				ON stmrt.wUsrRID = sti.wUsrRid
	    		
	    	--********回M佣 (Carey)*********************************
	    	--RollingM * 回M佣金率 > #sTmpMDCommTran wOrgIOUCommAmt > wMRateIOUCommAmt
	    	;WITH cteGroupID AS (
	    		SELECT ROW_NUMBER() OVER (PARTITION BY staf.wUsrRiD ORDER BY staf.wGroupID) AS RN,
	    			   staf.wUsrRiD,
	    			   staf.wGroupID
	    		FROM #sTmpAgentFollow AS staf
	    	),
	    	cteMRateComm AS (
	    		SELECT stmrt.wUsrRID, ISNULL(MAX(ett.wPoint), 0) AS wReturnMCommRate
	    		FROM #sTmpMDCommRateTran stmrt
	    		INNER JOIN cteGroupID AS sts ON sts.wUsrRiD = stmrt.wUsrRID AND sts.RN = 1
	    		LEFT JOIN dbo.eTeamTarget ett ON IIF(stmrt.wReturnMRate < 0,0,stmrt.wReturnMRate) >= ett.wTarget AND ett.wKPIType = 'RollComm_MD' AND ett.wStatus = 'A' AND ett.wType = 'KPI_RETURNM' AND ett.wGroupID = sts.wGroupID
	    		WHERE ett.wYearMth = @pYearMth AND ett.wTeamRid = 0
	    		GROUP BY stmrt.wUsrRID
	    	)
	    	UPDATE stmrt SET 
	    		stmrt.wReturnMCommRate = cmc.wReturnMCommRate
	    	FROM #sTmpMDCommRateTran stmrt
	    	LEFT JOIN cteMRateComm cmc ON stmrt.wUsrRID = cmc.wUsrRID
	    
	    	UPDATE stmt SET 
	    		stmt.wMRateIOUCommAmt = (stmt.wOrgIOUCommAmt - stmt.wOp_OrgIOUCommAmt) * stmrt.wReturnMCommRate / 100
	    	FROM #sTmpMDCommTran stmt
	    	INNER JOIN #sTmpMDCommRateTran stmrt ON stmt.wUsrRID = stmrt.wUsrRID
	    
	    	--********M價值 < Rolling * 回M率 > M單 (Carey)*********************************
	    	-- wMRateIOUCommAmt > #sTmpIOUTran wIsCurMthIOU = 'Y',wOrgCommAmt
	    	UPDATE sti SET 
	    		sti.wOrgCommAmt = ROUND((sti.wAmountHKD / (stmrt.wIOUAmtHKD - stmrt.wOp_IOUAmtHKD)) * stmt.wMRateIOUCommAmt,4,1)
	    	FROM #sTmpIOUTran sti 
	    	LEFT JOIN #sTmpMDCommTran stmt ON stmt.wUsrRID = sti.wUsrRid
	    	LEFT JOIN #sTmpMDCommRateTran stmrt ON stmrt.wUsrRID = sti.wUsrRid
	    	WHERE sti.wIsCurMthIOU = 'Y' AND sti.wAmountHKD > 0 AND stmrt.wIOUAmtHKD > 0 
			AND sti.wType <> 'Y'

			-- Operate Marker CommAmt
			;WITH cteOpRollComm AS (
				SELECT stort.wRefNo, 
					SUM(stort.wRollComm) AS wRollComm, 
					SUM(stort.wRollAmtHKD) AS wRollAmtHKD
				FROM #sTmpOpRollTran stort
				GROUP BY stort.wRefNo
			)
	    	UPDATE sti SET
				sti.wOrgCommAmt = stort.wRollComm,
				sti.wOpRollAmtHKD = stort.wRollAmtHKD
			FROM #sTmpIOUTran sti 
			INNER JOIN cteOpRollComm stort ON sti.wOperateRefNo = stort.wRefNo
			WHERE sti.wIsCurMthIOU = 'Y'
			AND sti.wType = 'Y'

			--SELECT '1269',* FROM #sTmpIOUTran sti WHERE sti.wIsCurMthIOU = 'Y'
	    
	    	
	    	--********實M佣 (Carey)*********************************
			--舊單 找出舊單的價值
	    	UPDATE sti SET 
	    		sti.wOrgCommAmt = ISNULL(ema.wOrgCommAmt,0) * stmcrt.wReturnMCommRate / 100, 
				sti.wAmount = ISNULL(ei.wAmount, esi.wAmount), 
	    		sti.wAmountHKD = ISNULL(ei.wAmount, esi.wAmount) * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ISNULL(ei.wFxRate,esi.wFxRate) END),
				sti.wOpRollAmtHKD = 0
	    	FROM #sTmpIOUTran sti 
			LEFT JOIN #sTmpMDCommRateTran AS stmcrt ON stmcrt.wUsrRID = sti.wUsrRid
	    	LEFT JOIN dbo.eMDIOUCommAmt ema ON ema.wRefNo = sti.wRefNo AND ema.wMType = sti.wMType AND ema.wIsCurMthIOU = 'Y'
	    	LEFT JOIN dbo.eIOUTran ei ON ei.RowID = ema.wRefRID AND ei.wRefNo = ema.wRefNo
	    	LEFT JOIN dbo.eSpecialIOUTran esi ON esi.RowID = ema.wRefRID AND esi.wRefNo = ema.wRefNo
	    	LEFT JOIN #sCurrRate scr ON sti.wCurrCode = scr.wToCurrCode
	    	WHERE sti.wIsCurMthIOU <> 'Y'
			
			--本月借單, 並還款 join借單 以得出價值
	    	UPDATE sti SET
	    		sti.wOrgCommAmt = ISNULL(sti2.wOrgCommAmt,0), sti.wAmount = ISNULL(sti2.wAmount,0), sti.wAmountHKD = ISNULL(sti2.wAmountHKD,0), sti.wOpRollAmtHKD = ISNULL(sti2.wOpRollAmtHKD,0)
	    	FROM #sTmpIOUTran sti 
	    	LEFT JOIN #sTmpIOUTran sti2 ON sti.wRefNo = sti2.wRefNo AND sti.wMType = sti2.wMType AND sti.wAgentCodeIn = sti2.wAgentCodeIn AND sti.wCurrCode = sti2.wCurrCode AND sti2.wIsCurMthIOU = 'Y'
	    	WHERE sti.wOrgCommAmt = 0

			;WITH cteIOURef AS (
				SELECT sti.wRefNo, MAX(sti.wLastSettleDate) AS wLastSettleDate, MAX(sti.wAmount) AS wAmount
				FROM #sTmpIOUTran sti
				WHERE sti.wTotSetAmt <> 0
				GROUP BY sti.wRefNo
			), cteIOUReturnSum AS (
				SELECT ci.wRefNo, SUM(ISNULL(ei.wAmount,esi.wAmount)) AS wTotSetAmt
				FROM cteIOURef ci
				LEFT JOIN dbo.eIOUTran ei ON ei.wRefNo = ci.wRefNo AND RIGHT(ei.wTranType, 1) = 'R' AND ei.wLastSettleDate <= ci.wLastSettleDate
	    		LEFT JOIN dbo.eSpecialIOUTran esi ON esi.wRefNo = ci.wRefNo AND RIGHT(esi.wTranType, 1) = 'R' AND esi.wLastSettleDate <= ci.wLastSettleDate
				GROUP BY ci.wRefNo
			),cteOrgIOU AS (
				SELECT ci.wRefNo, ISNULL(ci.wAmount,0) - ISNULL(ei.wTotSetAmt, 0) AS wOutStandingAmt
				FROM cteIOURef ci
				LEFT JOIN cteIOUReturnSum ei ON ei.wRefNo = ci.wRefNo
			)
			--cteOrgIOU AS (
			--	SELECT ci.wRefNo, ISNULL(ei.wAmount,esi.wAmount) - ISNULL(ei.wTotSetAmt, esi.wTotSetAmt) AS wOutStandingAmt
			--	FROM cteIOURef ci
			--	LEFT JOIN dbo.eIOUTran ei ON ei.wRefNo = ci.wRefNo AND RIGHT(ei.wTranType, 1) = 'O' AND ei.wLastSettleDate = ci.wLastSettleDate
	  --  		LEFT JOIN dbo.eSpecialIOUTran esi ON esi.wRefNo = ci.wRefNo AND RIGHT(esi.wTranType, 1) = 'O' AND esi.wLastSettleDate = ci.wLastSettleDate
			--)
			UPDATE sti SET
				sti.wIsCurMthSettle = 'Y'
			FROM #sTmpIOUTran sti
			INNER JOIN cteOrgIOU coi ON coi.wRefNo = sti.wRefNo AND coi.wOutStandingAmt = 0
			WHERE sti.wTotSetAmt <> 0

			UPDATE sti SET
				sti.wIsCurMthSettle = 'Y'
			FROM #sTmpIOUTran sti
			WHERE sti.wTranType = 'CWO'

			;WITH cteReturn AS (
				SELECT sti.wUsrRid, sti.wRefNo, wOrgCommAmt, sti.wType
				FROM #sTmpIOUTran sti
				WHERE sti.wIsCurMthSettle = 'Y' OR sti.wTranType = 'CWO'
				GROUP BY sti.wUsrRid, sti.wRefNo, sti.wOrgCommAmt, sti.wType
			),
			cteReturnIOUComm AS (
				SELECT cr.wUsrRid, SUM(ISNULL(cr.wOrgCommAmt,0)) AS wReturnIOUCommAmt,
					SUM(ISNULL((CASE WHEN cr.wType = 'Y' then cr.wOrgCommAmt ELSE 0 END),0)) AS wOp_ReturnIOUCommAmt
				FROM cteReturn cr
				GROUP BY cr.wUsrRid
			)
			UPDATE stmt SET 
	    		stmt.wReturnIOUCommAmt = cri.wReturnIOUCommAmt,
				stmt.wOp_ReturnIOUCommAmt = cri.wOp_ReturnIOUCommAmt
	    	FROM #sTmpMDCommTran stmt 
	    	INNER JOIN cteReturnIOUComm cri ON cri.wUsrRid = stmt.wUsrRID
			
			;WITH cteData AS
			(
				SELECT stit.wAgentCodeIn,
					   stit.wUsrRid,
					   stit.wMType,
					   stit.wRefNo,
					   stit.wRefRID,
					   stit.wCurrCode,
					   stit.wAmount,
					   stit.wAmountHKD,
					   stit.wTotSetAmt,
					   stit.wTotSetAmtHKD,
					   stit.wOrgCommAmt,
					   IIF(stit.wIsCurMthSettle = 'Y', stit.wOrgCommAmt, 0) AS wReturnIOUCommAmt,
					   --stit.wOrgCommAmt AS wReturnIOUCommAmt,
					   stit.wIsCurMthIOU,
					   stmcrt.wReturnMCommRate,
					   stit.wType,
					   stit.wOpRollAmtHKD
				FROM #sTmpIOUTran AS stit
				INNER JOIN #sTmpMDCommRateTran AS stmcrt
					ON stmcrt.wUsrRID = stit.wUsrRid
			),
				  cteTmpResult AS
			(
				SELECT d.wUsrRid,
					   --sts.wTeamRID,
					   d.wAgentCodeIn,
					   MAX(eit.wCurDateTime) AS wCheckOutDateTime,
					   msp.wYear + msp.wMonth AS wYearMth,
					   eit.wRefNo,
					   CAST(MAX(eit.wAmount * (CASE WHEN eit.wRateType = 'D' THEN (1 / scr.wFxRate) ELSE eit.wFxRate END)) AS NUMERIC(22, 4)) AS wAmountHKD,
					   CAST(MAX((eit.wAmount - eit.wTotSetAmt) * (CASE WHEN eit.wRateType = 'D' THEN (1 / scr.wFxRate) ELSE eit.wFxRate END)) AS NUMERIC(22, 4)) AS wOutStandingAmtHKD,
					   MAX(ISNULL(d.wOrgCommAmt, 0)) AS wOrgCommAmt,
					   SUM(IIF(d.wIsCurMthIOU = 'N', d.wTotSetAmtHKD, 0)) AS wCurMthSetAmtHKD,
					   MAX(d.wReturnMCommRate) AS wReturnMCommRate,
					   MAX(d.wReturnIOUCommAmt) AS wReturnIOUCommAmt,
					   d.wType,
					   MAX(d.wOpRollAmtHKD) AS wOpRollAmtHKD
				FROM cteData AS d
				INNER JOIN dbo.eIOUTran AS eit
					ON d.wRefNo = eit.wRefNo
				INNER JOIN dbo.mSettlePeriod AS msp
					ON eit.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
				--LEFT JOIN #sTeamStructure AS sts
				--	ON sts.wMemberUsrRID = d.wUsrRid
				LEFT JOIN #sCurrRate AS scr
					ON eit.wCurrCode = scr.wToCurrCode
				WHERE eit.wTranType IN ( 'IO', 'SO', 'CIO' )
				GROUP BY msp.wYear + msp.wMonth,
						 d.wUsrRid,
						 --sts.wTeamRID,
						 d.wAgentCodeIn,
						 eit.wRefNo,
						 d.wType
				UNION
				SELECT d.wUsrRid,
					   --sts.wTeamRID,
					   d.wAgentCodeIn,
					   MAX(eit.wCurDateTime) AS wCheckOutDateTime,
					   msp.wYear + msp.wMonth AS wYearMth,
					   eit.wRefNo,
					   CAST(MAX(eit.wAmount * (CASE WHEN eit.wRateType = 'D' THEN (1 / scr.wFxRate) ELSE eit.wFxRate END)
					        						  ) AS NUMERIC(22, 4)) AS wAmountHKD,
					   CAST(MAX((eit.wAmount - eit.wTotSetAmt) * (CASE WHEN eit.wRateType = 'D' THEN (1 / scr.wFxRate) ELSE eit.wFxRate END)
					        						  ) AS NUMERIC(22, 4)) AS wOutStandingAmtHKD,
					   MAX(ISNULL(d.wOrgCommAmt, 0)) AS wOrgCommAmt,
					   SUM(IIF(d.wIsCurMthIOU = 'N', d.wTotSetAmtHKD, 0)) AS wCurMthSetAmtHKD,
					   MAX(d.wReturnMCommRate) AS wReturnMCommRate,
					   MAX(d.wReturnIOUCommAmt) AS wReturnIOUCommAmt,
					   d.wType,
					   MAX(d.wOpRollAmtHKD) AS wOpRollAmtHKD
				FROM cteData AS d
				INNER JOIN dbo.eSpecialIOUTran AS eit
					ON d.wRefNo = eit.wRefNo
				INNER JOIN dbo.mSettlePeriod AS msp
					ON eit.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
				--LEFT JOIN #sTeamStructure AS sts
				--	ON sts.wMemberUsrRID = d.wUsrRid
				LEFT JOIN #sCurrRate AS scr
					ON eit.wCurrCode = scr.wToCurrCode
				WHERE eit.wTranType IN ( 'IO', 'SO', 'CIO', 'CWO' )
				GROUP BY msp.wYear + msp.wMonth,
						 d.wUsrRid,
						 --sts.wTeamRID,
						 d.wAgentCodeIn,
						 eit.wRefNo,
						 d.wType
			)
			SELECT DISTINCT
				   r.wUsrRid,
				   mu.wCName AS wUsrCName,
				   sts.wTeamRID,
				   ISNULL(mt.wName, '') AS wTeamName,
				   r.wAgentCodeIn,
				   ma.wAgentCode_Display,
				   ma.wCName AS wAgentCName,
				   r.wCheckOutDateTime,
				   r.wYearMth,
				   r.wRefNo,
				   r.wAmountHKD,
				   r.wOutStandingAmtHKD,
				   r.wOrgCommAmt,
				   r.wCurMthSetAmtHKD,
				   r.wReturnMCommRate,
				   r.wReturnIOUCommAmt,
				   r.wType,
				   r.wOpRollAmtHKD,
				   CAST(0 AS NUMERIC(22, 4)) AS wFinalTotalCommAmt
			INTO #sResult
			FROM cteTmpResult AS r
			INNER JOIN dbo.mAgent AS ma
				ON ma.wAgentCodeIn = r.wAgentCodeIn
			INNER JOIN dbo.mUsr AS mu
				ON mu.RowID = r.wUsrRid
			LEFT JOIN #sTeamStructure AS sts
				ON sts.wMemberUsrRID = r.wUsrRid
			LEFT JOIN dbo.mTeam AS mt
				ON mt.RowId = sts.wTeamRID
			ORDER BY sts.wTeamRID,
					 r.wUsrRid,
					 r.wAgentCodeIn,
					 r.wYearMth DESC;

		IF ISNULL(@pRptType,'') = '' BEGIN
			SELECT * FROM #sResult
		END
		ELSE BEGIN		
			DECLARE @sCreditRollingRatioStd INT = 4;

			;WITH cteOpIOURollAmt AS (
				SELECT sr.wRefNo,
					SUM(eotds.wRolling * (eotds.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotds.wCustFxRate / eotds.wCustFxRateDiv))) AS wOpRollAmtHKD
				FROM #sResult AS sr
				INNER JOIN dbo.eSpecialIOUTran AS esit ON esit.wRefNo = sr.wRefNo AND RIGHT(esit.wTranType, 1) = 'O'
				INNER JOIN opt.eOPTranDtlSection AS eotds ON eotds.wRefNo = esit.wOperateRefNo
				LEFT JOIN #tmpCurrRateOpRoll curr
					ON eotds.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = @pYearMth
				WHERE sr.wType = 'Y' AND sr.wOpRollAmtHKD = 0
				GROUP BY sr.wRefNo
			)
			UPDATE sr SET
				sr.wOpRollAmtHKD = coir.wOpRollAmtHKD
			FROM #sResult AS sr
			INNER JOIN cteOpIOURollAmt AS coir ON coir.wRefNo = sr.wRefNo
			WHERE sr.wType = 'Y' AND sr.wOpRollAmtHKD = 0

			--******開發率 (David)*******************************************************
			;WITH cteIsLost AS
			(
				SELECT stafl.wUsrRiD AS wUsrRiD,
					   stafl.wLvlAgentCodeIn AS wAgentCodeIn,
					   IIF(DATEADD(DAY, 90, MAX(ISNULL(ert.wInDateTime, '1900-01-01'))) > @sCurDateTime, 'Y', 'N') AS wRollIn90Days,
					   MAX(ISNULL(mac.wCreditAmt + mac.wCreditCapitalAmt + mac.wCreditAmtYellow + mac.wCreditAmtForeign, 0)) AS wCreditAmt
				FROM #sTmpAgentFollow AS stafl
				LEFT JOIN dbo.eRollTran AS ert
					ON stafl.wAgentCodeIn = ert.wAgentCodeIn
				LEFT JOIN dbo.mAgentCredit AS mac
					ON mac.wAgentCodeIn = stafl.wLvlAgentCodeIn
					   AND
					   (
						   (
							   mac.wType = 'LIVE'
							   AND @sIsCurrent = 'Y'
						   )
						   OR
						   (
							   mac.wType = 'DATE'
							   AND mac.wDate = CAST(@sCurDateTime AS DATE)
							   AND @sIsCurrent = 'N'
						   )
					   )
				WHERE stafl.wIsBossSpecial = 'N'
				GROUP BY stafl.wUsrRiD,
						 stafl.wLvlAgentCodeIn
			)
			SELECT *
			INTO #sRollingIn90Days
			FROM cteIsLost;

			-- 流失戶口
			SELECT DISTINCT
                   sla.wAgentCodeIn
			INTO #sLostAgent
			FROM #sRollingIn90Days AS sla
			WHERE sla.wCreditAmt = 0
				  AND ISNULL(sla.wRollIn90Days, 'N') = 'N';
			
			-- (本月KPI週期 + 前2個月)總轉碼數(A+B+Y+F) 
			;WITH cteAllThreeMthRolling AS
			(
				SELECT staf.wLvlAgentCodeIn,
					   ISNULL(SUM(mabrm.wRollingAPlayHKD_WithoutInstant + mabrm.wRollingBPlayHKD_WithoutInstant + mabrm.wForeignTranHKD), 0) AS wRollingHKD
				FROM dbo.mAgentBalRollingMonth AS mabrm WITH (NOLOCK)
				INNER JOIN #sRecentThreeYearMth AS srtym
					ON srtym.wYearMth = mabrm.wYearMth
				--INNER JOIN #sAgentList AS sal
				--	ON sal.wAgentCodeIn = mabrm.wAgentCodeIn
				INNER JOIN #sTmpAgentFollow AS staf
					ON staf.wAgentCodeIn = mabrm.wAgentCodeIn
				LEFT JOIN #sLostAgent AS sla
					ON sla.wAgentCodeIn = staf.wLvlAgentCodeIn
				WHERE ISNULL(sla.wAgentCodeIn, '') = ''
				GROUP BY staf.wLvlAgentCodeIn
				UNION ALL
				SELECT staf.wLvlAgentCodeIn AS wAgentCodeIn,
					   ISNULL(SUM(eotds.wRolling * (eotds.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotds.wCustFxRate / eotds.wCustFxRateDiv))), 0) AS wRollingHKD
				FROM opt.eOPTranDtlSection AS eotds WITH (NOLOCK)
				INNER JOIN #sRecentThreeYearMth AS srtym
					ON eotds.wPeriodCodeIn LIKE '%' + srtym.wYearMth + '%'
				--INNER JOIN #sAgentList AS sal
				--	ON sal.wAgentCodeIn = eotds.wIntroducer
				INNER JOIN #sTmpAgentFollow AS staf
					ON staf.wAgentCodeIn = eotds.wIntroducer
				LEFT JOIN #sLostAgent AS sla
					ON sla.wAgentCodeIn = staf.wLvlAgentCodeIn
				LEFT JOIN #tmpCurrRateOpRoll AS curr
					ON eotds.wCustCurrCode = curr.wCurrCode
					   AND curr.wYearMth = srtym.wYearMth
				INNER JOIN dbo.mCompany AS mc
					ON mc.wCompNo = eotds.wCompNo
				WHERE eotds.wStatusOperate NOT IN ( '4', '9' )
					  AND ISNULL(sla.wAgentCodeIn, '') = ''
				GROUP BY staf.wLvlAgentCodeIn
			)
			SELECT rt.wLvlAgentCodeIn,
                   SUM(rt.wRollingHKD) AS wRollingHKD
			INTO #sAllThreeMthRolling
			FROM cteAllThreeMthRolling AS rt
			GROUP BY rt.wLvlAgentCodeIn;

			BEGIN;
				
				SELECT ect.RowID,
					ect.wCompNo,
					ect.wCageCodeIn,
					ect.wCurDateTime,
					ect.wAgentCodeIn,
					ect.wType,
					ect.wCreditDay,
					ect.wCreditAmt,
					ect.wCapitalAmt,
					ect.wMthInterestAmt,
					ect.wPercent,
					ect.wGuarantorCodeIn,
					ect.wCreateDate,
					ect.wRemark,
					ect.wUpdBy,
					ect.wUpdDt,
					ect.wCreditCapitalAmt,
					ect.wStatus,
					ect.wURemark,
					ect.wMasterCasinoCreditAmt,
					ect.wCashLoanAmt,
					ect.wCreditAmtYellow,
					ect.wCreditAmtForeign,
					ect.wCreditYellow_Type,
					ect.wCreditForeign_Type,
					ect.wCreditAmtDiff,
					ect.wCapitalAmtDiff,
					ect.wMthInterestAmtDiff,
					ect.wCreditCapitalAmtDiff,
					ect.wMasterCasinoCreditAmtDiff,
					ect.wCashLoanAmtDiff,
					ect.wCreditAmtYellowDiff,
					ect.wCreditAmtForeignDiff,
					ect.wURemarkDiff,
					ect.wCreditYellow_TypeDiff,
					ect.wCreditForeign_TypeDiff,
					ect.wIOUContractNo,
					ect.wAuthBy,
					ect.wLocationGrp,
					ect.wCurrCode,
					ect.wExpiryDateTime,
					ect.wForeignCapitalAmt,
					ect.wForeignCapitalAmtDiff,
					ect.wFxRate,
					ect.wShareDate,
					ect.wCreditExpiryDate,
					ect.wExtGrpCreditAmt,
					ect.wExtGrpCreditAmtDiff,
					ect.wCentralCreditUpdBy,
					ect.wCentralCreditUpdDt
				INTO #tmpCreditTran 
				FROM #sTmpAgentList stal
				INNER JOIN dbo.eCreditTran ect
				        ON stal.wAgentCodeIn = ect.wAgentCodeIn

				SELECT ectp.wAgentCodeIn, wCurrCode,wCreditCapitalAmt,ectp.wCreditTranRefRID,ectp.wCreditPresetEndRID
				INTO #tmpCreditTranPreset
				FROM #sTmpAgentList cal 
				INNER JOIN dbo.eCreditTranPreset ectp ON cal.wAgentCodeIn = ectp.wAgentCodeIn
				WHERE ectp.wCreditTranRefRID IS NOT NULL --AND ectp.wStatus <> 'D'

				;WITH cteAgentLst as (
					SELECT safl.wAgentCodeIn
					FROM #sTmpAgentList AS safl
					INNER JOIN #tmpCreditTran ect
				        ON safl.wAgentCodeIn = ect.wAgentCodeIn
						AND CAST(ect.wCurDateTime AS DATE) <= @sDateBeforeThreeMth
						GROUP BY safl.wAgentCodeIn
				),cteCreditTranSort AS (
					SELECT ROW_NUMBER() OVER(PARTITION BY ect.wAgentCodeIn ORDER BY ect.wCurDateTime) AS wSort,
						ect.RowID
					FROM cteAgentLst cal
					INNER JOIN #tmpCreditTran ect ON cal.wAgentCodeIn = ect.wAgentCodeIn
				), cteCreditPresetSort AS (
					SELECT ectp.wAgentCodeIn, wCurrCode,wCreditCapitalAmt, ccts.wSort AS wStartSort, ISNULL(ccts2.wSort,99999) AS wEndSort
					FROM cteAgentLst cal 
					INNER JOIN #tmpCreditTranPreset ectp ON cal.wAgentCodeIn = ectp.wAgentCodeIn
					LEFT JOIN cteCreditTranSort ccts ON ccts.RowID = ectp.wCreditTranRefRID
					LEFT JOIN cteCreditTranSort ccts2 ON ccts2.RowID = ectp.wCreditPresetEndRID
					WHERE ectp.wCreditTranRefRID IS NOT NULL --AND ectp.wStatus <> 'D'
				)
				SELECT ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn,
				                                               ect.wCurrCode,
				                                               msp.wYear + msp.wMonth
				                                  ORDER BY ect.wCurDateTime
				                                 ) AS RN,
				               ect.wAgentCodeIn,
				               ect.wCurrCode,
				               CAST(ect.wCurDateTime AS DATE) AS wCurDateTime,
				               (ISNULL(ect.wCreditAmt, 0) + ISNULL(ect.wCreditCapitalAmt, 0) + ISNULL(ect.wCreditAmtYellow, 0) + ISNULL(ect.wCreditAmtForeign, 0)
							   - ISNULL(ectp.wCreditCapitalAmt, 0)) * curr.wFxRate AS wTtlCreditAmt,
				               msp.wYear,
				               msp.wMonth,
				               msp.wStartDate,
				               msp.wEndDate,
				               msp.wStartDateTime,
				               msp.wEndDateTime,
				               DATEDIFF(DAY, msp.wStartDateTime, msp.wEndDateTime) AS wNumOfDays
						INTO #sCreditTran
				        FROM cteAgentLst AS cts
						INNER JOIN #tmpCreditTran AS ect
				        ON cts.wAgentCodeIn = ect.wAgentCodeIn
						INNER JOIN cteCreditTranSort csort ON ect.RowID = csort.RowID
				        INNER JOIN #sRecentThreeYearMth AS msp
				        ON ect.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime
						LEFT JOIN cteCreditPresetSort ectp ON ectp.wAgentCodeIn = ect.wAgentCodeIn
							   AND ectp.wCurrCode = ect.wCurrCode
							   AND csort.wSort >= ectp.wStartSort AND csort.wSort < ectp.wEndSort
						LEFT JOIN #sCurrLst AS curr
							  ON curr.wCurrCode = ect.wCurrCode
				        WHERE ect.wCurDateTime < @sEndDateOfThreeMth
						--AND ect.wAgentCodeIn = '8600022264'

				--SELECT * FROM #sCreditTran sct order by wagentcodein
				--RETURN

				;WITH cteAgentLst as (
					SELECT safl.wAgentCodeIn, ect.wCurrCode, max(ect.RowID) AS wMaxRID, MAX(msp.RN) as wMthRN --最小月份
					FROM #sTmpAgentList AS safl
					INNER JOIN #tmpCreditTran ect
				        ON safl.wAgentCodeIn = ect.wAgentCodeIn
						AND CAST(ect.wCurDateTime AS DATE) <= @sDateBeforeThreeMth
					INNER JOIN #sRecentThreeYearMth AS msp
				        ON ect.wCurDateTime < msp.wEndDateTime
					GROUP BY safl.wAgentCodeIn, ect.wCurrCode
				),cteCreditTranSort AS (
					SELECT ROW_NUMBER() OVER(PARTITION BY ect.wAgentCodeIn ORDER BY ect.wCurDateTime) AS wSort,
						ect.RowID
					FROM #tmpCreditTran ect
					INNER JOIN cteAgentLst cal ON cal.wAgentCodeIn = ect.wAgentCodeIn
				), cteCreditPresetSort AS (
					SELECT ectp.wAgentCodeIn, ectp.wCurrCode,ectp.wCreditCapitalAmt, ccts.wSort AS wStartSort, ISNULL(ccts2.wSort,99999) AS wEndSort
					FROM #tmpCreditTranPreset ectp
					INNER JOIN cteAgentLst cal ON cal.wAgentCodeIn = ectp.wAgentCodeIn
					LEFT JOIN cteCreditTranSort ccts ON ccts.RowID = ectp.wCreditTranRefRID
					LEFT JOIN cteCreditTranSort ccts2 ON ccts2.RowID = ectp.wCreditPresetEndRID
					WHERE ectp.wCreditTranRefRID IS NOT NULL --AND ectp.wStatus <> 'D'
				)
				INSERT INTO #sCreditTran
				(
				    RN,
				    wAgentCodeIn,
				    wCurrCode,
				    wCurDateTime,
				    wTtlCreditAmt,
				    wYear,
				    wMonth,
				    wStartDate,
				    wEndDate,
				    wStartDateTime,
				    wEndDateTime,
				    wNumOfDays
				)
				SELECT 0,
                       ect.wAgentCodeIn,
                       ect.wCurrCode,
                       msp.wStartDate AS  wCurDateTime,
                       (ISNULL(ect.wCreditAmt, 0) + ISNULL(ect.wCreditCapitalAmt, 0) + ISNULL(ect.wCreditAmtYellow, 0) + ISNULL(ect.wCreditAmtForeign, 0)
					   - ISNULL(ectp.wCreditCapitalAmt, 0)) * curr.wFxRate AS wTtlCreditAmt,
                       msp.wYear,
                       msp.wMonth,
                       msp.wStartDate,
                       msp.wEndDate,
                       msp.wStartDateTime,
                       msp.wEndDateTime,
                       DATEDIFF(DAY, msp.wStartDateTime, msp.wEndDateTime) AS wNumOfDays
                FROM #tmpCreditTran AS ect
				INNER JOIN cteAgentLst AS cts
                ON cts.wAgentCodeIn = ect.wAgentCodeIn AND ect.RowID = cts.wMaxRID
				INNER JOIN cteCreditTranSort csort ON ect.RowID = csort.RowID
                INNER JOIN #sRecentThreeYearMth AS msp
                ON wMthRN = msp.RN
				LEFT JOIN cteCreditPresetSort ectp ON ectp.wAgentCodeIn = ect.wAgentCodeIn
					   AND ectp.wCurrCode = ect.wCurrCode
					   AND csort.wSort >= ectp.wStartSort AND csort.wSort < ectp.wEndSort
				LEFT JOIN #sCurrLst AS curr
					  ON curr.wCurrCode = ect.wCurrCode
    --            WHERE --ect.wCurDateTime <= @sDateBeforeThreeMth
				----AND 
				--ect.wAgentCodeIn = '8600022264'

				;WITH cteAgentMth AS (
					SELECT sct.wAgentCodeIn, msp.wYear, msp.wMonth, sct.wCurrCode
					FROM #sRecentThreeYearMth msp 
					LEFT JOIN #sCreditTran sct ON sct.wCurDateTime <= msp.wEndDateTime
					GROUP BY sct.wAgentCodeIn, msp.wYear, msp.wMonth, sct.wCurrCode
				), cteAgentMthSum AS (
					SELECT cam.wAgentCodeIn, cam.wYear, cam.wMonth,cam.wCurrCode, SUM(CASE WHEN ISNULL(sct.wAgentCodeIn,'') <> '' THEN 1 ELSE 0 END) AS wSum
					FROM cteAgentMth cam 
					LEFT JOIN #sCreditTran sct ON cam.wAgentCodeIn = sct.wAgentCodeIn AND cam.wYear = sct.wYear AND cam.wMonth = sct.wMonth
					GROUP BY cam.wAgentCodeIn, cam.wYear, cam.wMonth,cam.wCurrCode
				), cteAgentMthMiss AS (
					SELECT cams.wAgentCodeIn, cams.wYear, cams.wMonth,cams.wCurrCode
					FROM cteAgentMthSum cams 
					WHERE cams.wSum = 0
				), cteAgentMthRN AS (
					SELECT camm.wAgentCodeIn, camm.wCurrCode, camm.wYear, camm.wMonth, sct.wYear AS wRefYear, sct.wMonth AS wRefMonth, MAX(sct.RN) AS wRefRN
					FROM cteAgentMthMiss camm
					LEFT JOIN #sCreditTran sct ON sct.wAgentCodeIn = camm.wAgentCodeIn AND sct.wYear + sct.wMonth < camm.wYear + camm.wMonth AND sct.wCurrCode = camm.wCurrCode
					GROUP BY camm.wAgentCodeIn, camm.wCurrCode, camm.wYear, camm.wMonth, sct.wYear, sct.wMonth
				)--SELECT * FROM cteAgentMthRN
				INSERT INTO #sCreditTran(
					RN,
					wAgentCodeIn,
					wCurrCode,
					wCurDateTime,
					wTtlCreditAmt,
					wYear,
					wMonth,
					wStartDate,
					wEndDate,
					wStartDateTime,
					wEndDateTime,
					wNumOfDays
				)
				SELECT 1,
				           camr.wAgentCodeIn,
				           camr.wCurrCode,
				           msp.wStartDate AS wCurDateTime,
				           sct.wTtlCreditAmt,
				           msp.wYear,
				           msp.wMonth,
				           msp.wStartDate,
				           msp.wEndDate,
				           msp.wStartDateTime,
				           msp.wEndDateTime,
				           DATEDIFF(DAY, msp.wStartDateTime, msp.wEndDateTime) AS wNumOfDays
                FROM cteAgentMthRN camr
				INNER JOIN #sRecentThreeYearMth AS msp ON msp.wYear = camr.wYear AND msp.wMonth = camr.wMonth
				INNER JOIN #sCreditTran sct ON sct.wAgentCodeIn = camr.wAgentCodeIn AND sct.wCurrCode = camr.wCurrCode 
					AND sct.wYear = camr.wYear AND sct.wMonth = camr.wRefMonth AND sct.RN = camr.wRefRN
				LEFT JOIN #sCurrLst AS curr
					  ON curr.wCurrCode = sct.wCurrCode
    --            WHERE --ect.wCurDateTime <= @sDateBeforeThreeMth
				----AND 
				--camr.wAgentCodeIn = '8600022264'

				--SELECT * FROM #sCreditTran

				;WITH cteToDoLst AS
				(
				    /**********START Get 當月 beginning Credit Amt**********/
				    SELECT i.RN,
				           i.wAgentCodeIn,
				           i.wCurrCode,
				           i.wTtlCreditAmt,
				           i.wCurDateTime AS wCurDate,
				           i.wYear,
				           i.wMonth,
				           i.wStartDate,
				           i.wEndDate,
				           i.wStartDateTime,
				           i.wEndDateTime,
				           i.wNumOfDays
				    FROM #sCreditTran i
				)
				SELECT *
				INTO #sToDoLst
				FROM cteToDoLst ctdl
				ORDER BY ctdl.wAgentCodeIn, ctdl.wCurrCode, ctdl.wYear,ctdl.wMonth, ctdl.RN;

				;WITH cteProcess AS
				(
					SELECT p.RN,
						   p.wAgentCodeIn,
						   p.wCurrCode,
						   p.wTtlCreditAmt,
						   p.wCurDate,
						   p.wYear,
						   p.wMonth,
						   p.wStartDate,
						   p.wEndDate,
						   p.wStartDateTime,
						   p.wEndDateTime,
						   CAST(p.wNumOfDays AS NUMERIC(12, 4)) AS wNumOfDays,
						   CAST(p.wEndDateTime AS DATE) AS wNextTxDate,
						   CAST(DATEDIFF(DAY, p.wCurDate, CAST(p.wEndDateTime AS DATE)) AS NUMERIC(12, 4)) AS wDays
					FROM #sToDoLst AS p
					INNER JOIN
					(
						SELECT MAX(tdl.RN) AS RN,
							   tdl.wAgentCodeIn,
							   tdl.wCurrCode,
							   tdl.wYear + tdl.wMonth AS wYearMth
						FROM #sToDoLst AS tdl
						GROUP BY tdl.wYear + tdl.wMonth,
								 tdl.wAgentCodeIn,
								 tdl.wCurrCode
					) AS d
						ON d.wAgentCodeIn = p.wAgentCodeIn
						   AND d.wCurrCode = p.wCurrCode
						   AND d.RN = p.RN
						   AND p.wYear + p.wMonth = d.wYearMth
					UNION ALL
					SELECT t.RN,
						   t.wAgentCodeIn,
						   t.wCurrCode,
						   t.wTtlCreditAmt,
						   t.wCurDate,
						   t.wYear,
						   t.wMonth,
						   t.wStartDate,
						   t.wEndDate,
						   t.wStartDateTime,
						   t.wEndDateTime,
						   CAST(t.wNumOfDays AS NUMERIC(12, 4)) AS wNumOfDays,
						   p.wCurDate AS wNextTxDate,
						   CAST(DATEDIFF(DAY, t.wCurDate, p.wCurDate) AS NUMERIC(12, 4)) AS wDays
					FROM #sToDoLst AS t
					INNER JOIN cteProcess AS p
						ON p.wAgentCodeIn = t.wAgentCodeIn
						   AND p.wCurrCode = t.wCurrCode
						   AND p.wYear = t.wYear
						   AND p.wMonth = t.wMonth
					WHERE t.RN + 1 = p.RN
				),
					 cteTmpResult AS
				(
					SELECT p.wAgentCodeIn,
						   p.wCurrCode,
						   p.wYear + p.wMonth AS wYearMth,
						   p.wTtlCreditAmt,
						   p.wCurDate,
						   p.wNumOfDays,
						   p.wDays,
						   CAST((p.wDays / p.wNumOfDays) AS NUMERIC(12, 4)) AS wRatio
					FROM cteProcess AS p
				)
				SELECT r.wAgentCodeIn AS wLvlAgentCodeIn,
					   SUM(r.wTtlCreditAmt * r.wRatio * ISNULL(stcr.wFxRate, 1)) AS wTtlCredit
				INTO #sAllThreeMthCreditTran
				FROM cteTmpResult AS r
				LEFT JOIN #sTmpCurrRateMth AS stcr
					ON stcr.wCurrCode = r.wCurrCode
				GROUP BY r.wAgentCodeIn;

			--SELECT sctr.wLvlAgentCodeIn,
			--       sctr.wTtlCredit
			--FROM #sAllThreeMthCreditTran AS sctr;
			END;		

			-- 批額轉碼倍數
			SELECT DISTINCT
				   staf.wUsrRiD,
				   staf.wLvlAgentCodeIn,
				   ISNULL(satmr.wRollingHKD, 0) AS wRollingHKD,
				   ISNULL(satmct.wTtlCredit, 0) AS wTtlCredit,
				   IIF(ISNULL(satmct.wTtlCredit, 0) = 0, @sCreditRollingRatioStd, ISNULL(satmr.wRollingHKD, 0) / ISNULL(satmct.wTtlCredit, 0)) AS wCreditRollingRatio
			INTO #sCreditRollingRatio
			FROM #sTmpAgentFollow AS staf
			LEFT JOIN #sAllThreeMthCreditTran AS satmct
				ON satmct.wLvlAgentCodeIn = staf.wLvlAgentCodeIn
			LEFT JOIN #sAllThreeMthRolling AS satmr
				ON satmr.wLvlAgentCodeIn = staf.wLvlAgentCodeIn
			WHERE staf.wIsFollow = 'Y' AND staf.wIncludeCreditRatioTarget = 'Y';

	    	;WITH cteActiveAgent AS
	        (
	    		SELECT DISTINCT
	    			   stafl.wUsrRiD AS wUsrRiD,
	    			   stafl.wLvlAgentCodeIn,
	    			   stafl.wAgentCodeIn,
					   stafl.wKPIDevelopmentRateType
	    		FROM dbo.eRollTran AS ert
	    		INNER JOIN #sTmpAgentFollow AS stafl
	    			ON stafl.wAgentCodeIn = ert.wAgentCodeIn
	    		INNER JOIN dbo.mAgent AS ma
	    			ON ma.wAgentCodeIn = stafl.wLvlAgentCodeIn
	    			   AND
	    			   (
	    				   (
	    					   ma.wAgentType = 'GAMBLERS'
	    					   AND stafl.wIsFollow = 'Y'
	    				   )
	    				   OR ma.wAgentType <> 'GAMBLERS'
	    			   )
	    		INNER JOIN dbo.mSettlePeriod AS msp
	    			ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
	    		WHERE msp.wYear + msp.wMonth = @pYearMth
	        ),
	    	cteActiveCount AS (
	    		SELECT aa.wUsrRiD, COUNT(DISTINCT aa.wLvlAgentCodeIn) AS wCnt FROM cteActiveAgent AS aa GROUP BY aa.wUsrRiD
	    	),
	    	cteLostCount AS (
	    		SELECT il.wUsrRiD, COUNT(IIF(il.wCreditAmt = 0 AND ISNULL(il.wRollIn90Days, 'N') = 'N', 1, NULL)) AS wCnt FROM #sRollingIn90Days AS il GROUP BY il.wUsrRiD
	    	),
			cteDevelopmentRateType AS (
				SELECT aa.wUsrRiD, aa.wKPIDevelopmentRateType, aa.wIncludeCreditRatioTarget FROM #sTmpAgentFollow AS aa GROUP BY aa.wUsrRiD,aa.wKPIDevelopmentRateType, aa.wIncludeCreditRatioTarget
			),
			cteUsrCreditRollingRatio AS (
				SELECT scrr.wUsrRiD, COUNT(IIF(scrr.wCreditRollingRatio < @sCreditRollingRatioStd, 1, NULL)) AS wCnt FROM #sCreditRollingRatio AS scrr GROUP BY scrr.wUsrRiD
			)
			UPDATE rt
			SET rt.wActiveCount = ISNULL(aa.wCnt, 0),
				rt.wLoseCount = ISNULL(il.wCnt, 0),
				rt.wCreditRatioTargetCount = ISNULL(crr.wCnt, 0),
				rt.wActiveRate = --開發率
				(IIF(drt.wKPIDevelopmentRateType = 'DEVELOP',
					 (
					 --DEVELOP calculation (開工戶口數 / 總戶口數) - (流失戶口數 / 總戶口數) 
					 IIF(
						 IIF(rt.wAgentCount <> 0, (CAST(ISNULL(aa.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0)
						 - IIF(rt.wAgentCount <> 0, (CAST(ISNULL(il.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0) < 0,
						 0,
						 (IIF(rt.wAgentCount <> 0, (CAST(ISNULL(aa.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0)
						  - IIF(rt.wAgentCount <> 0, (CAST(ISNULL(il.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0)
						 ))
					 ),
					 --RETENTION calculation (開工戶口數 / 總戶口數)
					 IIF(IIF(rt.wAgentCount <> 0, (CAST(ISNULL(aa.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0) < 0,
						 0,
						 (IIF(rt.wAgentCount <> 0, (CAST(ISNULL(aa.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0)))) -
				--批額不達標戶口%
				(IIF(rt.wAgentCount <> 0, (CAST(ISNULL(crr.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0))
				) * 100
			FROM #sTmpMDCommRateTran AS rt
			LEFT JOIN cteActiveCount AS aa
				ON aa.wUsrRiD = rt.wUsrRID
			LEFT JOIN cteLostCount AS il
				ON il.wUsrRiD = rt.wUsrRID
			LEFT JOIN cteDevelopmentRateType AS drt
				ON rt.wUsrRID = drt.wUsrRiD
			LEFT JOIN cteUsrCreditRollingRatio AS crr
				ON crr.wUsrRiD = rt.wUsrRID;

			-- handle negative wActiveRate
			UPDATE rt SET rt.wActiveRate = 0 FROM #sTmpMDCommRateTran AS rt WHERE rt.wActiveCount < 0;

			-- Member 開發 實出佣金率
			INSERT INTO #sTmpMDCommRateTranByTeam
	    	(
	    	    wUsrRID,
	    	    wTeamRID,
	    	    wActiveCommRate
	    	)
			SELECT mdc.wUsrRID, mdc.wTeamRID, ISNULL(MAX(ett.wPoint), 0) AS wActiveCommRate
			FROM #sTmpMDCommTran AS mdc 
			INNER JOIN #sTmpMDCommRateTran AS stmrt on stmrt.wUsrRID = mdc.wUsrRID
			LEFT JOIN dbo.eTeamTarget AS ett
	    		ON IIF(stmrt.wActiveRate < 0, 0, stmrt.wActiveRate) >= ett.wTarget
	    		   AND ett.wKPIType = 'RollComm_MD'
	    		   AND ett.wStatus = 'A'
	    		   AND ett.wType = 'KPI_DEVELOP'
	    		   AND mdc.wTeamRID = ett.wTeamRid
				   AND ett.wYearMth = @pYearMth
			GROUP BY mdc.wUsrRID, mdc.wTeamRID

			UPDATE stmrt
	    	SET stmrt.wActiveCommRate = ISNULL(cmc.wActiveCommRate, 0)
	    	FROM #sTmpMDCommRateTran AS stmrt
	    	LEFT JOIN #sTmpMDCommRateTranByTeam AS cmc
	    		ON stmrt.wUsrRID = cmc.wUsrRID; 

			--******Handle manager & leader**********************************************
			;WITH cteLeaderMember AS (
	    		SELECT 
	    			DISTINCT
                       sts.wLeaderRole,
                       sts.wLeaderUsrRID,
                       sts.wMemberUsrRID,
                       sts.wKPIDevelopmentRateType
	    		FROM #sTeamStructure AS sts
	    	)
	    	   INSERT INTO #sTmpMDCommRateTran
	    	   (
	    	       wUsrRID,
	    	       wIOUAmtHKD,
	    	       wSettleIOUAmtHKD,
	    	       wReturnMRate,
	    	       wReturnMCommRate,
	    	       wAgentCount,
	    	       wActiveCount,
	    	       wLoseCount,
	    	       wActiveRate,
	    	       wActiveCommRate
	    	   )
			SELECT sts.wLeaderUsrRID,
				   SUM(stmcrt.wIOUAmtHKD),
				   SUM(stmcrt.wSettleIOUAmtHKD),
				   IIF(SUM(stmcrt.wIOUAmtHKD) = 0, SUM(stmcrt.wSettleIOUAmtHKD), SUM(stmcrt.wSettleIOUAmtHKD) / SUM(stmcrt.wIOUAmtHKD)) * 100,
				   0,
				   SUM(stmcrt.wAgentCount),
				   SUM(stmcrt.wActiveCount),
				   SUM(stmcrt.wLoseCount),
				   (IIF(SUM(stmcrt.wAgentCount) = 0,
						0,
						IIF(
							SUM(CAST(stmcrt.wActiveCount AS NUMERIC(12, 6))) / SUM(CAST(stmcrt.wAgentCount AS NUMERIC(12, 6)))
							- IIF(MIN(sts.wKPIDevelopmentRateType) <> 'DEVELOP',
								  0,
								  SUM(CAST(stmcrt.wLoseCount AS NUMERIC(12, 6))) / SUM(CAST(stmcrt.wAgentCount AS NUMERIC(12, 6)))) < 0,
							0,
							(SUM(CAST(stmcrt.wActiveCount AS NUMERIC(12, 6))) / SUM(CAST(stmcrt.wAgentCount AS NUMERIC(12, 6)))
							 - IIF(MIN(sts.wKPIDevelopmentRateType) <> 'DEVELOP',
								   0,
								   SUM(CAST(stmcrt.wLoseCount AS NUMERIC(12, 6))) / SUM(CAST(stmcrt.wAgentCount AS NUMERIC(12, 6))))
							)))
					- (SUM(CAST(stmcrt.wCreditRatioTargetCount AS NUMERIC(12, 6))) / SUM(CAST(stmcrt.wAgentCount AS NUMERIC(12, 6))))
				   ) * 100,
				   0
			FROM #sTmpMDCommRateTran AS stmcrt
			INNER JOIN cteLeaderMember AS sts
				ON sts.wMemberUsrRID = stmcrt.wUsrRID
			GROUP BY sts.wLeaderUsrRID;

			-- handle negative wActiveRate
			UPDATE rt SET rt.wActiveRate = 0 FROM #sTmpMDCommRateTran AS rt WHERE rt.wActiveCount < 0;

			;WITH cteGroupID AS (
	    		SELECT 
	    			DISTINCT
					sts.wTeamRID,
                       sts.wLeaderRole,
                       sts.wLeaderUsrRID AS wUsrRiD
	    		FROM #sTeamStructure AS sts
	    	)
			INSERT INTO #sTmpMDCommRateTranByTeam
	    	(
	    	    wUsrRID,
	    	    wTeamRID,
	    	    wActiveCommRate
	    	)
			SELECT stmrt.wUsrRID, sts.wTeamRID, ISNULL(MAX(ett.wPoint), 0) AS wActiveCommRate
			FROM #sTmpMDCommRateTran AS stmrt
	  		INNER JOIN cteGroupID AS sts ON sts.wUsrRiD = stmrt.wUsrRID
			INNER JOIN dbo.eTeamTarget AS ett
	    		ON IIF(stmrt.wActiveRate < 0, 0, stmrt.wActiveRate) >= ett.wTarget
	    		   AND ett.wKPIType = 'RollComm_MD'
	    		   AND ett.wStatus = 'A'
	    		   AND ett.wType = 'KPI_DEVELOP'
	    		   AND ett.wTeamRID = sts.wTeamRid
				   AND ett.wYearMth = @pYearMth
			GROUP BY stmrt.wUsrRiD, sts.wTeamRID

			CREATE TABLE #sTmpOpCommUser(
				wRefNo VARCHAR(15),
				wUsrRid BIGINT,
				wIOURoleCommAmt NUMERIC(18,4)
			)

			;WITH cteMemberUsrLst AS (
				SELECT staf.wUsrRiD, staf.wTeamRID, staf.wGroupID
				FROM #sTmpAgentFollow staf
				GROUP BY staf.wUsrRiD, staf.wTeamRID, staf.wGroupID
			)
			INSERT INTO #sTmpOpCommUser
			(
			    wRefNo,
			    wUsrRid,
			    wIOURoleCommAmt
			)
			SELECT sr.wRefNo, sr.wUsrRid, sr.wReturnIOUCommAmt * (stmcrtbt.wActiveCommRate / 100) * erms.wCommRate AS wIOURoleCommAmt
            FROM #sResult AS sr
			INNER JOIN cteMemberUsrLst AS staf ON staf.wUsrRiD = sr.wUsrRid AND staf.wTeamRID = sr.wTeamRID
			INNER JOIN #sTmpMDCommRateTranByTeam AS stmcrtbt ON stmcrtbt.wUsrRID = sr.wUsrRid
			INNER JOIN dbo.eReturnMCommSet erms 
				ON erms.wRole = 'MEMBER' 
				AND erms.wYearMth = @pYearMth 
				AND erms.wGroupID = staf.wGroupID 
				AND erms.wStatus = 'A' 
				AND erms.wKPIType = 'RollComm_MD'
				AND erms.wTeamRid = staf.wTeamRID
			WHERE sr.wType = 'Y'

			----
			CREATE TABLE #sTeamRoleCommRate
			(
				wTeamRID      BIGINT,
				wRole   VARCHAR(30),
				wCommRate numeric(12,6)
			);

			;With cteTeamRoleCount AS (
			SELECT satl.wTeamRID, (CASE WHEN satl.wRole LIKE '%MANAGER%' THEN 'MANAGER' ELSE wRole END) wRole, COUNT(1) AS wCount
 			FROM #sAllTeamLeader satl
			WHERE satl.wRole = 'LEADER' OR satl.wRole LIKE '%MANAGER%'
			GROUP BY (CASE
			         WHEN satl.wRole LIKE '%MANAGER%' THEN
			         'MANAGER'
			         ELSE
			         wRole
			         END
			         ),
			         satl.wTeamRID
			)
			INSERT INTO #sTeamRoleCommRate
			(
				wTeamRID,
				wRole,
				wCommRate
			)
			SELECT ctrc.wTeamRID,
				   ctrc.wRole,
				   ROUND(erms.wCommRate / ctrc.wCount, 6, 1)
			FROM cteTeamRoleCount AS ctrc
			INNER JOIN dbo.mTeam AS mt
				ON ctrc.wTeamRID = mt.RowID
			INNER JOIN dbo.eReturnMCommSet AS erms
				ON erms.wRole = ctrc.wRole
				   AND erms.wKPIType = 'RollComm_MD'
				   AND erms.wGroupID = mt.wGroupID
				   AND erms.wTeamRid = mt.RowID
				   AND erms.wYearMth = @pYearMth
				   AND erms.wStatus = 'A';
			----

			INSERT INTO #sTmpOpCommUser
			(
			    wRefNo,
			    wUsrRid,
			    wIOURoleCommAmt
			)
			SELECT sr.wRefNo, sts.wLeaderUsrRID, sr.wReturnIOUCommAmt * (stmrtbt.wActiveCommRate / 100) * strcr.wCommRate AS wIOURoleCommAmt
			FROM #sResult AS sr
			INNER JOIN #sTeamStructure AS sts
	    		ON sts.wMemberUsrRID = sr.wUsrRID AND sr.wTeamRID = sts.wTeamRID
			INNER JOIN #sTeamRoleCommRate strcr ON strcr.wTeamRID = sts.wTeamRID AND strcr.wRole = sts.wLeaderRole
			INNER JOIN #sTmpMDCommRateTranByTeam stmrtbt ON stmrtbt.wUsrRID = sts.wLeaderUsrRID AND stmrtbt.wTeamRID = sts.wTeamRID
			WHERE sr.wType = 'Y'

			;WITH cteOpCommSum AS (
				SELECT sr.wRefNo, SUM(wIOURoleCommAmt) AS wTot_IOURoleCommAmt
				FROM #sResult AS sr
				INNER JOIN #sTmpOpCommUser AS stocu ON sr.wRefNo = stocu.wRefNo
				WHERE sr.wType = 'Y'
				GROUP BY sr.wRefNo
			)
			UPDATE sr SET
				sr.wFinalTotalCommAmt = cocs.wTot_IOURoleCommAmt
			FROM #sResult AS sr
			INNER JOIN cteOpCommSum AS cocs ON sr.wRefNo = cocs.wRefNo
			WHERE sr.wType = 'Y'

			SELECT * FROM #sResult WHERE wType = 'Y'
		END

	END
		    
	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
        DROP TABLE #sAgentList;
    IF OBJECT_ID('tempdb..#sTeamReturnMCommSet') IS NOT NULL
        DROP TABLE #sTeamReturnMCommSet;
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
	IF OBJECT_ID('tempdb..#sExcludedIOU') IS NOT NULL
		DROP TABLE #sExcludedIOU;
	IF OBJECT_ID('tempdb..#tmpCurrRateOpRoll') IS NOT NULL
		DROP TABLE #tmpCurrRateOpRoll;
	IF OBJECT_ID('tempdb..#sTmpOpRollTran') IS NOT NULL
		DROP TABLE #sTmpOpRollTran;
	IF OBJECT_ID('tempdb..#sTmpMDCommRateTranByTeam') IS NOT NULL
		DROP TABLE #sTmpMDCommRateTranByTeam
	IF OBJECT_ID('tempdb..#sRecentThreeYearMth') IS NOT NULL
		DROP TABLE #sRecentThreeYearMth
	IF OBJECT_ID('tempdb..#sTmpCurrRateMth') IS NOT NULL
		DROP TABLE #sTmpCurrRateMth
	IF OBJECT_ID('tempdb..#sCurrLst') IS NOT NULL
		DROP TABLE #sCurrLst
	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult
END

GO
