SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_AppointDinner] (
    /*
	   EXEC [spq].[GetMD_AgentDataAnalysis_V2_AppointDinner] 1000002276, '201802', '', 'MEMBER', 10000000010000	
	 */
    @pUsrRid  BIGINT,
    @pYearMth VARCHAR(6),
    @pLineGrp NVARCHAR(10),
    @pRole    VARCHAR(30), -- 身份
    @pTeamRID BIGINT	  --組別
)
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    DECLARE
	   @sCurYearMth		  VARCHAR(6),
	   @sCurDateTime		  DATETIME2(7),
	   @sCurMonthStartDate	  DATE,
	   @sCurMonthEndDate	  DATE,
	   @sCurMonthStartDateTime DATETIME2,
	   @sCurMonthEndDateTime	  DATETIME2,
	   @sIsCurrent			  VARCHAR(1)  = 'Y',
	   @sDefaultMainCompNo	  INT	    = 95, --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
	   @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001';

    ----返回table
    DECLARE @sRtnTable AS TABLE (
	   wTabType		    VARCHAR(30),
	   wGroupType		    VARCHAR(30),
	   wGroupCode		    VARCHAR(50),
	   wGroupName		    NVARCHAR(20),
	   wSeqNo			    INT, --用于排序 
	   wGroupAgentCnt	    INT,
	   wGroupOtherCnt	    INT,
	   wGroupAmtHKD	    NUMERIC(18, 4),
	   wGroupOtherAmtHKD    NUMERIC(18, 4),
	   wGroupAgentList	    VARCHAR(MAX),
	   wGroupOtherAgentList VARCHAR(MAX)
    )
    --SELECT *  FROM @sRtnTable;
    --RETURN;

    --獲取當前月份	
    --本月的開始時間和結束時間
    SELECT
	   @sCurYearMth = wCurYearMth,
	   @sCurDateTime = wCurDateTime,
	   @sCurMonthStartDate = wCurMonthStartDate,
	   @sCurMonthStartDateTime = wCurMonthStartDateTime,
	   @sCurMonthEndDate = wCurMonthEndDate,
	   @sCurMonthEndDateTime = wCurMonthEndDateTime,
	   @sIsCurrent = wIsCurrent
    FROM [dbo].[fnGetMD_MthPeriod](@pYearMth);

    --返回的table
    CREATE TABLE #sRtnTable (
	   wTabType		    VARCHAR(30),
	   wGroupType		    VARCHAR(30),
	   wGroupCode		    VARCHAR(50),
	   wGroupName		    NVARCHAR(20),
	   wSeqNo			    INT, --用于排序 
	   wGroupAgentCnt	    INT,
	   wGroupOtherCnt	    INT,
	   wGroupAmtHKD	    NUMERIC(18, 4),
	   wGroupOtherAmtHKD    NUMERIC(18, 4),
	   wGroupAgentList	    VARCHAR(MAX),
	   wGroupOtherAgentList VARCHAR(MAX)
    );

    --跟進戶口連下線
    CREATE TABLE #sTmpAgentFollow (
	   [wTeamRID]		 BIGINT,
	   [wGroupID]		 NVARCHAR(100),
	   [wUsrRiD]		 BIGINT,
	   [wRole]		 VARCHAR(30),
	   [wLvlAgentCodeIn] VARCHAR(14),
	   [wAgentCodeIn]	 VARCHAR(14),
	   [wIsFollow]		 VARCHAR(1)
    )

    -- 跟進戶口
    ;
    CREATE TABLE #sTmpAgentList (
	   wUsrRiD	 BIGINT,
	   wRole		 VARCHAR(30),
	   wAgentCodeIn VARCHAR(14),
	   wTeamRID	 BIGINT
    );

    --跟進戶口的下線
    ;
    CREATE TABLE #sTmpGrpLevelList (
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14),
	   wUsrRiD	    BIGINT,
	   wRole		    VARCHAR(30),
    );

    --當前港幣的匯率
    ;
    CREATE TABLE #sTmpCurrRate (
	   wCurrCode VARCHAR(3),
	   wFxRate   DECIMAL(18, 6)
    );

    --當前所有貨幣換成港幣的匯率
    INSERT INTO #sTmpCurrRate (   wCurrCode,
						    wFxRate
						)
    SELECT wCurrCode, wFxRate FROM dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

    --------------------------------------------------------------------------------------------------------------------------------------------

    INSERT INTO #sTmpAgentFollow (	  wTeamRID,
							  wGroupID,
							  wUsrRiD,
							  wRole,
							  wLvlAgentCodeIn,
							  wAgentCodeIn,
							  wIsFollow
						   )
    SELECT
	   wTeamRID,
	   wGroupID,
	   wUsrRiD,
	   wRole,
	   wLvlAgentCodeIn,
	   wAgentCodeIn,
	   wIsFollow
    FROM dbo.fnGetMD_AgentFollow(@pUsrRid, @sCurYearMth, @pLineGrp, @pRole, @sIsCurrent, @pTeamRID);

    INSERT INTO #sTmpAgentList (	wUsrRiD,
							wRole,
							wAgentCodeIn,
							wTeamRID
						 )
    SELECT wUsrRiD, wRole, wAgentCodeIn, wTeamRID FROM #sTmpAgentFollow WHERE wIsFollow = 'Y';

    --獲取戶口的所有下線
    INSERT INTO #sTmpGrpLevelList (   wAgentCodeIn,
							   wLvlAgentCodeIn,
							   wUsrRiD,
							   wRole
						    )
    SELECT wAgentCodeIn, wLvlAgentCodeIn, wUsrRiD, wRole FROM #sTmpAgentFollow;

    SELECT DISTINCT stal.wAgentCodeIn INTO #sAgentLst FROM #sTmpAgentList AS stal;

    --SELECT * FROM #sAgentLst AS sal;

    --指定飯局
    WITH cteData AS
    (
	   SELECT
		  ROW_NUMBER() OVER (PARTITION BY esd.RowID ORDER BY ect.wDateFrom) AS RN,
		  esd.RowID,
		  --esd.wTheme,
		  tala.wAgentCodeIn,
		  ISNULL(ect.wContactStatus, '') AS wContactStatus
		  --ect.RowID AS wRefRID,
	   --ect.wUpdBy,
	   --ect.wUpdDt
	   FROM #sAgentLst tala
	   INNER JOIN dbo.eSpecifyDinner AS esd ON esd.wAgentCodeIn = tala.wAgentCodeIn
	   LEFT JOIN CRM.dbo.eContactTran AS ect ON ect.wCategoryCd LIKE '%13%'
									    AND esd.wCurDateTime <= ect.wDateFrom
	   LEFT JOIN CRM.dbo.eContactTranParticipant AS ectp ON ectp.wContactTranRid = ect.RowID
												 AND ectp.wAgentCodeIn = esd.wAgentCodeIn
	   WHERE (   esd.wCurDateTime
		    BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
			   OR ISNULL(ect.wContactStatus, '') IN ('', 'INPROGRESS', 'PENDING')
		    )
    ),
	    cteTmpResult AS
    (
	   SELECT d.RN, d.RowID, d.wAgentCodeIn, d.wContactStatus FROM cteData AS d WHERE RN = 1
    )
    SELECT * INTO #sAppointDinner FROM cteTmpResult;

    --SELECT * FROM #sAppointDinner AS sad;

    INSERT INTO #sRtnTable
    	   ( wTabType,
    		wGroupType,
    		wGroupCode,
    		wGroupName,
    		wSeqNo,
    		wGroupAgentCnt,
    		wGroupOtherCnt,
    		wGroupAmtHKD,
    		wGroupOtherAmtHKD,
    		wGroupAgentList,
    		wGroupOtherAgentList )
    SELECT
	   'APPOINTDINNER',
	   'APPOINTDINNER',
	   'FINISHED',
	   N'完成',
	   1,
	   COUNT(1),
	   0,
	   0,
	   0,
	   ISNULL(STUFF((	SELECT DISTINCT
					    ',' + ccd.wAgentCodeIn
					FROM #sAppointDinner ccd
					WHERE ccd.wContactStatus = 'FINISHED'
					FOR XML PATH('')
				 ), 1, 1, ''
				), ''
		    ),
	   ''
    FROM #sAppointDinner AS sad
    WHERE sad.wContactStatus = 'FINISHED';

    INSERT INTO #sRtnTable (	 wTabType,
						 wGroupType,
						 wGroupCode,
						 wGroupName,
						 wSeqNo,
						 wGroupAgentCnt,
						 wGroupOtherCnt,
						 wGroupAmtHKD,
						 wGroupOtherAmtHKD,
						 wGroupAgentList,
						 wGroupOtherAgentList
					  )
    SELECT
	   'APPOINTDINNER',
	   'APPOINTDINNER',
	   'UNFINISHED',
	   N'未完成',
	   1,
	   COUNT(1),
	   0,
	   0,
	   0,
	   ISNULL(STUFF((	SELECT DISTINCT
					    ',' + ccd.wAgentCodeIn
					FROM #sAppointDinner ccd
					WHERE ccd.wContactStatus <> 'FINISHED'
					FOR XML PATH('')
				 ), 1, 1, ''
				), ''
		    ),
	   ''
    FROM #sAppointDinner AS sad
    WHERE sad.wContactStatus <> 'FINISHED';

    SELECT
	   wTabType,
	   wGroupType,
	   wGroupCode,
	   wGroupName,
	   wSeqNo,
	   wGroupAgentCnt,
	   wGroupOtherCnt,
	   wGroupAmtHKD,
	   wGroupOtherAmtHKD,
	   wGroupAgentList,
	   wGroupOtherAgentList
    FROM #sRtnTable;

    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
	   DROP TABLE #sTmpAgentList;
    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
	   DROP TABLE #sTmpGrpLevelList;
    IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
	   DROP TABLE #sRtnTable;
    IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
	   DROP TABLE #sTmpCurrRate;
    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
	   DROP TABLE #sTmpAgentFollow;
    IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL
	   DROP TABLE #sAgentLst;
    IF OBJECT_ID('tempdb..#sAppointDinner') IS NOT NULL
	   DROP TABLE #sAppointDinner;
END;


GO
