SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessMDKPIComm_offline](
	@pUsrRid bigint,
	@pYearMth varchar(6),
	@pTryRun char(1) = 'Y',
	@pOutputType varchar(50) = 'API' 
)
AS
--DECLARE @pUsrRid BIGINT = 0,
--        @pYearMth VARCHAR(6) = '201809',
--        @pTryRun CHAR(1) = 'Y',
--        @pOutputType VARCHAR(50) = 'KPIMDCOMMISSIONDTLRPT'; --KPIMDCOMMISSIONSUMMARYRPT , KPIMDCOMMISSIONDTLRPT
BEGIN

	SET NOCOUNT ON;

	DECLARE @sDB_Address varchar(50)
	SELECT @sDB_Address = CAST(CONNECTIONPROPERTY('local_net_address') AS varchar(50))
	IF (@sDB_Address = '192.201.200.20') BEGIN
		SET @pYearMth = '201802';
	END
	/*
	DECLARE @sRtn TABLE(
		wRecordType char(1), --API H / D
		wUsrRid bigint,
		wUsrID varchar(15),
		wUsrCName nvarchar(30),
		wSalesUsrRid bigint,
		wSalesUsrID varchar(15),
		wSalesUsrCName nvarchar(30),
		wTeamName nvarchar(40),
		wTeamRid bigint,
		wRole varchar(30),
		wRoleCommRate numeric(12,6),
		wTotalCommAmt numeric(22,4),--業績
		wTotalCommAmtRate numeric(12,6),--業績%(1)
		wCommM_Rate numeric(12,6), --M數%(2)
		wCommM_RateColor varchar(20),
		wCommM_Amt  numeric(22,4), --M業績(2)
		wCommM_Win_Amt  numeric(22,4), --M業績上(4)
		wCommM_Loss_Amt numeric(22,4), --M業績下(4)
		wCommC_Rate numeric(12,6), --現金%(2)
		wCommC_RateColor varchar(20),
		wCommC_Amt numeric(22,4), --現金業績(2)
		wCommC_Win_Amt numeric(22,4), --現金業績上(4)
		wCommC_Loss_Amt numeric(22,4), --現金業績下(4)
		wTotalSettleMRate numeric(12,6), --回M% (1)
		wMarkerAmt numeric(22,4), --本月出 (2)
		wSettleMarkerAmt numeric(22,4), --本月回 (2) 
		wTotalActiveRate numeric(12,6), --開發比例 (1) 
		wActiveRate numeric(12,6), --開工率% (3)
		wActiveRateColor varchar(20),
		wActiveCount int, --開工戶 (X)
		wLossRate numeric(12,6), --流失率% (3)
		wLossRateColor varchar(20),
		wLossCount int, --流失戶 (X)
		wAgentCount int, --總戶口 (X) 
		wApiDetailType varchar(10), --API Detail(RollType / Location)
		wDetailTitle nvarchar(10), --API Detail
		wCurrCode varchar(3),
		wLocation varchar(50),
		wType char(1), 
		wWinLossType char(1), 
		wColor varchar(20), --API Detail
		wDetailRate numeric(12,6), --API Detail
		wRollCashComm numeric(22,4), --API Detail
		wRollIOUComm numeric(22,4), --API Detail
		wRollCashWinComm numeric(22,4), --API Detail
		wRollCashLossComm numeric(22,4), --API Detail
		wRollIOUWinComm numeric(22,4), --API Detail
		wRollIOULossComm numeric(22,4), --API Detail
		wTotalSettleMCommRate numeric(12,6), --回M佣% MD佣金明細報表
		wReturnIOUCommAmt numeric(22,4), --報表 回M佣
		wActiveCommRate numeric(22,4), -- 報表 開發佣%
		wFinalCashCommAmt numeric(22,4),
		wFinalIOUCommAmt numeric(22,4),
		wFinalRoleCommAmt numeric(22,4)
	)
	select * from @sRtn
	return;
	--*/
	--SET @pYearMth = '201802'

	/*
		Get Usr Team & Role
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

	DECLARE @sRole varchar(30) = 'MEMBER', @sHaveHistory CHAR(1) = 'N';
	
	DECLARE @sBeginTranCount INT = 0

	SET @sBeginTranCount = @@trancount;

	DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurDateTime DATETIME2(7) ,
            @sCurMonthStartDateTime DATETIME2(7) ,
            @sCurMonthEndDateTime DATETIME2(7) ,
            @sIsCurrent VARCHAR(1) = 'Y'

	SELECT  @sCurYearMth = wCurYearMth ,
            @sCurDateTime = wCurDateTime ,
            @sCurMonthStartDateTime = wCurMonthStartDateTime ,
            @sCurMonthEndDateTime = wCurMonthEndDateTime ,
            @sIsCurrent = wIsCurrent
    FROM    dbo.fnGetMD_MthPeriod(@pYearMth)

	SET @pYearMth = @sCurYearMth

	CREATE TABLE #sRtn(
		wRecordType char(1), --API H / D
		wUsrRid bigint,
		wUsrID varchar(15),
		wUsrCName nvarchar(30),
		wSalesUsrRid bigint,
		wSalesUsrID varchar(15),
		wSalesUsrCName nvarchar(30),
		wTeamName nvarchar(40),
		wTeamRid bigint,
		wRole varchar(30),
		wRoleCommRate numeric(12,6),
		wTotalCommAmt numeric(22,4),--業績
		wTotalCommAmtRate numeric(12,6),--業績%(1)
		wCommM_Rate numeric(12,6), --M數%(2)
		wCommM_RateColor varchar(20),
		wCommM_Amt  numeric(22,4), --M業績(2)
		wCommM_Win_Amt  numeric(22,4), --M業績上(4)
		wCommM_Loss_Amt numeric(22,4), --M業績下(4)
		wCommC_Rate numeric(12,6), --現金%(2)
		wCommC_RateColor varchar(20),
		wCommC_Amt numeric(22,4), --現金業績(2)
		wCommC_Win_Amt numeric(22,4), --現金業績上(4)
		wCommC_Loss_Amt numeric(22,4), --現金業績下(4)
		wTotalSettleMRate numeric(22,6), --回M% (1)
		wMarkerAmt numeric(22,4), --本月出 (2)
		wSettleMarkerAmt numeric(22,4), --本月回 (2) 
		wTotalActiveRate numeric(12,6), --開發比例 (1) 
		wActiveRate numeric(12,6), --開工率% (3)
		wActiveRateColor varchar(20),
		wActiveCount int, --開工戶 (X)
		wLossRate numeric(12,6), --流失率% (3)
		wLossRateColor varchar(20),
		wLossCount int, --流失戶 (X)
		wAgentCount int, --總戶口 (X) 
		wApiDetailType varchar(10), --API Detail(RollType / Location)
		wDetailTitle nvarchar(10),
		wCurrCode varchar(3),
		wLocation varchar(50),
		wType char(1), 
		wWinLossType char(1), 
		wColor varchar(20), --API Detail
		wDetailRate numeric(12,6), --API Detail
		wRollCashComm numeric(22,4), --API Detail
		wRollIOUComm numeric(22,4), --API Detail
		wRollCashWinComm numeric(22,4), --API Detail
		wRollCashLossComm numeric(22,4), --API Detail
		wRollIOUWinComm numeric(22,4), --API Detail
		wRollIOULossComm numeric(22,4), --API Detail
		wTotalSettleMCommRate numeric(12,6), --回M佣% MD佣金明細報表
		wReturnIOUCommAmt numeric(22,4), --回M佣
		wActiveCommRate numeric(22,4), -- 開發佣%
		wFinalCashCommAmt numeric(22,4),
		wFinalIOUCommAmt numeric(22,4),
		wFinalRoleCommAmt numeric(22,4)
	)

	--跟進戶口連下線
	CREATE TABLE #sTmpAgentFollow
	(
		[wTeamRID]                BIGINT,
		[wGroupID]                NVARCHAR(100),
		[wUsrRiD]                 BIGINT,
		[wRole]                   VARCHAR(30),
		[wLvlAgentCodeIn]         VARCHAR(14),
		[wAgentCodeIn]            VARCHAR(14),
		[wIsFollow]               VARCHAR(1),
		[wKPIDevelopmentRateType] VARCHAR(10)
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
		wFinalRoleCommAmt numeric(18,4)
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
		wLastSettleDate date
	)

	CREATE TABLE #sTmpMDCommRateTran(
		wUsrRID bigint,
		wIOUAmtHKD numeric(22,4),
		wSettleIOUAmtHKD numeric(22,4),
		wReturnMRate numeric(22,6),
		wReturnMCommRate numeric(12,6),
		wAgentCount int,
		wActiveCount int,
		wLoseCount int,
		wActiveRate numeric(12,6),
		wActiveCommRate numeric(12,6)
	)

	CREATE TABLE #sTmpMDCommRateTranByTeam(
		wUsrRID bigint,
		wTeamRID bigint,
		wActiveCommRate numeric(12,6)
	)

	CREATE TABLE #sExcludedIOU (
		wRefNo VARCHAR(50)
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

		INSERT INTO #sTmpAgentFollow
		(
		    wTeamRID,
		    wGroupID,
		    wUsrRiD,
		    wRole,
		    wLvlAgentCodeIn,
		    wAgentCodeIn,
		    wIsFollow,
		    wKPIDevelopmentRateType
		)
		SELECT faf.wTeamRID,
			   faf.wGroupID,
			   faf.wUsrRiD,
			   faf.wRole,
			   faf.wLvlAgentCodeIn,
			   faf.wAgentCodeIn,
			   faf.wIsFollow,
			   faf.wKPIDevelopmentRateType
		FROM dbo.fnGetMDKPI_AgentFollow(@pUsrRid, @sCurYearMth, @pLineGrp, @pRole, @sIsCurrent, '') as faf
		WHERE faf.wRole = 'MEMBER'
		;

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

		UPDATE tmp SET 
			wLeaderRole = 'MANAGER'
		FROM #sTeamStructure tmp
		WHERE wLeaderRole LIKE '%MANAGER%';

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
	--#sTeamRoleCommRate , wKPIType = 'RollComm_MD', if m team more than 1 leader / manager(include SR.1,SR.2), commRate = commRate/Count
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

	--SELECT * FROM #sTeamRoleCommRate AS strcr ORDER BY strcr.wTeamRID;

	SELECT @sHaveHistory = IIF(COUNT(1) > 0, 'Y', 'N') FROM dbo.eMDCommTran AS emct WHERE emct.wYear + emct.wMonth = @pYearMth;

	--SET @sHaveHistory = 'N'

	PRINT @sHaveHistory;

	IF (@sHaveHistory = 'N')
	BEGIN 
	-- Calculation Logic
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
		SELECT staf.wUsrRiD, 0, 0, 0, 0, COUNT(DISTINCT staf.wLvlAgentCodeIn), 0, 0, 0, 0
		FROM #sTmpAgentFollow AS staf
		GROUP BY staf.wUsrRiD;

		--SELECT * FROM #sTmpMDCommRateTran AS stmcrt ORDER BY stmcrt.wUsrRID;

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
	       --            SUM(IIF(eftd.wCapitalType IN ( 'I', 'CI' ), eftd.wRolling * (eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv) * (mfgs.wCustFxRate / mfgs.wCustFxRateDiv), 0)) AS wRollingIOUHKD
					   SUM(IIF(eftd.wCapitalType IN ( 'C', 'S' ), eftd.wRolling * mcp.wFxRateDivide, 0)) AS wRollingCashHKD,
	                   SUM(IIF(eftd.wCapitalType IN ( 'I', 'CI' ), eftd.wRolling * mcp.wFxRateDivide, 0)) AS wRollingIOUHKD
	            FROM dbo.eForeignTranDtl AS eftd WITH (NOLOCK)
	            INNER JOIN #sAgentList AS sal
	                ON sal.wAgentCodeIn = eftd.wAgentCodeIn
	            --INNER JOIN dbo.mForeignGameSite mfgs WITH (NOLOCK)
	            --    ON eftd.wGameSite = mfgs.wGameSiteCode
	            INNER JOIN dbo.mSettlePeriod AS msp WITH (NOLOCK)
	                ON msp.wPeriodCodeIn = eftd.wPeriodCodeIn
				LEFT JOIN dbo.mCurrencyPeriod mcp ON mcp.wCurrCode = 'HKD' AND mcp.wToCurrCode = eftd.wCapitalCurrCode AND mcp.wDate = eftd.wDate
	            LEFT JOIN dbo.mLookUp mluGameSite ON eftd.wGameSite = mluGameSite.wCode AND mluGameSite.wType = 'F_GAMESITE'
				WHERE msp.wYear + msp.wMonth = @pYearMth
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
	    
	        WITH cteOperate AS
	        (
	            SELECT eotds.wIntroducer AS wAgentCodeIn,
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
				INNER JOIN #sAgentList AS sal
                ON sal.wAgentCodeIn = eotds.wIntroducer
				--INNER JOIN dbo.eRollTran ert ON eotds.wRefNo = ert.wRefNoOperate
				--INNER JOIN dbo.eRollTranDtl AS ertd WITH (NOLOCK)
    --            ON ertd.wTranNo = ert.wTranNo
	   --         INNER JOIN dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
	   --             ON ertdr.wReferRID = ertd.RowID
				LEFT JOIN #tmpCurrRateOpRoll curr
				ON eotds.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = @pYearMth
	            INNER JOIN dbo.mCompany AS mc
	                ON mc.wCompNo = eotds.wCompNo
	            --WHERE eotds.wStatusOperate NOT IN ( '4', '9' )
				WHERE eotds.wStatusOperate = '11'
	                  AND SUBSTRING(eotds.wPeriodCodeIn, 4, 6) = @pYearMth
	            GROUP BY IIF(eotds.wWinLoss >= 0, 'W', 'L'),
	                     eotds.wIntroducer,
	                     eotds.wSettleCurrCode,
	                     mc.wLocation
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
	        INNER JOIN cteOperate AS r
	            ON r.wAgentCodeIn = stgll.wAgentCodeIn
	        GROUP BY stgll.wLvlAgentCodeIn,
	                 r.wCurrCode,
	                 r.wLocation,
	                 r.wShowType,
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
	               ekcs.wUpdDt 
			INTO #sTmpMDCommRateRoll 
	    	FROM dbo.eKPICommSet AS ekcs 
	    	WHERE ekcs.wYear + ekcs.wMonth = @pYearMth
	    	AND ekcs.wStatus = 'A';
	    
	    	--SELECT * FROM #sTmpMDCommRateRoll AS tmcrr;
	    	
	    	WITH cteRollCommRate AS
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
	    
	    	SELECT '879',* FROM #sTmpMDCommTranRoll;
	    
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
				wFinalRoleCommAmt
	    	)
	    	SELECT DISTINCT stal.wUsrRiD, stal.wTeamRID, 0, 0, 0, 0, 0, 0, 0, 0, 0 FROM #sTmpAgentList AS stal;
	    	
	    	WITH cteData AS
	    	(
	    		SELECT stmtr.wUsrRID,
	    			   --stmtr.wTeamRID,
	    			   SUM(stmtr.wRollCashComm) AS wRollCashComm,
	    			   SUM(stmtr.wRollIOUComm) AS wRollIOUComm,
	    			   0 AS wMRateIOUCommAmt,
	    			   0 AS wReturnIOUCommAmt,
	    			   0 AS wFinalCashCommAmt,
	    			   0 AS wFinalIOUCommAmt
	    		FROM #sTmpMDCommTranRoll AS stmtr
	    		GROUP BY stmtr.wUsrRID
	    	)
	    	UPDATE stmtr
	    	SET stmtr.wOrgCashCommAmt = d.wRollCashComm,
	    		stmtr.wOrgIOUCommAmt = d.wRollIOUComm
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
					  AND rtn.wReturnType IN ( 'R', 'M' )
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
					  AND rtn.wReturnType IN ( 'R', 'M' )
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
				LEFT JOIN dbo.eRollTranDtlIOU ertdi ON eit.wRefNo =ertdi.wIOURefNo 
				LEFT JOIN dbo.eRollTranDtl AS ertd WITH (NOLOCK)
					ON ertd.RowID = ertdi.wReferRID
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

			--SELECT * FROM #sExcludedIOU AS sei;
	    
	    	--********回M率 (Carey)*********************************
	    	--Insert into #sTmpIOUTran, 回M率以 HKD 計算
	    	INSERT INTO #sTmpIOUTran
	    	(wAgentCodeIn, wUsrRid, wMType, wRefNo, wRefRID, wCurrCode, wAmount, wAmountHKD, wTotSetAmt, wTotSetAmtHKD, wOrgCommAmt, wIsCurMthIOU, wIsCurMthSettle, wLastSettleDate)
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
				ei.wLastSettleDate
	    	FROM #sAgentList AS sal
			INNER JOIN #sTmpGrpLevelList stgll ON stgll.wAgentCodeIn = sal.wAgentCodeIn
	    	INNER JOIN dbo.eIOUTran ei ON ei.wAgentCodeIn = sal.wAgentCodeIn
			LEFT JOIN #sExcludedIOU AS sei ON sei.wRefNo = ei.wRefNo
	    	LEFT JOIN #sCurrRate scr ON ei.wCurrCode = scr.wToCurrCode
	    	WHERE ei.wCurDateTime BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
			AND ei.wRollSource NOT IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','MTHINT_M','HOLD_STORE','MTHINT')
			AND sei.wRefNo IS NULL;
	    
	    	INSERT INTO #sTmpIOUTran
	    	(wAgentCodeIn, wUsrRid, wMType, wRefNo, wRefRID, wCurrCode, wAmount, wAmountHKD, wTotSetAmt, wTotSetAmtHKD, wOrgCommAmt, wIsCurMthIOU, wIsCurMthSettle, wLastSettleDate)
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
				ei.wLastSettleDate
	    	FROM #sAgentList AS sal
	    	INNER JOIN #sTmpGrpLevelList stgll ON stgll.wAgentCodeIn = sal.wAgentCodeIn
	    	INNER JOIN dbo.eSpecialIOUTran ei ON ei.wAgentCodeIn = sal.wAgentCodeIn
			LEFT JOIN #sExcludedIOU AS sei ON sei.wRefNo = ei.wRefNo
	    	LEFT JOIN #sCurrRate scr ON ei.wCurrCode = scr.wToCurrCode
	    	WHERE ei.wCurDateTime BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
	    	AND ei.wTranType NOT IN ('CWO','CWR','TSO','TSR')
			AND ei.wRollSource NOT IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','MTHINT_M','HOLD_STORE','MTHINT')
			AND sei.wRefNo IS NULL;
	    	
	    	;WITH cteIOUTranByUsr AS (
	    		SELECT sti.wUsrRid,
	    			   SUM(sti.wAmountHKD) AS wIOUAmtHKD,
	    			   SUM(sti.wTotSetAmtHKD) AS wSettleIOUAmtHKD,
	    			   (SUM(sti.wTotSetAmtHKD) / (CASE
	    											 WHEN SUM(sti.wAmountHKD) > 0 THEN
	    												 SUM(sti.wAmountHKD)
	    											 ELSE
	    												 1
	    										 END
	    										)) * 100 AS wReturnMRate
	    		FROM #sTmpIOUTran AS sti
	    		GROUP BY sti.wUsrRid
	    	)
			UPDATE stmrt
			SET stmrt.wIOUAmtHKD = sti.wIOUAmtHKD,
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
	    		stmt.wMRateIOUCommAmt = stmt.wOrgIOUCommAmt * stmrt.wReturnMCommRate / 100
	    	FROM #sTmpMDCommTran stmt
	    	INNER JOIN #sTmpMDCommRateTran stmrt ON stmt.wUsrRID = stmrt.wUsrRID
	    
	    	--********M價值 < Rolling * 回M率 > M單 (Carey)*********************************
	    	-- wMRateIOUCommAmt > #sTmpIOUTran wIsCurMthIOU = 'Y',wOrgCommAmt
	    	UPDATE sti SET 
	    		sti.wOrgCommAmt = ROUND((sti.wAmountHKD / stmrt.wIOUAmtHKD) * stmt.wMRateIOUCommAmt,4,1)
	    	FROM #sTmpIOUTran sti 
	    	LEFT JOIN #sTmpMDCommTran stmt ON stmt.wUsrRID = sti.wUsrRid
	    	LEFT JOIN #sTmpMDCommRateTran stmrt ON stmrt.wUsrRID = sti.wUsrRid
	    	WHERE sti.wIsCurMthIOU = 'Y' AND sti.wAmountHKD > 0 AND stmrt.wIOUAmtHKD > 0 
	    
	    	
	    	--********實M佣 (Carey)*********************************
			--舊單 找出舊單的價值
	    	UPDATE sti SET 
	    		sti.wOrgCommAmt = ISNULL(ema.wOrgCommAmt,0) * stmcrt.wReturnMCommRate / 100, 
				sti.wAmount = ISNULL(ei.wAmount, esi.wAmount), 
	    		sti.wAmountHKD = ISNULL(ei.wAmount, esi.wAmount) * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ISNULL(ei.wFxRate,esi.wFxRate) END)
	    	FROM #sTmpIOUTran sti 
			LEFT JOIN #sTmpMDCommRateTran AS stmcrt ON stmcrt.wUsrRID = sti.wUsrRid
	    	LEFT JOIN dbo.eMDIOUCommAmt ema ON ema.wRefNo = sti.wRefNo AND ema.wMType = sti.wMType AND ema.wIsCurMthIOU = 'Y'
	    	LEFT JOIN dbo.eIOUTran ei ON ei.RowID = ema.wRefRID AND ei.wRefNo = ema.wRefNo
	    	LEFT JOIN dbo.eSpecialIOUTran esi ON esi.RowID = ema.wRefRID AND esi.wRefNo = ema.wRefNo
	    	LEFT JOIN #sCurrRate scr ON sti.wCurrCode = scr.wToCurrCode
	    	WHERE sti.wIsCurMthIOU <> 'Y'
			
			--本月借單, 並還款 join借單 以得出價值
	    	UPDATE sti SET
	    		sti.wOrgCommAmt = ISNULL(sti2.wOrgCommAmt,0), sti.wAmount = ISNULL(sti2.wAmount,0), sti.wAmountHKD = ISNULL(sti2.wAmountHKD,0)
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

			;WITH cteReturn AS (
				SELECT sti.wUsrRid, sti.wRefNo, wOrgCommAmt
				FROM #sTmpIOUTran sti
				WHERE sti.wIsCurMthSettle = 'Y'
				GROUP BY sti.wUsrRid, sti.wRefNo, sti.wOrgCommAmt
			),
			cteReturnIOUComm AS (
				SELECT cr.wUsrRid, SUM(ISNULL(cr.wOrgCommAmt,0)) AS wReturnIOUCommAmt
				FROM cteReturn cr
				GROUP BY cr.wUsrRid
			)
			UPDATE stmt SET 
	    		stmt.wReturnIOUCommAmt = cri.wReturnIOUCommAmt
	    	FROM #sTmpMDCommTran stmt 
	    	INNER JOIN cteReturnIOUComm cri ON cri.wUsrRid = stmt.wUsrRID
	    
		/* --OP#21057
	    	;WITH cteReturnIOUComm AS (
	    		SELECT sti.wUsrRid, SUM((sti.wTotSetAmtHKD / sti.wAmountHKD) * sti.wOrgCommAmt) AS wReturnIOUCommAmt
	    		FROM #sTmpIOUTran sti
	    		WHERE sti.wTotSetAmtHKD > 0 AND sti.wOrgCommAmt > 0
	    		GROUP BY sti.wUsrRid
	    	)
	    	UPDATE stmt SET 
	    		stmt.wReturnIOUCommAmt = cri.wReturnIOUCommAmt
	    	FROM #sTmpMDCommTran stmt 
	    	INNER JOIN cteReturnIOUComm cri ON cri.wUsrRid = stmt.wUsrRID
	    */
	    	--******開發率 (David)*******************************************************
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
	    	cteIsLost AS
	        (
	    		SELECT stafl.wUsrRiD AS wUsrRiD,
	    			   stafl.wLvlAgentCodeIn AS wAgentCodeIn,
	    			   IIF(DATEADD(DAY, 90, MAX(ISNULL(ert.wInDateTime, '1900-01-01'))) > @sCurDateTime, 'Y', 'N') AS wRollIn90Days,
	    			   MAX(ISNULL(mac.wCreditAmt, 0)) AS wCreditAmt
	    		FROM #sTmpAgentFollow AS stafl
	    		LEFT JOIN dbo.eRollTran AS ert
	    			ON stafl.wAgentCodeIn = ert.wAgentCodeIn
	    		LEFT JOIN dbo.mAgentCredit AS mac
	    			ON mac.wAgentCodeIn = stafl.wLvlAgentCodeIn
	    			   AND ((mac.wType = 'LIVE' AND @sIsCurrent = 'Y') OR (mac.wType = 'DATE' AND mac.wDate = CAST(@sCurDateTime AS DATE) AND @sIsCurrent = 'N'))
	    		GROUP BY stafl.wUsrRiD,
	    				 stafl.wLvlAgentCodeIn
	        ),
	    	cteActiveCount AS (
	    		SELECT aa.wUsrRiD, COUNT(DISTINCT aa.wLvlAgentCodeIn) AS wCnt FROM cteActiveAgent AS aa GROUP BY aa.wUsrRiD
	    	),
	    	cteLostCount AS (
	    		SELECT il.wUsrRiD, COUNT(IIF(il.wCreditAmt = 0 AND ISNULL(il.wRollIn90Days, 'N') = 'N', 1, NULL)) AS wCnt FROM cteIsLost AS il GROUP BY il.wUsrRiD
	    	),
			cteDevelopmentRateType AS (
				SELECT aa.wUsrRiD, aa.wKPIDevelopmentRateType FROM cteActiveAgent AS aa GROUP BY aa.wUsrRiD,aa.wKPIDevelopmentRateType
			)
			UPDATE rt
			SET rt.wActiveCount = ISNULL(aa.wCnt, 0),
				rt.wLoseCount = ISNULL(il.wCnt, 0),
				rt.wActiveRate = --開發率
				IIF(drt.wKPIDevelopmentRateType = 'DEVELOP',
					(
					--DEVELOP calculation (開工戶口數 / 總戶口數) - (流失戶口數 / 總戶口數) 
					IIF(
						IIF(rt.wAgentCount <> 0, (CAST(ISNULL(aa.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0)
						- IIF(rt.wAgentCount <> 0, (CAST(ISNULL(il.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0) < 0,
						0,
						(IIF(rt.wAgentCount <> 0, (CAST(ISNULL(aa.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0)
						 - IIF(rt.wAgentCount <> 0, (CAST(ISNULL(il.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0)
						)) * 100
					),
					--RETENTION calculation (開工戶口數 / 總戶口數)
					IIF(IIF(rt.wAgentCount <> 0, (CAST(ISNULL(aa.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0) < 0,
						0,
						(IIF(rt.wAgentCount <> 0, (CAST(ISNULL(aa.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0))) * 100)
			FROM #sTmpMDCommRateTran AS rt
			LEFT JOIN cteActiveCount AS aa
				ON aa.wUsrRiD = rt.wUsrRID
			LEFT JOIN cteLostCount AS il
				ON il.wUsrRiD = rt.wUsrRID
			LEFT JOIN cteDevelopmentRateType AS drt
				ON rt.wUsrRID = drt.wUsrRiD;
	    
	   -- 	;WITH cteGroupID AS (
	   -- 		SELECT 
	   -- 			   staf.wUsrRiD,
	   -- 			   staf.wGroupID
	   -- 		FROM #sTmpAgentFollow AS staf
				--GROUP BY staf.wUsrRiD,
	   -- 			   staf.wGroupID
	   -- 	),
	   -- 	cteActiveRateComm AS
	   -- 	(
	   -- 		SELECT stmrt.wUsrRID,
	   -- 			   ISNULL(MAX(ett.wPoint), 0) AS wActiveCommRate
	   -- 		FROM #sTmpMDCommRateTran AS stmrt
	   -- 		INNER JOIN cteGroupID AS sts ON sts.wUsrRiD = stmrt.wUsrRID
	   -- 		LEFT JOIN dbo.eTeamTarget AS ett
	   -- 			ON IIF(stmrt.wActiveRate < 0, 0, stmrt.wActiveRate) >= ett.wTarget
	   -- 			   AND ett.wKPIType = 'RollComm_MD'
	   -- 			   AND ett.wStatus = 'A'
	   -- 			   AND ett.wType LIKE 'KPI_DEVELOP'
	   -- 			   AND sts.wGroupID = ett.wGroupID
	   -- 		WHERE ett.wYearMth = @pYearMth AND ett.wTeamRid = 0
	   -- 		GROUP BY stmrt.wUsrRID
	   -- 	)
	   -- 	UPDATE stmrt
	   -- 	SET stmrt.wActiveCommRate = ISNULL(cmc.wActiveCommRate, 0)
	   -- 	FROM #sTmpMDCommRateTran AS stmrt
	   -- 	LEFT JOIN cteActiveRateComm AS cmc
	   -- 		ON stmrt.wUsrRID = cmc.wUsrRID;
	    
	    	--SELECT * FROM #sTmpMDCommRateTran AS stmcrt;
	    
	    
	    	--******實出佣 (佣 * 開發率)  (David)*****************************************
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
			
			UPDATE mdc
	    	SET mdc.wFinalCashCommAmt = mdc.wOrgCashCommAmt * stmcrt.wActiveCommRate / 100,
	    		mdc.wFinalIOUCommAmt = mdc.wReturnIOUCommAmt * stmcrt.wActiveCommRate / 100
	    	FROM #sTmpMDCommTran AS mdc
	    	INNER JOIN #sTmpMDCommRateTranByTeam AS stmcrt
	    		ON stmcrt.wUsrRID = mdc.wUsrRID AND mdc.wTeamRID = stmcrt.wTeamRID

			--*******實出職級佣 ****************************************************************
			;WITH cteMemberUsrLst AS (
				SELECT staf.wUsrRiD, staf.wTeamRID, staf.wGroupID
				FROM #sTmpAgentFollow staf
				GROUP BY staf.wUsrRiD, staf.wTeamRID, staf.wGroupID
			)
			UPDATE mdc SET
				wOrgCashRoleCommAmt = mdc.wOrgCashCommAmt * erms.wCommRate,
				wOrgIOURoleCommAmt = mdc.wOrgIOUCommAmt * erms.wCommRate,
				wFinalRoleCommAmt = ROUND((mdc.wFinalCashCommAmt + mdc.wFinalIOUCommAmt) * erms.wCommRate, 0 ,1)
			FROM #sTmpMDCommTran mdc
			INNER JOIN cteMemberUsrLst cmul ON cmul.wUsrRiD = mdc.wUsrRID
			INNER JOIN dbo.eReturnMCommSet erms 
			ON erms.wRole = 'MEMBER' 
				AND erms.wYearMth = @pYearMth 
				AND erms.wGroupID = cmul.wGroupID 
				AND erms.wStatus = 'A' 
				AND erms.wKPIType = 'RollComm_MD'
				AND erms.wTeamRid = mdc.wTeamRID;
	    
	    	--******Handle manager & leader**********************************************
	    	BEGIN
	    		WITH cteLeaderMember AS (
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
					   IIF(SUM(stmcrt.wAgentCount) = 0,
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
							   ))) * 100,
					   0
				FROM #sTmpMDCommRateTran AS stmcrt
				INNER JOIN cteLeaderMember AS sts
					ON sts.wMemberUsrRID = stmcrt.wUsrRID
				GROUP BY sts.wLeaderUsrRID;
	    
				--WITH cteGroupID AS (
	   -- 			SELECT 
	   -- 				DISTINCT
				--		sts.wGroupID,
    --                    sts.wLeaderRole,
    --                    sts.wLeaderUsrRID AS wUsrRiD
	   -- 			FROM #sTeamStructure AS sts
	   -- 		),
	   -- 		cteActiveRateComm AS
	   -- 		(
	   -- 			SELECT stmrt.wUsrRID,
	   -- 				   ISNULL(MAX(ett.wPoint), 0) AS wActiveCommRate
	   -- 			FROM #sTmpMDCommRateTran AS stmrt
	   -- 			INNER JOIN cteGroupID AS sts ON sts.wUsrRiD = stmrt.wUsrRID
	   -- 			LEFT JOIN dbo.eTeamTarget AS ett
	   -- 				ON IIF(stmrt.wActiveRate < 0, 0, stmrt.wActiveRate) >= ett.wTarget
	   -- 				   AND ett.wKPIType = 'RollComm_MD'
	   -- 				   AND ett.wStatus = 'A'
	   -- 				   AND ett.wType LIKE 'KPI_DEVELOP'
	   -- 				   AND sts.wGroupID = ett.wGroupID
	   -- 			WHERE ett.wYearMth = @pYearMth AND ett.wTeamRid = 0
	   -- 			GROUP BY stmrt.wUsrRID
	   -- 		)
	   -- 		UPDATE stmrt
	   -- 		SET stmrt.wActiveCommRate = ISNULL(cmc.wActiveCommRate, 0)
	   -- 		FROM #sTmpMDCommRateTran AS stmrt
	   -- 		INNER JOIN cteActiveRateComm AS cmc
	   -- 			ON stmrt.wUsrRID = cmc.wUsrRID;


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
					wRollCashAmtHKD,
					wRollIOUAmtHKD,
	    			wRollCashComm,
	    			wRollIOUComm
	    		)
	    		SELECT sts.wLeaderUsrRID,
	    			   --sts.wTeamRID,
	    			   stmctr.wCurrCode,
	    			   stmctr.wLocation,
	    			   stmctr.wType,
	    			   stmctr.wWinLossType,
	    			   SUM(ISNULL(stmctr.wRollCashAmt,0)),
	    			   SUM(ISNULL(stmctr.wRollIOUAmt,0)),
					   SUM(ISNULL(stmctr.wRollCashAmtHKD,0)),
	    			   SUM(ISNULL(stmctr.wRollIOUAmtHKD,0)),
	    			   SUM(ISNULL(stmctr.wRollCashComm,0)),
	    			   SUM(ISNULL(stmctr.wRollIOUComm,0))
	    		FROM #sTmpMDCommTranRoll AS stmctr
	    		INNER JOIN #sTeamStructure AS sts
	    			ON sts.wMemberUsrRID = stmctr.wUsrRID
	    		GROUP BY sts.wLeaderUsrRID,
	                     --sts.wTeamRID,
	                     stmctr.wCurrCode,
	                     stmctr.wLocation,
	                     stmctr.wType,
	                     stmctr.wWinLossType;
	    
	    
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
					wFinalRoleCommAmt
	    		)
	    		SELECT sts.wLeaderUsrRID,
	                   sts.wTeamRID,
	                   SUM(stmct.wOrgCashCommAmt),
	                   SUM(stmct.wOrgIOUCommAmt),
					   SUM(stmct.wOrgCashCommAmt * strcr.wCommRate),
					   SUM(stmct.wOrgIOUCommAmt * strcr.wCommRate),
	                   SUM(stmct.wMRateIOUCommAmt),
	                   SUM(stmct.wReturnIOUCommAmt),
	                   SUM(stmct.wFinalCashCommAmt),
	                   SUM(stmct.wFinalIOUCommAmt),
					   --SUM((stmct.wFinalCashCommAmt + stmct.wFinalIOUCommAmt) * strcr.wCommRate)
					   SUM((stmct.wOrgCashCommAmt + stmct.wReturnIOUCommAmt) * strcr.wCommRate * (stmrtbt.wActiveCommRate / 100))
	    		FROM #sTmpMDCommTran AS stmct
	    		INNER JOIN #sTeamStructure AS sts
	    			ON sts.wMemberUsrRID = stmct.wUsrRID AND stmct.wTeamRID = sts.wTeamRID
				INNER JOIN #sTeamRoleCommRate strcr ON strcr.wTeamRID = sts.wTeamRID AND strcr.wRole = sts.wLeaderRole
				--INNER JOIN #sTmpMDCommRateTran crt ON crt.wUsrRID = sts.wLeaderUsrRID
				INNER JOIN #sTmpMDCommRateTranByTeam stmrtbt ON stmrtbt.wUsrRID = sts.wLeaderUsrRID AND stmrtbt.wTeamRID = sts.wTeamRID
	    		GROUP BY sts.wLeaderUsrRID,
						 sts.wTeamRID;
	    
	    
	    		--SELECT *
	    		--FROM #sTmpMDCommRateTran AS stmcrt;
	    
	    		--SELECT *
	    		--FROM #sTmpMDCommTranRoll;
	    
	    		--SELECT *
	    		--FROM #sTmpMDCommTran;
	    
	    		--SELECT @sRole
	    
	    	END
	END
	ELSE
	BEGIN -- Get Existing Record from DB
		CREATE TABLE #sTeamMember
		(
			wTeamRID BIGINT,
			wUsrRiD BIGINT
		);

		INSERT INTO #sTeamMember
		(
		    wTeamRID,
		    wUsrRiD
		)
		SELECT d.wTeamRID,
               d.wUsrRiD 
		FROM (
			SELECT DISTINCT staf.wTeamRID, staf.wUsrRiD FROM #sTmpAgentFollow AS staf
			UNION
			SELECT DISTINCT satl.wTeamRID, satl.wUsrRID FROM #sAllTeamLeader AS satl
		) AS d
		
		BEGIN -- #sTmpIOUTran
			INSERT INTO #sTmpIOUTran
			(
			    wAgentCodeIn,
			    wUsrRid,
			    wMType,
			    wRefNo,
			    wRefRID,
			    wCurrCode,
			    wAmount,
			    wAmountHKD,
			    wTotSetAmt,
			    wTotSetAmtHKD,
			    wOrgCommAmt,
			    wIsCurMthIOU
			)
			SELECT eit.wAgentCodeIn,
				   emca.wFollowUsrRid,
				   emca.wMType,
				   emca.wRefNo,
				   emca.wRefRID,
				   eit.wCurrCode,
				   emca.wAmount,
				   emca.wAmountHKD,
				   emca.wTotSetAmt,
				   emca.wTotSetAmtHKD,
				   emca.wOrgCommAmt,
				   emca.wIsCurMthIOU
			FROM dbo.eMDIOUCommAmt AS emca
			INNER JOIN dbo.eIOUTran AS eit
				ON eit.wRefNo = emca.wRefNo
				   AND eit.wTranType IN ( 'IO', 'SO', 'CIO' )
			WHERE emca.wYear + emca.wMonth = @pYearMth
			AND (emca.wFollowUsrRid = @pUsrRid OR ISNULL(@pUsrRid, 0) = 0);

			INSERT INTO #sTmpIOUTran
			(
			    wAgentCodeIn,
			    wUsrRid,
			    wMType,
			    wRefNo,
			    wRefRID,
			    wCurrCode,
			    wAmount,
			    wAmountHKD,
			    wTotSetAmt,
			    wTotSetAmtHKD,
			    wOrgCommAmt,
			    wIsCurMthIOU
			)
			SELECT eit.wAgentCodeIn,
				   emca.wFollowUsrRid,
				   emca.wMType,
				   emca.wRefNo,
				   emca.wRefRID,
				   eit.wCurrCode,
				   emca.wAmount,
				   emca.wAmountHKD,
				   emca.wTotSetAmt,
				   emca.wTotSetAmtHKD,
				   emca.wOrgCommAmt,
				   emca.wIsCurMthIOU
			FROM dbo.eMDIOUCommAmt AS emca
			INNER JOIN dbo.eSpecialIOUTran AS eit
				ON eit.wRefNo = emca.wRefNo
				   AND eit.wTranType IN ( 'IO', 'SO', 'CIO' )
			WHERE emca.wYear + emca.wMonth = @pYearMth
			AND (emca.wFollowUsrRid = @pUsrRid OR ISNULL(@pUsrRid, 0) = 0);
		END;

		BEGIN -- #sTmpMDCommRateTran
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
		    SELECT emcrt.wUsrRID,
                   emcrt.wIOUAmtHKD,
                   emcrt.wSettleIOUAmtHKD,
                   emcrt.wReturnMRate,
				   0,
                   emcrt.wAgentCount,
                   emcrt.wActiveCount,
                   emcrt.wLoseCount,
                   emcrt.wActiveRate,
				   0
			FROM dbo.eMDCommRateTran AS emcrt
			WHERE emcrt.wYear + emcrt.wMonth = @pYearMth
			AND (emcrt.wUsrRID = @pUsrRid OR ISNULL(@pUsrRid, 0) = 0);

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
	    		LEFT JOIN dbo.eTeamTarget ett ON stmrt.wReturnMRate >= ett.wTarget AND ett.wKPIType = 'RollComm_MD' AND ett.wStatus = 'A' AND ett.wType = 'KPI_RETURNM' AND ett.wGroupID = sts.wGroupID
	    		WHERE ett.wYearMth = @pYearMth AND ett.wTeamRid = 0
	    		GROUP BY stmrt.wUsrRID
	    	)
	    	UPDATE stmrt SET 
	    		stmrt.wReturnMCommRate = cmc.wReturnMCommRate
	    	FROM #sTmpMDCommRateTran stmrt
	    	LEFT JOIN cteMRateComm cmc ON stmrt.wUsrRID = cmc.wUsrRID;

			BEGIN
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
			    SELECT slm.wUsrRiD,
					   --slm.wTeamRID,
			           emctr.wCurrCode,
			           emctr.wLocation,
			           emctr.wType,
			           emctr.wWinLossType,
			           emctr.wRollCashAmt,
			           emctr.wRollIOUAmt,
			           emctr.wRollCashCommAmt,
			           emctr.wRollIOUCommAmt,
					   emctr.wRollCashAmtHKD,
					   emctr.wRollIOUAmtHKD
				FROM dbo.eMDCommTranRoll AS emctr
				INNER JOIN #sTeamMember AS slm ON slm.wUsrRiD = emctr.wUsrRID
				WHERE emctr.wYear + emctr.wMonth = @pYearMth 
				AND (emctr.wUsrRID = @pUsrRid OR ISNULL(@pUsrRid, 0) = 0);

			END
			
			BEGIN -- #sTmpMDCommTran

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
				    wFinalRoleCommAmt
				)
				SELECT emct.wUsrRID,
					   emct.wTeamRID,
			           emct.wOrgCashCommAmt,
			           emct.wOrgIOUCommAmt,
					   emct.wOrgCashRoleCommAmt,
					   emct.wOrgIOURoleCommAmt,
			           emct.wMRateIOUCommAmt,
			           emct.wReturnIOUCommAmt,
			           emct.wFinalCashCommAmt,
			           emct.wFinalIOUCommAmt,
			           emct.wFinalRoleCommAmt
			    FROM dbo.eMDCommTran AS emct
				WHERE emct.wYear + emct.wMonth = @pYearMth 
				AND (emct.wUsrRID = @pUsrRid OR ISNULL(@pUsrRid, 0) = 0);
				
			END

			-- Update User's ActiveCommRate
			--;WITH cteGroupID AS (
	  --  		SELECT ROW_NUMBER() OVER (PARTITION BY staf.wUsrRiD ORDER BY staf.wGroupID) AS RN,
	  --  			   staf.wUsrRiD,
	  --  			   staf.wGroupID
	  --  		FROM #sTmpAgentFollow AS staf
	  --  	),
	  --  	cteActiveRateComm AS
	  --  	(
	  --  		SELECT stmrt.wUsrRID,
	  --  			   ISNULL(MAX(ett.wPoint), 0) AS wActiveCommRate
	  --  		FROM #sTmpMDCommRateTran AS stmrt
	  --  		INNER JOIN cteGroupID AS sts ON sts.wUsrRiD = stmrt.wUsrRID AND sts.RN = 1
	  --  		LEFT JOIN dbo.eTeamTarget AS ett
	  --  			ON IIF(stmrt.wActiveRate < 0, 0, stmrt.wActiveRate) >= ett.wTarget
	  --  			   AND ett.wKPIType = 'RollComm_MD'
	  --  			   AND ett.wStatus = 'A'
	  --  			   AND ett.wType = 'KPI_DEVELOP'
	  --  			   AND sts.wGroupID = ett.wGroupID
	  --  		WHERE ett.wYearMth = @pYearMth AND ett.wTeamRid = 0
	  --  		GROUP BY stmrt.wUsrRID
	  --  	)
	  --  	UPDATE stmrt
	  --  	SET stmrt.wActiveCommRate = cmc.wActiveCommRate
	  --  	FROM #sTmpMDCommRateTran AS stmrt
	  --  	LEFT JOIN cteActiveRateComm AS cmc
	  --  		ON stmrt.wUsrRID = cmc.wUsrRID;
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

			-- Update Leader/Manager's ActiveCommRate
			--;WITH cteGroupID AS (
	  --  			SELECT 
	  --  				DISTINCT
			--			sts.wGroupID,
   --                     sts.wLeaderRole,
   --                     sts.wLeaderUsrRID AS wUsrRiD
	  --  			FROM #sTeamStructure AS sts
	  --  		),
	  --  		cteActiveRateComm AS
	  --  		(
	  --  			SELECT stmrt.wUsrRID,
	  --  				   ISNULL(MAX(ett.wPoint), 0) AS wActiveCommRate
	  --  			FROM #sTmpMDCommRateTran AS stmrt
	  --  			INNER JOIN cteGroupID AS sts ON sts.wUsrRiD = stmrt.wUsrRID
	  --  			LEFT JOIN dbo.eTeamTarget AS ett
	  --  				ON IIF(stmrt.wActiveRate < 0, 0, stmrt.wActiveRate) >= ett.wTarget
	  --  				   AND ett.wKPIType = 'RollComm_MD'
	  --  				   AND ett.wStatus = 'A'
	  --  				   AND ett.wType LIKE 'KPI_DEVELOP'
	  --  				   AND sts.wGroupID = ett.wGroupID
	  --  			WHERE ett.wYearMth = @pYearMth AND ett.wTeamRid = 0
	  --  			GROUP BY stmrt.wUsrRID
	  --  		)
	  --  		UPDATE stmrt
	  --  		SET stmrt.wActiveCommRate = ISNULL(cmc.wActiveCommRate, 0)
	  --  		FROM #sTmpMDCommRateTran AS stmrt
	  --  		LEFT JOIN cteActiveRateComm AS cmc
	  --  			ON stmrt.wUsrRID = cmc.wUsrRID;

			--;WITH cteGroupID AS (
	  --  		SELECT 
	  --  			DISTINCT
			--		sts.wTeamRID,
   --                    sts.wLeaderRole,
   --                    sts.wLeaderUsrRID AS wUsrRiD
	  --  		FROM #sTeamStructure AS sts
	  --  	)
			--INSERT INTO #sTmpMDCommRateTranByTeam
	  --  	(
	  --  	    wUsrRID,
	  --  	    wTeamRID,
	  --  	    wActiveCommRate
	  --  	)
			--SELECT stmrt.wUsrRID, sts.wTeamRID, ISNULL(MAX(ett.wPoint), 0) AS wActiveCommRate
			--	FROM #sTmpMDCommRateTran AS stmrt
	  --			INNER JOIN cteGroupID AS sts ON sts.wUsrRiD = stmrt.wUsrRID
			--	LEFT JOIN dbo.eTeamTarget AS ett
	  --  			ON IIF(stmrt.wActiveRate < 0, 0, stmrt.wActiveRate) >= ett.wTarget
	  --  			   AND ett.wKPIType = 'RollComm_MD'
	  --  			   AND ett.wStatus = 'A'
	  --  			   AND ett.wType = 'KPI_DEVELOP'
	  --  			   AND ett.wTeamRID = sts.wTeamRid
			--		   AND ett.wYearMth = @pYearMth
			--	GROUP BY stmrt.wUsrRiD, sts.wTeamRID
		END

		--SELECT *
		--FROM #sTmpMDCommTran;

		--SELECT *
		--FROM #sTmpMDCommRateTran AS stmcrt;

		--SELECT *
		--FROM #sTmpMDCommTranRoll;

		--SELECT * FROM #sTmpIOUTran AS stit;
	END

	--******Output result********************************************************
	    	/*
	    	INSERT INTO #sRtn
	    	(
	    	    wRecordType, wUsrRid, wUsrID, wUsrCName, wSalesUsrRid, wSalesUsrID, wSalesUsrCName, wTeamName, wTeamRid,wRole,wRoleCommRate,
	    		wTotalCommAmt, wTotalCommAmtRate, 
	    		wCommM_Rate, wCommM_RateColor, wCommM_Amt, wCommM_Win_Amt, wCommM_Loss_Amt,
	    		wCommC_Rate, wCommC_RateColor, wCommC_Amt, wCommC_Win_Amt, wCommC_Loss_Amt, 
	    		wTotalSettleMRate, wMarkerAmt, wSettleMarkerAmt, 
	    		wTotalActiveRate, wActiveRate, wActiveRateColor, wActiveCount, wLossRate, wLossRateColor, wLossCount, wAgentCount,
	    		wApiDetailType, wDetailTitle,
	    		wCurrCode, wLocation, wType, wWinLossType,
	    		wColor, wDetailRate, wRollCashComm, wRollIOUComm, wRollCashWinComm, wRollCashLossComm, wRollIOUWinComm, wRollIOULossComm,
	    		wTotalSettleMCommRate, wReturnIOUCommAmt, wActiveCommRate, wFinalCashCommAmt, wFinalIOUCommAmt, wFinalRoleCommAmt
	    	)
	    	*/
	    
	IF @pOutputType = 'API' BEGIN

		WITH cteRollTranHKD AS (
			SELECT stmctr.wUsrRID,
                   SUM(stmctr.wRollCashAmtHKD) AS wRollCashAmtHKD,
                   SUM(stmctr.wRollIOUAmtHKD) AS wRollIOUAmtHKD
			FROM #sTmpMDCommTranRoll AS stmctr
			GROUP BY stmctr.wUsrRID
		), cteTmpMDCommTranSum AS (
			SELECT stmt.wUsrRID, SUM(wOrgCashRoleCommAmt) AS wOrgCashRoleCommAmt,  SUM(wOrgIOURoleCommAmt) AS wOrgIOURoleCommAmt
			FROM #sTmpMDCommTran stmt
			WHERE stmt.wUsrRID = @pUsrRid
			GROUP BY stmt.wUsrRID
		)
		INSERT INTO #sRtn
		(
		    wRecordType, wUsrRid, wUsrID, wUsrCName, wTeamName, wTeamRid,
			wTotalCommAmt, wTotalCommAmtRate, 
			wCommM_Rate, wCommM_RateColor, wCommM_Amt, wCommM_Win_Amt, wCommM_Loss_Amt,
			wCommC_Rate, wCommC_RateColor, wCommC_Amt, wCommC_Win_Amt, wCommC_Loss_Amt, 
			wTotalSettleMRate, wMarkerAmt, wSettleMarkerAmt, 
			wTotalActiveRate, wActiveRate, wActiveRateColor, wActiveCount, wLossRate, wLossRateColor, wLossCount, wAgentCount
		)
		SELECT 'H',
			   stmt.wUsrRID,
			   mu.wUsrId,
			   mu.wCName,
			   '',
			   0,
			   ROUND((stmt.wOrgCashRoleCommAmt + stmt.wOrgIOURoleCommAmt), 0, 1) AS wTotalCommAmt,  --<<<#20921 乘職級佣金率
			   ROUND(IIF(sttcar.wMaxCommAmt <> 0,
				   CASE
					   WHEN (((stmt.wOrgCashRoleCommAmt + stmt.wOrgIOURoleCommAmt) / sttcar.wMaxCommAmt) * 100) > 100 THEN
						   100
					   ELSE
				   (stmt.wOrgCashRoleCommAmt + stmt.wOrgIOURoleCommAmt) / sttcar.wMaxCommAmt
				   END,
				   0), 0, 1),
			   ROUND(IIF((crt.wRollCashAmtHKD + crt.wRollIOUAmtHKD) <> 0, crt.wRollIOUAmtHKD / (crt.wRollCashAmtHKD + crt.wRollIOUAmtHKD), 0) * 100, 0, 1) AS wCommM_Rate,
			   'rgb(114, 102, 186)',
			   ROUND(crt.wRollIOUAmtHKD/ 10000, 0, 1),
			   0,
			   0,
			   100 - (ROUND(IIF((crt.wRollCashAmtHKD + crt.wRollIOUAmtHKD) <> 0, crt.wRollIOUAmtHKD / (crt.wRollCashAmtHKD + crt.wRollIOUAmtHKD), 0) * 100, 0, 1)) AS wCommC_Rate,
			   'rgb(23, 180, 152)',
			   ROUND(crt.wRollCashAmtHKD / 10000, 0, 1),
			   0,
			   0,
			   ROUND(stmrt.wReturnMRate, 0, 1),
			   ROUND(stmrt.wIOUAmtHKD / 10000, 0, 1),
			   ROUND(stmrt.wSettleIOUAmtHKD / 10000, 0, 1),
			   ROUND(stmrt.wActiveRate, 0, 1),
			   ROUND((CAST(stmrt.wActiveCount AS NUMERIC(12, 6)) / CAST(stmrt.wAgentCount AS NUMERIC(12, 6))) * 100, 0, 1),
			   'rgb(114, 102, 186)',
			   stmrt.wActiveCount,
			   ROUND((CAST(stmrt.wLoseCount AS NUMERIC(12, 6)) / CAST(stmrt.wAgentCount AS NUMERIC(12, 6))) * 100, 0, 1),
			   'rgb(209, 89, 104)',
			   stmrt.wLoseCount,
			   stmrt.wAgentCount
		--FROM #sTmpMDCommTran AS stmt
		FROM cteTmpMDCommTranSum stmt 
		INNER JOIN dbo.mUsr AS mu
			ON mu.RowID = stmt.wUsrRID
		--INNER JOIN dbo.mTeam mt ON mt.RowID = stmt.wTeamRID
		INNER JOIN #sTmpTotalCommAmtRate AS sttcar
			ON sttcar.wRole = @sRole
		INNER JOIN #sTmpMDCommRateTran AS stmrt
			ON stmt.wUsrRID = stmrt.wUsrRID
		LEFT JOIN cteRollTranHKD AS crt
			ON crt.wUsrRID = stmt.wUsrRID
		WHERE stmt.wUsrRID = @pUsrRid

		;WITH cteSumCommByWinLossType AS (
			SELECT 
				sr.wUsrRid,
				SUM(CASE WHEN stmtr.wWinLossType = 'W' THEN stmtr.wRollIOUAmtHKD ELSE 0 END) AS wCommM_Win_Amt,
				SUM(CASE WHEN stmtr.wWinLossType = 'L' THEN stmtr.wRollIOUAmtHKD ELSE 0 END) AS wCommM_Loss_Amt,
				SUM(CASE WHEN stmtr.wWinLossType = 'W' THEN stmtr.wRollCashAmtHKD ELSE 0 END) AS wCommC_Win_Amt,
				SUM(CASE WHEN stmtr.wWinLossType = 'L' THEN stmtr.wRollCashAmtHKD ELSE 0 END) AS wCommC_Loss_Amt
			FROM #sRtn sr
			INNER JOIN #sTmpMDCommTranRoll stmtr ON sr.wUsrRid = stmtr.wUsrRID
			GROUP BY sr.wUsrRid
		)
		UPDATE rtn SET 
			 rtn.wCommM_Win_Amt = ROUND(csc.wCommM_Win_Amt / 10000, 0, 1),
			 rtn.wCommM_Loss_Amt = ROUND(csc.wCommM_Loss_Amt / 10000, 0, 1),
			 rtn.wCommC_Win_Amt = ROUND(csc.wCommC_Win_Amt / 10000, 0, 1),
			 rtn.wCommC_Loss_Amt = ROUND(csc.wCommC_Loss_Amt / 10000, 0, 1)
		FROM #sRtn rtn
		INNER JOIN cteSumCommByWinLossType csc ON rtn.wUsrRid = csc.wUsrRid


		;with cteTmpMDCommTran AS (
			SELECT stmt.wUsrRID
			FROM #sTmpMDCommTran stmt
			WHERE stmt.wUsrRID = @pUsrRid
			GROUP BY stmt.wUsrRID
		)
		INSERT INTO #sRtn
		(
		    wRecordType, wUsrRid, 
			wApiDetailType, wDetailTitle,
			wColor, wDetailRate, wRollCashComm, wRollIOUComm, 
			wRollCashWinComm, wRollCashLossComm, 
			wRollIOUWinComm, wRollIOULossComm,
			wType
		)
		SELECT 'D', stmt.wUsrRID, 'RollType', sttc.wTitle,
				sttc.wColor, 0, ROUND(SUM(stmtr.wRollCashAmtHKD) / 10000, 0, 1), ROUND(SUM(stmtr.wRollIOUAmtHKD) / 10000, 0, 1), 
				ROUND(SUM(stmtr.wRollCashAmtHKD * (CASE WHEN stmtr.wWinLossType = 'W' THEN 1 ELSE 0 END)) / 10000, 0, 1), 
				ROUND(SUM(stmtr.wRollCashAmtHKD * (CASE WHEN stmtr.wWinLossType = 'L' THEN 1 ELSE 0 END)) / 10000, 0, 1),
				ROUND(SUM(stmtr.wRollIOUAmtHKD * (CASE WHEN stmtr.wWinLossType = 'W' THEN 1 ELSE 0 END)) / 10000, 0, 1), 
				ROUND(SUM(stmtr.wRollIOUAmtHKD * (CASE WHEN stmtr.wWinLossType = 'L' THEN 1 ELSE 0 END)) / 10000, 0, 1),
				CAST(sttc.wSorting AS varchar(5))
		FROM cteTmpMDCommTran stmt
		INNER JOIN #sTmpMDCommTranRoll stmtr ON stmt.wUsrRID = stmtr.wUsrRID
		INNER JOIN #sTmpTypeColor sttc ON stmtr.wType = sttc.wType
		WHERE stmt.wUsrRID = @pUsrRid
		GROUP BY stmt.wUsrRID, stmtr.wType, sttc.wTitle, sttc.wColor, sttc.wSorting
		ORDER BY stmt.wUsrRID, sttc.wSorting


		;with cteTmpMDCommTran AS (
			SELECT stmt.wUsrRID
			FROM #sTmpMDCommTran stmt
			WHERE stmt.wUsrRID = @pUsrRid
			GROUP BY stmt.wUsrRID
		)
		INSERT INTO #sRtn
		(
		    wRecordType, wUsrRid, 
			wApiDetailType, wDetailTitle,
			wColor, wDetailRate, wRollCashComm, wRollIOUComm, 
			wRollCashWinComm, wRollCashLossComm, 
			wRollIOUWinComm, wRollIOULossComm, wLocation
		)
		SELECT 'D', stmt.wUsrRID, 'Location', sttc.wTitle,
				sttc.wColor, 0, ROUND(SUM(stmtr.wRollCashAmtHKD) / 10000, 0, 1), ROUND(SUM(stmtr.wRollIOUAmtHKD) / 10000, 0, 1), 
				ROUND(SUM(stmtr.wRollCashAmtHKD * (CASE WHEN stmtr.wWinLossType = 'W' THEN 1 ELSE 0 END)) / 10000, 0, 1), 
				ROUND(SUM(stmtr.wRollCashAmtHKD * (CASE WHEN stmtr.wWinLossType = 'L' THEN 1 ELSE 0 END)) / 10000, 0, 1),
				ROUND(SUM(stmtr.wRollIOUAmtHKD * (CASE WHEN stmtr.wWinLossType = 'W' THEN 1 ELSE 0 END)) / 10000, 0, 1), 
				ROUND(SUM(stmtr.wRollIOUAmtHKD * (CASE WHEN stmtr.wWinLossType = 'L' THEN 1 ELSE 0 END)) / 10000, 0, 1),
				CAST(sttc.wSorting AS varchar(5))
		FROM cteTmpMDCommTran stmt
		INNER JOIN #sTmpMDCommTranRoll stmtr ON stmt.wUsrRID = stmtr.wUsrRID
		INNER JOIN #sTmpLocationColor sttc ON stmtr.wLocation = sttc.wLocation
		WHERE stmt.wUsrRID = @pUsrRid
		GROUP BY stmt.wUsrRID, stmtr.wLocation, sttc.wTitle, sttc.wColor, sttc.wSorting
		ORDER BY stmt.wUsrRID, sttc.wSorting
		
		;WITH cteRollTypeSUM AS (
			SELECT rtn.wUsrRid, rtn.wApiDetailType, SUM(rtn.wRollCashComm + rtn.wRollIOUComm) AS wRollComm
			FROM #sRtn rtn
			WHERE rtn.wRecordType = 'D'
			GROUP BY rtn.wUsrRid, rtn.wApiDetailType,rtn.wRecordType
		), cteRollRollTypeRate AS (
			SELECT rtn.wUsrRid, rtn.wApiDetailType, rtn.wDetailTitle, ROUND((rtn.wRollCashComm + rtn.wRollIOUComm) / crts.wRollComm * 100,0,1) AS wDetailRate
			FROM cteRollTypeSUM crts
			INNER JOIN #sRtn rtn ON rtn.wUsrRid = crts.wUsrRid AND rtn.wApiDetailType = crts.wApiDetailType
			WHERE crts.wRollComm > 0 AND rtn.wRecordType = 'D'
		)
		UPDATE rtn SET 
			rtn.wDetailRate = crt.wDetailRate
		FROM #sRtn rtn
		INNER JOIN cteRollRollTypeRate crt ON rtn.wUsrRid = crt.wUsrRid AND rtn.wDetailTitle = crt.wDetailTitle AND rtn.wApiDetailType = crt.wApiDetailType
		WHERE rtn.wRecordType = 'D'
	END
	ELSE IF @pOutputType = 'KPIMDCOMMISSIONDTLRPT' OR @pOutputType = 'KPIMDCOMMISSIONSUMMARYRPT' BEGIN

		;WITH cteMemberUsrLst AS (
			SELECT staf.wUsrRiD, staf.wTeamRID
			FROM #sTmpAgentFollow staf
			GROUP BY staf.wUsrRiD, staf.wTeamRID
		)
		INSERT INTO #sRtn
	    (
	        wUsrRid, wUsrID, wUsrCName, wSalesUsrRid, wSalesUsrID, wSalesUsrCName, wTeamName, wTeamRid, wRole, wRoleCommRate,
	    	wRollCashComm, wRollIOUComm, 
	    	wTotalSettleMCommRate, wReturnIOUCommAmt, wActiveCommRate, wFinalCashCommAmt, wFinalIOUCommAmt, wFinalRoleCommAmt
	    )
		SELECT cmul.wUsrRiD, mu.wUsrId, mu.wCName,cmul.wUsrRiD, mu.wUsrId, mu.wCName, mt.wName, cmul.wTeamRID, 'MEMBER', erms.wCommRate,
			stmt.wOrgCashCommAmt, stmt.wOrgIOUCommAmt,
			ISNULL(stmrt.wReturnMCommRate,0), stmt.wReturnIOUCommAmt, stmrtbt.wActiveCommRate, stmt.wFinalCashCommAmt, stmt.wFinalIOUCommAmt, ROUND((stmt.wFinalCashCommAmt + stmt.wFinalIOUCommAmt) * erms.wCommRate, 4 ,1)
		FROM cteMemberUsrLst cmul
		INNER JOIN #sTmpMDCommTran stmt ON stmt.wUsrRID = cmul.wUsrRiD
		INNER JOIN #sTmpMDCommRateTran stmrt ON stmt.wUsrRID = stmrt.wUsrRID
		INNER JOIN #sTmpMDCommRateTranByTeam stmrtbt ON stmrtbt.wUsrRID = stmt.wUsrRID AND stmrtbt.wTeamRID = stmt.wTeamRID
		INNER JOIN dbo.mUsr mu ON mu.RowID = cmul.wUsrRID
		INNER JOIN dbo.mTeam mt ON mt.RowID = cmul.wTeamRID
		INNER JOIN dbo.eReturnMCommSet erms ON erms.wGroupID = mt.wGroupID AND erms.wYearMth = @pYearMth AND erms.wKPIType = 'RollComm_MD' AND erms.wRole = 'MEMBER' AND erms.wStatus = 'A' AND erms.wTeamRid = cmul.wTeamRID

		IF @pOutputType = 'KPIMDCOMMISSIONDTLRPT' BEGIN
			INSERT INTO #sRtn
			(
			    wUsrRid, wUsrID, wUsrCName, wSalesUsrRid, wSalesUsrID, wSalesUsrCName, wTeamName, wTeamRid, wRole, wRoleCommRate,
				wRollCashComm, wRollIOUComm, 
				wTotalSettleMCommRate, wReturnIOUCommAmt, wActiveCommRate, wFinalCashCommAmt, wFinalIOUCommAmt, wFinalRoleCommAmt
			)
			SELECT mu.RowID, mu.wUsrId, mu.wCName,mu2.RowID, mu2.wUsrId, mu2.wCName, mt.wName, sts.wTeamRID, sts.wLeaderRole, strcr.wCommRate,
				SUM(stmt.wOrgCashCommAmt), SUM(stmt.wOrgIOUCommAmt),
				100, SUM(stmt.wReturnIOUCommAmt), stmrtbt.wActiveCommRate, SUM(stmt.wFinalCashCommAmt), SUM(stmt.wFinalIOUCommAmt), 
				ROUND(SUM(stmt.wOrgCashCommAmt + stmt.wReturnIOUCommAmt) * (stmrtbt.wActiveCommRate / 100) * strcr.wCommRate,4,1)
			FROM #sTeamStructure sts
			INNER JOIN dbo.mUsr mu ON mu.RowID = sts.wLeaderUsrRID
			INNER JOIN dbo.mUsr mu2 ON mu2.RowID = sts.wMemberUsrRID
			INNER JOIN dbo.mTeam mt ON mt.RowID = sts.wTeamRID
			INNER JOIN #sTmpMDCommRateTran stmrt ON stmrt.wUsrRID = sts.wLeaderUsrRID
			INNER JOIN #sTmpMDCommRateTranByTeam stmrtbt ON stmrtbt.wUsrRID = sts.wLeaderUsrRID AND stmrtbt.wTeamRID = sts.wTeamRID
			INNER JOIN #sTeamRoleCommRate strcr ON sts.wTeamRID = strcr.wTeamRID AND strcr.wRole = sts.wLeaderRole
			LEFT JOIN #sTmpMDCommTran stmt ON stmt.wUsrRID = sts.wMemberUsrRID AND sts.wTeamRID = stmt.wTeamRID
			GROUP BY mu.RowID, mu.wUsrId, mu.wCName,mu2.RowID, mu2.wUsrId, mu2.wCName, mt.wName, sts.wTeamRID, sts.wLeaderRole, strcr.wCommRate, stmrtbt.wActiveCommRate
		END
		ELSE BEGIN
			INSERT INTO #sRtn
			(
			    wUsrRid, wUsrID, wUsrCName, wTeamName, wTeamRid, wRole, wRoleCommRate,
				wRollCashComm, wRollIOUComm, 
				wTotalSettleMCommRate, wReturnIOUCommAmt, wActiveCommRate, wFinalCashCommAmt, wFinalIOUCommAmt, wFinalRoleCommAmt
			)
			SELECT mu.RowID, mu.wUsrId, mu.wCName, mt.wName, sts.wTeamRID, sts.wLeaderRole, strcr.wCommRate,
				SUM(stmt.wOrgCashCommAmt), SUM(stmt.wOrgIOUCommAmt),
				0, SUM(stmt.wReturnIOUCommAmt), 0, SUM(stmt.wFinalCashCommAmt), SUM(stmt.wFinalIOUCommAmt), 
				ROUND(SUM(stmt.wOrgCashCommAmt + stmt.wReturnIOUCommAmt) * (stmrtbt.wActiveCommRate / 100) * strcr.wCommRate,4,1)
			FROM #sTeamStructure sts
			INNER JOIN dbo.mUsr mu ON mu.RowID = sts.wLeaderUsrRID
			INNER JOIN dbo.mTeam mt ON mt.RowID = sts.wTeamRID
			INNER JOIN #sTmpMDCommRateTran stmrt ON stmrt.wUsrRID = sts.wMemberUsrRID
			INNER JOIN #sTeamRoleCommRate strcr ON sts.wTeamRID = strcr.wTeamRID AND strcr.wRole = sts.wLeaderRole
			INNER JOIN #sTmpMDCommRateTranByTeam stmrtbt ON stmrtbt.wUsrRID = sts.wLeaderUsrRID AND stmrtbt.wTeamRID = sts.wTeamRID
			LEFT JOIN #sTmpMDCommTran stmt ON stmt.wUsrRID = sts.wMemberUsrRID
			GROUP BY mu.RowID, mu.wUsrId, mu.wCName, mt.wName, sts.wTeamRID, sts.wLeaderRole, strcr.wCommRate, stmrtbt.wActiveCommRate
		END

	END

	IF (@pTryRun = 'Y')
	BEGIN
		SELECT *
		FROM #sRtn AS sr;
	END;
	ELSE IF(@sHaveHistory = 'N')
    BEGIN
		--SELECT * FROM #sTmpIOUTran AS stit
		--SELECT * FROM #sTmpMDCommRateTran AS stmcrt		
		--SELECT * FROM #sTmpMDCommTranRoll AS stmctr
		--SELECT * FROM #sTmpMDCommTran AS emct

		BEGIN TRY

		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		--DECLARE @sReturnRowID TABLE (
		--	RowID BIGINT
		--);
		CREATE TABLE #sReturnRowID (
			RowID BIGINT
		);

		DECLARE @pErrCode INT = 0,
		        @pErrMsg NVARCHAR(200) = '',
				@sXML XML,
				@sNow DATETIME2 = dbo.fnUTC8Now();

		-- SetMDIOUCommAmt
		--SET @sXML =
		--(
		--	SELECT 0 AS RowID,
		--		   LEFT(@pYearMth, 4) AS wYear,
		--		   RIGHT(@pYearMth, 2) AS wMonth,
		--		   stit.wUsrRid AS wFollowUsrRid,
		--		   stit.wMType AS wMType,
		--		   stit.wRefNo AS wRefNo,
		--		   stit.wRefRID AS wRefRID,
		--		   ISNULL(stit.wOrgCommAmt, 0) AS wOrgCommAmt,
		--		   ISNULL(stit.wAmount, 0) AS wAmount,
		--		   ISNULL(stit.wAmountHKD, 0) AS wAmountHKD,
		--		   ISNULL(stit.wTotSetAmt, 0) AS wTotSetAmt,
		--		   ISNULL(stit.wTotSetAmtHKD, 0) AS wTotSetAmtHKD,
		--		   ISNULL(stit.wIsCurMthIOU, 0) AS wIsCurMthIOU,
		--		   'I' AS RecordState
		--	FROM #sTmpIOUTran AS stit
		--	FOR XML RAW('Record'), ROOT('DataSet')
		--);

		--INSERT INTO #sReturnRowID
		--EXEC spa.SetMDIOUCommAmt @pXML = @sXML,
		--                         @pMainCompNo = 95,
		--                         @pNonceToken = '',
		--                         @pErrCode = @pErrCode OUTPUT,
		--                         @pErrMsg = @pErrMsg OUTPUT;

		--IF (@pErrCode <> 0)
		--	RAISERROR(@pErrMsg, 16, 1)
		declare @sRecCount int = 0, @sStartRID bigint, @sRowID bigint;

		SELECT @sRecCount = COUNT(*)FROM #sTmpIOUTran AS ssq;

		EXEC spa.GetRowID_Mut
		   @pCompNo = 99,			-- int
		   @pTableName = 'eMDIOUCommAmt', -- varchar(50)
		   @pRecNum = @sRecCount,	-- bigint
		   @pReturnRID = @sRowID OUTPUT; -- bigint

		SET @sStartRID = @sRowID - (@sRecCount);

		WITH cteData AS (
			SELECT ROW_NUMBER() over(order by stit.wRefNo) as RN,
				   LEFT(@pYearMth, 4) AS wYear,
				   RIGHT(@pYearMth, 2) AS wMonth,
				   stit.wUsrRid AS wFollowUsrRid,
				   stit.wMType AS wMType,
				   stit.wRefNo AS wRefNo,
				   stit.wRefRID AS wRefRID,
				   ISNULL(stit.wOrgCommAmt, 0) AS wOrgCommAmt,
				   ISNULL(stit.wAmount, 0) AS wAmount,
				   ISNULL(stit.wAmountHKD, 0) AS wAmountHKD,
				   ISNULL(stit.wTotSetAmt, 0) AS wTotSetAmt,
				   ISNULL(stit.wTotSetAmtHKD, 0) AS wTotSetAmtHKD,
				   ISNULL(stit.wIsCurMthIOU, 0) AS wIsCurMthIOU
			FROM #sTmpIOUTran AS stit
		)
		insert into eMDIOUCommAmt
		(
			RowID,
			wYear,
			wMonth,
			wFollowUsrRid,
			wRefRID,
			wRefNo,
			wMType,
			wOrgCommAmt,
			wAmount,
			wAmountHKD,
			wTotSetAmt,
			wTotSetAmtHKD,
			wIsCurMthIOU
		)
		select @sStartRID + d.RN,
               d.wYear,
			   d.wMonth,
			   d.wFollowUsrRid,
			   d.wRefRID,
			   d.wRefNo,
			   d.wMType,
			   d.wOrgCommAmt,
			   d.wAmount,
			   d.wAmountHKD,
			   d.wTotSetAmt,
			   d.wTotSetAmtHKD,
			   d.wIsCurMthIOU
		from cteData as d;


		-- SetMDCommRateTran
		SET @sXML =
		(
			SELECT 0 AS RowID,
				   LEFT(@pYearMth, 4) AS wYear,
				   RIGHT(@pYearMth, 2) AS wMonth,
				   stmcrt.wUsrRID AS wUsrRID,
				   ISNULL(stmcrt.wIOUAmtHKD, 0) AS wIOUAmtHKD,
				   ISNULL(stmcrt.wSettleIOUAmtHKD, 0) AS wSettleIOUAmtHKD,
				   ISNULL(stmcrt.wReturnMRate, 0) AS wReturnMRate,
				   ISNULL(stmcrt.wAgentCount, 0) AS wAgentCount,
				   ISNULL(stmcrt.wActiveCount, 0) AS wActiveCount,
				   ISNULL(stmcrt.wLoseCount, 0) AS wLoseCount,
				   ISNULL(stmcrt.wActiveRate, 0) AS wActiveRate,
				   @sNow AS wCurDateTime,
				   @sNow AS wUpdDt,
				   @pUsrRid AS wUpdBy,
				   'I' AS RecordState
			FROM #sTmpMDCommRateTran AS stmcrt
			FOR XML RAW('Record'), ROOT('DataSet')
		);
		INSERT INTO #sReturnRowID
		EXEC spa.SetMDCommRateTran @pXML = @sXML,
		                           @pMainCompNo = 95,
		                           @pNonceToken = '',
		                           @pErrCode = @pErrCode OUTPUT,
								   @pErrMsg = @pErrMsg OUTPUT;

		IF (@pErrCode <> 0)
			RAISERROR(@pErrMsg, 16, 1)
		
		-- SetMDCommTranRoll
		SET @sXML =
		(
			SELECT 0 AS RowID,
				   LEFT(@pYearMth, 4) AS wYear,
				   RIGHT(@pYearMth, 2) AS wMonth,
				   emctr.wUsrRID AS wUsrRID,
				   emctr.wCurrCode AS wCurrCode,
				   emctr.wLocation AS wLocation,
				   emctr.wType AS wType,
				   emctr.wWinLossType AS wWinLossType,
				   ISNULL(emctr.wRollCashAmt, 0) AS wRollCashAmt,
				   ISNULL(emctr.wRollIOUAmt, 0) AS wRollIOUAmt,
				   ISNULL(emctr.wRollCashComm, 0) AS wRollCashCommAmt,
				   ISNULL(emctr.wRollIOUComm, 0) AS wRollIOUCommAmt,
				   ISNULL(emctr.wRollCashAmtHKD, 0) AS wRollCashAmtHKD,
				   ISNULL(emctr.wRollIOUAmtHKD, 0) AS wRollIOUAmtHKD,
				   'I' AS RecordState
			FROM #sTmpMDCommTranRoll AS emctr
			FOR XML RAW('Record'), ROOT('DataSet')
		);
		INSERT INTO #sReturnRowID
		EXEC spa.SetMDCommTranRoll @pXML = @sXML,
		                           @pMainCompNo = 95,
		                           @pNonceToken = '',
		                           @pErrCode = @pErrCode OUTPUT,
		                           @pErrMsg = @pErrMsg OUTPUT;

		IF (@pErrCode <> 0)
			RAISERROR(@pErrMsg, 16, 1)
		
		-- SetMDCommTran
		SET @sXML =
		(
			SELECT 0 AS RowID,
				   LEFT(@pYearMth, 4) AS wYear,
				   RIGHT(@pYearMth, 2) AS wMonth,
				   emct.wUsrRID AS wUsrRID,
				   emct.wTeamRID AS wTeamRID,
				   ISNULL(emct.wOrgCashCommAmt, 0) AS wOrgCashCommAmt,
				   ISNULL(emct.wOrgIOUCommAmt, 0) AS wOrgIOUCommAmt,
				   ISNULL(emct.wOrgCashRoleCommAmt, 0) AS wOrgCashRoleCommAmt,
				   ISNULL(emct.wOrgIOURoleCommAmt, 0) AS wOrgIOURoleCommAmt,
				   ISNULL(emct.wMRateIOUCommAmt, 0) AS wMRateIOUCommAmt,
				   ISNULL(emct.wReturnIOUCommAmt, 0) AS wReturnIOUCommAmt,
				   ISNULL(emct.wFinalCashCommAmt, 0) AS wFinalCashCommAmt,
				   ISNULL(emct.wFinalIOUCommAmt, 0) AS wFinalIOUCommAmt,
				   ISNULL(emct.wFinalRoleCommAmt, 0) AS wFinalRoleCommAmt,
				   @sNow AS wCurDateTime,
				   @sNow AS wUpdDt,
				   @pUsrRid AS wUpdBy,
				   'I' AS RecordState
			FROM #sTmpMDCommTran AS emct
			FOR XML RAW('Record'), ROOT('DataSet')
		);
		INSERT INTO #sReturnRowID
		EXEC spa.SetMDCommTran @pXML = @sXML,
		                       @pMainCompNo = 95,
		                       @pNonceToken = '',
		                       @pErrCode = @pErrCode OUTPUT,
		                       @pErrMsg = @pErrMsg OUTPUT

		IF (@pErrCode <> 0)
			RAISERROR(@pErrMsg, 16, 1)
		

		 IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	      END
		END TRY
		BEGIN CATCH
		DECLARE 
				@sErrorNum INT, 
				@sCatchErrorMessage NVARCHAR(4000), 
				@xstate INT,
				@sProcedureName VARCHAR(100),
				@sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000)
	        
			SELECT 
				@sErrorNum = ERROR_NUMBER(), 
				@sCatchErrorMessage = ERROR_MESSAGE(), 
				@xstate = XACT_STATE(), 
				@sProcedureName = OBJECT_NAME(@@PROCID)
			
			IF ISNULL(@pErrCode, 0) = 0 BEGIN
				SET @pErrCode = 999;
			END
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

			PRINT @pErrMsg;
			
			IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
				ROLLBACK;
			END
	        
			-- Write Log
	  		--EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		END CATCH
    END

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
		DROP TABLE #sTmpMDCommRateTranByTeam
END



GO
