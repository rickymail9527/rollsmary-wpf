SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDKPIRollComm] (
	@pUsrRid bigint,
	@pYearMth varchar(6),
	@pIncludeProgramRolling AS VARCHAR(1) = 'N' --OP#36774,介面&報表加入Program數Section顯示  Y:包括Program  N:不包括Program  O:只顯示Program
)
AS
--DECLARE @pUsrRid BIGINT = 0,
--        @pYearMth VARCHAR(6) = '202005',
--		@pIncludeProgramRolling AS VARCHAR(1) = 'N'
/*
	EXEC spq.GetRptMDKPIRollComm 0, '201808'
*/
BEGIN

    SET NOCOUNT ON;


	
	DECLARE @sRtn TABLE
	(
		wUsrRiD            BIGINT,
		wUsrCName          NVARCHAR(30),
		wTeamRID           BIGINT,
		wTeamName          NVARCHAR(40),
		wLvlAgentCodeIn    VARCHAR(14),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName        NVARCHAR(50),
		wCurrCode          VARCHAR(3),
		wLocation          VARCHAR(50),
		wLocationCName     NVARCHAR(50),
		wType              CHAR(1),
		wWinLossType       CHAR(1),
		wWinLossTypeStr    NVARCHAR(2),
		wSourceType        VARCHAR(10),
		wSourceTypeStr     NVARCHAR(2),
		wRollAmt           NUMERIC(22, 4),
		wRollAmtHKD        NUMERIC(22, 4),
		wRollComm          NUMERIC(22, 4),
		wIsMiss			   CHAR(1), 
		wIsBossCustomer VARCHAR(1),
		wDetailRemark		NVARCHAR(4000)
	);
	--SELECT * FROM @sRtn AS sr;
	--RETURN;

    DECLARE @sRole VARCHAR(30) = 'MEMBER',
            @sHaveHistory CHAR(1) = 'N';

    DECLARE @sCurYearMth VARCHAR(6),
            @sCurDateTime DATETIME2(7),
            @sCurMonthStartDateTime DATETIME2(7),
            @sCurMonthEndDateTime DATETIME2(7),
            @sIsCurrent VARCHAR(1) = 'Y';

    SELECT @sCurYearMth = wCurYearMth,
           @sCurDateTime = wCurDateTime,
           @sCurMonthStartDateTime = wCurMonthStartDateTime,
           @sCurMonthEndDateTime = wCurMonthEndDateTime,
           @sIsCurrent = wIsCurrent
    FROM dbo.fnGetMD_MthPeriod(@pYearMth);

	CREATE TABLE #sRtn
	(
		wUsrRiD            BIGINT,
		wUsrCName          NVARCHAR(30),
		wTeamRID           BIGINT,
		wTeamName          NVARCHAR(40),
		wLvlAgentCodeIn    VARCHAR(14),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName        NVARCHAR(50),
		wCurrCode          VARCHAR(3),
		wLocation          VARCHAR(50),
		wLocationCName     NVARCHAR(50),
		wType              CHAR(1),
		wWinLossType       CHAR(1),
		wWinLossTypeStr    NVARCHAR(2),
		wSourceType        VARCHAR(10),
		wSourceTypeStr     NVARCHAR(2),
		wRollAmt           NUMERIC(22, 4),
		wRollAmtHKD        NUMERIC(22, 4),
		wRollComm          NUMERIC(22, 4),
		wIsMiss			   CHAR(1)
	);

    --跟進戶口連下線
    CREATE TABLE #sTmpAgentFollow
    (
        [wTeamRID]        BIGINT,
        [wGroupID]        NVARCHAR(100),
        [wUsrRiD]         BIGINT,
        [wRole]           VARCHAR(30),
        [wLvlAgentCodeIn] VARCHAR(14),
        [wAgentCodeIn]    VARCHAR(14),
        [wIsFollow]       VARCHAR(1),
		[wIsBossCustomer] VARCHAR(1)
    );

    -- 跟進戶口
    CREATE TABLE #sTmpAgentList
    (
        wUsrRiD      BIGINT,
        wRole        VARCHAR(30),
        wAgentCodeIn VARCHAR(14),
        wTeamRID     BIGINT
    );

    --跟進戶口的下線
    CREATE TABLE #sTmpGrpLevelList
    (
        wAgentCodeIn    VARCHAR(14),
        wLvlAgentCodeIn VARCHAR(14),
        wUsrRiD         BIGINT,
        wRole           VARCHAR(30),
		wIsBossCustomer VARCHAR(1)
    );

	CREATE TABLE #sTmpAgentMiss(
		wAgentCodeIn VARCHAR(14),
		wUsrRID BIGINT,
		wTeamRID BIGINT,
		wIsNickName CHAR(1),
		wIsNationality CHAR(1),
		wRollAmtHKD NUMERIC(22,4),
		wIsMDCompInfo CHAR(1),
		wIsMDLoyaltyRating CHAR(1)
	)

    CREATE TABLE #sTmpAgentRollTran
    (
        wLvlAgentCodeIn VARCHAR(14),
        wCurrCode       VARCHAR(3),
        wLocation       VARCHAR(50),
        wType           CHAR(1),
        wWinLossType    CHAR(1), --W /L
                                 --wRollCashAmt numeric(22,4),
                                 --wRollIOUAmt numeric(22,4),
                                 --wRollCashComm numeric(22,4),
                                 --wRollIOUComm numeric(22,4),
                                 --wRollCashAmtHKD numeric(22,4),
                                 --wRollIOUAmtHKD numeric(22,4),
        wSourceType     VARCHAR(10),
        wRollAmt        NUMERIC(22, 4),
        wRollAmtHKD     NUMERIC(22, 4),
        wRollComm       NUMERIC(22, 4),
		wIsMiss CHAR(1),
		wIsBossCustomer VARCHAR(1)
    );

    CREATE TABLE #sTmpMDCommTranRoll
    (
        wUsrRID      BIGINT,
                              --wTeamRID bigint,
        wCurrCode    VARCHAR(3),
        wLocation    VARCHAR(50),
        wType        CHAR(1),
        wWinLossType CHAR(1), --W /L
                              --wRollCashAmt numeric(22,4),
                              --wRollIOUAmt numeric(22,4),
                              --wRollCashAmtHKD numeric(22,4),
                              --wRollIOUAmtHKD numeric(22,4),
                              --wRollCashComm numeric(22,4),
                              --wRollIOUComm numeric(22,4)
        wSourceType  VARCHAR(10),
        wRollAmt     NUMERIC(22, 4),
        wRollAmtHKD  NUMERIC(22, 4),
        wRollComm    NUMERIC(22, 4),
		wMiss_RollAmtHKD numeric(22,4)
    );

    CREATE TABLE #sTmpMDCommTran
    (
        wUsrRID           BIGINT,
        --wTeamRID bigint,
        wOrgCashCommAmt   NUMERIC(22, 4),
        wOrgIOUCommAmt    NUMERIC(22, 4),
        wMRateIOUCommAmt  NUMERIC(22, 4),
        wReturnIOUCommAmt NUMERIC(22, 4),
        wFinalCashCommAmt NUMERIC(22, 4),
        wFinalIOUCommAmt  NUMERIC(22, 4)
    );

    CREATE TABLE #sTmpMDCommRateTran
    (
        wUsrRID          BIGINT,
        wIOUAmtHKD       NUMERIC(22, 4),
        wSettleIOUAmtHKD NUMERIC(22, 4),
        wReturnMRate     NUMERIC(22, 6),
        wReturnMCommRate NUMERIC(12, 6),
        wAgentCount      INT,
        wActiveCount     INT,
        wLoseCount       INT,
        wActiveRate      NUMERIC(12, 6),
        wActiveCommRate  NUMERIC(12, 6)
    );

    CREATE TABLE #sTmpLocationColor
    (
        wSorting  INT,
        wLocation VARCHAR(50),
        wTitle    NVARCHAR(50),
        wColor    VARCHAR(50)
    );
    INSERT INTO #sTmpLocationColor
    VALUES
    (1, 'macau', N'澳門', 'rgb(114, 102, 186)');
    INSERT INTO #sTmpLocationColor
    VALUES
    (2, 'philippines', N'菲律賓', 'rgb(4, 159, 233)');
    INSERT INTO #sTmpLocationColor
    VALUES
    (5, 'korea', N'韓國', 'rgb(23, 180, 152)');
    INSERT INTO #sTmpLocationColor
    VALUES
    (4, 'australia', N'澳洲', 'rgb(153, 195, 33)');
    INSERT INTO #sTmpLocationColor
    VALUES
    (3, 'vietnam', N'越南', 'rgb(222, 161, 61)');
    INSERT INTO #sTmpLocationColor
    VALUES
    (6, 'cambodia', N'柬埔寨', 'rgb(209, 89, 104)');
    INSERT INTO #sTmpLocationColor
    VALUES
    (7, 'foreign', N'海外團', 'rgb(18, 100, 193)');

    CREATE TABLE #sTmpTypeColor
    (
        wSorting INT,
        wType    VARCHAR(50),
        wTitle   NVARCHAR(50),
        wColor   VARCHAR(50)
    );
    INSERT INTO #sTmpTypeColor
    VALUES
    (1, 'A', N'A', 'rgb(114, 102, 186)');
    INSERT INTO #sTmpTypeColor
    VALUES
    (2, 'B', N'B', 'rgb(23, 180, 152)');
    INSERT INTO #sTmpTypeColor
    VALUES
    (3, 'Y', N'營運', 'rgb(222, 161, 61)');

    CREATE TABLE #sTmpTotalCommAmtRate
    (
        wRole       VARCHAR(30),
        wMaxCommAmt NUMERIC(18, 6)
    );
    INSERT INTO #sTmpTotalCommAmtRate
    VALUES
    ('MEMBER', 24000),
    ('LEADER', 36000),
    ('MANAGER', 70000);

    SELECT wCurr AS wCurrCode,
           wToCurr AS wToCurrCode,
           wFxRate,
           'D' AS wRateType
    INTO #sCurrRate
    FROM dbo.fnGetCurrListByDate('HKD', '', dbo.fnUTC8Now());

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
    DECLARE @pLineGrp NVARCHAR(10) = '',
            @pRole VARCHAR(10);            --身份 MEMBER | LEADER

    SELECT @pRole = etm.wRole
    FROM dbo.eTeamMembers AS etm
    WHERE etm.wUsrRID = @pUsrRid
          OR (ISNULL(@pUsrRid, 0) = 0)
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
        SET @pRole = 'LEADER';
    END;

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
        wMemberUsrRID BIGINT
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
          AND
          (
              etm.wUsrRID = @pUsrRid
              OR ISNULL(@pUsrRid, 0) = 0
          )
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
          AND
          (
              vtm.wUsrRID = @pUsrRid
              OR ISNULL(@pUsrRid, 0) = 0
          );

    --SELECT * FROM #sAllTeamLeader AS satl;

 --   INSERT INTO #sTmpAgentFollow
 --   (
 --       wTeamRID,
 --       wGroupID,
 --       wUsrRiD,
 --       wRole,
 --       wLvlAgentCodeIn,
 --       wAgentCodeIn,
 --       wIsFollow,
	--	wIsBossCustomer
 --   )
 --   SELECT faf.wTeamRID,
 --          faf.wGroupID,
 --          faf.wUsrRiD,
 --          faf.wRole,
 --          faf.wLvlAgentCodeIn,
 --          faf.wAgentCodeIn,
 --          faf.wIsFollow,
	--	   faf.wIsBossCustomer
 --   FROM dbo.fnGetMDKPI_AgentFollow(@pUsrRid, @sCurYearMth, @pLineGrp, @pRole, @sIsCurrent, '') AS faf
	--WHERE faf.wRole = 'MEMBER'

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
		wIsBossCustomer
    )
	SELECT faf.wTeamRID,
		   faf.wGroupID,
		   faf.wUsrRiD,
		   faf.wRole,
		   faf.wLvlAgentCodeIn,
		   faf.wAgentCodeIn,
		   faf.wIsFollow,
		   faf.wIsBossCustomer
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
		wIsBossCustomer VARCHAR(1) '$.wIsBossCustomer'
	) AS faf
	WHERE faf.wRole = 'MEMBER'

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
		), cteAgentMD AS (
			SELECT caf.wAgentCodeIn, COUNT(amci.RowID) AS wCompCnt, ISNULL(ami.LoyaltyRating, '') AS wLoyaltyRating 
			FROM cteAgentFollow caf
			LEFT JOIN SUNERP.dbo.AgentMD AS am ON am.AgentCodeIn = caf.wAgentCodeIn AND am.RecStatus <> 'D'
			LEFT JOIN sunerp.dbo.AgentMDInfo AS ami ON ami.RefRID = am.RowID
			LEFT JOIN SUNERP.dbo.AgentMDCompInfo AS amci ON amci.RefRID = am.RowID AND amci.RecStatus = 'A'
			GROUP BY ISNULL(ami.LoyaltyRating, ''),
                     caf.wAgentCodeIn
		), cteIsCredit AS (
			SELECT caf.wAgentCodeIn,
				   (CASE
						WHEN SUM(ISNULL(ect.wCreditAmt, 0) + ISNULL(ect.wCreditCapitalAmt, 0) + ISNULL(ect.wCreditAmtYellow, 0) + ISNULL(ect.wCreditAmtForeign, 0)) > 0 THEN
							'Y'
						ELSE
							'N'
					END
				   ) AS wIsCredit
			FROM cteAgentFollow       AS caf
			LEFT JOIN dbo.eCreditTran AS ect
				ON ect.wAgentCodeIn = caf.wAgentCodeIn AND ect.wStatus = 'O'
			GROUP BY caf.wAgentCodeIn
		)
		INSERT INTO #sTmpAgentMiss
		(
			wAgentCodeIn,
			wUsrRID,
			wTeamRID,
			wIsNickName,
			wIsNationality,
			wRollAmtHKD,
			wIsMDCompInfo,
			wIsMDLoyaltyRating
		)
		SELECT caf.wAgentCodeIn,
			   caf.wUsrRiD,
			   caf.wTeamRID,
			   (CASE WHEN ISNULL(ma.wNickName, '') = '' THEN 'Y' ELSE 'N' END) AS wIsNickName,
			   (CASE
					WHEN
					(
						ISNULL(ma.wNationality, '') = ''
						OR
						(
							ISNULL(ma.wNationality, '') = 'CHN'
							AND ISNULL(mae.wProvinceCode, '') = ''
						)
					) THEN 'Y'
					ELSE 'N'
				END
			   )                                                               AS wIsNationality,
			   0,
			   --IIF(amd.wCompCnt = 0 AND cis.wIsCredit = 'Y', 'Y', 'N') AS wIsMDCompInfo,
			   --IIF((fgai.wIsCapital = 'Y' OR fgai.wAgentType = 'AGENT') AND amd.wLoyaltyRating = '' AND cis.wIsCredit = 'Y', 'Y', 'N') AS wIsMDLoyaltyRating
			   'N' AS wIsMDCompInfo,
			   'N' AS wIsMDLoyaltyRating
		FROM cteAgentFollow                                 AS caf
		INNER JOIN dbo.mAgent                               AS ma
			ON ma.wAgentCodeIn = caf.wAgentCodeIn
		CROSS APPLY dbo.fnGetAgentIdentity(ma.wAgentCodeIn) AS fgai
		INNER JOIN dbo.mAgentExt        AS mae
			ON mae.wAgentCodeIn = ma.wAgentCodeIn
		INNER JOIN cteAgentRollDayCount AS ardc
			ON ardc.wAgentCodeIn = caf.wAgentCodeIn
		--INNER JOIN cteAgentMD           AS amd
		--	ON amd.wAgentCodeIn = caf.wAgentCodeIn
		--INNER JOIN cteIsCredit AS		cis
		--	ON cis.wAgentCodeIn = caf.wAgentCodeIn
		WHERE (
				  ISNULL(ma.wNickName, '') = ''
				  OR
				  (
					  ISNULL(ma.wNationality, '') = ''
					  OR
					  (
						  ISNULL(ma.wNationality, '') = 'CHN'
						  AND ISNULL(mae.wProvinceCode, '') = ''
					  )
				  )
				  --OR
				  --(
					 -- ((
						--  (
						--	  fgai.wIsCapital = 'Y'
						--	  OR fgai.wAgentType = 'AGENT'
						--  )
						--  AND
						--  (
						--	  amd.wCompCnt = 0
						--	  OR amd.wLoyaltyRating = ''
						--  )
					 -- )
					 -- OR
					 -- (
						--  fgai.wAgentType = 'GAMBLERS'
						--  AND amd.wCompCnt = 0
					 -- ))
					 -- AND cis.wIsCredit = 'Y'
				  --)
			  )
			  AND ardc.wRollDayCount >= 3;


    INSERT INTO #sTeamStructure
    (
        wTeamRID,
        wGroupID,
        wLeaderRole,
        wLeaderUsrRID,
        wMemberUsrRID
    )
    SELECT DISTINCT
           satl.wTeamRID,
           mt.wGroupID,
           satl.wRole,
           satl.wUsrRID,
           staf.wUsrRiD
    FROM #sAllTeamLeader AS satl
    LEFT JOIN #sTmpAgentFollow AS staf
        ON staf.wTeamRID = satl.wTeamRID
    LEFT JOIN dbo.mTeam AS mt
        ON mt.RowId = satl.wTeamRID;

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
        wActiveCommRate
    )
    SELECT staf.wUsrRiD,
           0,
           0,
           0,
           0,
           COUNT(DISTINCT staf.wLvlAgentCodeIn),
           0,
           0,
           0,
           0
    FROM #sTmpAgentFollow AS staf
    GROUP BY staf.wUsrRiD;

    --SELECT * FROM #sTmpMDCommRateTran AS stmcrt ORDER BY stmcrt.wUsrRID;

    INSERT INTO #sTmpAgentList
    (
        wUsrRiD,
        wRole,
        wAgentCodeIn,
        wTeamRID
    )
    SELECT wUsrRiD,
           wRole,
           wAgentCodeIn,
           wTeamRID
    FROM #sTmpAgentFollow
    WHERE wIsFollow = 'Y';

    --獲取戶口的所有下線
    INSERT INTO #sTmpGrpLevelList
    (
        wAgentCodeIn,
        wLvlAgentCodeIn,
        wUsrRiD,
        wRole,
		wIsBossCustomer
    )
    SELECT wAgentCodeIn,
           wLvlAgentCodeIn,
           wUsrRiD,
           wRole,
		   wIsBossCustomer
    FROM #sTmpAgentFollow;

    SELECT DISTINCT
           wAgentCodeIn
    INTO #sAgentList
    FROM #sTmpGrpLevelList;

    --****Check agent more than 1 follower  (Carey)*********************

    --*****TeamRoles Comm (Carey)**********************
    --#sTeamReturnMCommSet , wKPIType = 'RollComm_MD', if m team more than 1 leader / manager(include SR.1,SR.2), commRate = commRate/Count

    BEGIN;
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
                   --SUM(IIF(ertdr.wRollTypeCode IN ( 'C', 'MI', 'S' ), ertdr.wRollRatio, 0)) AS wRollingCash,
                   --SUM(IIF(ertdr.wRollTypeCode IN ( 'I', 'CI' ), ertdr.wRollRatio, 0)) AS wRollingIOU,
                   IIF(ert.wCustWinLoss >= 0, 'W', 'L') AS wWinLossType,
                   --SUM(IIF(ertdr.wRollTypeCode IN ( 'C', 'MI', 'S' ), ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip, 0)) AS wRollingCashHKD,
                   --            SUM(IIF(ertdr.wRollTypeCode IN ( 'I', 'CI' ), ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip, 0)) AS wRollingIOUHKD,
                   IIF(ertdr.wRollTypeCode IN ( 'C', 'MI', 'S' ), 'CASH', 'IOU') AS wSourceType,
                   SUM(ertdr.wRollRatio) AS wRolling,
                   SUM(ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip) AS wRollingHKD
            FROM dbo.eRollTran AS ert WITH (NOLOCK)
            INNER JOIN #sAgentList AS sal
                ON sal.wAgentCodeIn = ert.wAgentCodeIn
            INNER JOIN dbo.eRollTranDtl AS ertd WITH (NOLOCK)
                ON ertd.wTranNo = ert.wTranNo AND ertd.wShift <> 4
            INNER JOIN dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
                ON ertdr.wReferRID = ertd.RowID
            INNER JOIN dbo.mCompany AS mc
                ON mc.wCompNo = ertd.wCompNo
            WHERE ertd.wYear + ertd.wMonth = @pYearMth
                  --AND ertdr.wRollTypeCode IN ( 'C', 'MI', 'S' )
                  AND ISNULL(ertd.wSettleInstantTranNo, '') = ''
				  AND ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(ert.wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(ert.wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
            GROUP BY IIF(ISNULL(ert.wShowType, '') IN ( '', 'BX', 'E' ), 'A', 'B'),
					 IIF(ert.wCustWinLoss >= 0, 'W', 'L'),
					 IIF(ertdr.wRollTypeCode IN ( 'C', 'MI', 'S' ), 'CASH', 'IOU'),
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
                   --SUM(IIF(eftd.wCapitalType IN ( 'C', 'S' ), eftd.wRolling, 0)) AS wRollingCash,
                   --SUM(IIF(eftd.wCapitalType IN ( 'I', 'CI' ), eftd.wRolling, 0)) AS wRollingIOU,
                   IIF(eftd.wWinLoss >= 0, 'W', 'L') AS wWinLossType,
                   --SUM(IIF(eftd.wCapitalType IN ( 'C', 'S' ), eftd.wRolling * (eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv) * (mfgs.wCustFxRate / mfgs.wCustFxRateDiv), 0)) AS wRollingCashHKD,
                   --            SUM(IIF(eftd.wCapitalType IN ( 'I', 'CI' ), eftd.wRolling * (eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv) * (mfgs.wCustFxRate / mfgs.wCustFxRateDiv), 0)) AS wRollingIOUHKD
                   IIF(eftd.wCapitalType IN ( 'C', 'S' ), 'CASH', 'IOU') AS wSourceType,
                   SUM(eftd.wRolling) AS wRolling,
                   --SUM(eftd.wRolling * (eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv) * (mfgs.wCustFxRate / mfgs.wCustFxRateDiv)) AS wRollingHKD
				   SUM(eftd.wRolling * ISNULL(mcp.wFxRateDivide,mcp2.wFxRateDivide * eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv)) AS wRollingHKD
            FROM dbo.eForeignTranDtl AS eftd WITH (NOLOCK)
            INNER JOIN #sAgentList AS sal
                ON sal.wAgentCodeIn = eftd.wAgentCodeIn
            INNER JOIN dbo.mForeignGameSite AS mfgs WITH (NOLOCK)
                ON eftd.wGameSite = mfgs.wGameSiteCode
            --INNER JOIN dbo.mSettlePeriod AS msp WITH (NOLOCK)
            --    ON msp.wPeriodCodeIn = eftd.wPeriodCodeIn
			LEFT JOIN dbo.mCurrencyPeriod mcp ON mcp.wCurrCode = 'HKD' AND mcp.wToCurrCode = eftd.wCapitalCurrCode AND mcp.wDate = eftd.wDate
			LEFT JOIN dbo.mCurrencyPeriod mcp2 ON mcp2.wCurrCode = 'HKD' AND mcp2.wToCurrCode = eftd.wCustCurrCode AND mcp2.wDate = eftd.wDate
            LEFT JOIN dbo.mLookUp mluGameSite ON eftd.wGameSite = mluGameSite.wCode AND mluGameSite.wType = 'F_GAMESITE'
			WHERE eftd.wCurDateTime BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
                  AND eftd.wStatusForeign NOT IN ( '4', '9' )
				  AND mluGameSite.wParentCode NOT IN ('USA') AND mluGameSite.wActive = 'Y'
				  AND eftd.wGameSite NOT IN ('203', '205') -- OP#32059, Exclude 墨爾本皇冠和悉尼星城的海外點業績
            GROUP BY IIF(eftd.wWinLoss >= 0, 'W', 'L'),
IIF(eftd.wCapitalType IN ( 'C', 'S' ), 'CASH', 'IOU'),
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
            --         wRollCashAmt,
            --         wRollIOUAmt,
            --wRollCashAmtHKD,
            --wRollIOUAmtHKD
            wSourceType,
            wRollAmt,
            wRollAmtHKD,
			wIsMiss,
			wIsBossCustomer
        )
        SELECT stgll.wLvlAgentCodeIn,
               r.wCurrCode,
               r.wLocation,
               r.wShowType,
               r.wWinLossType,
               --         SUM(r.wRollingCash),
               --         SUM(r.wRollingIOU),
               --SUM(r.wRollingCashHKD),
               --         SUM(r.wRollingIOUHKD)
               r.wSourceType,
               SUM(r.wRolling),
               SUM(r.wRollingHKD),
			   'N',
			   stgll.wIsBossCustomer
        FROM #sTmpGrpLevelList AS stgll
        INNER JOIN cteRollingAB AS r
            ON r.wAgentCodeIn = stgll.wAgentCodeIn
        GROUP BY stgll.wLvlAgentCodeIn,
                 r.wCurrCode,
                 r.wLocation,
                 r.wShowType,
                 r.wWinLossType,
                 r.wSourceType,
				 stgll.wIsBossCustomer;

		;WITH cteOperateLocation AS (
			SELECT eods.wRefNo, ISNULL(mc.wLocation, 'foreign') AS wLocation 
			FROM opt.eOPTranDtlSection eods
			LEFT JOIN dbo.eRollTranDtlOperate AS ertdo ON ertdo.wOperateTranRefNo = eods.wRefNo
			LEFT JOIN dbo.eRollTran ert ON ertdo.wTranNo = ert.wTranNo
			LEFT JOIN dbo.mCompany mc ON ert.wCompNo = mc.wCompNo
			GROUP BY eods.wRefNo, mc.wLocation
		), cteSettleOperate AS (
				SELECT eotds.wRefNo
				FROM opt.eOPTranDtlSection AS eotds WITH (NOLOCK)
				WHERE eotds.wStatusOperate = '11'
				AND SUBSTRING(eotds.wPeriodCodeIn, 4, 6) = @pYearMth
				GROUP BY eotds.wRefNo
		), cteOperate AS (
            SELECT eotds.wIntroducer AS wAgentCodeIn,
                   eotds.wSettleCurrCode AS wCurrCode,
                   mc.wLocation,
                   'Y' AS wShowType,
                   --SUM(IIF(ertdr.wRollTypeCode IN ( 'C', 'MI', 'S' ), ertdr.wRollRatio, 0) * eotds.wMutiplyPercentage / 100) AS wRollingCash,
                   --SUM(IIF(ertdr.wRollTypeCode IN ( 'I', 'CI' ), ertdr.wRollRatio, 0) * eotds.wMutiplyPercentage / 100) AS wRollingIOU,
                   IIF(eotds.wWinLoss >= 0, 'W', 'L') AS wWinLossType,
                   --SUM(IIF(ertdr.wRollTypeCode IN ( 'C', 'MI', 'S' ), ertdr.wRollRatio, 0) * ertd.wFxRate * ertd.wFxRateChip * eotds.wMutiplyPercentage / 100) AS wRollingCashHKD,
                   --            SUM(IIF(ertdr.wRollTypeCode IN ( 'I', 'CI' ), ertdr.wRollRatio, 0) * ertd.wFxRate * ertd.wFxRateChip * eotds.wMutiplyPercentage / 100) AS wRollingIOUHKD
				   'IOU' AS wSourceType,
                   --SUM(ertdr.wRollRatio * eotds.wMutiplyPercentage / 100) AS wRolling,
                   --SUM(ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip * eotds.wMutiplyPercentage / 100) AS wRollingHKD
				   SUM(eotds.wRolling * (eotds.wMutiplyPercentage / 100)) AS wRolling,
				   SUM(eotds.wRolling * (eotds.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotds.wCustFxRate / eotds.wCustFxRateDiv))) AS wRollingHKD
            FROM opt.eOPTranDtlSection AS eotds WITH (NOLOCK)
			INNER JOIN cteSettleOperate cso ON eotds.wRefNo = cso.wRefNo
            INNER JOIN #sAgentList AS sal
                ON sal.wAgentCodeIn = eotds.wIntroducer
			--INNER JOIN dbo.eRollTran ert ON eotds.wRefNo = ert.wRefNoOperate
   --         INNER JOIN dbo.eRollTranDtl AS ertd WITH (NOLOCK)
   --             ON ertd.wTranNo = ert.wTranNo
   --         INNER JOIN dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
   --             ON ertdr.wReferRID = ertd.RowID
            INNER JOIN cteOperateLocation AS mc
                ON mc.wRefNo = eotds.wRefNo
			LEFT JOIN #tmpCurrRateOpRoll curr
				ON eotds.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = @pYearMth
            WHERE eotds.wStatusOperate NOT IN ( '4', '9' )
                  AND SUBSTRING(eotds.wPeriodCodeIn, 4, 6) <> '201808'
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
            --         wRollCashAmt,
            --         wRollIOUAmt,
            --wRollCashAmtHKD,
            --wRollIOUAmtHKD
            wSourceType,
            wRollAmt,
            wRollAmtHKD,
			wIsMiss,
			wIsBossCustomer
        )
        SELECT stgll.wLvlAgentCodeIn,
               r.wCurrCode,
               r.wLocation,
               r.wShowType,
               r.wWinLossType,
               --         SUM(r.wRollingCash),
               --         SUM(r.wRollingIOU),
               --SUM(r.wRollingCashHKD),
               --         SUM(r.wRollingIOUHKD)
               r.wSourceType,
               SUM(r.wRolling),
               SUM(r.wRollingHKD),
			   'N',
			   stgll.wIsBossCustomer
        FROM #sTmpGrpLevelList AS stgll
        INNER JOIN cteOperate AS r
            ON r.wAgentCodeIn = stgll.wAgentCodeIn
        GROUP BY stgll.wLvlAgentCodeIn,
                 r.wCurrCode,
                 r.wLocation,
                 r.wShowType,
                 r.wWinLossType,
                 r.wSourceType,
				 stgll.wIsBossCustomer;

		UPDATE tart SET 
				tart.wIsMiss = 'Y'
		FROM #sTmpAgentRollTran AS tart
		INNER JOIN #sTmpAgentMiss AS stam ON stam.wAgentCodeIn = tart.wLvlAgentCodeIn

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
               ekcs.wUpdDt,
			   ekcs.wTeamLocation,
			   ekcs.wIsBossCustomer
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
                   tart.wSourceType,
                   tart.wRollAmtHKD,
                   stmcrr.wDeptRid,
                   --MAX(IIF(ISNULL(stmcrr.wCommType, '') = 'CASH', ISNULL(stmcrr.wCommRate, 0), 0)) AS wCashCommRate,
                   --MAX(IIF(ISNULL(stmcrr.wCommType, '') = 'IOU', ISNULL(stmcrr.wCommRate, 0), 0)) AS wIOUCommRate
                   MIN(ISNULL(stmcrr.wCommRate, 0)) AS wCommRate
            FROM #sTmpAgentFollow AS staf
			INNER JOIN dbo.mTeam AS mt ON staf.wTeamRID = mt.RowID
            INNER JOIN #sTmpAgentRollTran AS tart
                ON tart.wLvlAgentCodeIn = staf.wLvlAgentCodeIn
            LEFT JOIN #sTmpMDCommRateRoll AS stmcrr
                ON stmcrr.wCurrCode = IIF(tart.wCurrCode NOT IN ( 'HKD', 'CNY', 'PHP' ), 'HKD', tart.wCurrCode)
                   AND stmcrr.wGroupID = staf.wGroupID
                   AND stmcrr.wLocation = tart.wLocation
                   AND stmcrr.wType = tart.wType
                   AND stmcrr.wWinLossType = tart.wWinLossType
                   AND stmcrr.wCommType = tart.wSourceType
				   AND mt.wLocation = stmcrr.wTeamLocation
				   AND stmcrr.wIsBossCustomer = tart.wIsBossCustomer
            GROUP BY staf.wLvlAgentCodeIn,
                     staf.wGroupID,
                     tart.wCurrCode,
                     tart.wLocation,
                     tart.wType,
                     tart.wWinLossType,
                     tart.wSourceType,
                     tart.wRollAmtHKD,
                     stmcrr.wDeptRid
        )
        UPDATE tart
        SET tart.wRollComm = (CASE WHEN tart.wIsMiss = 'N' THEN ISNULL(tart.wRollAmtHKD / 100000 * cr.wCommRate, 0) ELSE 0 END)
        --tart.wRollCashComm = ISNULL(tart.wRollCashAmt / 100000 * cr.wCashCommRate, 0),
        -- 		tart.wRollIOUComm = ISNULL(tart.wRollIOUAmt / 100000 * cr.wIOUCommRate, 0)
        FROM #sTmpAgentRollTran AS tart
        INNER JOIN cteRollCommRate AS cr
            ON cr.wLvlAgentCodeIn = tart.wLvlAgentCodeIn
               AND cr.wCurrCode = tart.wCurrCode
               AND cr.wLocation = tart.wLocation
               AND cr.wType = tart.wType
               AND cr.wWinLossType = tart.wWinLossType
               AND cr.wSourceType = tart.wSourceType;

		-- Reture Result
		WITH cteLocation AS (
			SELECT mlu.wCode, mlu.wTitle FROM dbo.mLookUp AS mlu WHERE mlu.wType = 'COUNTRY'
			UNION
			SELECT 'foreign', N'海外'
		)
        SELECT --DISTINCT
               stal.wUsrRiD,
               mu.wCName AS wUsrCName,
               stal.wTeamRID,
               ISNULL(mt.wName, '') AS wTeamName,
               sard.wLvlAgentCodeIn,
			   maup.wAgentCode_Display AS wAgentCode_Display,
               maup.wCName AS wAgentCName,
               --ma.wAgentCode_Display,
               --ma.wCName AS wAgentCName,
               sard.wCurrCode,
               sard.wLocation,
               mlu.wTitle AS wLocationCName,
               sard.wType,
               sard.wWinLossType,
               sard.wSourceType,
               cast(SUM(ISNULL(sard.wRollAmt,0)) AS numeric(22,4)) AS wRollAmt,
               cast(SUM(ISNULL(sard.wRollAmtHKD,0)) AS numeric(22,4)) AS wRollAmtHKD,
               cast(SUM(ISNULL(sard.wRollComm,0)) AS numeric(22,4)) AS wRollComm,
			   sard.wIsMiss,
			   sard.wIsBossCustomer
		INTO #tmpRollSum
        FROM #sTmpAgentRollTran AS sard
        INNER JOIN #sTmpAgentList AS stal
            ON sard.wLvlAgentCodeIn = stal.wAgentCodeIn
        INNER JOIN dbo.mAgent AS ma
            ON ma.wAgentCodeIn = stal.wAgentCodeIn
		INNER JOIN dbo.mAgent maup
			ON maup.wAgentCodeIn = sard.wLvlAgentCodeIn
        INNER JOIN dbo.mUsr AS mu
            ON mu.RowID = stal.wUsrRiD
        LEFT JOIN dbo.mTeam AS mt
            ON mt.RowId = stal.wTeamRID
        LEFT JOIN cteLocation AS mlu
            ON mlu.wCode = sard.wLocation
        WHERE sard.wRollAmt <> 0
		GROUP BY stal.wUsrRiD,
               mu.wCName,
               stal.wTeamRID,
               ISNULL(mt.wName, ''),
               sard.wLvlAgentCodeIn,
			   maup.wAgentCode_Display,
               maup.wCName,
               --ma.wAgentCode_Display,
               --ma.wCName,
               sard.wCurrCode,
               sard.wLocation,
               mlu.wTitle,
               sard.wType,
               sard.wWinLossType,
               sard.wSourceType,
			   sard.wIsMiss,
			   sard.wIsBossCustomer

		SELECT crts.wUsrRiD,
               crts.wUsrCName,
               crts.wTeamRID,
               crts.wTeamName,
               crts.wLvlAgentCodeIn,
			   crts.wAgentCode_Display,
			    crts.wAgentCName,
               --ma.wAgentCode_Display,
               --ma.wCName AS wAgentCName,
               crts.wCurrCode,
               crts.wLocation,
               crts.wLocationCName,
               crts.wType,
               crts.wWinLossType,
               IIF(crts.wWinLossType = 'W', N'上數', N'下數') AS wWinLossTypeStr,
               crts.wSourceType,
               IIF(crts.wSourceType = 'CASH', N'現金', N'M數') AS wSourceTypeStr,
               crts.wRollAmt,
               crts.wRollAmtHKD,
               crts.wRollComm,
			   crts.wIsMiss,
			   crts.wIsBossCustomer,
			   CAST(TRIM(IIF(stam.wIsNickName = 'Y', N'暱稱 ', '') + IIF(stam.wIsNationality = 'Y', N'地區 ', '') + IIF(stam.wIsMDCompInfo = 'Y', N'業務背景 ', '') + IIF(stam.wIsMDLoyaltyRating = 'Y', N'評級定義 ', '')) AS NVARCHAR(4000)) AS wDetailRemark
		FROM #tmpRollSum crts
		LEFT JOIN #sTmpAgentMiss AS stam ON stam.wAgentCodeIn = crts.wLvlAgentCodeIn
		ORDER BY crts.wTeamRID,
                 crts.wUsrRiD,
                 crts.wLvlAgentCodeIn,
                 crts.wLocation,
                 crts.wType

    END;

    IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
        DROP TABLE #sAgentList;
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
    IF OBJECT_ID('tempdb..#sTmpMDCommTranRoll') IS NOT NULL
        DROP TABLE #sTmpMDCommTranRoll;
    IF OBJECT_ID('tempdb..#sTmpMDCommRateTran') IS NOT NULL
        DROP TABLE #sTmpMDCommRateTran;
    IF OBJECT_ID('tempdb..#sTmpMDCommRateRoll') IS NOT NULL
        DROP TABLE #sTmpMDCommRateRoll;
    IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
        DROP TABLE #sCurrRate;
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
	IF OBJECT_ID('tempdb..#tmpCurrRateOpRoll') IS NOT NULL
        DROP TABLE #tmpCurrRateOpRoll;
	IF OBJECT_ID('tempdb..#sTmpAgentMiss') IS NOT NULL
        DROP TABLE #sTmpAgentMiss
	IF OBJECT_ID('tempdb..#tmpRollSum') IS NOT NULL
        DROP TABLE #tmpRollSum
END;












GO
