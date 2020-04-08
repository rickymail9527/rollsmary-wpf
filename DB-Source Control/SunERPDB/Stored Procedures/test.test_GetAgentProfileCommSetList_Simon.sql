SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[test_GetAgentProfileCommSetList_Simon] (
/*
    版面:個人化OP#30672, SUNERP->股東下線設定 ->下線戶口條件設定/下線獨立戶口設定 
	2019-07-02 第4層UseAdvanced只會爲N       ***s***
    2019-08-06 00:35:53  韓國, 澳洲DEFAULT HKD ***s***

   exec [spq].[GetAgentProfileCommSetList]  '1000011794', 'I','Y'    -------個人->預設,找上線--------
   exec [spq].[GetAgentProfileCommSetList] '1000010209', 'D'
   exec [test].[test_GetAgentProfileCommSetList_Simon] '1000013005', 'I'
*/
@pAgentCodeIn VARCHAR(14),
@pProfileTranType VARCHAR(5),  --D/I  D預設, 即下線戶口條件設定  I: 自己,即下線獨立戶口設定 
@pIsDefaultSetting VARCHAR(1) = 'N' -- Y /N    @pProfileTranType='I' &  @pIsDefaultSetting='Y',要查Db的是否跟DB的一致,, 不一致就找上線 
)
AS
BEGIN
  SET NOCOUNT ON;
  /*
 --dbml
 DECLARE @RtnDataSet_SUNAgentProfileCommSetList AS TABLE
   (   AgentCodeIn VARCHAR(14) , 
	   ProfileTranType VARCHAR(5) , --D/I  D預設, 即下線戶口條件設定  I: 自己,即下線獨立戶口設定 
	   CageYear VARCHAR(4), --因爲設定的是下月,所以是下月的
	   CageMonth VARCHAR(4), --因爲設定的是下月,所以是下月的
	   LocationGrp VARCHAR(15) , ---地區Code
	   CompNo INT, --公司CompNo
	   CageCodeIn VARCHAR(14), 

	   BaseLevel INT, --1/2/3/4  1佣金基本設定 ,2澳門/菲律賓/韓國等地區,  3晨麗/COD/卡卡灣等公司, 4HKD/CNY/AUD等貨幣
	   LocationGrpName NVARCHAR(50),--地區名稱e.g. 澳門/菲律賓/韓國
	   CageCName  NVARCHAR(30),---公司名稱e.g.晨麗/COD/卡卡灣
	   CurrCode VARCHAR(3), --貨幣

	   Capital_RowID BIGINT,
	   Capital_UseAdvanced VARCHAR(1),
	   Capital_CommRateCurrMonth NUMERIC(18,4),
	   Capital_CommRateNextMonth NUMERIC(18,4),
	   Capital_HavePoint VARCHAR(1),

	   Cash_RowID BIGINT,
	   Cash_UseAdvanced VARCHAR(1),
	   Cash_CommRateCurrMonth NUMERIC(18,4),
	   Cash_CommRateNextMonth NUMERIC(18,4),
	   Cash_HavePoint VARCHAR(1),

	   IOU_RowID BIGINT,
	   IOU_UseAdvanced VARCHAR(1),
	   IOU_CommRateCurrMonth NUMERIC(18,4),
	   IOU_CommRateNextMonth NUMERIC(18,4),
	   IOU_HavePoint VARCHAR(1)
	); 
 SELECT *  FROM @RtnDataSet_SUNAgentProfileCommSetList
 return;
 
*/

  DECLARE @sNow DATETIME = GETDATE();
  ----下個月, API佣金設定是設置下個月
  DECLARE @sCageYearCurrMonth VARCHAR(4) = DATEPART(YEAR, @sNow)
         ,@sCageMonthCurrMonth VARCHAR(2) = RIGHT('0' + CONVERT(VARCHAR, DATEPART(MONTH, @sNow)), 2)
         ,@sCageYearNext VARCHAR(4)
         , ---下個月(年)
          @sCageMonthNext VARCHAR(2);---下個月(月)
  --用mSettlePeriod的中央賬房拿Year, Month
  SELECT
    @sCageYearCurrMonth = msp.wYear
   ,@sCageMonthCurrMonth = msp.wMonth
  FROM RollsMary.dbo.mSettlePeriod msp WITH (NOLOCK)
  WHERE msp.wCompNo = 95
  AND @sNow BETWEEN msp.wStartDateTime AND msp.wEndDateTime;

  IF CONVERT(INT, @sCageMonthCurrMonth) = 12
  BEGIN
    SELECT
      @sCageYearNext = CONVERT(VARCHAR(4), CONVERT(INT, @sCageYearCurrMonth) + 1);
    SELECT
      @sCageMonthNext = '01'
  END
  ELSE
  BEGIN
    SELECT
      @sCageYearNext = @sCageYearCurrMonth;
    SELECT
      @sCageMonthNext = RIGHT('0' + CONVERT(VARCHAR, CONVERT(INT, @sCageMonthCurrMonth) + 1), 2);
  END

  --2019-07-17 下線戶口預設條件時, 要用上線股東的(AgentProfileConditionSet->IsDefaultSetting = Y)
  --不能直接改, 因爲會有影響
  --DECLARE @sAgentCodeIn VARCHAR(14)
  --IF @pProfileTranType  = 'I'
  --BEGIN
  --	IF NOT EXISTS(SELECT 1  FROM dbo.AgentProfileConditionSet apcs 
  --						WHERE apcs.AgentCodeIn = @pAgentCodeIn AND apcs.ProfileTranType = 'I' AND apcs.RecStatus = 'A'
  --						      AND apcs.IsDefaultSetting = 'N')
  --	BEGIN
  --		SET  @pProfileTranType = 'D'
  --		SELECT  @pAgentCodeIn = ma.wUpLvlAgentCodeIn 
  --			FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AGENT';

  --	END

  --END

  --2019-07-17 @pProfileTranType='I' &  @pIsDefaultSetting='Y'(IsDefaultSetting N-> Y),個人->預設時，用上線
  IF @pProfileTranType = 'I'
    AND @pIsDefaultSetting = 'Y'
  BEGIN
    IF EXISTS (SELECT
          1
        FROM dbo.AgentProfileConditionSet apcs
        WHERE apcs.AgentCodeIn = @pAgentCodeIn
        AND apcs.ProfileTranType = 'I'
        AND apcs.RecStatus = 'A'
        AND apcs.IsDefaultSetting = 'N')
    BEGIN
      SET @pProfileTranType = 'D'
      SELECT
        @pAgentCodeIn = ma.wUpLvlAgentCodeIn
      FROM RollsMary.dbo.mAgent ma
      WHERE ma.wAgentCodeIn = @pAgentCodeIn
      AND ma.wType = 'AGENT';
    END

  END

  ------Create Table/ Commom Table Data--------------
  BEGIN
    --Return的主Record都是下個月的
    CREATE TABLE #RtnDataSet_SUNAgentProfileCommSetList (
      RowNum INT IDENTITY (1, 1)
     ,RowID BIGINT
     ,AgentCodeIn VARCHAR(14)
     ,ProfileTranType VARCHAR(5)
     , --D/I  D預設, 即下線戶口條件設定  I: 自己,即下線獨立戶口設定 
      CageYear VARCHAR(4)
     , --因爲設定的是下月,所以CageYear是下月的
      CageMonth VARCHAR(4)
     , --因爲設定的是下月,所以CageMonth是下月的
      BaseLevel INT
     , --1/2/3/4  1佣金基本設定 ,2澳門/菲律賓/韓國等地區,  3晨麗/COD/卡卡灣等公司, 4HKD/CNY/AUD等貨幣
      RecTitle NVARCHAR(50)
     , ---根據BaseLevel不同, 顯示不同的此記錄的中文名或標題.e.g.股本/現金/澳門/
      RollTypeGroup VARCHAR(10)
     , ---股本CAPTITAL/現金CASH/簽碼IOU
      UseAdvanced VARCHAR(1)
     , --進階
      LocationGrp VARCHAR(15)
     , ---地區Code
      LocationGrpName NVARCHAR(50)
     ,--地區名稱e.g. 澳門/菲律賓/韓國
      LocationSeqNo INT
     ,CompSeqNo INT
     ,CompNo INT
     , --公司CompNo
      CageCodeIn VARCHAR(14)
     ,CageCName NVARCHAR(30)
     ,---公司名稱e.g.晨麗/COD/卡卡灣
      CurrCode VARCHAR(3)
     , --貨幣
      CommRateCurrMonth NUMERIC
     ,CommRateNextMonth NUMERIC
     ,HavePoint VARCHAR(1)
    );

    ---股本CAPTITAL/現金CASH/簽碼IOU的Data
    ;
    WITH cteRollTypeGroup
    AS
    (SELECT
        'CAPTITAL' AS RollTypeGroup
       ,N'股本' AS RecTitle
      UNION ALL
      SELECT
        'CASH' AS RollTypeGroup
       ,N'現金' AS RecTitle
      UNION ALL
      SELECT
        'IOU' AS RollTypeGroup
       ,N'簽碼' AS RecTitle)
    SELECT
      * INTO #sRollTypeGroupList
    FROM cteRollTypeGroup;

    -- Cage List 晨麗/COD/卡卡灣等所有地區公司
    ;
    WITH cteCageList
    AS
    (SELECT
        cg.wCompNo AS CompNo
       ,cg.wCageCodeIn AS CageCodeIn
       ,cg.wCName AS CageCName
       ,mc.wLocationGrp
       ,mc.wSortSeq
      FROM RollsMary.dbo.mCage cg WITH (NOLOCK)
      INNER JOIN RollsMary.dbo.mCompany mc WITH (NOLOCK)
        ON cg.wCompNo = mc.wCompNo
      WHERE mc.wStatus = 'A'
      AND cg.wStatus = 'A'
      AND wNotForRolling = 0)
    SELECT
      * INTO #sCageList
    FROM cteCageList;

    ;
    WITH cteLocationGrpList
    AS
    (SELECT
        mc.wLocation
       ,wTitle = ISNULL(ml.wTitle, mc.wLocation)
       ,wLocationGrp = ISNULL(mc.wLocationGrp, '')
       ,ml.wSeqNo
      FROM [RollsMary].dbo.mCompany mc WITH (NOLOCK)
      LEFT JOIN [RollsMary].dbo.mLookUp ml WITH (NOLOCK)
        ON mc.wLocation = ml.wCode
      WHERE ml.wType = 'COUNTRY'
      AND ml.wActive = 'Y'
      AND mc.wStatus = 'A'
      GROUP BY ml.wSeqNo
              ,ml.wTitle
              ,mc.wLocation
              ,mc.wLocationGrp)
    SELECT
      * INTO #LocationGrpList
    FROM cteLocationGrpList;


    CREATE TABLE #sCompList (
      RowNum INT IDENTITY (1, 1)
     ,CompNo INT
    );

    CREATE TABLE #sCompCurrList (
      RowNum INT IDENTITY (1, 1)
     ,CompNo INT
     ,CurrCode VARCHAR(3)
    );

    SELECT cl.RowNum
          ,cl.CompNo FROM #sCompList cl
    ;
    WITH cteCompList
    AS
    (SELECT
        CompNo
      FROM #sCageList
      GROUP BY CompNo)
    INSERT INTO #sCompList (CompNo)
      SELECT
        CompNo
      FROM cteCompList
    DECLARE @sLoopIndex INT = 0
           ,@sCompCount INT = 0
           ,@sCompNo INT;

    SELECT
      @sCompCount = COUNT(1)
    FROM #sCompList
    WHILE (@sLoopIndex <= @sCompCount)
    BEGIN
    SELECT
      @sCompNo = CompNo
    FROM #sCompList c
    WHERE c.RowNum = @sLoopIndex
    INSERT INTO #sCompCurrList (CompNo, CurrCode)
      SELECT
        @sCompNo
       ,CurrCode = item
      FROM dbo.fnSplit((--2019-08-06 00:35:53  韓國, 澳洲DEFAULT HKD
        SELECT
          ',' +
          CASE
            WHEN mc.wLocationGrp IN ('aust01', 'aust02', 'kor01') THEN 'HKD'
            ELSE wCurrCodeAvailable
          END
        FROM RollsMary.dbo.mCompany mc WITH (NOLOCK)
        WHERE mc.wCompNo = @sCompNo
        GROUP BY wLocationGrp
                ,wCurrCodeAvailable
        FOR XML PATH (''))
      , ',')
      WHERE item != ''
      GROUP BY item

    SELECT
      @sLoopIndex = @sLoopIndex + 1
     ,@sCompNo = NULL
    END

    SELECT
      *
    FROM #sCompCurrList
    ORDER BY CompNo
    DELETE #sCompCurrList;
    SET @sLoopIndex = 0
    SELECT
      @sCompCount = COUNT(1)
    FROM #sCompList
    WHILE (@sLoopIndex <= @sCompCount)
    BEGIN
    SELECT
      @sCompNo = CompNo
    FROM #sCompList c
    WHERE c.RowNum = @sLoopIndex
    INSERT INTO #sCompCurrList (CompNo, CurrCode)
      SELECT
        @sCompNo
       ,CurrCode = item
      FROM dbo.fnSplit((--2019-08-06 00:35:53  韓國, 澳洲DEFAULT HKD
        SELECT
          ',' + wCurrCodeAvailable
        FROM RollsMary.dbo.mCompany mc WITH (NOLOCK)
        WHERE mc.wCompNo = @sCompNo
        GROUP BY wLocationGrp
                ,wCurrCodeAvailable
        FOR XML PATH (''))
      , ',')
      WHERE item != ''
      GROUP BY item

    SELECT
      @sLoopIndex = @sLoopIndex + 1
     ,@sCompNo = NULL
    END

    SELECT
      *
    FROM #sCompCurrList
    ORDER BY CompNo

  END


  --------END Create Table/ Commom Table Data--------------------------



  ---------BaseLevel = 1 第一層 股本CAPTITAL/現金CASH/簽碼IOU ------------------
  BEGIN
    ;
    WITH cteAgentProfileCommSet
    AS
    ( ---第一層 下個月
      SELECT
        RowID
       ,AgentCodeIn
       ,ProfileTranType
       ,BaseLevel
       ,UseAdvanced
       ,LocationGrp
       ,CompNo
       ,CageCodeIn
       ,CageYear
       ,CageMonth
       ,CurrCode
       ,RollTypeGroup
       ,CommRate
       ,HavePoint
      FROM dbo.AgentProfileCommSet apcs WITH (NOLOCK)
      WHERE apcs.AgentCodeIn = @pAgentCodeIn
      AND apcs.ProfileTranType = @pProfileTranType
      AND apcs.BaseLevel = 1
      AND apcs.CageYear = @sCageYearNext
      AND apcs.CageMonth = @sCageMonthNext
      AND apcs.RecStatus = 'A'),
    cteAgentProfileCommSetCurrMonth
    AS
    (  ---本月
      SELECT
        RowID
       ,AgentCodeIn
       ,ProfileTranType
       ,BaseLevel
       ,UseAdvanced
       ,LocationGrp
       ,CompNo
       ,CageCodeIn
       ,CageYear
       ,CageMonth
       ,CurrCode
       ,RollTypeGroup
       ,CommRate
      FROM dbo.AgentProfileCommSet apcs WITH (NOLOCK)
      WHERE apcs.AgentCodeIn = @pAgentCodeIn
      AND apcs.ProfileTranType = @pProfileTranType
      AND apcs.BaseLevel = 1
      AND apcs.CageYear = @sCageYearCurrMonth
      AND apcs.CageMonth = @sCageMonthCurrMonth
      AND apcs.RecStatus = 'A')
    INSERT INTO #RtnDataSet_SUNAgentProfileCommSetList (RowID,
    AgentCodeIn,
    ProfileTranType,
    CageYear,
    CageMonth,
    BaseLevel,
    RecTitle,
    RollTypeGroup,
    UseAdvanced,
    LocationGrp,
    LocationGrpName,
    LocationSeqNo,
    CompSeqNo,
    CompNo,
    CageCodeIn,
    CageCName,
    CurrCode,
    CommRateCurrMonth,
    CommRateNextMonth,
    HavePoint)
      SELECT
        ISNULL(capcs.RowID, 0)
       ,AgentCodeIn = @pAgentCodeIn
       ,ProfileTranType = @pProfileTranType
       ,ISNULL(capcs.CageYear, @sCageYearNext)
       ,ISNULL(capcs.CageMonth, @sCageMonthNext)
       ,BaseLevel = ISNULL(capcs.BaseLevel, 1)
       ,rtg.RecTitle
       ,rtg.RollTypeGroup
       ,UseAdvanced = ISNULL(capcs.UseAdvanced, 'N')
       ,ISNULL(capcs.LocationGrp, 'all')
       ,LocationGrpName = 'All'
       ,0
       ,0
       ,ISNULL(capcs.CompNo, 0)
       ,ISNULL(capcs.CageCodeIn, '')
       ,CageCName = ''
       ,ISNULL(capcs.CurrCode, '')
       ,CommRateCurrMonth = ISNULL(capcsCurr.CommRate, 0)
       ,--本月
        CommRateNextMonth = capcs.CommRate
       ,--下個月, API佣金設定是設置下個月
        capcs.HavePoint
      FROM #sRollTypeGroupList rtg
      LEFT JOIN cteAgentProfileCommSet capcs
        ON capcs.RollTypeGroup = rtg.RollTypeGroup
      LEFT JOIN cteAgentProfileCommSetCurrMonth capcsCurr
        ON capcsCurr.RollTypeGroup = rtg.RollTypeGroup

  END
  --------END  BaseLevel = 1 第一層 股本CAPTITAL/現金CASH/簽碼IOU-----------------------

  ---------BaseLevel = 2 第二層 澳門/菲律賓/韓國等地區 ------------------
  BEGIN
    ;
    WITH cteAgentProfileCommSet
    AS
    ( ---下個月, APP佣金設定設置的是下個月
      SELECT
        RowID
       ,AgentCodeIn
       ,ProfileTranType
       ,BaseLevel
       ,UseAdvanced
       ,LocationGrp
       ,CompNo
       ,CageCodeIn
       ,CageYear
       ,CageMonth
       ,CurrCode
       ,RollTypeGroup
       ,CommRate
       ,apcs.HavePoint
      FROM dbo.AgentProfileCommSet apcs WITH (NOLOCK)
      WHERE apcs.AgentCodeIn = @pAgentCodeIn
      AND apcs.ProfileTranType = @pProfileTranType
      AND apcs.BaseLevel = 2
      AND apcs.CageYear = @sCageYearNext
      AND apcs.CageMonth = @sCageMonthNext
      AND apcs.RecStatus = 'A'),
    cteAgentProfileCommSetCurrMonth
    AS
    (  ---本月
      SELECT
        RowID
       ,AgentCodeIn
       ,ProfileTranType
       ,BaseLevel
       ,UseAdvanced
       ,LocationGrp
       ,CompNo
       ,CageCodeIn
       ,CageYear
       ,CageMonth
       ,CurrCode
       ,RollTypeGroup
       ,CommRate
      FROM dbo.AgentProfileCommSet apcs WITH (NOLOCK)
      WHERE apcs.AgentCodeIn = @pAgentCodeIn
      AND apcs.ProfileTranType = @pProfileTranType
      AND apcs.BaseLevel = 2
      AND apcs.CageYear = @sCageYearCurrMonth
      AND apcs.CageMonth = @sCageMonthCurrMonth
      AND apcs.RecStatus = 'A')
    INSERT INTO #RtnDataSet_SUNAgentProfileCommSetList (RowID,
    AgentCodeIn,
    ProfileTranType,
    CageYear,
    CageMonth,
    BaseLevel,
    RecTitle,
    RollTypeGroup,
    UseAdvanced,
    LocationGrp,
    LocationGrpName,
    LocationSeqNo,
    CompSeqNo,
    CompNo,
    CageCodeIn,
    CageCName,
    CurrCode,
    CommRateCurrMonth,
    CommRateNextMonth,
    HavePoint)
      SELECT
        ISNULL(capcs.RowID, 0)
       ,AgentCodeIn = @pAgentCodeIn
       ,ProfileTranType = @pProfileTranType
       ,ISNULL(capcs.CageYear, @sCageYearNext)
       ,ISNULL(capcs.CageMonth, @sCageMonthNext)
       ,BaseLevel = 2
       ,RecTitle = clg.wTitle
       ,rtg.RollTypeGroup
       ,UseAdvanced = ISNULL(capcs.UseAdvanced, 'N')
       ,ISNULL(capcs.LocationGrp, clg.wLocationGrp)
       ,LocationGrpName = clg.wTitle
       ,LocationSeqNo = clg.wSeqNo
       ,0
       ,ISNULL(capcs.CompNo, 0)
       ,ISNULL(capcs.CageCodeIn, '')
       ,CageCName = ''
       ,ISNULL(capcs.CurrCode, '')
       ,CommRateCurrMonth = ISNULL(capcsCurr.CommRate, 0)
       ,--本月
        CommRateNextMonth = capcs.CommRate
       ,--下個月, API佣金設定是設置下個月
        ISNULL(capcs.HavePoint, 'N')
      FROM #LocationGrpList clg
      LEFT JOIN #sRollTypeGroupList rtg
        ON 1 = 1
      LEFT JOIN cteAgentProfileCommSet capcs
        ON capcs.LocationGrp = clg.wLocationGrp
          AND capcs.RollTypeGroup = rtg.RollTypeGroup
      LEFT JOIN cteAgentProfileCommSetCurrMonth capcsCurr
        ON capcsCurr.LocationGrp = clg.wLocationGrp
          AND capcs.RollTypeGroup = rtg.RollTypeGroup
  END
  ---------END BaseLevel = 2 第二層 澳門/菲律賓/韓國等地區 ------------------


  ---------BaseLevel = 3 第三層 晨麗/COD/卡卡灣等公司 ------------------
  BEGIN
    ;
    WITH cteAgentProfileCommSet
    AS
    ( ---下個月, APP佣金設定設置的是下個月
      SELECT
        RowID
       ,AgentCodeIn
       ,ProfileTranType
       ,BaseLevel
       ,UseAdvanced
       ,LocationGrp
       ,CompNo
       ,CageCodeIn
       ,CageYear
       ,CageMonth
       ,CurrCode
       ,RollTypeGroup
       ,CommRate
       ,HavePoint
      FROM dbo.AgentProfileCommSet apcs WITH (NOLOCK)
      WHERE apcs.AgentCodeIn = @pAgentCodeIn
      AND apcs.ProfileTranType = @pProfileTranType
      AND apcs.BaseLevel = 3
      AND apcs.CageYear = @sCageYearNext
      AND apcs.CageMonth = @sCageMonthNext
      AND apcs.RecStatus = 'A'),
    cteAgentProfileCommSetCurrMonth
    AS
    (  ---本月
      SELECT
        RowID
       ,AgentCodeIn
       ,ProfileTranType
       ,BaseLevel
       ,UseAdvanced
       ,LocationGrp
       ,CompNo
       ,CageCodeIn
       ,CageYear
       ,CageMonth
       ,CurrCode
       ,RollTypeGroup
       ,CommRate
      FROM dbo.AgentProfileCommSet apcs WITH (NOLOCK)
      WHERE apcs.AgentCodeIn = @pAgentCodeIn
      AND apcs.ProfileTranType = @pProfileTranType
      AND apcs.CageYear = @sCageYearCurrMonth
      AND apcs.CageMonth = @sCageMonthCurrMonth
      AND apcs.RecStatus = 'A')
    INSERT INTO #RtnDataSet_SUNAgentProfileCommSetList (RowID,
    AgentCodeIn,
    ProfileTranType,
    CageYear,
    CageMonth,
    BaseLevel,
    RecTitle,
    RollTypeGroup,
    UseAdvanced,
    LocationGrp,
    LocationGrpName,
    LocationSeqNo,
    CompSeqNo,
    CompNo,
    CageCodeIn,
    CageCName,
    CurrCode,
    CommRateCurrMonth,
    CommRateNextMonth,
    HavePoint)
      SELECT
        ISNULL(capcs.RowID, 0)
       ,AgentCodeIn = @pAgentCodeIn
       ,ProfileTranType = @pProfileTranType
       ,ISNULL(capcs.CageYear, @sCageYearNext)
       ,ISNULL(capcs.CageMonth, @sCageMonthNext)
       ,BaseLevel = 3
       ,RecTitle = cc.CageCName
       ,ISNULL(capcs.RollTypeGroup, rtg.RollTypeGroup)
       ,UseAdvanced = ISNULL(capcs.UseAdvanced, 'N')
       ,ISNULL(capcs.LocationGrp, clg.wLocationGrp)
       ,LocationGrpName = clg.wTitle
       ,LocationSeqNo = clg.wSeqNo
       ,CompSeqNo = cc.wSortSeq
       ,ISNULL(capcs.CompNo, cc.CompNo)
       ,ISNULL(capcs.CageCodeIn, cc.CageCodeIn)
       ,CageCName = cc.CageCName
       ,ISNULL(capcs.CurrCode, '')
       ,CommRateCurrMonth = ISNULL(capcsCurr.CommRate, 0)
       ,--本月
        CommRateNextMonth = capcs.CommRate
       ,--下個月, API佣金設定是設置下個月
        ISNULL(capcs.HavePoint, 'N')
      FROM #sCageList cc
      INNER JOIN #LocationGrpList AS clg
        ON cc.wLocationGrp = clg.wLocationGrp
      LEFT JOIN #sRollTypeGroupList rtg
        ON 1 = 1
      LEFT JOIN cteAgentProfileCommSet capcs
        ON capcs.CageCodeIn = cc.CageCodeIn
          AND clg.wLocationGrp = capcs.LocationGrp
          AND rtg.RollTypeGroup = capcs.RollTypeGroup
      LEFT JOIN cteAgentProfileCommSetCurrMonth capcsCurr
        ON capcsCurr.CageCodeIn = cc.CageCodeIn
          AND clg.wLocationGrp = capcsCurr.LocationGrp
          AND rtg.RollTypeGroup = capcsCurr.RollTypeGroup
  END
  ---------END BaseLevel = 3 第三層 晨麗/COD/卡卡灣等公司 ------------------

  ---------BaseLevel = 4 第四層 HKD/CNY/AUD等貨幣 ------------------
  BEGIN
    ;
    WITH cteAgentProfileCommSet
    AS
    ( ---下個月, APP佣金設定設置的是下個月
      SELECT
        RowID
       ,AgentCodeIn
       ,ProfileTranType
       ,BaseLevel
       ,UseAdvanced
       ,LocationGrp
       ,CompNo
       ,CageCodeIn
       ,CageYear
       ,CageMonth
       ,CurrCode
       ,RollTypeGroup
       ,CommRate
       ,HavePoint
      FROM dbo.AgentProfileCommSet apcs
      WHERE apcs.AgentCodeIn = @pAgentCodeIn
      AND apcs.ProfileTranType = @pProfileTranType
      AND apcs.BaseLevel = 4
      AND apcs.CageYear = @sCageYearNext
      AND apcs.CageMonth = @sCageMonthNext
      AND apcs.RecStatus = 'A'),
    cteAgentProfileCommSetCurrMonth
    AS
    (  ---本月
      SELECT
        RowID
       ,AgentCodeIn
       ,ProfileTranType
       ,BaseLevel
       ,UseAdvanced
       ,LocationGrp
       ,CompNo
       ,CageCodeIn
       ,CageYear
       ,CageMonth
       ,CurrCode
       ,RollTypeGroup
       ,CommRate
      FROM dbo.AgentProfileCommSet apcs WITH (NOLOCK)
      WHERE apcs.AgentCodeIn = @pAgentCodeIn
      AND apcs.ProfileTranType = @pProfileTranType
      AND apcs.BaseLevel = 4
      AND apcs.CageYear = @sCageYearCurrMonth
      AND apcs.CageMonth = @sCageMonthCurrMonth
      AND apcs.RecStatus = 'A')
    INSERT INTO #RtnDataSet_SUNAgentProfileCommSetList (RowID,
    AgentCodeIn,
    ProfileTranType,
    CageYear,
    CageMonth,
    BaseLevel,
    RecTitle,
    RollTypeGroup,
    UseAdvanced,
    LocationGrp,
    LocationGrpName,
    LocationSeqNo,
    CompSeqNo,
    CompNo,
    CageCodeIn,
    CageCName,
    CurrCode,
    CommRateCurrMonth,
    CommRateNextMonth,
    HavePoint)
      SELECT
        ISNULL(capcs.RowID, 0)
       ,AgentCodeIn = @pAgentCodeIn
       ,ProfileTranType = @pProfileTranType
       ,ISNULL(capcs.CageYear, @sCageYearNext)
       ,ISNULL(capcs.CageMonth, @sCageMonthNext)
       ,BaseLevel = 4
       ,RecTitle = curr.CurrCode
       ,prelvlApcs.RollTypeGroup
       ,UseAdvanced = 'N'
       ,--第4層UseAdvanced只會爲N  2019-07-02 ***s***
        --UseAdvanced = ISNULL(capcs.UseAdvanced,'N'),
        prelvlApcs.LocationGrp
       ,prelvlApcs.LocationGrpName
       ,prelvlApcs.LocationSeqNo
       ,prelvlApcs.CompSeqNo
       ,prelvlApcs.CompNo
       ,prelvlApcs.CageCodeIn
       ,prelvlApcs.CageCName
       ,curr.CurrCode
       ,CommRateCurrMonth = ISNULL(capcsCurr.CommRate, 0)
       ,--本月
        CommRateNextMonth = capcs.CommRate
       ,--下個月, API佣金設定是設置下個月
        ISNULL(capcs.HavePoint, 'N')
      FROM #RtnDataSet_SUNAgentProfileCommSetList prelvlApcs
      INNER JOIN #sCompCurrList curr
        ON prelvlApcs.CompNo = curr.CompNo
      LEFT JOIN cteAgentProfileCommSet capcs
        ON capcs.CageCodeIn = prelvlApcs.CageCodeIn
          AND prelvlApcs.ProfileTranType = capcs.ProfileTranType
          AND prelvlApcs.LocationGrp = capcs.LocationGrp
          AND prelvlApcs.RollTypeGroup = capcs.RollTypeGroup
          AND capcs.CageYear = prelvlApcs.CageYear
          AND capcs.CageYear = prelvlApcs.CageYear
          AND capcs.CurrCode = curr.CurrCode
      LEFT JOIN cteAgentProfileCommSetCurrMonth capcsCurr
        ON capcsCurr.CageCodeIn = prelvlApcs.CageCodeIn
          AND prelvlApcs.ProfileTranType = capcsCurr.ProfileTranType
          AND prelvlApcs.LocationGrp = capcsCurr.LocationGrp
          AND prelvlApcs.RollTypeGroup = capcsCurr.RollTypeGroup
          AND capcsCurr.CageYear = prelvlApcs.CageYear
          AND capcsCurr.CageYear = prelvlApcs.CageYear
          AND capcsCurr.CurrCode = curr.CurrCode
      WHERE prelvlApcs.BaseLevel = 3

  END

  ---------END BaseLevel = 4 第四層 HKD/CNY/AUD等貨幣 ------------------
  --Return
  SELECT
    apcs.AgentCodeIn
   ,apcs.ProfileTranType
   ,apcs.CageYear
   ,apcs.CageMonth
   ,apcs.LocationGrp
   ,apcs.CompNo
   ,apcs.CageCodeIn
   ,apcs.BaseLevel
   ,apcs.LocationGrpName
   ,apcs.CageCName
   ,apcs.CurrCode
   ,MAX(IIF(apcs.RollTypeGroup = 'CAPTITAL', apcs.RowID, 0)) AS Capital_RowID
   ,MAX(IIF(apcs.RollTypeGroup = 'CAPTITAL', apcs.UseAdvanced, 'N')) AS Capital_UseAdvanced
   ,MAX(IIF(apcs.RollTypeGroup = 'CAPTITAL', apcs.CommRateCurrMonth, 0)) AS Capital_CommRateCurrMonth
   ,MAX(IIF(apcs.RollTypeGroup = 'CAPTITAL', apcs.CommRateNextMonth, 0)) AS Capital_CommRateNextMonth
   ,MAX(IIF(apcs.RollTypeGroup = 'CAPTITAL', apcs.HavePoint, 'N')) AS Capital_HavePoint
   ,MAX(IIF(apcs.RollTypeGroup = 'CASH', apcs.RowID, 0)) AS Cash_RowID
   ,MAX(IIF(apcs.RollTypeGroup = 'CASH', apcs.UseAdvanced, 'N')) AS Cash_UseAdvanced
   ,MAX(IIF(apcs.RollTypeGroup = 'CASH', apcs.CommRateCurrMonth, 0)) AS Cash_CommRateCurrMonth
   ,MAX(IIF(apcs.RollTypeGroup = 'CASH', apcs.CommRateNextMonth, 0)) AS Cash_CommRateNextMonth
   ,MAX(IIF(apcs.RollTypeGroup = 'CASH', apcs.HavePoint, 'N')) AS Cash_HavePoint
   ,MAX(IIF(apcs.RollTypeGroup = 'IOU', apcs.RowID, 0)) AS IOU_RowID
   ,MAX(IIF(apcs.RollTypeGroup = 'IOU', apcs.UseAdvanced, 'N')) AS IOU_UseAdvanced
   ,MAX(IIF(apcs.RollTypeGroup = 'IOU', apcs.CommRateCurrMonth, 0)) AS IOU_CommRateCurrMonth
   ,MAX(IIF(apcs.RollTypeGroup = 'IOU', apcs.CommRateNextMonth, 0)) AS IOU_CommRateNextMonth
   ,MAX(IIF(apcs.RollTypeGroup = 'IOU', apcs.HavePoint, 'N')) AS IOU_HavePoint
  FROM #RtnDataSet_SUNAgentProfileCommSetList apcs
  GROUP BY apcs.AgentCodeIn
          ,apcs.ProfileTranType
          ,apcs.CageYear
          ,apcs.CageMonth
          ,apcs.LocationGrp
          ,apcs.CompNo
          ,apcs.CageCodeIn
          ,apcs.BaseLevel
          ,apcs.LocationGrpName
          ,apcs.LocationSeqNo
          ,apcs.CompSeqNo
          ,apcs.CageCName
          ,apcs.CurrCode
  ORDER BY apcs.LocationSeqNo, apcs.CompSeqNo, apcs.CageCName, apcs.CurrCode

  IF OBJECT_ID('tempdb..#RtnDataSet_SUNAgentProfileCommSetList') IS NOT NULL
    DROP TABLE #RtnDataSet_SUNAgentProfileCommSetList;

  IF OBJECT_ID('tempdb..#sRollTypeGroupList') IS NOT NULL
    DROP TABLE #sRollTypeGroupList;

  IF OBJECT_ID('tempdb..#sCageList') IS NOT NULL
    DROP TABLE #sCageList;

  IF OBJECT_ID('tempdb..#LocationGrpList') IS NOT NULL
    DROP TABLE #LocationGrpList;

  IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
    DROP TABLE #sCompList;

  IF OBJECT_ID('tempdb..#sCompCurrList') IS NOT NULL
    DROP TABLE #sCompCurrList;



END
GO
