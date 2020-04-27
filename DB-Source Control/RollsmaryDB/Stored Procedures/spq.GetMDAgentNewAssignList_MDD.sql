SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec[spq].[GetMDAgentNewAssignList_MDD] 0, '','','DEFAULT','MEMBER',99000000010023,null,1,100
CREATE PROCEDURE [spq].[GetMDAgentNewAssignList_MDD]
    (
      @pUsrID VARCHAR(15) ,
      @pConditionXML AS XML ,
      @pYearMth AS VARCHAR(6) ,
      @pSort AS VARCHAR(20) ,
      @pRole AS VARCHAR(10) ,
      @pTeamRID AS BIGINT ,
	  @pSizeType CHAR(1) = 'O',
      @pPageNum AS INT ,
      @pPageSize AS INT
    )
AS
    BEGIN
        SET NOCOUNT ON;

        SET @pSort = 'DEFAULT' -- ISNULL(@pSort, 'DEFAULT');
        SET @pPageSize = 10000--ISNULL(@pPageSize, 10000);
        SET @pPageNum = 1 --ISNULL(@pPageNum, 1);

        IF ISNULL(@pSort, '') = ''
            BEGIN
                SET @pSort = ( SELECT TOP 1
                                        wDefaultSort
                               FROM     mFunctionSort
                               WHERE    wFunctionCd = 'MDAGENT_LST'
                             );
            END;
        IF @pPageSize <= 0
            SET @pPageSize = 0;

	----DBML

	/*
	DECLARE @rtn TABLE (
		wContactDate				DATE,
		wReason						VARCHAR(5),
		wReasonStr					NVARCHAR(200),
		wAgentCodeIn				VARCHAR(14),
		wAgentCode_Display			NVARCHAR(30),
		wAgentCode_Old				NVARCHAR(20),
		wUplvlAgentCodeIn			VARCHAR(14),
		wCName						NVARCHAR(50),
		wNickName					NVARCHAR(30),
		wAgentType					VARCHAR(15),
		wPlace						NVARCHAR(500),		
		wLang1						VARCHAR(50),
		wSex						CHAR(1),
		wInOutPeriod				BIGINT,
		wCreateDate					DATETIME2,
		wBirthDate					DATETIME2,
		wAge						INT,
		wCurrTtlRolling				NUMERIC(22, 4),
		wTtlRolling_last			NUMERIC(22, 4),
		wTtlRolling_last2			NUMERIC(22, 4),
		wTtlRolling_last3			NUMERIC(22, 4),
		wCreditRollingRatio			NUMERIC(12, 6),
		wCurrTtlRolling_C			NUMERIC(22, 4),
		wCurrTtlRolling_M			NUMERIC(22, 4),
		wCurrTtlRolling_CNY			NUMERIC(22, 4),
		wRolling_OP					NUMERIC(22, 4),
		wCurrTtlRolling_NonMac		NUMERIC(22, 4),
		wCurrForeign				NUMERIC(22, 4),
		wCurrTtlRollingTel			NUMERIC(22, 4),
		wCurrTtlWinLoss				NUMERIC(22, 4),
		wTtlWinLoss_last			NUMERIC(22, 4),
		wTtlWinLoss_last2			NUMERIC(22, 4),
		wTtlWinLoss_last3			NUMERIC(22, 4),
		wHighRollingKey				NUMERIC(22, 4),
		wCreditAmt					NUMERIC(22, 4),
		wCapitalAmt					NUMERIC(22, 4),
		wForeignCapitalAmt			NUMERIC(22, 4),
		wMthInterestAmt				NUMERIC(22, 4),
		wMasterCasinoCreditAmt		NUMERIC(22, 4),
		wCreditDate					DATETIME2,
		wTTLOutstanding				NUMERIC(22, 4),
		wTTLOutstanding_M			NUMERIC(22, 4),
		wTTLOutstanding_F			NUMERIC(22, 4),
		wTTLOutstanding_Y			NUMERIC(22, 4),
		wStoreCashChip				NUMERIC(22, 4),
		wHoldChipAmt				NUMERIC(22, 4),
		wPaidAmt					NUMERIC(22, 4),
		wTTLOutstanding_OD			NUMERIC(22, 4),
		wTTLOutstanding_M_OD		NUMERIC(22, 4),
		wTTLOutstanding_F_OD		NUMERIC(22, 4),
		wTTLOutstanding_Y_OD		NUMERIC(22, 4),
		wTTLFreezeAmt				NUMERIC(22, 4),
		wIOUPenalty					NUMERIC(22, 4),
		wPhoto						varbinary(MAX),
		wCnt						int,
		wMDAgentCodeIn				NVARCHAR(14),
		wMDBossCName				NVARCHAR(50),
		wMDBossNickName				NVARCHAR(40),
	   wPhotoGuid				VARCHAR(30),
		wPhotoSizeType				CHAR(1)
	)
	SELECT * FROM @rtn r RETURN
	--*/

        CREATE TABLE #sMDAgentList
            (
              wAgentCodeIn VARCHAR(14)
            );
        CREATE TABLE #sAgentList
            (
              wAgentCodeIn VARCHAR(14) ,
              wAgentCode_Display NVARCHAR(30) ,
              wAgentCode_Old NVARCHAR(20) ,
              wUplvlAgentCodeIn VARCHAR(14) ,
              wCName NVARCHAR(50) ,
              wNickName NVARCHAR(40) ,
              wAgentType VARCHAR(15) ,
              wCreateDate DATETIME2(7) ,
              wLang1 VARCHAR(50) ,
              wSex CHAR(1) ,
              wBirthDate DATE ,
              wAge INT ,
              wNationality VARCHAR(3) ,
              wProvinceCode VARCHAR(14) ,
              wCityCode VARCHAR(14) ,
              wCountyCode VARCHAR(14) ,
              wStreetCode VARCHAR(14) ,
              wMDAgentCodeIn VARCHAR(14) ,
              wMDBossCName NVARCHAR(50) ,
              wMDBossNickName NVARCHAR(40)
            );

        CREATE TABLE #sUpAgentList
            (
              wAgentCodeIn VARCHAR(14) ,
              wUpLvlAgentCodeIn VARCHAR(14)
            );

        CREATE TABLE #sAgentInOutPeriod
            (
              wAgentCodeIn VARCHAR(14) ,
              wInOutPeriod BIGINT
            );

        CREATE TABLE #sHighRollKeyAmt
            (
              wAgentCodeIn VARCHAR(14) ,
              wRolling NUMERIC(22, 4)
            );

        CREATE TABLE #sCurrBal
            (
              wAgentCodeIn VARCHAR(14) ,
              wYearMth VARCHAR(6) ,
              wCurrTtlRolling NUMERIC(22, 4) ,
              wCurrTtlWinLoss NUMERIC(22, 4) ,
              wCurrTtlRolling_C NUMERIC(22, 4) ,
              wCurrTtlRolling_M NUMERIC(22, 4) ,
              wCurrTtlRolling_CNY NUMERIC(22, 4) ,
              wCurrTtlRolling_NonMac NUMERIC(22, 4) ,
              wCurrForeign NUMERIC(22, 4) ,
              wCurrTtlRollingTel NUMERIC(22, 4)
            );

        CREATE TABLE #sLastBal
            (
              wAgentCodeIn VARCHAR(14) ,
              wTtlRolling_last NUMERIC(22, 4) ,
              wTtlRolling_last2 NUMERIC(22, 4) ,
              wTtlRolling_last3 NUMERIC(22, 4) ,
              wTtlWinLoss_last NUMERIC(22, 4) ,
              wTtlWinLoss_last2 NUMERIC(22, 4) ,
              wTtlWinLoss_last3 NUMERIC(22, 4)
            );

        CREATE TABLE #sFxRateLst
            (
              wCurrCode VARCHAR(3) ,
              wCName NVARCHAR(20) ,
              wEName VARCHAR(30) ,
              wFxRate NUMERIC(12, 6) ,
              wFxRateDivide NUMERIC(12, 6) ,
              wToCurr VARCHAR(3)
            );

        CREATE TABLE #sAgentCredit
            (
              wAgentCodeIn VARCHAR(14) ,
              wCurDate DATETIME2 ,
              wCreditAmt NUMERIC(22, 4) ,
              wCapitalAmt NUMERIC(22, 4) ,
              wForeignCapitalAmt NUMERIC(22, 4) ,
              wMthInterestAmt NUMERIC(22, 4) ,
              wMasterCasinoCreditAmt NUMERIC(22, 4)
            );

        CREATE TABLE #sAgentSummyCredit
            (
              wAgentCodeIn VARCHAR(14) ,
              wTTLOutstanding_M NUMERIC(22, 4) ,
              wTTLOutstanding_F NUMERIC(22, 4) ,
              wTTLOutstanding_Y NUMERIC(22, 4) ,
              wTTLOutstanding_M_OD NUMERIC(22, 4) ,
              wTTLOutstanding_F_OD NUMERIC(22, 4) ,
              wTTLOutstanding_Y_OD NUMERIC(22, 4) ,
              wTTLFreezeAmt NUMERIC(22, 4)
            );

        CREATE TABLE #sAgentStore
            (
              wAgentCodeIn VARCHAR(14) ,
              wStoreCashChip NUMERIC(22, 4) ,
              wHoldChipAmt NUMERIC(22, 4)
            );

        CREATE TABLE #sAgentFilter
            (
              wAgentCodeIn VARCHAR(14) PRIMARY KEY
                                       NOT NULL ,
              wAgentLevel INT ,
              wIsShareGrp CHAR(1) ,
              wType VARCHAR(50) ,
              wStatus CHAR(1)
            );

        CREATE TABLE #sAgentGrouping
            (
              wAgentCodeIn VARCHAR(14) NOT NULL ,
              wLvlAgentCodeIn VARCHAR(14)
                NOT NULL UNIQUE ( wAgentCodeIn, wLvlAgentCodeIn )
            );
        CREATE CLUSTERED INDEX idx_tmp_sAgentGrouping ON #sAgentGrouping(wAgentCodeIn);


        CREATE TABLE #sIOUPaidAmt
            (
              wAgentCodeIn VARCHAR(14) ,
              wAmountHKD NUMERIC(22, 4) ,
              wPenaltyHKD NUMERIC(22, 4) ,
              wPaidAmt NUMERIC(22, 4)
            );

        CREATE TABLE #sAgentPenalty
            (
              wAgentCodeIn VARCHAR(14) ,
              wIOUPenalty NUMERIC(22, 4) ,
              wIOUPenaltyHKD NUMERIC(22, 4)
            );

        CREATE TABLE #sAgentOP
            (
              wAgentCodeIn VARCHAR(14) ,
              wRolling_OP NUMERIC(22, 4) ,
              wWinLoss_OP NUMERIC(22, 4)
            );

        CREATE TABLE #sAgentContact
            (
              wAgentCodeIn VARCHAR(14) ,
              wContactDate DATE
            );

        CREATE TABLE #sAgentLabel
            (
              wAgentCodeIn VARCHAR(14) ,
              wLabel NVARCHAR(50) ,
              wSeq INT ,
              wTextColor VARCHAR(20) ,
              wBGColor VARCHAR(20) ,
              wTitle NVARCHAR(100)
            );

        CREATE TABLE #ShowLabel
            (
              wLevel VARCHAR(1) ,
              wSeq INT ,
              wLabelCode VARCHAR(50)
            );

        CREATE TABLE #sReasonLabelLst
            (
              wAgentCodeIn VARCHAR(14) ,
              wLabel NVARCHAR(3000) ,
              wLevel INT
            );

        CREATE TABLE #sAgentPhotoLst
            (
              wAgentCodeIn VARCHAR(14) ,
              wFileData VARBINARY(MAX),
		    wGuid	    VARCHAR(30),
		    wSizeType CHAR(1)
            );

        DECLARE @sCurrMth VARCHAR(6) ,
            @sLastMth VARCHAR(6) ,
            @sLast2Mth VARCHAR(6) ,
            @sLast3Mth VARCHAR(6) ,
            @sCurDateTime DATETIME2 ,
            @pSpGroupCode VARCHAR(50) ,
            @pSpLineGrp NVARCHAR(10) ,
            @sMDAgentListCount INT ,
            @sYearMth VARCHAR(6) ,
            @sIsCurrent VARCHAR(1) = 'Y' ,
            @sCurYearMth VARCHAR(6) ,
            @sDefaultMainCompNo INT = 95 , --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001' ,
            @sCurMonthStartDateTime DATETIME2(7) ,
            @sCurMonthEndDateTime DATETIME2(7);


	--獲取當前月份	
	--本月的開始時間和結束時間
        IF ISNULL(@pYearMth, '') = ''
            OR ( @pYearMth >= FORMAT(dbo.fnUTC8Now(), 'yyyyMM') )
            BEGIN
                SET @sCurDateTime = FORMAT(dbo.fnUTC8Now(), 'yyyy-MM-dd 00:00');

                SELECT  @sCurYearMth = CONCAT(sp.wYear, sp.wMonth) ,
                        @sCurMonthStartDateTime = sp.wStartDateTime ,
                        @sCurMonthEndDateTime = sp.wEndDateTime
                FROM    dbo.mSettlePeriod sp WITH ( NOLOCK )
                WHERE   sp.wCompNo = @sDefaultMainCompNo
                        AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
                        AND @sCurDateTime BETWEEN sp.wStartDateTime
                                          AND     sp.wEndDateTime;
            END;
        ELSE
            BEGIN
                SET @sCurYearMth = @pYearMth;

                SELECT  @sCurDateTime = sp.wEndDateTime ,
                        @sCurMonthStartDateTime = sp.wStartDateTime ,
                        @sCurMonthEndDateTime = sp.wEndDateTime
                FROM    dbo.mSettlePeriod sp WITH ( NOLOCK )
                WHERE   sp.wCompNo = @sDefaultMainCompNo
                        AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
                        AND sp.wYear + sp.wMonth = @sCurYearMth;

                IF @sCurDateTime <= dbo.fnUTC8Now()
                    BEGIN
                        SET @sIsCurrent = 'N';
                    END; 
            END;	

        SET @sCurrMth = FORMAT(@sCurDateTime, 'yyyyMM');
        SET @sLastMth = FORMAT(DATEADD(MONTH, -1, @sCurDateTime), 'yyyyMM');
        SET @sLast2Mth = FORMAT(DATEADD(MONTH, -2, @sCurDateTime), 'yyyyMM');
        SET @sLast3Mth = FORMAT(DATEADD(MONTH, -3, @sCurDateTime), 'yyyyMM');

        INSERT  INTO #sFxRateLst
                ( wCurrCode ,
                  wCName ,
                  wEName ,
                  wFxRate ,
                  wFxRateDivide ,
                  wToCurr
                )
                SELECT  wCurr ,
                        wCName ,
                        wEName ,
                        wFxRate ,
                        wFxRateDivide ,
                        wToCurr
                FROM    dbo.fnGetCurrList('', 'HKD', @sCurrMth, '', '');

	-- Low
        INSERT  INTO #ShowLabel
                SELECT  'L' ,
                        1 ,
                        'NOPLACEINNOCONTACT';
        INSERT  INTO #ShowLabel
                SELECT  'L' ,
                        2 ,
                        'PLACEINNOCONTACT';
        INSERT  INTO #ShowLabel
                SELECT  'L' ,
                        3 ,
                        'LOSSWITHOUTGIFT';
        INSERT  INTO #ShowLabel
                SELECT  'L' ,
                        4 ,
                        'ROLLINGBREAKTHROUGH';
        INSERT  INTO #ShowLabel
                SELECT  'L' ,
                        5 ,
                        'CREDITUNUSED';
        INSERT  INTO #ShowLabel
                SELECT  'L' ,
                        6 ,
                        'CREDITROLLINGRATIONON3TIME';
        INSERT  INTO #ShowLabel
                SELECT  'L' ,
                        7 ,
                        'ADVICEINPROGRESS';
        INSERT  INTO #ShowLabel
                SELECT  'L' ,
                        8 ,
                        '30RETURNROLLING';
        INSERT  INTO #ShowLabel
                SELECT  'L' ,
                        9 ,
                        '30RETURNNOROLLING';	
        INSERT  INTO #ShowLabel
                SELECT  'L' ,
                        10 ,
                        'REDUCEM';
        INSERT  INTO #ShowLabel
                SELECT  'L' ,
                        11 ,
                        'REOWEM';

	-- High
        INSERT  INTO #ShowLabel
                SELECT  'H' ,
                        12 ,
                        '180NOPLACEIN';
        INSERT  INTO #ShowLabel
                SELECT  'H' ,
                        13 ,
                        '90NOPLACEIN';
        INSERT  INTO #ShowLabel
                SELECT  'H' ,
                        14 ,
                        '60NOPLACEIN';
        INSERT  INTO #ShowLabel
                SELECT  'H' ,
                        15 ,
                        '30RETURNNOCONTACT';
        INSERT  INTO #ShowLabel
                SELECT  'H' ,
                        16 ,
                        'COMPLAINTINPROGRESS';
        INSERT  INTO #ShowLabel
                SELECT  'H' ,
                        17 ,
                        '30NORETURNROLLING';
        INSERT  INTO #ShowLabel
                SELECT  'H' ,
                        18 ,
                        '30NORETURNNOROLLING';	
        INSERT  INTO #ShowLabel
                SELECT  'H' ,
                        19 ,
                        'STOPM';
        INSERT  INTO #ShowLabel
                SELECT  'H' ,
                        20 ,
                        'BADDEBT';
        INSERT  INTO #ShowLabel
                SELECT  'H' ,
                        21 ,
                        'NEWCREDITEXPIRED';
        INSERT  INTO #ShowLabel
                SELECT  'H' ,
                        22 ,
                        '60NORETURN';


	-- Other
        INSERT  INTO #ShowLabel
                SELECT  'O' ,
                        23 ,
                        'RollingOver12NoMeet';
        INSERT  INTO #ShowLabel
                SELECT  'O' ,
                        24 ,
                        'CreditOver500NoMeet';
        INSERT  INTO #ShowLabel
                SELECT  'O' ,
                        25 ,
                        'DropRollingIn3Month';
        INSERT  INTO #ShowLabel
                SELECT  'O' ,
                        26 ,
                        'NewRollCreditRatioSmallerThen5';
        INSERT  INTO #ShowLabel
                SELECT  'O' ,
                        27 ,
                        'RollCreditRatioSmallerThen5';
        INSERT  INTO #ShowLabel
                SELECT  'O' ,
                        28 ,
                        'CreditAgent60DaysNoRoll';
        INSERT  INTO #ShowLabel
                SELECT  'O' ,
                        29 ,
                        'FirstCreditNoRoll';
        INSERT  INTO #ShowLabel
                SELECT  'O' ,
                        30 ,
                        'CreditAgentRollOverNoMeet';
        INSERT  INTO #ShowLabel
                SELECT  'O' ,
                        31 ,
                        'Over2000RollNoMeet';
        INSERT  INTO #ShowLabel
                SELECT  'O' ,
                        32 ,
                        'Over20000RollKeepIncrease';
        INSERT  INTO #ShowLabel
                SELECT  'O' ,
                        33 ,
                        'Over1000LossKeepIncrease';
        INSERT  INTO #ShowLabel
                SELECT  'O' ,
                        34 ,
                        'Top10List';

	/***********************************Search Condition***********************************/
        SELECT  *
        INTO    #sCon
        FROM    dbo.fnGetSearchCondition(@pConditionXML) AS fgsc;
	--SELECT * FROM #sCon;

        DECLARE @cLastContactDate DATETIME2 ,
            @cLastContactDateTo DATETIME2 ,
            @cAgentCodeIn VARCHAR(14) ,
            @cCName NVARCHAR(50) ,
            @cAgentType VARCHAR(15) ,
            @cAgentCreateDate DATETIME2 ,
            @cAgentCreateDateTo DATETIME2 ,
            @cLangCd VARCHAR(50) ,
            @cSex CHAR(1) ,
            @cAge INT ,
            @cAgeTo INT ,
            @cCreditAmount NUMERIC(18, 4) ,
            @cCreditAmountTo NUMERIC(18, 4) ,
            @cPlace NVARCHAR(200);
		

        DECLARE @cLastContactDateCon VARCHAR(20) ,
            @cAgentCodeInCon VARCHAR(20) ,
            @cCNameCon VARCHAR(20) ,
            @cAgentTypeCon VARCHAR(20) ,
            @cAgentCreateDateCon VARCHAR(20) ,
            @cLangCdCon VARCHAR(20) ,
            @cSexCon VARCHAR(20) ,
            @cAgeCon VARCHAR(20) ,
            @cCreditAmountCon VARCHAR(20) ,
            @cPlaceCon VARCHAR(20);

        SELECT  @cLastContactDate = CAST(sc.wValue AS DATETIME2) ,
                @cLastContactDateTo = CAST(sc.wValue_TO AS DATETIME2) ,
                @cLastContactDateCon = sc.wCondition
        FROM    #sCon AS sc
        WHERE   sc.wFieldName = 'wLastContactDate';	
        SELECT  @cAgentCodeIn = CAST(sc.wValue AS VARCHAR(14)) ,
                @cAgentCodeInCon = sc.wCondition
        FROM    #sCon AS sc
        WHERE   sc.wFieldName = 'UC_AGENT';
        SELECT  @cCName = CAST(sc.wValue AS NVARCHAR(30)) ,
                @cCNameCon = sc.wCondition
        FROM    #sCon AS sc
        WHERE   sc.wFieldName = 'wCName';
        SELECT  @cAgentType = CAST(sc.wValue AS VARCHAR(15)) ,
                @cAgentTypeCon = sc.wCondition
        FROM    #sCon AS sc
        WHERE   sc.wFieldName = 'wAgentType';
        SELECT  @cAgentCreateDate = CAST(sc.wValue AS DATETIME2) ,
                @cAgentCreateDateTo = CAST(sc.wValue_TO AS DATETIME2) ,
                @cAgentCreateDateCon = sc.wCondition
        FROM    #sCon AS sc
        WHERE   sc.wFieldName = 'wAgentCreateDate';
        SELECT  @cLangCd = CAST(sc.wValue AS VARCHAR(50)) ,
                @cLangCdCon = sc.wCondition
        FROM    #sCon AS sc
        WHERE   sc.wFieldName = 'wLangCd';
        SELECT  @cSex = CAST(sc.wValue AS CHAR(1)) ,
                @cSexCon = sc.wCondition
        FROM    #sCon AS sc
        WHERE   sc.wFieldName = 'wSex';
        SELECT  @cAge = CAST(sc.wValue AS INT) ,
                @cAgeTo = CAST(sc.wValue_TO AS INT) ,
                @cAgeCon = sc.wCondition
        FROM    #sCon AS sc
        WHERE   sc.wFieldName = 'wAge';
        SELECT  @cCreditAmount = CAST(sc.wValue AS NUMERIC(18, 4)) ,
                @cCreditAmountTo = CAST(sc.wValue_TO AS NUMERIC(18, 4)) ,
                @cCreditAmountCon = sc.wCondition
        FROM    #sCon AS sc
        WHERE   sc.wFieldName = 'wCashType_Credit';
        SELECT  @cPlace = CAST(sc.wValue AS NVARCHAR(200)) ,
                @cPlaceCon = sc.wCondition
        FROM    #sCon AS sc
        WHERE   sc.wFieldName = 'wPlace';
	-----------------------------
        SELECT  @pSpGroupCode = CAST(sc.wValue AS VARCHAR(50))
        FROM    #sCon AS sc
        WHERE   sc.wFieldName = 'wGroupType';

        SELECT  @pSpLineGrp = wLineGrp
        FROM    dbo.mUsr
        WHERE   RowID = @pUsrID;
	/*
	SET @sCurrMth = @pSpYearMth;
	SET @sLastMth =@pSpYearMth;
	SET @sLast2Mth = @pSpYearMth;
	SET @sLast3Mth = @pSpYearMth;
	--*/
	-----------------------------------------------------------------------------------------------------------------------------------
        INSERT  INTO #sMDAgentList
                ( wAgentCodeIn
                )
                EXEC spq.GetMD_AgentList_DataAnalysisDtl @pUsrID, @pYearMth,
                    @pSpLineGrp, @pSpGroupCode, @pRole, @pTeamRID;
	--SELECT @pSpGroupCode as SpGroupCode, @pUsrID as pUserId, @pSpYearMth AS wYearMth, @pSpLineGrp AS wLineGrp ;
	--select wAgentCodeIn  FROM #sMDAgentList;
	--PRINT(SELECT COUNT(*) FROM #sMDAgentList)

        SET @sMDAgentListCount = ( SELECT   COUNT(smal.wAgentCodeIn)
                                   FROM     #sMDAgentList smal
                                 )
            
            DECLARE @sUseArch VARCHAR(1)
            SELECT @sUseArch = dbo.fnGetUseArch(@sCurMonthStartDateTime)

            DECLARE @sUseArch2 VARCHAR(1)
            SELECT @sUseArch2 = dbo.fnGetUseArch(@sCurYearMth)
            
            ;WITH    cteAgentContactCurrentMonth
                      AS ( SELECT   ac.wAgentCodeIn
                           FROM     dbo.eAgentContact ac
                           WHERE    ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
                                                        AND   @sCurMonthEndDateTime
                                    AND ac.wStatus = 'A'
                           GROUP BY ac.wAgentCodeIn

                           UNION ALL
                           
                           SELECT   ac.wAgentCodeIn
                           FROM     arch.vwAgentContact ac
                           WHERE    @sUseArch = 'Y'
                                    AND ac.wContactDateTime BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
                                    AND ac.wStatus = 'A'
                           GROUP BY ac.wAgentCodeIn
                         ),
                    cteAllTeamMembers
                      AS ( SELECT   wUsrRID ,
                                    wRole ,
                                    wTeamRID ,
                                    wStatus ,
                                    wYearMth
                           FROM     dbo.eTeamMembers AS etm WITH ( NOLOCK )
                           WHERE    ( ( @sIsCurrent = 'Y'
                                        AND etm.wYearMth = ''
                                      )
                                      OR ( @sIsCurrent = 'N'
                                           AND etm.wYearMth = @sCurYearMth
                                         )
                                    )
                                    AND etm.wStatus = 'A'
							 AND etm.wTeamRID = @pTeamRID 
							 AND etm.wRole = 'MEMBER'
                           UNION ALL
                           SELECT   wUsrRID ,
                                    wRole ,
                                    wTeamRID ,
                                    wStatus ,
                                    wYearMth
                           FROM     arch.vwTeamMembers AS vtm WITH ( NOLOCK )
                           WHERE    @sUseArch2 = 'Y'
                                    AND ( ( @sIsCurrent = 'Y'
                                        AND vtm.wYearMth = ''
                                      )
                                      OR ( @sIsCurrent = 'N'
                                           AND vtm.wYearMth = @sCurYearMth
                                         )
                                    )
                                    AND vtm.wStatus = 'A'
							 AND vtm.wTeamRID = @pTeamRID 
							 AND vtm.wRole = 'MEMBER'
                         ),
                    cteAllAgentFollow
                      AS ( SELECT   maf.wAgentCodeIn ,
                                    maf.wStatus ,
                                    maf.wOrgRID ,
                                    maf.wUpdDt
                           FROM     mAgentFollow AS maf WITH ( NOLOCK )
                           WHERE    ( ( @sIsCurrent = 'Y'
                                        AND maf.wYearMth = ''
                                      )
                                      OR ( @sIsCurrent = 'N'
                                           AND maf.wYearMth = @sCurYearMth
                                         )
                                    )
                                    AND maf.wStatus = 'A'
							 AND maf.wTeamRid = @pTeamRID
                         ),
                    cteAllAgentFollowDtl
                      AS ( SELECT   mafd.wAgentFollowRid ,
                                    mafd.wUsrRid ,
                                    mafd.wUpdDt
                           FROM     mAgentFollowDtl AS mafd WITH ( NOLOCK )
                           WHERE    ( ( @sIsCurrent = 'Y'
                                        AND mafd.wYearMth = ''
                                      )
                                      OR ( @sIsCurrent = 'N'
                                           AND mafd.wYearMth = @sCurYearMth
                                         )
                                    )
                                    AND mafd.wStatus = 'A'
                         )
            INSERT  INTO #sAgentList
                    ( wAgentCodeIn ,
                      wAgentCode_Display ,
                      wAgentCode_Old ,
                      wUplvlAgentCodeIn ,
                      wCName ,
                      wNickName ,
                      wAgentType ,
                      wCreateDate ,
                      wLang1 ,
                      wSex ,
                      wBirthDate ,
                      wAge ,
                      wNationality ,
                      wProvinceCode ,
                      wCityCode ,
                      wCountyCode ,
                      wStreetCode ,
                      wMDAgentCodeIn ,
                      wMDBossCName ,
                      wMDBossNickName
                    )
                    SELECT 
		DISTINCT          ma.wAgentCodeIn ,
                            ma.wAgentCode_Display ,
                            ma.wAgentCode_Old ,
                            ma.wUpLvlAgentCodeIn ,
                            ma.wCName ,
                            ma.wNickName ,
                            ma.wAgentType ,
                            ma.wCreateDate ,
                            ma.wLang1 ,
                            ma.wSex ,
                            ma.wBirthDate ,
                            DATEDIFF(yy, ma.wBirthDate, @sCurDateTime) ,
                            ma.wNationality ,
                            mae.wProvinceCode ,
                            mae.wCityCode ,
                            mae.wCountyCode ,
                            mae.wStreetCode ,
                            md.wAgentCodeIn ,
                            md.wCName ,
                            md.wNickName
                    FROM    cteAllTeamMembers etm WITH ( NOLOCK )
                            INNER JOIN cteAllAgentFollowDtl mafd WITH ( NOLOCK ) ON mafd.wUsrRid = etm.wUsrRID
                            INNER JOIN cteAllAgentFollow maf ON mafd.wAgentFollowRid = maf.wOrgRID
                            INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = maf.wAgentCodeIn
                            LEFT JOIN #sMDAgentList mda ON ma.wAgentCodeIn = mda.wAgentCodeIn
                            INNER JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
                            LEFT JOIN cteAgentContactCurrentMonth cac ON cac.wAgentCodeIn = ma.wAgentCodeIn
                            LEFT JOIN dbo.mAgent md ON md.wUpLvlAgentCodeIn = ma.wAgentCodeIn
                                                       AND md.wAuthIdentity = 'MDBOSS'
                                                       AND md.wType = 'AUTH'
                                                       AND md.wStatus = 'A'
                    WHERE   ( etm.wTeamRID = @pTeamRID
                              OR ISNULL(@pTeamRID, '') = ''
                            )
                            AND ( ( @pRole = 'MEMBER'
                                    AND etm.wUsrRID = @pUsrID
                                  )
                                  OR ( @pRole = 'VP'
                                       OR @pRole = 'DIRECTOR'
                                       OR @pRole = 'MANAGER'
                                       OR @pRole = 'LEADER'
                                     )
                                  OR ( ISNULL(@pRole, '') = '' )
                                )
                            AND mafd.wUsrRid = etm.wUsrRID
                            AND cac.wAgentCodeIn IS NULL
                            AND ( @cAgentCodeIn IS NULL
                                  OR ( ma.wAgentCodeIn = @cAgentCodeIn
                                       AND @cAgentCodeInCon = 'EQUAL'
                                     )
                                )
                            AND ( @cCName IS NULL
                                  OR ( ma.wCName = @cCName
                                       AND @cCNameCon = 'EQUAL'
                                     )
                                )
                            AND ( @cAgentType IS NULL
                                  OR ( ma.wAgentType = @cAgentType
                                       AND @cAgentTypeCon = 'EQUAL'
                                     )
                                )
                            AND ( ( maf.wUpdDt >= @sCurMonthStartDateTime
                                    AND maf.wUpdDt <= @sCurMonthEndDateTime
                                  )
                                  OR ( mafd.wUpdDt >= @sCurMonthStartDateTime
                                       AND mafd.wUpdDt <= @sCurMonthEndDateTime
                                     )
                                ) -- 不累積 只計本月 與上月的比較
                            AND ( @cAgentCreateDate IS NULL
                                  OR ( ma.wCreateDate > @cAgentCreateDate )
                                )
                            AND ( @cAgentCreateDateTo IS NULL
                                  OR ( ma.wCreateDate <= @cAgentCreateDateTo )
                                )
                            AND ( @cLangCd IS NULL
                                  OR ( ma.wLang1 = @cLangCd
                                       AND @cLangCdCon = 'EQUAL'
                                     )
                                )
                            AND ( @cSex IS NULL
                                  OR ( ma.wSex = @cSex
                                       AND @cSexCon = 'EQUAL'
                                     )
                                )
                            AND ( @cAge IS NULL
                                  OR ( DATEDIFF(yy, ma.wBirthDate,
                                                @sCurDateTime) >= @cAge )
                                )
                            AND ( @cAgeTo IS NULL
                                  OR ( DATEDIFF(yy, ma.wBirthDate,
                                                @sCurDateTime) <= @cAgeTo )
                                )
                            AND ( ( @sMDAgentListCount > 0
                                    AND mda.wAgentCodeIn IS NOT NULL
                                  )
                                  OR ( ISNULL(@sMDAgentListCount, 0) = 0
                                       AND ISNULL(@pSpGroupCode, '') = ''
                                     )
                                );

        INSERT  INTO #sUpAgentList
                ( wAgentCodeIn ,
                  wUpLvlAgentCodeIn
                )
                SELECT  male.wAgentCodeIn ,
                        male.wLvlAgentCodeIn
                FROM    dbo.mAgentLevel male
                        INNER JOIN #sAgentList sal ON sal.wAgentCodeIn = male.wLvlAgentCodeIn
                WHERE   ( male.wExpireYearMth = ''
                          OR male.wExpireYearMth <= @sCurYearMth
                        )
                        AND male.wEffectYearMth <= @sCurYearMth;


        IF ( SELECT COUNT(*)
             FROM   #sAgentList sal
           ) > 0
            BEGIN
		-- 週期
                INSERT  INTO #sAgentInOutPeriod
                        ( wAgentCodeIn ,
                          wInOutPeriod
                        )
                        SELECT  maiop.wAgentCodeIn ,
                                SUM(maiop.wOutDateCount)
                                / CASE WHEN SUM(maiop.wOutCount) = 0 THEN 1
                                       ELSE SUM(maiop.wOutCount)
                                  END AS wInOutPeriod
                        FROM    dbo.mAgentInOutPeriod maiop
                        WHERE   maiop.wType = 'A'
                        GROUP BY maiop.wAgentCodeIn;

		-- Current Month
                INSERT  INTO #sCurrBal
                        ( wAgentCodeIn ,
                          wYearMth ,
                          wCurrTtlRolling ,
                          wCurrTtlWinLoss ,
                          wCurrTtlRolling_C ,
                          wCurrTtlRolling_M ,
                          wCurrTtlRolling_CNY ,
                          wCurrTtlRolling_NonMac ,
                          wCurrForeign ,
                          wCurrTtlRollingTel
                        )
                        SELECT  sal.wUpLvlAgentCodeIn ,
                                mabrd.wYearMth ,
                                SUM(mabrd.wRollingAPlayHKD
                                    + mabrd.wRollingBPlayHKD
                                    + mabrd.wForeignTranHKD) AS wCurrTtlRolling ,
                                SUM(mabrd.wWinLossAPlayHKD
                                    + mabrd.wWinLossBPlayHKD
                                    + mabrd.wWinLossForeignHKD) AS wCurrTtlWinLoss ,
                                SUM(mabrd.wRollingAPlayTypeC
                                    + mabrd.wRollingBPlayTypeC) AS wCurrTtlRolling_C ,
                                SUM(mabrd.wRollingAPlayTypeI
                                    + mabrd.wRollingBPlayTypeI
                                    + mabrd.wRollingAPlayTypeS
                                    + mabrd.wRollingBPlayTypeS
                                    + mabrd.wRollingAPlayTypeCI
                                    + mabrd.wRollingBPlayTypeCI
                                    + mabrd.wRollingAPlayTypeMI
                                    + mabrd.wRollingBPlayTypeMI) AS wCurrTtlRolling_M ,
                                SUM(CASE WHEN mabrd.wCurrCode = 'CNY'
                                         THEN ( mabrd.wRollingAPlayHKD
                                                + mabrd.wRollingBPlayHKD
                                                + mabrd.wForeignTranHKD )
                                         ELSE 0
                                    END) AS wCurrTtlRolling_CNY ,
                                SUM(CASE WHEN mc.wLocationGrp != 'mac01'
                                         THEN ( mabrd.wRollingAPlayHKD
                                                + mabrd.wRollingBPlayHKD
                                                + mabrd.wForeignTranHKD )
                                         ELSE 0
                                    END) AS wCurrTtlRolling_NonMac ,
                                SUM(mabrd.wForeignTranHKD) AS wCurrForeign ,
                                SUM(mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD) AS wCurrTtlRollingTel
                        FROM    dbo.mAgentBalRollingDay mabrd
                                INNER JOIN #sUpAgentList sal ON sal.wAgentCodeIn = mabrd.wAgentCodeIn
                                INNER JOIN dbo.mCompany mc ON mc.wCompNo = mabrd.wCompNo
                        WHERE   mabrd.wYearMth = @sCurrMth
                        GROUP BY sal.wUpLvlAgentCodeIn ,
                                mabrd.wYearMth;

		-- 上1月, 上2月, 上3月
                INSERT  INTO #sLastBal
                        ( wAgentCodeIn ,
                          wTtlRolling_last ,
                          wTtlRolling_last2 ,
                          wTtlRolling_last3 ,
                          wTtlWinLoss_last ,
                          wTtlWinLoss_last2 ,
                          wTtlWinLoss_last3
                        )
                        SELECT  sal.wUpLvlAgentCodeIn ,
                                SUM(CASE WHEN mabrd.wYearMth = @sLastMth
                                         THEN ( mabrd.wRollingAPlayHKD
                                                + mabrd.wRollingBPlayHKD
                                                + mabrd.wForeignTranHKD )
                                         ELSE 0
                                    END) AS wTtlRolling_last ,
                                SUM(CASE WHEN mabrd.wYearMth = @sLast2Mth
                                         THEN ( mabrd.wRollingAPlayHKD
                                                + mabrd.wRollingBPlayHKD
                                                + mabrd.wForeignTranHKD )
                                         ELSE 0
                                    END) AS wTtlRolling_last2 ,
                                SUM(CASE WHEN mabrd.wYearMth = @sLast3Mth
                                         THEN ( mabrd.wRollingAPlayHKD
                                                + mabrd.wRollingBPlayHKD
                                                + mabrd.wForeignTranHKD )
                                         ELSE 0
                                    END) AS wTtlRolling_last3 ,
                                SUM(CASE WHEN mabrd.wYearMth = @sLastMth
                                         THEN ( mabrd.wWinLossAPlayHKD
                                                + mabrd.wWinLossBPlayHKD
                                                + mabrd.wWinLossForeignHKD )
                                         ELSE 0
                                    END) AS wTtlWinLoss_last ,
                                SUM(CASE WHEN mabrd.wYearMth = @sLast2Mth
                                         THEN ( mabrd.wWinLossAPlayHKD
                                                + mabrd.wWinLossBPlayHKD
                                                + mabrd.wWinLossForeignHKD )
                                         ELSE 0
                                    END) AS wTtlWinLoss_last2 ,
                                SUM(CASE WHEN mabrd.wYearMth = @sLast3Mth
                                         THEN ( mabrd.wWinLossAPlayHKD
                                                + mabrd.wWinLossBPlayHKD
                                                + mabrd.wWinLossForeignHKD )
                                         ELSE 0
                                    END) AS wTtlWinLoss_last3
                        FROM    dbo.mAgentBalRollingDay mabrd
                                INNER JOIN #sUpAgentList sal ON sal.wAgentCodeIn = mabrd.wAgentCodeIn
                        WHERE   mabrd.wYearMth IN ( @sLastMth, @sLast2Mth,
                                                    @sLast3Mth )
                        GROUP BY sal.wUpLvlAgentCodeIn


	
		-- 最高本金
		;
                WITH    cteRollSum
                          AS ( SELECT   sal.wUpLvlAgentCodeIn AS wAgentCodeIn ,
                                        ertd.wTranNo ,
                                        SUM(ertd.wRollingHKD) AS wRolling
                               FROM     dbo.eRollTranDtl ertd
                                        INNER JOIN #sUpAgentList sal ON sal.wAgentCodeIn = ertd.wAgentCodeIn
                               WHERE    ertd.wSetType = 'KEY'
                                        AND ertd.wRollDateTime <= @sCurDateTime
                               GROUP BY sal.wUpLvlAgentCodeIn ,
                                        ertd.wTranNo
                             )
                    INSERT  INTO #sHighRollKeyAmt
                            ( wAgentCodeIn ,
                              wRolling
                            )
                            SELECT  cr.wAgentCodeIn ,
                                    MAX(cr.wRolling) AS wRolling
                            FROM    cteRollSum cr
                            GROUP BY cr.wAgentCodeIn

		-- 批額資料
		;
                WITH    cteAllCreditTran
                          AS ( SELECT   RowID ,
                                        wAgentCodeIn ,
                                        wCurDateTime ,
                                        wCreditAmt ,
                                        wCapitalAmt ,
                                        wForeignCapitalAmt ,
                                        wMthInterestAmt ,
                                        wMasterCasinoCreditAmt ,
                                        wCurrCode ,
                                        wStatus
                               FROM     dbo.eCreditTran AS ect WITH ( NOLOCK )
                               WHERE    ect.wCurDateTime <= @sCurDateTime
                        --        UNION ALL
                        --        SELECT   RowID ,
                        --                 wAgentCodeIn ,
                        --                 wCurDateTime ,
                        --                 wCreditAmt ,
                        --                 wCapitalAmt ,
                        --                 wForeignCapitalAmt ,
                        --                 wMthInterestAmt ,
                        --                 wMasterCasinoCreditAmt ,
                        --                 wCurrCode ,
                        --                 wStatus
                        --        FROM     arch.vwCreditTran AS vct WITH ( NOLOCK )
                        --        WHERE    vct.wCurDateTime <= @sCurDateTime
                             )
                    INSERT  INTO #sAgentCredit
                            ( wAgentCodeIn ,
                              wCurDate ,
                              wCreditAmt ,
                              wCapitalAmt ,
                              wForeignCapitalAmt ,
                              wMthInterestAmt ,
                              wMasterCasinoCreditAmt
                            )
                            SELECT  sal.wUpLvlAgentCodeIn ,
                                    MAX(ect.wCurDateTime) AS wCurDate ,
                                    SUM(ect.wCreditAmt * sfr.wFxRate) AS wCreditAmt ,
                                    SUM(ect.wCapitalAmt * sfr.wFxRate) AS wCapitalAmt ,
                                    SUM(ect.wForeignCapitalAmt * sfr.wFxRate) AS wForeignCapitalAmt ,
                                    SUM(ect.wMthInterestAmt * sfr.wFxRate) AS wMthInterestAmt ,
                                    SUM(ect.wMasterCasinoCreditAmt
                                        * sfr.wFxRate) AS wMasterCasinoCreditAmt
                            FROM    cteAllCreditTran ect
                                    INNER JOIN #sUpAgentList sal ON sal.wAgentCodeIn = ect.wAgentCodeIn
                                    INNER JOIN #sFxRateLst sfr ON sfr.wCurrCode = ect.wCurrCode
                            WHERE   ect.wStatus = 'O'
                            GROUP BY sal.wUpLvlAgentCodeIn;

		-- 拎唱M數
                INSERT  INTO #sAgentSummyCredit
                        ( wAgentCodeIn ,
                          wTTLOutstanding_M ,
                          wTTLOutstanding_F ,
                          wTTLOutstanding_Y ,
                          wTTLOutstanding_M_OD ,
                          wTTLOutstanding_F_OD ,
                          wTTLOutstanding_Y_OD ,
                          wTTLFreezeAmt
                        )
                        SELECT  mac.wAgentCodeIn ,
                                SUM(mac.wRealOutstanding_CAP
                                    + mac.wRealOutstanding_IOU
                                    + mac.wRealOutstanding_CIO
                                    + mac.wOutstanding_CH) AS wTTLOutstanding_M , -- 已簽M
                                SUM(mac.wRealOutstanding_F) AS wTTLOutstanding_F , -- 已簽海外
                                SUM(mac.wRealOutstanding_Y) AS wTTLOutstanding_Y , -- 已簽營運	
                                SUM(mac.wRealOutstanding_CAP_OD
                                    + mac.wRealOutstanding_MTH_OD
                                    + mac.wRealOutstanding_MASTER_OD
                                    + mac.wRealOutstanding_CREDIT_OD
                                    + mac.wRealOutstanding_IOU_OD
                                    + mac.wRealOutstanding_CIO_OD
                                    + mac.wOutstanding_CH_OD) AS wTTLOutstanding_M_OD , -- 過期M
                                SUM(mac.wRealOutstanding_F_OD) AS wTTLOutstanding_F_OD , -- 過期海外
                                SUM(mac.wRealOutstanding_Y_OD) AS wTTLOutstanding_Y_OD , -- 過期營運
                                SUM(mac.wTTLFreezeAmt) AS wTTLFreezeAmt -- 凍M
                        FROM    dbo.mAgentCredit mac
                                INNER JOIN #sAgentList sal ON sal.wAgentCodeIn = mac.wAgentCodeIn
                        WHERE   mac.wType = 'DATE'
                                AND mac.wDate = CAST(@sCurDateTime AS DATE)
                        GROUP BY mac.wAgentCodeIn;

		-- 戶口存卡, 凍結存卡
                INSERT  INTO #sAgentStore
                        ( wAgentCodeIn ,
                          wStoreCashChip ,
                          wHoldChipAmt
                        )
                        SELECT  mab.wAgentCodeIn ,
                                SUM(mab.wStoreCashChip * sfrl.wFxRate) AS wStoreCashChip ,
                                SUM(mab.wHoldChipAmt * sfrl.wFxRate) AS wHoldChipAmt
                        FROM    dbo.mAgentBal mab
                                INNER JOIN #sAgentList sal ON sal.wAgentCodeIn = mab.wAgentCodeIn
                                INNER JOIN #sFxRateLst sfrl ON sfrl.wCurrCode = mab.wCurrCode
                        WHERE   @sIsCurrent = 'Y'
                        GROUP BY mab.wAgentCodeIn;



		-- 總利息 Start
                DECLARE @sExcludeLineGrp AS TABLE
                    (
                      wLineGrp NVARCHAR(10) PRIMARY KEY
                    );
    
                INSERT  INTO @sExcludeLineGrp
                        ( wLineGrp
                        )
                        SELECT  clg.wLineGrp
                        FROM    dbo.mCompanyLineGrp clg
                        WHERE   ( clg.wLineGrp != ''
                                  AND clg.wExpireYearMth = ''
                                  AND clg.wHaveCounter IN ( 1, -2 )
                                )
                        GROUP BY clg.wLineGrp;

		-- 要包括: Q線16年7月份開始的M單, R線除銀2場館的M單
                DELETE  FROM @sExcludeLineGrp
                WHERE   wLineGrp IN ( 'Q', 'R' );	

		-- P當外線
                IF ( SELECT COUNT(*)
                     FROM   @sExcludeLineGrp
                     WHERE  wLineGrp = 'P'
                   ) = 0
                    BEGIN
                        INSERT  INTO @sExcludeLineGrp
                                ( wLineGrp )
                                SELECT  'P';	
                    END;

                INSERT  INTO #sAgentFilter
                        ( wAgentCodeIn ,
                          wAgentLevel ,
                          wIsShareGrp ,
                          wType ,
                          wStatus
                        )
                        SELECT  a.wAgentCodeIn ,
                                a.wAgentLevel ,
                                a.wIsShareGrp ,
                                a.wType ,
                                a.wStatus
                        FROM    dbo.mAgent a
                                LEFT JOIN @sExcludeLineGrp filLineGrp ON a.wLineGrp = filLineGrp.wLineGrp
                        WHERE   a.wAgentLevel != 1
                                AND ( ISNULL(a.wIsDirectCreditAcc, 'N') = 'Y' )
                                AND filLineGrp.wLineGrp IS NULL;
                    WITH    cteDirectAgent
                              AS ( SELECT   wAgentCodeIn = a.wAgentCodeIn ,
                                            a.wAgentLevel
                                   FROM     dbo.mAgent a
                                            INNER JOIN #sAgentFilter fil ON a.wAgentCodeIn = fil.wAgentCodeIn
                                   WHERE    ISNULL(a.wIsShareGrp, 'N') != 'Y'
                                            AND a.wAgentLevel > 2
                                            AND a.wType = 'AGENT'
                                            AND a.wStatus = 'A'
                                 ),
                            cteDirectCreditLevel
                              AS ( SELECT   al.wAgentCodeIn ,
                                            wDirectCreditAgentLevel = MAX(dc.wAgentLevel)
                                   FROM     dbo.mAgentLevel al
                                            INNER JOIN cteDirectAgent dc ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
                                   WHERE    al.wEffectYearMth <= @sCurYearMth
                                            AND ( ISNULL(al.wExpireYearMth, '') >= @sCurYearMth
                                                  OR ISNULL(al.wExpireYearMth,
                                                            '') = ''
                                                )
                                   GROUP BY al.wAgentCodeIn
                                 )
                    INSERT  INTO #sAgentGrouping
                            ( wAgentCodeIn ,
                              wLvlAgentCodeIn
                            )
                            SELECT  dcal.wAgentCodeIn ,
                                    wLvlDirectCreditAgentCodeIn = al.wLvlAgentCodeIn
                            FROM    cteDirectCreditLevel dcal
                                    INNER JOIN dbo.mAgentLevel al ON al.wAgentCodeIn = dcal.wAgentCodeIn
                                                              AND al.wAgentLevel = dcal.wDirectCreditAgentLevel
                            WHERE   al.wExpireYearMth = ''
                            GROUP BY dcal.wAgentCodeIn ,
                                    al.wLvlAgentCodeIn;
                    WITH    cteAgentGrouping
                              AS (    --此處過濾重複的股東單號	
                                   SELECT DISTINCT
                                            fil.wAgentCodeIn ,
                                            fil.wLvlAgentCodeIn
                                   FROM     #sAgentGrouping AS fil
                                 ),
                            cteAllIOUPenalty
                              AS ( SELECT   wCurPenalty ,
                                            wTotSettleAmt ,
                                            wCurPenaltyHKD ,
                                            wTotSettleAmtHKD ,
                                            wAgentCodeIn ,
                                            wActionType ,
                                            wDisable_Current ,
                                            wDisable_Permanent ,
                                            wStatus
                                   FROM     dbo.eIOUPenalty AS eip WITH ( NOLOCK )
                                --    UNION ALL
                                --    SELECT   wCurPenalty ,
                                --             wTotSettleAmt ,
                                --             wCurPenaltyHKD ,
                                --             wTotSettleAmtHKD ,
                                --             wAgentCodeIn ,
                                --             wActionType ,
                                --             wDisable_Current ,
                                --             wDisable_Permanent ,
                                --             wStatus
                                --    FROM     arch.vwIOUPenalty AS vip WITH ( NOLOCK )
                                 ),
                            cteIOUPenaltyALL
                              AS ( SELECT   wAgentCodeIn = fil.wLvlAgentCodeIn ,
                                            wIOUPenalty = SUM(ISNULL(ip.wCurPenalty,
                                                              0)
                                                              - ISNULL(ip.wTotSettleAmt,
                                                              0)) ,
                                            wIOUPenaltyHKD = SUM(ISNULL(ip.wCurPenaltyHKD,
                                                              0)
                                                              - ISNULL(ip.wTotSettleAmtHKD,
                                                              0))
                                   FROM     cteAllIOUPenalty ip
                                            INNER JOIN cteAgentGrouping fil ON ip.wAgentCodeIn = fil.wAgentCodeIn
                                   WHERE    ip.wActionType = ''
                                            AND ip.wDisable_Current != 1
                                            AND ip.wDisable_Permanent != 1
                                            AND ip.wStatus = 'O'
                                   GROUP BY fil.wLvlAgentCodeIn
                                 )
                    INSERT  INTO #sAgentPenalty
                            ( wAgentCodeIn ,
                              wIOUPenalty ,
                              wIOUPenaltyHKD
                            )
                            SELECT  cteIOUPenaltyALL.wAgentCodeIn ,
                                    wIOUPenalty = SUM(cteIOUPenaltyALL.wIOUPenalty) ,
                                    wIOUPenaltyHKD = SUM(cteIOUPenaltyALL.wIOUPenaltyHKD)
                            FROM    cteIOUPenaltyALL
                            WHERE   @sIsCurrent = 'Y'
                            GROUP BY cteIOUPenaltyALL.wAgentCodeIn
		-- End

		-- 現碼回M
		;
                WITH    cteAllIOUTran
                          AS ( SELECT   RowID ,
                                        wAgentCodeIn ,
                                        wRefNo ,
                                        wCreditDay ,
                                        wCheckOutDateTime ,
                                        wCurDateTime ,
                                        wTranType ,
                                        wAmount ,
                                        wRateType ,
                                        wFxRate ,
                                        wPenaltyRtnAmount ,
                                        wCurrCode ,
                                        wReturnType
                               FROM     dbo.eIOUTran AS eit
                               WHERE    eit.wCurDateTime <= @sCurDateTime
                               UNION ALL
                               SELECT   RowID ,
                                        wAgentCodeIn ,
                                        wRefNo ,
                                        wCreditDay ,
                                        wCheckOutDateTime ,
                                        wCurDateTime ,
                                        wTranType ,
                                        wAmount ,
                                        wRateType ,
                                        wFxRate ,
                                        wPenaltyRtnAmount ,
                                        wCurrCode ,
                                        wReturnType
                               FROM     arch.vwIOUTran AS vit
                               WHERE    vit.wCurDateTime <= @sCurDateTime
                             ),
                        cteAllSpecialIOUTran
                          AS ( SELECT   RowID ,
                                        wAgentCodeIn ,
                                        wRefNo ,
                                        wCreditDay ,
                                        wCheckOutDateTime ,
                                        wCurDateTime ,
                                        wTranType ,
                                        wAmount ,
                                        wRateType ,
                                        wFxRate ,
                                        wPenaltyRtnAmount ,
                                        wSettleCurrCode ,
                                        wReturnType
                               FROM     dbo.eSpecialIOUTran AS esit
                               WHERE    esit.wCurDateTime = @sCurDateTime
                               UNION ALL
                               SELECT   RowID ,
                                        wAgentCodeIn ,
                                        wRefNo ,
                                        wCreditDay ,
                                        wCheckOutDateTime ,
                                        wCurDateTime ,
                                        wTranType ,
                                        wAmount ,
                                        wRateType ,
                                        wFxRate ,
                                        wPenaltyRtnAmount ,
                                        wSettleCurrCode ,
                                        wReturnType
                               FROM     arch.vwSpecialIOUTran AS vsit
                               WHERE    dbo.fnGetUseArch(@sCurDateTime) = 'Y'
                                        AND vsit.wCurDateTime = @sCurDateTime
                             ),
                        cteCurrRate
                          AS ( SELECT   wCurr AS wCurrCode ,
                                        wToCurr AS wToCurrCode ,
                                        wFxRate ,
                                        'D' AS wRateType
                               FROM     dbo.fnGetCurrListByDate('', 'HKD',
                                                              @sCurDateTime)
                             ),
                        cteIOUDueDateList
                          AS ( SELECT 
				DISTINCT            sal.wUpLvlAgentCodeIn AS wAgentCodeIn ,
                                        iou.wRefNo ,
                                        DATEADD(DAY, iou.wCreditDay,
                                                iou.wCurDateTime) AS wDueDate
                               FROM     cteAllIOUTran iou
                                        INNER JOIN #sUpAgentList sal ON sal.wAgentCodeIn = iou.wAgentCodeIn
                               WHERE    RIGHT(iou.wTranType, 1) = 'O'
                             ),
                        cteSpecialIOUDueDateList
                          AS ( SELECT 
				DISTINCT            sal.wUpLvlAgentCodeIn AS wAgentCodeIn ,
                                        iou.wRefNo ,
                                        DATEADD(DAY, iou.wCreditDay,
                                                ISNULL(iou.wCheckOutDateTime,
                                                       iou.wCurDateTime)) AS wDueDate
                               FROM     cteAllSpecialIOUTran iou
                                        INNER JOIN #sUpAgentList sal ON sal.wAgentCodeIn = iou.wAgentCodeIn
                               WHERE    RIGHT(iou.wTranType, 1) = 'O'
                             ),
                        cteIOU
                          AS ( SELECT   iou.wAgentCodeIn ,
                                        SUM(iou.wAmount
                                            * CASE WHEN iou.wRateType = 'D'
                                                   THEN ISNULL(cr.wFxRate, 1)
                                                   ELSE iou.wFxRate
                                              END) AS wAmountHKD ,
                                        SUM(ISNULL(iou.wPenaltyRtnAmount, 0)
                                            * CASE WHEN iou.wRateType = 'D'
                                                   THEN ISNULL(cr.wFxRate, 1)
                                                   ELSE iou.wFxRate
                                              END) AS wPenaltyHKD
                               FROM     cteAllIOUTran iou
                                        INNER JOIN cteIOUDueDateList cid ON cid.wRefNo = iou.wRefNo
                                        LEFT JOIN cteCurrRate cr ON iou.wCurrCode = cr.wCurrCode
                               WHERE    RIGHT(iou.wTranType, 1) = 'R'
                                        AND iou.wReturnType = 'C'
                               GROUP BY iou.wAgentCodeIn
                               UNION ALL
                               SELECT   iou.wAgentCodeIn ,
                                        SUM(iou.wAmount
                                            * CASE WHEN iou.wRateType = 'D'
                                                   THEN ISNULL(cr.wFxRate, 1)
                                                   ELSE iou.wFxRate
                                              END) AS wAmountHKD ,
                                        SUM(ISNULL(iou.wPenaltyRtnAmount, 0)
                                            * CASE WHEN iou.wRateType = 'D'
                                                   THEN ISNULL(cr.wFxRate, 1)
                                                   ELSE iou.wFxRate
                                              END) AS wPenaltyHKD
                               FROM     cteAllSpecialIOUTran iou
                                        INNER JOIN cteSpecialIOUDueDateList cid ON cid.wRefNo = iou.wRefNo
                                        LEFT JOIN cteCurrRate cr ON iou.wSettleCurrCode = cr.wCurrCode
                               WHERE    RIGHT(iou.wTranType, 1) = 'R'
                                        AND iou.wReturnType = 'C'
                                        AND iou.wTranType NOT IN ( 'CWR',
                                                              'TSR' )
                               GROUP BY iou.wAgentCodeIn
                             )
                    INSERT  INTO #sIOUPaidAmt
                            ( wAgentCodeIn ,
                              wAmountHKD ,
                              wPenaltyHKD ,
                              wPaidAmt
                            )
                            SELECT  c.wAgentCodeIn ,
                                    SUM(c.wAmountHKD) AS wAmountHKD ,
                                    SUM(c.wPenaltyHKD) AS wPenaltyHKD ,
                                    SUM(c.wAmountHKD) + SUM(c.wPenaltyHKD) AS wPaidAmt
                            FROM    cteIOU c
                            GROUP BY c.wAgentCodeIn;


		-- OP Rolling 
                INSERT  INTO #sAgentOP
                        ( wAgentCodeIn ,
                          wRolling_OP ,
                          wWinLoss_OP
                        )
                        SELECT  sal.wUpLvlAgentCodeIn ,
                                SUM(eotds.wRolling * eotds.wMutiplyPercentage
                                    / 100 * sfrl.wFxRate) AS wRolling_OP ,
                                SUM(eotds.wWinLoss * eotds.wMutiplyPercentage
                                    / 100 * sfrl.wFxRate) AS wWinLoss_OP
                        FROM    opt.eOPTranDtlSection eotds
                                INNER JOIN #sUpAgentList sal ON sal.wAgentCodeIn = eotds.wAgentCodeIn
                                INNER JOIN #sFxRateLst sfrl ON eotds.wSettleCurrCode = sfrl.wCurrCode
                                INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = eotds.wPeriodCodeIn
                        WHERE   msp.wYear + msp.wMonth = @sCurrMth
                                AND eotds.wStatusOperate NOT IN ( '4', '9' )
                        GROUP BY sal.wUpLvlAgentCodeIn;

                INSERT  INTO #sAgentContact
                        ( wAgentCodeIn ,
                          wContactDate
                        )
                        SELECT  ac.wAgentCodeIn ,
                                MAX(ac.wContactDateTime)
                        FROM    dbo.eAgentContact ac
                                INNER JOIN #sAgentList sal ON sal.wAgentCodeIn = ac.wAgentCodeIn
                        WHERE   ac.wStatus = 'A'
                        GROUP BY ac.wAgentCodeIn;

		-- Get Agent Label
		-- Credit Label
		--INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )		
		--EXEC [spq].[GetAgentCreditLabel] ''

		---- MD Label
		--INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )		
		--EXEC [spq].[GetAgentMDLabel] ''

                INSERT  INTO #sAgentLabel
                        ( wAgentCodeIn ,
                          wLabel ,
                          wSeq ,
                          wTextColor ,
                          wBGColor ,
                          wTitle
                        )
                        SELECT  mald.wAgentCodeIn ,
                                mald.wLabel ,
                                mald.wSeq ,
                                mald.wTextColor ,
                                mald.wBGColor ,
                                mald.wTitle
                        FROM    dbo.mAgentLabel_TryRun mald
                                INNER JOIN #sAgentList sal ON sal.wAgentCodeIn = mald.wAgentCodeIn;

                INSERT  INTO #sReasonLabelLst
                        ( wAgentCodeIn ,
                          wLabel ,
                          wLevel
                        )
                        SELECT  sa.wAgentCodeIn ,
                                STUFF(( SELECT 
					DISTINCT               CAST(ROW_NUMBER() OVER ( ORDER BY sl.wAgentCodeIn, sl2.wSeq ) AS VARCHAR(3))
                                                + '. ' + sl.wTitle + ';'
                                        FROM    #sAgentLabel sl
                                                INNER JOIN #sAgentList sal ON sal.wAgentCodeIn = sl.wAgentCodeIn
                                                INNER JOIN #ShowLabel sl2 ON sl2.wLabelCode = sl.wLabel
                                        WHERE   sa.wAgentCodeIn = sl.wAgentCodeIn
                                      FOR
                                        XML PATH('')
                                      ), 1, 0, '') AS wLabel ,
                                SUM(CASE WHEN l.wLevel = 'H' THEN 1
                                         ELSE 0
                                    END) AS wLevel
                        FROM    #sAgentLabel sa
                                INNER JOIN #ShowLabel l ON l.wLabelCode = sa.wLabel
                        GROUP BY sa.wAgentCodeIn;

                UPDATE  srll
                SET     srll.wLabel = REPLACE(LEFT(srll.wLabel,
                                                   LEN(srll.wLabel) - 1), ';',
                                              CHAR(10))
                FROM    #sReasonLabelLst srll;

		-- Get Photo
                DECLARE @sDbName AS VARCHAR(100) ,
                    @sSql AS NVARCHAR(MAX);

                SELECT  @sDbName = DB_NAME();
    
                SET @sSql = '
				DECLARE @wSizeType CHAR(1) = ''' + ISNULL(@pSizeType, 'O') + ''',
				        @RowSort  INT = 1 , 
						@wCategory VARCHAR(20) =  ''AGENT'',
						@wType  VARCHAR(20) =  ''PHOTO'',
						@wStatus CHAR(1) = ''A'',
						@empty  CHAR(1) = '''';
				;WITH cteDocLst AS (
			SELECT 
				ROW_NUMBER()  OVER (Partition By ed.wRefRID ORDER BY ed.wUpdDt desc) AS RowSort, 
				ed.RowID, 
				ed.wRefRID
			FROM ' + @sDbName + '_Doc.dbo.eDocument ed
			inner join #sAgentList sal
				ON sal.wAgentCodeIn = ed.wRefRID
			WHERE 
			ed.wCategory = @wCategory
			AND ed.wType = @wType
			AND ed.wStatus = @wStatus
			AND (@wSizeType = ed.wSizeType OR  ed.wGuid is null OR ed.wGuid = @empty)
			)
			SELECT 
				ed.wRefRID,
				ed.wFileData,
				ed.wGuid,
				ed.wSizeType 
			FROM cteDocLst t
			INNER JOIN ' + @sDbName + '_Doc.dbo.eDocument ed
				ON ed.RowID = t.RowID
			WHERE 
				t.RowSort = @RowSort';

                INSERT  INTO #sAgentPhotoLst
                        ( wAgentCodeIn, wFileData, wGuid, wSizeType )
                        EXECUTE ( @sSql
                               ); 
		--END
            END;
            WITH    cteData
                      AS ( SELECT   sact.wContactDate , -- 上次聯絡			
                                    CASE WHEN ISNULL(srll.wLevel, -1) = -1
                                         THEN 'N'
                                         ELSE CASE WHEN srll.wLevel > 0
                                                   THEN 'H'
                                                   ELSE 'L'
                                              END
                                    END AS wReason ,	-- 原因
                                    ISNULL(srll.wLabel, '') AS wReasonStr , -- 原因
                                    sal.wAgentCodeIn , -- 戶口號碼
                                    sal.wAgentCode_Display ,
                                    sal.wAgentCode_Old ,
                                    sal.wUplvlAgentCodeIn ,
                                    sal.wCName , -- 戶口姓名,
                                    sal.wNickName ,
                                    sal.wAgentType , -- 戶口類型
                                    mc.wCName + ISNULL(mcp.wCName
                                                       + mcp.wCSuffix, '')
                                    + ISNULL(mcc.wCName + mcc.wCSuffix, '')
                                    + ISNULL(mcy.wCName + mcy.wCSuffix, '')
                                    + ISNULL(mcs.wCName + mcs.wCSuffix, '') AS wPlace , -- 地區省份
                                    sal.wLang1 , -- 語言
                                    sal.wSex , -- 性別
                                    ISNULL(saiop.wInOutPeriod, 0) AS wInOutPeriod , -- 週期
                                    sal.wCreateDate , -- 開戶日期
                                    sal.wBirthDate , -- 出生日期
                                    sal.wAge , -- 年鹷
                                    ISNULL(scb.wCurrTtlRolling, 0) AS wCurrTtlRolling , -- 轉碼 (本月)
                                    ISNULL(slb.wTtlRolling_last, 0) AS wTtlRolling_last , -- 轉碼 (上1月)
                                    ISNULL(slb.wTtlRolling_last2, 0) AS wTtlRolling_last2 , -- 轉碼 (上2月)
                                    ISNULL(slb.wTtlRolling_last3, 0) AS wTtlRolling_last3 , -- 轉碼 (上3月)
                                    CASE WHEN ISNULL(sac.wCreditAmt, 0) <> 0
                                         THEN ISNULL(scb.wCurrTtlRolling, 0)
                                              / sac.wCreditAmt
                                         ELSE 0
                                    END AS wCreditRollingRatio , -- 批額轉碼倍數 (本月)
                                    ISNULL(scb.wCurrTtlRolling_C, 0) AS wCurrTtlRolling_C , -- 現金轉碼 (本月)
                                    ISNULL(scb.wCurrTtlRolling_M, 0) AS wCurrTtlRolling_M , -- M轉碼 (本月)
                                    ISNULL(scb.wCurrTtlRolling_CNY, 0) AS wCurrTtlRolling_CNY , -- 人民幣轉碼 (本月)
                                    ISNULL(sao.wRolling_OP, 0) AS wRolling_OP , -- 營運轉碼 (本月)
                                    ISNULL(scb.wCurrTtlRolling_NonMac, 0) AS wCurrTtlRolling_NonMac , -- 海外廳轉碼 (本月)
                                    ISNULL(scb.wCurrForeign, 0) AS wCurrForeign , -- 海外點轉碼 (本月)
                                    ISNULL(scb.wCurrTtlRollingTel, 0) AS wCurrTtlRollingTel , -- SCM轉碼 (本月), 好E投轉碼 (本月)
                                    ISNULL(scb.wCurrTtlWinLoss, 0) AS wCurrTtlWinLoss , -- 上下數 (本月)
                                    ISNULL(slb.wTtlWinLoss_last, 0) AS wTtlWinLoss_last , -- 上下數 (上1月)
                                    ISNULL(slb.wTtlWinLoss_last2, 0) AS wTtlWinLoss_last2 , -- 上下數 (上2月)
                                    ISNULL(slb.wTtlWinLoss_last3, 0) AS wTtlWinLoss_last3 , -- 上下數 (上3月)
                                    ISNULL(shrka.wRolling, 0) AS wHighRollingKey , -- 最高本金
                                    ISNULL(sac.wCreditAmt, 0) AS wCreditAmt , -- 批額
                                    ISNULL(sac.wCapitalAmt, 0) AS wCapitalAmt , -- 澳門股本
                                    ISNULL(sac.wForeignCapitalAmt, 0) AS wForeignCapitalAmt , -- 海外股本
                                    ISNULL(sac.wMthInterestAmt, 0) AS wMthInterestAmt , -- 月息
                                    ISNULL(sac.wMasterCasinoCreditAmt, 0) AS wMasterCasinoCreditAmt , -- 娛樂場額
                                    sac.wCurDate AS wCreditDate , -- 批額日期
                                    ( ISNULL(sasc.wTTLOutstanding_M, 0)
                                      + ISNULL(sasc.wTTLOutstanding_F, 0)
                                      + ISNULL(sasc.wTTLOutstanding_Y, 0) ) AS wTTLOutstanding , -- 己簽額
                                    ISNULL(sasc.wTTLOutstanding_M, 0) AS wTTLOutstanding_M , -- 已簽M
                                    ISNULL(sasc.wTTLOutstanding_F, 0) AS wTTLOutstanding_F , -- 已簽海外
                                    ISNULL(sasc.wTTLOutstanding_Y, 0) AS wTTLOutstanding_Y , -- 已簽營運
                                    ISNULL(sas.wStoreCashChip, 0) AS wStoreCashChip , -- 戶口存卡
                                    ISNULL(sas.wHoldChipAmt, 0) AS wHoldChipAmt , -- 凍結存卡
                                    ISNULL(sipa.wPaidAmt, 0) AS wPaidAmt , -- 現金回M
                                    ( ISNULL(sasc.wTTLOutstanding_M_OD, 0)
                                      + ISNULL(sasc.wTTLOutstanding_F_OD, 0)
                                      + ISNULL(sasc.wTTLOutstanding_Y_OD, 0) ) AS wTTLOutstanding_OD , -- 總過期
                                    ISNULL(sasc.wTTLOutstanding_M_OD, 0) AS wTTLOutstanding_M_OD , -- 過期M
                                    ISNULL(sasc.wTTLOutstanding_F_OD, 0) AS wTTLOutstanding_F_OD , -- 過期海外
                                    ISNULL(sasc.wTTLOutstanding_Y_OD, 0) AS wTTLOutstanding_Y_OD , -- 過期營運
                                    ISNULL(sasc.wTTLFreezeAmt, 0) AS wTTLFreezeAmt , -- 凍M
                                    ISNULL(sap.wIOUPenaltyHKD, 0) AS wIOUPenalty , -- 總利息,
                                    sal.wMDAgentCodeIn ,
                                    sal.wMDBossCName ,
                                    sal.wMDBossNickName ,
                                    sapl.wFileData AS wPhoto,
							 sapl.wGuid AS wPhotoGuid,
							 sapl.wSizeType AS wPhotoSizeType
                           FROM     #sAgentList sal
                                    LEFT JOIN dbo.mCountry mc ON mc.wCountryCode = sal.wNationality
                                    LEFT JOIN dbo.mCountryDtl mcp ON mcp.wCountryDtlCode = sal.wProvinceCode
                                    LEFT JOIN dbo.mCountryDtl mcc ON mcc.wCountryDtlCode = sal.wCityCode
                                    LEFT JOIN dbo.mCountryDtl mcy ON mcy.wCountryDtlCode = sal.wCountyCode
                                    LEFT JOIN dbo.mCountryDtl mcs ON mcs.wCountryDtlCode = sal.wCountyCode
                                    LEFT JOIN #sAgentInOutPeriod saiop ON saiop.wAgentCodeIn = sal.wAgentCodeIn
                                    LEFT JOIN #sCurrBal scb ON scb.wAgentCodeIn = sal.wAgentCodeIn
                                    LEFT JOIN #sLastBal slb ON slb.wAgentCodeIn = sal.wAgentCodeIn
                                    LEFT JOIN #sHighRollKeyAmt shrka ON shrka.wAgentCodeIn = sal.wAgentCodeIn
                                    LEFT JOIN #sAgentCredit sac ON sac.wAgentCodeIn = sal.wAgentCodeIn
                                    LEFT JOIN #sAgentSummyCredit sasc ON sasc.wAgentCodeIn = sal.wAgentCodeIn
                                    LEFT JOIN #sAgentStore sas ON sas.wAgentCodeIn = sal.wAgentCodeIn
                                    LEFT JOIN #sIOUPaidAmt sipa ON sipa.wAgentCodeIn = sal.wAgentCodeIn
                                    LEFT JOIN #sAgentPenalty sap ON sap.wAgentCodeIn = sal.wAgentCodeIn
                                    LEFT JOIN #sAgentOP sao ON sao.wAgentCodeIn = sal.wAgentCodeIn
                                    LEFT JOIN #sAgentContact sact ON sact.wAgentCodeIn = sal.wAgentCodeIn
                                    LEFT JOIN #sReasonLabelLst srll ON srll.wAgentCodeIn = sal.wAgentCodeIn
                                    LEFT JOIN #sAgentPhotoLst sapl ON sapl.wAgentCodeIn = sal.wAgentCodeIn
                           WHERE    ( @cLastContactDate IS NULL
                                      OR ( sact.wContactDate > @cLastContactDate )
                                    )
                                    AND ( @cLastContactDateTo IS NULL
                                          OR ( sact.wContactDate <= @cLastContactDateTo )
                                        )
                                    AND ( @cPlace IS NULL
                                          OR ( ( mc.wCName + ISNULL(mcp.wCName
                                                              + mcp.wCSuffix,
                                                              '')
                                                 + ISNULL(mcc.wCName
                                                          + mcc.wCSuffix, '')
                                                 + ISNULL(mcy.wCName
                                                          + mcy.wCSuffix, '')
                                                 + ISNULL(mcs.wCName
                                                          + mcs.wCSuffix, '') ) LIKE N'%'
                                               + @cPlace + N'%'
                                               AND @cPlaceCon = 'EQUAL'
                                             )
                                        )
                                    AND ( @cCreditAmount IS NULL
                                          OR ( sac.wCreditAmt >= @cCreditAmount )
                                        )
                                    AND ( @cCreditAmountTo IS NULL
                                          OR ( sac.wCreditAmt <= @cCreditAmountTo )
                                        )
                         ),
                    cteCnt
                      AS ( SELECT   COUNT(cd.wAgentCodeIn) AS wCnt
                           FROM     cteData cd
                         )
            SELECT  *
            FROM    cteData cd ,
                    cteCnt cc
            ORDER BY  -- Sort More than one, First Sort = 1, Next Sort > 1   
                    CASE WHEN CHARINDEX('|wAgentCode_Display|', @pSort) = 1
                         THEN wAgentCode_Display
                    END ,
                    CASE WHEN CHARINDEX('|wAgentCode_Display_Desc|', @pSort) = 1
                         THEN wAgentCode_Display
                    END DESC ,
                    CASE WHEN CHARINDEX('|wContactDate|', @pSort) = 1
                         THEN wContactDate
                    END ,
                    CASE WHEN CHARINDEX('|wContactDate_Desc|', @pSort) = 1
                         THEN wContactDate
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCName|', @pSort) = 1 THEN wCName
                    END ,
                    CASE WHEN CHARINDEX('|wCName_Desc|', @pSort) = 1
                         THEN wCName
                    END DESC ,
                    CASE WHEN CHARINDEX('|wAgentType|', @pSort) = 1
                         THEN wAgentType
                    END ,
                    CASE WHEN CHARINDEX('|wAgentType_Desc|', @pSort) = 1
                         THEN wAgentType
                    END DESC ,
                    CASE WHEN CHARINDEX('|wPlace|', @pSort) = 1 THEN wPlace
                    END ,
                    CASE WHEN CHARINDEX('|wPlace_Desc|', @pSort) = 1
                         THEN wPlace
                    END DESC ,
                    CASE WHEN CHARINDEX('|wLang1|', @pSort) = 1 THEN wLang1
                    END ,
                    CASE WHEN CHARINDEX('|wLang1_Desc|', @pSort) = 1
                         THEN wLang1
                    END DESC ,
                    CASE WHEN CHARINDEX('|wSex|', @pSort) = 1 THEN wSex
                    END ,
                    CASE WHEN CHARINDEX('|wSex_Desc|', @pSort) = 1 THEN wSex
                    END DESC ,
                    CASE WHEN CHARINDEX('|wInOutPeriod|', @pSort) = 1
                         THEN wInOutPeriod
                    END ,
                    CASE WHEN CHARINDEX('|wInOutPeriod_Desc|', @pSort) = 1
                         THEN wInOutPeriod
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCreateDate|', @pSort) = 1
                         THEN wCreateDate
                    END ,
                    CASE WHEN CHARINDEX('|wCreateDate_Desc|', @pSort) = 1
                         THEN wCreateDate
                    END DESC ,
                    CASE WHEN CHARINDEX('|wBirthDate|', @pSort) = 1
                         THEN wBirthDate
                    END ,
                    CASE WHEN CHARINDEX('|wBirthDate_Desc|', @pSort) = 1
                         THEN wBirthDate
                    END DESC ,
                    CASE WHEN CHARINDEX('|wAge|', @pSort) = 1 THEN wAge
                    END ,
                    CASE WHEN CHARINDEX('|wAge_Desc|', @pSort) = 1 THEN wAge
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling|', @pSort) = 1
                         THEN wCurrTtlRolling
                    END ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling_Desc|', @pSort) = 1
                         THEN wCurrTtlRolling
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTtlRolling_last|', @pSort) = 1
                         THEN wTtlRolling_last
                    END ,
                    CASE WHEN CHARINDEX('|wTtlRolling_last_Desc|', @pSort) = 1
                         THEN wTtlRolling_last
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTtlRolling_last2|', @pSort) = 1
                         THEN wTtlRolling_last2
                    END ,
                    CASE WHEN CHARINDEX('|wTtlRolling_last2_Desc|', @pSort) = 1
                         THEN wTtlRolling_last2
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTtlRolling_last3|', @pSort) = 1
                         THEN wTtlRolling_last3
                    END ,
                    CASE WHEN CHARINDEX('|wTtlRolling_last3_Desc|', @pSort) = 1
                         THEN wTtlRolling_last3
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCreditRollingRatio|', @pSort) = 1
                         THEN wCreditRollingRatio
                    END ,
                    CASE WHEN CHARINDEX('|wCreditRollingRatio_Desc|', @pSort) = 1
                         THEN wCreditRollingRatio
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling_C|', @pSort) = 1
                         THEN wCurrTtlRolling_C
                    END ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling_C_Desc|', @pSort) = 1
                         THEN wCurrTtlRolling_C
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling_M|', @pSort) = 1
                         THEN wCurrTtlRolling_M
                    END ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling_M_Desc|', @pSort) = 1
                         THEN wCurrTtlRolling_M
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling_CNY|', @pSort) = 1
                         THEN wCurrTtlRolling_CNY
                    END ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling_CNY_Desc|', @pSort) = 1
                         THEN wCurrTtlRolling_CNY
                    END DESC ,
                    CASE WHEN CHARINDEX('|wRolling_OP|', @pSort) = 1
                         THEN wRolling_OP
                    END ,
                    CASE WHEN CHARINDEX('|wRolling_OP_Desc|', @pSort) = 1
                         THEN wRolling_OP
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling_NonMac|', @pSort) = 1
                         THEN wCurrTtlRolling_NonMac
                    END ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling_NonMac_Desc|',
                                        @pSort) = 1
                         THEN wCurrTtlRolling_NonMac
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrForeign|', @pSort) = 1
                         THEN wCurrForeign
                    END ,
                    CASE WHEN CHARINDEX('|wCurrForeign_Desc|', @pSort) = 1
                         THEN wCurrForeign
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrTtlRollingTel|', @pSort) = 1
                         THEN wCurrTtlRollingTel
                    END ,
                    CASE WHEN CHARINDEX('|wCurrTtlRollingTel_Desc|', @pSort) = 1
                         THEN wCurrTtlRollingTel
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrTtlWinLoss|', @pSort) = 1
                         THEN wCurrTtlWinLoss
                    END ,
                    CASE WHEN CHARINDEX('|wCurrTtlWinLoss_Desc|', @pSort) = 1
                         THEN wCurrTtlWinLoss
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTtlWinLoss_last|', @pSort) = 1
                         THEN wTtlWinLoss_last
                    END ,
                    CASE WHEN CHARINDEX('|wTtlWinLoss_last_Desc|', @pSort) = 1
                         THEN wTtlWinLoss_last
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTtlWinLoss_last2|', @pSort) = 1
                         THEN wTtlWinLoss_last2
                    END ,
                    CASE WHEN CHARINDEX('|wTtlWinLoss_last2_Desc|', @pSort) = 1
                         THEN wTtlWinLoss_last2
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTtlWinLoss_last3|', @pSort) = 1
                         THEN wTtlWinLoss_last3
                    END ,
                    CASE WHEN CHARINDEX('|wTtlWinLoss_last3_Desc|', @pSort) = 1
                         THEN wTtlWinLoss_last3
                    END DESC ,
                    CASE WHEN CHARINDEX('|wHighRollingKey|', @pSort) = 1
                         THEN wHighRollingKey
                    END ,
                    CASE WHEN CHARINDEX('|wHighRollingKey_Desc|', @pSort) = 1
                         THEN wHighRollingKey
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCreditAmt|', @pSort) = 1
                         THEN wCreditAmt
                    END ,
                    CASE WHEN CHARINDEX('|wCreditAmt_Desc|', @pSort) = 1
                         THEN wCreditAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCapitalAmt|', @pSort) = 1
                         THEN wCapitalAmt
                    END ,
                    CASE WHEN CHARINDEX('|wCapitalAmt_Desc|', @pSort) = 1
                         THEN wCapitalAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wForeignCapitalAmt|', @pSort) = 1
                         THEN wForeignCapitalAmt
                    END ,
                    CASE WHEN CHARINDEX('|wForeignCapitalAmt_Desc|', @pSort) = 1
                         THEN wForeignCapitalAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wMthInterestAmt|', @pSort) = 1
                         THEN wMthInterestAmt
                    END ,
                    CASE WHEN CHARINDEX('|wMthInterestAmt_Desc|', @pSort) = 1
                         THEN wMthInterestAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wMasterCasinoCreditAmt|', @pSort) = 1
                         THEN wMasterCasinoCreditAmt
                    END ,
                    CASE WHEN CHARINDEX('|wMasterCasinoCreditAmt_Desc|',
                                        @pSort) = 1
                         THEN wMasterCasinoCreditAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCreditDate|', @pSort) = 1
                         THEN wCreditDate
                    END ,
                    CASE WHEN CHARINDEX('|wCreditDate_Desc|', @pSort) = 1
                         THEN wCreditDate
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding|', @pSort) = 1
                         THEN wTTLOutstanding
                    END ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_Desc|', @pSort) = 1
                         THEN wTTLOutstanding
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_M|', @pSort) = 1
                         THEN wTTLOutstanding_M
                    END ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_M_Desc|', @pSort) = 1
                         THEN wTTLOutstanding_M
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_F|', @pSort) = 1
                         THEN wTTLOutstanding_F
                    END ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_F_Desc|', @pSort) = 1
                         THEN wTTLOutstanding_F
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_Y|', @pSort) = 1
                         THEN wTTLOutstanding_Y
                    END ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_Y_Desc|', @pSort) = 1
                         THEN wTTLOutstanding_Y
                    END DESC ,
                    CASE WHEN CHARINDEX('|wStoreCashChip|', @pSort) = 1
                         THEN wStoreCashChip
                    END ,
                    CASE WHEN CHARINDEX('|wStoreCashChip_Desc|', @pSort) = 1
                         THEN wStoreCashChip
                    END DESC ,
                    CASE WHEN CHARINDEX('|wHoldChipAmt|', @pSort) = 1
                         THEN wHoldChipAmt
                    END ,
                    CASE WHEN CHARINDEX('|wHoldChipAmt_Desc|', @pSort) = 1
                         THEN wHoldChipAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wPaidAmt|', @pSort) = 1
                         THEN wPaidAmt
                    END ,
                    CASE WHEN CHARINDEX('|wPaidAmt_Desc|', @pSort) = 1
                         THEN wPaidAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_OD|', @pSort) = 1
                         THEN wTTLOutstanding_OD
                    END ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_OD_Desc|', @pSort) = 1
                         THEN wTTLOutstanding_OD
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_M_OD|', @pSort) = 1
                         THEN wTTLOutstanding_M_OD
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_M_OD_Desc|', @pSort) = 1
                         THEN wTTLOutstanding_M_OD
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_F_OD|', @pSort) = 1
                         THEN wTTLOutstanding_F_OD
                    END ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_F_OD_Desc|', @pSort) = 1
                         THEN wTTLOutstanding_F_OD
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_Y_OD|', @pSort) = 1
                         THEN wTTLOutstanding_Y_OD
                    END ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_Y_OD_Desc|', @pSort) = 1
                         THEN wTTLOutstanding_Y_OD
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLFreezeAmt|', @pSort) = 1
                         THEN wTTLFreezeAmt
                    END ,
                    CASE WHEN CHARINDEX('|wTTLFreezeAmt_Desc|', @pSort) = 1
                         THEN wTTLFreezeAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wIOUPenalty|', @pSort) = 1
                         THEN wIOUPenalty
                    END ,
                    CASE WHEN CHARINDEX('|wIOUPenalty_Desc|', @pSort) = 1
                         THEN wIOUPenalty
                    END DESC ,

			----More than one
                    CASE WHEN CHARINDEX('|wAgentCode_Display|', @pSort) > 1
                         THEN wAgentCode_Display
                    END ,
                    CASE WHEN CHARINDEX('|wAgentCode_Display_Desc|', @pSort) > 1
                         THEN wAgentCode_Display
                    END DESC ,
                    CASE WHEN CHARINDEX('|wContactDate|', @pSort) > 1
                         THEN wContactDate
                    END ,
                    CASE WHEN CHARINDEX('|wContactDate_Desc|', @pSort) > 1
                         THEN wContactDate
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCName|', @pSort) > 1 THEN wCName
                    END ,
                    CASE WHEN CHARINDEX('|wCName_Desc|', @pSort) > 1
                         THEN wCName
                    END DESC ,
                    CASE WHEN CHARINDEX('|wAgentType|', @pSort) > 1
                         THEN wAgentType
                    END ,
                    CASE WHEN CHARINDEX('|wAgentType_Desc|', @pSort) > 1
                         THEN wAgentType
                    END DESC ,
                    CASE WHEN CHARINDEX('|wPlace|', @pSort) > 1 THEN wPlace
                    END ,
                    CASE WHEN CHARINDEX('|wPlace_Desc|', @pSort) > 1
                         THEN wPlace
                    END DESC ,
                    CASE WHEN CHARINDEX('|wLang1|', @pSort) > 1 THEN wLang1
                    END ,
                    CASE WHEN CHARINDEX('|wLang1_Desc|', @pSort) > 1
                         THEN wLang1
                    END DESC ,
                    CASE WHEN CHARINDEX('|wSex|', @pSort) > 1 THEN wSex
                    END ,
                    CASE WHEN CHARINDEX('|wSex_Desc|', @pSort) > 1 THEN wSex
                    END DESC ,
                    CASE WHEN CHARINDEX('|wInOutPeriod|', @pSort) > 1
                         THEN wInOutPeriod
                    END ,
                    CASE WHEN CHARINDEX('|wInOutPeriod_Desc|', @pSort) > 1
                         THEN wInOutPeriod
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCreateDate|', @pSort) > 1
                         THEN wCreateDate
                    END ,
                    CASE WHEN CHARINDEX('|wCreateDate_Desc|', @pSort) > 1
                         THEN wCreateDate
                    END DESC ,
                    CASE WHEN CHARINDEX('|wBirthDate|', @pSort) > 1
                         THEN wBirthDate
                    END ,
                    CASE WHEN CHARINDEX('|wBirthDate_Desc|', @pSort) > 1
                         THEN wBirthDate
                    END DESC ,
                    CASE WHEN CHARINDEX('|wAge|', @pSort) > 1 THEN wAge
                    END ,
                    CASE WHEN CHARINDEX('|wAge_Desc|', @pSort) > 1 THEN wAge
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling|', @pSort) > 1
                         THEN wCurrTtlRolling
                    END ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling_Desc|', @pSort) > 1
                         THEN wCurrTtlRolling
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTtlRolling_last|', @pSort) > 1
                         THEN wTtlRolling_last
                    END ,
                    CASE WHEN CHARINDEX('|wTtlRolling_last_Desc|', @pSort) > 1
                         THEN wTtlRolling_last
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTtlRolling_last2|', @pSort) > 1
                         THEN wTtlRolling_last2
                    END ,
                    CASE WHEN CHARINDEX('|wTtlRolling_last2_Desc|', @pSort) > 1
                         THEN wTtlRolling_last2
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTtlRolling_last3|', @pSort) > 1
                         THEN wTtlRolling_last3
                    END ,
                    CASE WHEN CHARINDEX('|wTtlRolling_last3_Desc|', @pSort) > 1
                         THEN wTtlRolling_last3
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCreditRollingRatio|', @pSort) > 1
                         THEN wCreditRollingRatio
                    END ,
                    CASE WHEN CHARINDEX('|wCreditRollingRatio_Desc|', @pSort) > 1
                         THEN wCreditRollingRatio
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling_C|', @pSort) > 1
                         THEN wCurrTtlRolling_C
                    END ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling_C_Desc|', @pSort) > 1
                         THEN wCurrTtlRolling_C
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling_M|', @pSort) > 1
                         THEN wCurrTtlRolling_M
                    END ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling_M_Desc|', @pSort) > 1
                         THEN wCurrTtlRolling_M
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling_CNY|', @pSort) > 1
                         THEN wCurrTtlRolling_CNY
                    END ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling_CNY_Desc|', @pSort) > 1
                         THEN wCurrTtlRolling_CNY
                    END DESC ,
                    CASE WHEN CHARINDEX('|wRolling_OP|', @pSort) > 1
                         THEN wRolling_OP
                    END ,
                    CASE WHEN CHARINDEX('|wRolling_OP_Desc|', @pSort) > 1
                         THEN wRolling_OP
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling_NonMac|', @pSort) > 1
                         THEN wCurrTtlRolling_NonMac
                    END ,
                    CASE WHEN CHARINDEX('|wCurrTtlRolling_NonMac_Desc|',
                                        @pSort) > 1
                         THEN wCurrTtlRolling_NonMac
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrForeign|', @pSort) > 1
                         THEN wCurrForeign
                    END ,
                    CASE WHEN CHARINDEX('|wCurrForeign_Desc|', @pSort) > 1
                         THEN wCurrForeign
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrTtlRollingTel|', @pSort) > 1
                         THEN wCurrTtlRollingTel
                    END ,
                    CASE WHEN CHARINDEX('|wCurrTtlRollingTel_Desc|', @pSort) > 1
                         THEN wCurrTtlRollingTel
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrTtlWinLoss|', @pSort) > 1
                         THEN wCurrTtlWinLoss
                    END ,
                    CASE WHEN CHARINDEX('|wCurrTtlWinLoss_Desc|', @pSort) > 1
                         THEN wCurrTtlWinLoss
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTtlWinLoss_last|', @pSort) > 1
                         THEN wTtlWinLoss_last
                    END ,
                    CASE WHEN CHARINDEX('|wTtlWinLoss_last_Desc|', @pSort) > 1
                         THEN wTtlWinLoss_last
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTtlWinLoss_last2|', @pSort) > 1
                         THEN wTtlWinLoss_last2
                    END ,
                    CASE WHEN CHARINDEX('|wTtlWinLoss_last2_Desc|', @pSort) > 1
                         THEN wTtlWinLoss_last2
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTtlWinLoss_last3|', @pSort) > 1
                         THEN wTtlWinLoss_last3
                    END ,
                    CASE WHEN CHARINDEX('|wTtlWinLoss_last3_Desc|', @pSort) > 1
                         THEN wTtlWinLoss_last3
                    END DESC ,
                    CASE WHEN CHARINDEX('|wHighRollingKey|', @pSort) > 1
                         THEN wHighRollingKey
                    END ,
                    CASE WHEN CHARINDEX('|wHighRollingKey_Desc|', @pSort) > 1
                         THEN wHighRollingKey
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCreditAmt|', @pSort) > 1
                         THEN wCreditAmt
                    END ,
                    CASE WHEN CHARINDEX('|wCreditAmt_Desc|', @pSort) > 1
                         THEN wCreditAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCapitalAmt|', @pSort) > 1
                         THEN wCapitalAmt
                    END ,
                    CASE WHEN CHARINDEX('|wCapitalAmt_Desc|', @pSort) > 1
                         THEN wCapitalAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wForeignCapitalAmt|', @pSort) > 1
                         THEN wForeignCapitalAmt
                    END ,
                    CASE WHEN CHARINDEX('|wForeignCapitalAmt_Desc|', @pSort) > 1
                         THEN wForeignCapitalAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wMthInterestAmt|', @pSort) > 1
                         THEN wMthInterestAmt
                    END ,
                    CASE WHEN CHARINDEX('|wMthInterestAmt_Desc|', @pSort) > 1
                         THEN wMthInterestAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wMasterCasinoCreditAmt|', @pSort) > 1
                         THEN wMasterCasinoCreditAmt
                    END ,
                    CASE WHEN CHARINDEX('|wMasterCasinoCreditAmt_Desc|',
                                        @pSort) > 1
                         THEN wMasterCasinoCreditAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCreditDate|', @pSort) > 1
                         THEN wCreditDate
                    END ,
                    CASE WHEN CHARINDEX('|wCreditDate_Desc|', @pSort) > 1
                         THEN wCreditDate
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding|', @pSort) > 1
                         THEN wTTLOutstanding
                    END ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_Desc|', @pSort) > 1
                         THEN wTTLOutstanding
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_M|', @pSort) > 1
                         THEN wTTLOutstanding_M
                    END ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_M_Desc|', @pSort) > 1
                         THEN wTTLOutstanding_M
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_F|', @pSort) > 1
                         THEN wTTLOutstanding_F
                    END ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_F_Desc|', @pSort) > 1
                         THEN wTTLOutstanding_F
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_Y|', @pSort) > 1
                         THEN wTTLOutstanding_Y
                    END ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_Y_Desc|', @pSort) > 1
                         THEN wTTLOutstanding_Y
                    END DESC ,
                    CASE WHEN CHARINDEX('|wStoreCashChip|', @pSort) > 1
                         THEN wStoreCashChip
                    END ,
                    CASE WHEN CHARINDEX('|wStoreCashChip_Desc|', @pSort) > 1
                         THEN wStoreCashChip
                    END DESC ,
                    CASE WHEN CHARINDEX('|wHoldChipAmt|', @pSort) > 1
                         THEN wHoldChipAmt
                    END ,
                    CASE WHEN CHARINDEX('|wHoldChipAmt_Desc|', @pSort) > 1
                         THEN wHoldChipAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wPaidAmt|', @pSort) > 1
                         THEN wPaidAmt
                    END ,
                    CASE WHEN CHARINDEX('|wPaidAmt_Desc|', @pSort) > 1
                         THEN wPaidAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_OD|', @pSort) > 1
                         THEN wTTLOutstanding_OD
                    END ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_OD_Desc|', @pSort) > 1
                         THEN wTTLOutstanding_OD
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_M_OD|', @pSort) > 1
                         THEN wTTLOutstanding_M_OD
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_M_OD_Desc|', @pSort) > 1
                         THEN wTTLOutstanding_M_OD
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_F_OD|', @pSort) > 1
                         THEN wTTLOutstanding_F_OD
                    END ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_F_OD_Desc|', @pSort) > 1
                         THEN wTTLOutstanding_F_OD
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_Y_OD|', @pSort) > 1
                         THEN wTTLOutstanding_Y_OD
                    END ,
                    CASE WHEN CHARINDEX('|wTTLOutstanding_Y_OD_Desc|', @pSort) > 1
                         THEN wTTLOutstanding_Y_OD
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTTLFreezeAmt|', @pSort) > 1
                         THEN wTTLFreezeAmt
                    END ,
                    CASE WHEN CHARINDEX('|wTTLFreezeAmt_Desc|', @pSort) > 1
                         THEN wTTLFreezeAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wIOUPenalty|', @pSort) > 1
                         THEN wIOUPenalty
                    END ,
                    CASE WHEN CHARINDEX('|wIOUPenalty_Desc|', @pSort) > 1
                         THEN wIOUPenalty
                    END DESC
                    OFFSET ( @pPageNum - 1 ) * @pPageSize ROWS
	 

	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );

        IF OBJECT_ID('tempdb..#sCon') IS NOT NULL
            DROP TABLE #sCon;
        IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
            DROP TABLE #sAgentList;
        IF OBJECT_ID('tempdb..#sUpAgentList') IS NOT NULL
            DROP TABLE #sUpAgentList;
        IF OBJECT_ID('tempdb..#sAgentInOutPeriod') IS NOT NULL
            DROP TABLE #sAgentInOutPeriod;
        IF OBJECT_ID('tempdb..#sCurrBal') IS NOT NULL
            DROP TABLE #sCurrBal;
        IF OBJECT_ID('tempdb..#sLastBal') IS NOT NULL
            DROP TABLE #sLastBal;
        IF OBJECT_ID('tempdb..#sFxRateLst') IS NOT NULL
            DROP TABLE #sFxRateLst;
        IF OBJECT_ID('tempdb..#sAgentCredit') IS NOT NULL
            DROP TABLE #sAgentCredit;
        IF OBJECT_ID('tempdb..#sAgentSummyCredit') IS NOT NULL
            DROP TABLE #sAgentSummyCredit;
        IF OBJECT_ID('tempdb..#sAgentStore') IS NOT NULL
            DROP TABLE #sAgentStore;
        IF OBJECT_ID('tempdb..#sAgentFilter') IS NOT NULL
            DROP TABLE #sAgentFilter;
        IF OBJECT_ID('tempdb..#sAgentGrouping') IS NOT NULL
            DROP TABLE #sAgentGrouping;
        IF OBJECT_ID('tempdb..#sIOUPaidAmt') IS NOT NULL
            DROP TABLE #sIOUPaidAmt;
        IF OBJECT_ID('tempdb..#sAgentOP') IS NOT NULL
            DROP TABLE #sAgentOP;
        IF OBJECT_ID('tempdb..#sHighRollKeyAmt') IS NOT NULL
            DROP TABLE #sHighRollKeyAmt;
        IF OBJECT_ID('tempdb..#sAgentPenalty') IS NOT NULL
            DROP TABLE #sAgentPenalty;
        IF OBJECT_ID('tempdb..#sAgentContact') IS NOT NULL
            DROP TABLE #sAgentContact;
        IF OBJECT_ID('tempdb..#sMDAgentList') IS NOT NULL
            DROP TABLE #sMDAgentList;
        IF OBJECT_ID('tempdb..#sAgentLabel') IS NOT NULL
            DROP TABLE #sAgentLabel;
        IF OBJECT_ID('tempdb..#ShowLabel') IS NOT NULL
            DROP TABLE #ShowLabel;
        IF OBJECT_ID('tempdb..#sAgentPhotoLst') IS NOT NULL
            DROP TABLE #sAgentPhotoLst;
        IF OBJECT_ID('tempdb..#sReasonLabelLst') IS NOT NULL
            DROP TABLE #sReasonLabelLst;

    END;

    SET ANSI_NULLS ON;






GO
