SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTeamRolling_MDMonthlyReport] (
    @pYearMth	  VARCHAR(6) = '201702',
    @pXMLOperate XML	   = N'<DataSet><Record></Record></DataSet>'
)
AS
BEGIN
    SET NOCOUNT ON;
    SET FMTONLY OFF;
    ------------------------------------------------------------------------
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTeamMembers VARCHAR(1),
				@sUseArchTeamTarget VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

    DECLARE
	   @sYear		VARCHAR(4),
	   @sMth		VARCHAR(2),
	   @sDate		DATETIME2,
	   @sDept		INT		= 22,
	   @sDocHandle INT;

    SELECT
	   @sYear = LEFT(@pYearMth, 4),
	   @sMth = RIGHT(@pYearMth, 2),
	   @sDate = LEFT(@pYearMth, 4) + '-' + RIGHT(@pYearMth, 2) + '-01';
    SET @sDate = DATEADD(MONTH, 1, @sDate);

    --SELECT * FROM dbo.mDepartment md WHERE md.wUserLineGrp = '' AND md.wCode = 'DEVELOP'

    --Load Operate Table---------------------------------------------------

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXMLOperate;

    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY wAgentCodeIn),
	   *
    INTO #sDataSet_Operate
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  wAgentCodeIn VARCHAR(14),
			  wCurrCode VARCHAR(3),
			  wRolling DECIMAL(18, 6),
			  wRollingHKD DECIMAL(18, 6)
		   );

    --SELECT * FROM #sDataSet_Operate

    ------------------------------------------------------------------------------------------------
    --Clone Table------------------------------------------------

    DECLARE @sTableYearMth VARCHAR(6) = @pYearMth;

    --Check Table
    IF (SELECT COUNT(*)FROM mTeam WHERE wYearMth = @sTableYearMth) = 0
    BEGIN
	   SET @sTableYearMth = '';
    END;

    --SELECT @sTableYearMth

    SELECT * INTO #stmpTeam FROM dbo.mTeam mt WHERE 1 = 2;
    SELECT * INTO #stmpTeamMembers FROM dbo.eTeamMembers etm WHERE 1 = 2;

    INSERT INTO #stmpTeam SELECT * FROM mTeam WHERE wYearMth = @sTableYearMth AND wStatus = 'A' AND wDeptRID = @sDept;

	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sTableYearMth, '01'))
		SET @sTable = 'eTeamMembers';
		SET @sDateTime = CONCAT(@sTableYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchTeamMembers OUTPUT;	--varchar(1)
		
		SET @sTable = 'eTeamTarget';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchTeamTarget OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

    ;WITH cteAllTeamMembers AS
    (
	    SELECT RowID, wTeamRID, wUsrRID, wCreateDt, wStatus, wYearMth, wOrgRID, wRole FROM dbo.eTeamMembers AS etm WITH (nolock)
		UNION ALL
		SELECT RowID, wTeamRID, wUsrRID, wCreateDt, wStatus, wYearMth, wOrgRID, wRole FROM arch.vwTeamMembers AS vtm WITH (nolock) WHERE @sUseArchTeamMembers = 'Y'
    )
    INSERT INTO #stmpTeamMembers
    SELECT tm.*
    FROM cteAllTeamMembers tm
    INNER JOIN #stmpTeam tt ON tm.wTeamRID = tt.wOrgRID
    WHERE tm.wYearMth = @sTableYearMth
		AND tm.wStatus = 'A';

    SELECT * INTO #stmpAgentFollow FROM dbo.mAgentFollow maf WHERE 1 = 2;
    SELECT * INTO #stmpAgentFollowDtl FROM dbo.mAgentFollowDtl mafd WHERE 1 = 2;

    INSERT INTO #stmpAgentFollow
    SELECT maf.*
    FROM dbo.mAgentFollow maf
    INNER JOIN #stmpTeam tt ON maf.wYearMth = @sTableYearMth
						 AND maf.wStatus = 'A'
						 AND maf.wTeamRid = tt.wOrgRID;

    INSERT INTO #stmpAgentFollowDtl
    SELECT mafd.*
    FROM dbo.mAgentFollowDtl mafd
    INNER JOIN #stmpAgentFollow maf ON mafd.wYearMth = @sTableYearMth
							    AND mafd.wStatus = 'A'
							    AND mafd.wAgentFollowRid = maf.wOrgRID;
    WITH cteFollowAgentHead AS
    (
	   SELECT wTeamRid, st.wName, wAgentCodeIn FROM #stmpAgentFollow af INNER JOIN #stmpTeam st ON af.wTeamRid = st.wOrgRID
    )
    --Get Follow Agent Down level
    SELECT
	   ah.wTeamRid,
	   ah.wName,
	   mal.wAgentCodeIn
    INTO #sTeamFollowAgent
    FROM dbo.mAgentLevel mal
    INNER JOIN cteFollowAgentHead ah ON mal.wLvlAgentCodeIn = ah.wAgentCodeIn
								AND mal.wEffectYearMth <= @pYearMth
								AND CASE WHEN mal.wExpireYearMth = '' THEN @pYearMth + 1 ELSE mal.wExpireYearMth END > @pYearMth;

    --SELECT * FROM #stmpTeam
    --SELECT * FROM #stmpTeamMembers
    --SELECT * FROM #stmpAgentFollow
    --SELECT * FROM #stmpAgentFollowDtl
    --SELECT * FROM #sTeamFollowAgent


    ------------------------------------------------------------------------------------------------
    --Team Target------------------------------------------------








	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

    ;WITH cteTeamHeadCount AS
    (
	   SELECT
		  tt.wOrgRID AS wTeamRid,
		  tt.wName,
		  COUNT(ttm.wUsrRID) AS wMemberCount
	   FROM #stmpTeam tt
	   INNER JOIN #stmpTeamMembers ttm ON tt.wOrgRID = ttm.wTeamRID
	   GROUP BY tt.wOrgRID,
			  tt.wName
    ),
	    cteAllTeamTarget AS
    (
	   SELECT RowID, wYearMth, wType, wTarget, wTeamRid, wDeptRid FROM dbo.eTeamTarget AS ett WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wYearMth, wType, wTarget, wTeamRid, wDeptRid FROM arch.vwTeamTarget AS vtt WITH (NOLOCK) WHERE @sUseArchTeamTarget = 'Y'
    )
    SELECT
	   st.wOrgRID AS wTeamRid,
	   st.wName,
	   ett.wYearMth,
	   wType,
	   ett.wTarget AS wTarget,
	   thc.wMemberCount,
	   ett.wTarget / thc.wMemberCount AS wTarget_Avg,
	   st.wGroupID
    INTO #tmpTeamTarget
    FROM cteAllTeamTarget ett
    INNER JOIN #stmpTeam st ON ett.wTeamRid = st.wOrgRID
    INNER JOIN cteTeamHeadCount thc ON ett.wTeamRid = thc.wTeamRid
    WHERE ett.wDeptRid = @sDept
		AND ett.wYearMth = @pYearMth;

    ------------------------------------------------------------------------------------------------
    --Get Agent

    --Get Agent Type
    CREATE TABLE #stmpAgentType (
	   [wAgentCodeIn]	  VARCHAR(14),
	   [wAgentCount]	  INT,
	   [wGamblersCount]	  INT,
	   [wAgentCapital]	  DECIMAL(22, 4),
	   [wGamblersCapital] DECIMAL(22, 4),
	   [wAgentType]	  VARCHAR(15)
    );

    INSERT INTO #stmpAgentType EXEC spq.GetAgentTypeRatioV2 '', @sMth, @sYear, '0';

    --Get Agent is Count AgentExt wIsMDCount = 'Y'
    SELECT ma.wAgentCodeIn
    INTO #sCountAgent
    FROM dbo.mAgent ma
    INNER JOIN dbo.mAgentExt mae ON ma.wAgentCodeIn = mae.wAgentCodeIn
							 AND ma.wType = 'Agent'
							 AND mae.wIsMDCount = 'Y'


    --Get Agent Down level
    ;
    WITH cteAllCapitalTran AS
    (
	   SELECT RowID, wAmountHKD, wTranType, wAgentCodeIn, wDate, wType FROM dbo.eCapitalTran AS ect WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wAmountHKD, wTranType, wAgentCodeIn, wDate, wType FROM arch.vwCapitalTran AS vct WITH (NOLOCK)
    ),
	    cteAllCreditTran AS
    (
	   SELECT
		  RowID,
		  wAgentCodeIn,
		  wCreateDate,
		  wCurrCode,
		  wUpdDt,
		  wExpiryDateTime,
		  wCreditAmt,
		  wCapitalAmt,
		  wCreditCapitalAmt
	   FROM dbo.eCreditTran AS ect WITH (NOLOCK)
	   UNION ALL
	   SELECT
		  RowID,
		  wAgentCodeIn,
		  wCreateDate,
		  wCurrCode,
		  wUpdDt,
		  wExpiryDateTime,
		  wCreditAmt,
		  wCapitalAmt,
		  wCreditCapitalAmt
	   FROM arch.vwCreditTran AS vct WITH (NOLOCK)
    ),
	    cteAgent AS
    (
	   SELECT mal.wAgentCodeIn
	   FROM dbo.mAgentLevel mal
	   INNER JOIN #sCountAgent ah ON mal.wLvlAgentCodeIn = ah.wAgentCodeIn
							   AND mal.wEffectYearMth <= @pYearMth
							   AND CASE WHEN mal.wExpireYearMth = '' THEN @pYearMth + 1 ELSE mal.wExpireYearMth END > @pYearMth
    ), --Get Agent Capital
	    cteAgentBal AS
    (
	   --SELECT ma.wAgentCodeIn, SUM(mab.wCapitalAmt) AS wCapitalAmt 
	   --FROM cteAgent ma
	   --INNER JOIN dbo.mAgentBal mab
	   --ON ma.wAgentCodeIn = mab.wAgentCodeIn
	   --GROUP BY ma.wAgentCodeIn
	   --HAVING SUM(mab.wCapitalAmt) > 0
	   SELECT
		  ma.wAgentCodeIn,
		  SUM(ect.wAmountHKD * CASE WHEN RIGHT(ect.wTranType, 1) = 'R' THEN -1 ELSE 1 END) AS wCapitalAmt
	   FROM cteAgent ma
	   INNER JOIN cteAllCapitalTran ect ON ma.wAgentCodeIn = ect.wAgentCodeIn
								    AND ect.wDate < @sDate
								    AND ect.wType = 'M'
	   GROUP BY ma.wAgentCodeIn
    ), --Get Agent Credit
	    cteAgentCreditMax AS
    (
	   SELECT
		  ma.wAgentCodeIn,
		  ect.wCurrCode,
		  MAX(ect.wUpdDt) AS wUpdDt
	   FROM cteAgent ma
	   INNER JOIN cteAllCreditTran ect ON ma.wAgentCodeIn = ect.wAgentCodeIn
								   AND ect.wCreateDate < @sDate
								   AND (	 ect.wExpiryDateTime > @sDate
										 OR ISNULL(ect.wExpiryDateTime, '') = ''
									  )
	   GROUP BY ma.wAgentCodeIn,
			  ect.wCurrCode
    ),
	    cteAgentCredit AS
    (
	   SELECT
		  ectm.wAgentCodeIn,
		  SUM(ISNULL(ect.wCreditAmt, 0) + ISNULL(ect.wCapitalAmt, 0) + ISNULL(ect.wCreditCapitalAmt, 0)) AS wCreditAmt
	   FROM cteAgentCreditMax ectm
	   INNER JOIN cteAllCreditTran ect ON ectm.wAgentCodeIn = ect.wAgentCodeIn
								   AND ectm.wCurrCode = ect.wCurrCode
								   AND ectm.wUpdDt = ect.wUpdDt
	   GROUP BY ectm.wAgentCodeIn
    )
	  --Map Agent Type 股東 | AGENT | PLAYER
    --wHaveCredit 批額戶口
    SELECT
	   ma.wAgentCodeIn,
	   stfa.wTeamRid,
	   stfa.wName,
	   CASE WHEN ISNULL(mab.wCapitalAmt, 0) > 0 THEN 'STORE' ELSE at.wAgentType END AS wAgentType,
	   CASE WHEN ac.wCreditAmt > 0 THEN 'Y' ELSE 'N' END AS wHaveCredit,
	   mae.wMDAdjust / 100 AS wMDAdjust
    INTO #sAgentList
    FROM cteAgent ma
    INNER JOIN dbo.mAgentExt mae ON ma.wAgentCodeIn = mae.wAgentCodeIn
    LEFT JOIN #stmpAgentType at ON ma.wAgentCodeIn = at.wAgentCodeIn
    LEFT JOIN cteAgentBal mab ON ma.wAgentCodeIn = mab.wAgentCodeIn
    LEFT JOIN cteAgentCredit ac ON ma.wAgentCodeIn = ac.wAgentCodeIn
    LEFT JOIN #sTeamFollowAgent stfa ON ma.wAgentCodeIn = stfa.wAgentCodeIn;

    --SELECT
    --	*
    --FROM
    --	#sAgentList; 

    ------------------------------------------------------------------------------------------------
    --Mapping Table
    CREATE TABLE #sTypeMapping (
	   wType		  VARCHAR(30),
	   wRollTypeCode VARCHAR(10),
	   wCurrCode	  VARCHAR(3)
    );

    INSERT INTO #sTypeMapping (   wType,
						    wRollTypeCode,
						    wCurrCode
						)
    VALUES
    (
	   'IOU_ROLLING', 'S', 'ALL'
    ),
    (
	   'IOU_ROLLING', 'I', 'ALL'
    ),
    (
	   'IOU_ROLLING', 'CI', 'ALL'
    ),
    (
	   'CASH_ROLLING', 'C', 'ALL'
    ),
    (
	   'CASH_ROLLING', 'MI', 'ALL'
    ),
    (
	   'CNY_ROLLING', 'C', 'CNY'
    ),
    (
	   'CNY_ROLLING', 'MI', 'CNY'
    ),
    (
	   'OPERATE_ROLLING', 'OPERATE', 'ALL'
    );

    --SELECT * FROM #sTypeMapping

    --Get Rolling

	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

    ;WITH cteAllRollTranDtl AS
    (
	   SELECT
		  RowID,
		  wAgentCodeIn,
		  wCurrCode,
		  wFxRate,
		  wFxRateChip,
		  wYear,
		  wMonth,
		  wSettleInstantTranNo
	   FROM arch.vwRollTranDtl WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
	   UNION ALL
	   SELECT
		  RowID,
		  wAgentCodeIn,
		  wCurrCode,
		  wFxRate,
		  wFxRateChip,
		  wYear,
		  wMonth,
		  wSettleInstantTranNo
	   FROM dbo.eRollTranDtl WITH (NOLOCK)
    ),
    cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
    )
    SELECT
	   ag.wAgentCodeIn,
	   ert.wCurrCode,
	   CONVERT(VARCHAR(10), ertdr.wRollTypeCode) AS wRollTypeCode,
	   SUM(ertdr.wRollRatio * ert.wFxRate * ert.wFxRateChip) AS wRollRatioHKD,
	   SUM(ertdr.wRollRatio * ert.wFxRate * ert.wFxRateChip * ag.wMDAdjust) AS wRollRatioHKD_Adjust
    INTO #sRollingSource
    FROM #sAgentList ag
    INNER JOIN cteAllRollTranDtl ert ON ag.wAgentCodeIn = ert.wAgentCodeIn
								AND ert.wYear = @sYear
								AND ert.wMonth = @sMth
								AND ert.wSettleInstantTranNo = '' --­p埋即出數
    INNER JOIN cteAllRollTranDtlRatio ertdr ON ert.RowID = ertdr.wReferRID
    WHERE ertdr.wRollRatio != 0
    GROUP BY ag.wAgentCodeIn,
		   ert.wCurrCode,
		   ertdr.wRollTypeCode;

    --Add Operate Rolling
    INSERT INTO #sRollingSource (	 wAgentCodeIn,
							 wCurrCode,
							 wRollTypeCode,
							 wRollRatioHKD,
							 wRollRatioHKD_Adjust
						  )
    SELECT
	   sdso.wAgentCodeIn,
	   sdso.wCurrCode,
	   'OPERATE' AS wRollTypeCode,
	   sdso.wRollingHKD AS wRollRatioHKD,
	   sdso.wRollingHKD * sal.wMDAdjust AS wRollRatioHKD_Adjust
    FROM #sDataSet_Operate sdso
    INNER JOIN #sAgentList sal ON sal.wAgentCodeIn = sdso.wAgentCodeIn;

    --SELECT * FROM #sRollingSource

    ------------------------------------------------------------------------------------------------------------------

    SELECT
	   tt.wTeamRid,
	   tt.wName,
	   tt.wYearMth,
	   tt.wType,
	   tt.wTarget,
	   tt.wMemberCount,
	   SUM(rs.wRollRatioHKD) AS wRollingHKD,
	   SUM(rs.wRollRatioHKD_Adjust) AS wRollRatioHKD_Adjust,
	   tt.wGroupID
    FROM #tmpTeamTarget tt
    INNER JOIN #sTypeMapping tm ON tt.wType = tm.wType
    INNER JOIN #stmpAgentFollow saf ON tt.wTeamRid = saf.wTeamRid
    INNER JOIN #sRollingSource rs ON saf.wAgentCodeIn = rs.wAgentCodeIn
							  AND tm.wRollTypeCode = rs.wRollTypeCode
							  AND (	tm.wCurrCode = 'ALL'
									OR tm.wCurrCode = rs.wCurrCode
								 )
    GROUP BY tt.wTeamRid,
		   tt.wName,
		   tt.wYearMth,
		   tt.wType,
		   tt.wTarget,
		   tt.wMemberCount,
		   tt.wGroupID;


    ------------------------------------------------------------------------------------------------

    IF OBJECT_ID('tempdb..#sDataSet_Operate') IS NOT NULL
	   DROP TABLE #sDataSet_Operate;
    IF OBJECT_ID('tempdb..#stmpTeam') IS NOT NULL
	   DROP TABLE #stmpTeam;
    IF OBJECT_ID('tempdb..#stmpTeamMembers') IS NOT NULL
	   DROP TABLE #stmpTeamMembers;
    IF OBJECT_ID('tempdb..#stmpAgentFollow') IS NOT NULL
	   DROP TABLE #stmpAgentFollow;
    IF OBJECT_ID('tempdb..#stmpAgentFollowDtl') IS NOT NULL
	   DROP TABLE #stmpAgentFollowDtl;
    IF OBJECT_ID('tempdb..#sTeamFollowAgent') IS NOT NULL
	   DROP TABLE #sTeamFollowAgent;
    IF OBJECT_ID('tempdb..#tmpTeamTarget') IS NOT NULL
	   DROP TABLE #tmpTeamTarget;
    IF OBJECT_ID('tempdb..#stmpAgentType') IS NOT NULL
	   DROP TABLE #stmpAgentType;
    IF OBJECT_ID('tempdb..#sCountAgent') IS NOT NULL
	   DROP TABLE #sCountAgent;
    IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
	   DROP TABLE #sAgentList;
    IF OBJECT_ID('tempdb..#sTypeMapping') IS NOT NULL
	   DROP TABLE #sTypeMapping;
    IF OBJECT_ID('tempdb..#sRollingSource') IS NOT NULL
	   DROP TABLE #sRollingSource;
END;


GO
