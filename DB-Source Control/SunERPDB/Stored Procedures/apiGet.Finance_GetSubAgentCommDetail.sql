SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetSubAgentCommDetail]
(
    @pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3) = '', 
	@pIncludeDown VARCHAR(3) = 'S',  -- 包下線類型(S(自己)/D(只是下線)
	@pAppType VARCHAR(20)=''       
	/*
      Finance App
		4.9 Get Sub Agent Comm Detail 下線管理-下線收益(詳情)

	   EXEC [apiGet].[Finance_GetSubAgentCommDetail]  '10000000015857','','S'
	*/
)
AS

BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE  @sRtnLst AS TABLE
	 ( 
		TotalComm NUMERIC(18,4) NOT NULL,     -- 下線收益
		AgentCodeIn VARCHAR(14),              -- 代理
		AgentCode_Display NVARCHAR(20),       -- 戶口
	    AgentCName  NVARCHAR(20) ,            -- 戶口名稱
		RollingCurMth NUMERIC(18,4) NOT NULL, -- 本月轉碼
		CommCurMth  NUMERIC(18,4) NOT NULL,   -- 本月佣金
		CompNo  VARCHAR(14),                  -- 公司編號
		CompCName NVARCHAR(20)                -- 公司名稱
	);

	--FOR DBML 
	 
	  --Select * from @sRtnLst
	  --RETURN
	
    DECLARE @sAgentCodeIn varchar(14);
	SET @sAgentCodeIn = @pAgentCodeIn;

	----------CREATE TABLE  --------------
	CREATE TABLE #sRtnDataUEApps_GetSubAgentCommDetail
	 (  
		TotalComm NUMERIC(18,4) NOT NULL,     -- 下線收益
		AgentCodeIn VARCHAR(14),              -- 代理
		AgentCode_Display NVARCHAR(20),       -- 戶口
	    AgentCName  NVARCHAR(20) ,            -- 戶口名稱
		RollingCurMth NUMERIC(18,4) NOT NULL, -- 本月轉碼
		CommCurMth  NUMERIC(18,4) NOT NULL,   -- 本月佣金
		CompNo  VARCHAR(14),                  -- 公司編號
		CompCName NVARCHAR(20)                -- 公司名稱
      )

	CREATE TABLE #sLocalCommRtnList
	(
		wSeqNo INT ,
		wCompNo INT ,
		wCompCName NVARCHAR(30) ,
		wAgentCode NVARCHAR(20) ,
		wAgentCodeIn VARCHAR(14) ,
		wAgentCName NVARCHAR(50) ,
		wLvlAgentCode VARCHAR(14) ,
		wLvlAgentCodeIn VARCHAR(14) ,
		wLvlAgentCName NVARCHAR(50) ,
		wCurrCode VARCHAR(6) ,
		wRolling NUMERIC(22, 4) DEFAULT 0 ,
		wComm NUMERIC(18, 4) DEFAULT 0 ,
		wDrinkShare NUMERIC(18, 4) DEFAULT 0 ,
		wDrinkNonShare NUMERIC(18, 4) DEFAULT 0 ,
		wType NVARCHAR(2)
	);
	----------CREATE TABLE END --------------


    DECLARE @sAgentCode NVARCHAR(20) ,
			@sType VARCHAR(10),
			@sYearMth VARCHAR(6),
			@sCutOffDate DATETIME = CONVERT(DATE, GETDATE());

    -- Get YearMth
	SELECT @sYearMth = MAX(msp.wYear + msp.wMonth)
	FROM Rollsmary.dbo.mSettlePeriod msp
	WHERE GETDATE() BETWEEN msp.wStartDateTime AND msp.wEndDateTime

	IF @sYearMth IS NULL
	BEGIN
		SET @sYearMth = CONVERT(VARCHAR(4), YEAR(@sCutOffDate)) + RIGHT('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)), 2);
	END

	-------------------------------------------------------------------------------------
	SELECT @sAgentCode =  ma.wAgentCode, 
	      @sType = ma.wType 
	FROM  Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

	IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn 
		FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
		WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END
	
    INSERT  INTO #sLocalCommRtnList
	( 
		wSeqNo,
		wCompNo ,
		wCompCName ,
		wAgentCode ,
		wAgentCodeIn ,
		wAgentCName ,
		wLvlAgentCode ,
		wLvlAgentCodeIn ,
		wLvlAgentCName ,
		wCurrCode ,
		wRolling ,
		wComm ,
		wDrinkShare ,
		wDrinkNonShare ,
		wType 
	)
	EXEC Rollsmary.spq.GetAgentCommDrinkDtl_AgentLine 0, @sYearMth, @pAgentCodeIn, '', '', '', '', '';

	;WITH cteComm AS (
	  SELECT  
		slcrl.wAgentCodeIn ,
		ma.wAgentCode_Display ,
		slcrl.wAgentCName ,
		ISNULL(slcrl.wRolling,0) AS wRolling,
		ISNULL(slcrl.wComm,0) AS wComm,
		slcrl.wCompNo ,
		slcrl.wCompCName
	  FROM #sLocalCommRtnList slcrl
	  INNER JOIN Rollsmary.dbo.mAgent ma WITH ( NOLOCK ) ON ma.wAgentCodeIn = slcrl.wAgentCodeIn
	  WHERE slcrl.wCurrCode = @pCurrCode
            AND ( 
					 ( @pIncludeDown = 'S' AND slcrl.wAgentCodeIn = @sAgentCodeIn ) OR
                     ( @pIncludeDown = 'D'  AND slcrl.wAgentCodeIn <> @sAgentCodeIn)
                )
    )
	INSERT INTO #sRtnDataUEApps_GetSubAgentCommDetail(
		TotalComm,          -- 下線收益
		AgentCodeIn,
		AgentCode_Display,
	    AgentCName ,       -- 戶口名稱
		RollingCurMth ,     -- 本月轉碼
		CommCurMth ,        -- 本月佣金
		CompNo  ,           -- 公司編號
		CompCName           -- 公司名稱
    )
	SELECT 0,
		cc.wAgentCodeIn,
		cc.wAgentCode_Display,
		cc.wAgentCName,
		ISNULL(cc.wRolling,0),
		iSNULL(cc.wComm,0),
		cc.wCompNo,
		cc.wCompCName
	FROM cteComm cc

	;WITH cteSum AS (
	 SELECT 
	    SUM(ISNULL(acd.CommCurMth,0)) AS TotalComm
	 FROM #sRtnDataUEApps_GetSubAgentCommDetail acd
	)
	UPDATE acd
	SET acd.TotalComm = ISNULL(cs.TotalComm,0)
	FROM #sRtnDataUEApps_GetSubAgentCommDetail acd
	INNER JOIN cteSum cs ON 1=1

	SELECT * FROM #sRtnDataUEApps_GetSubAgentCommDetail

	IF OBJECT_ID('tempdb..#sRtnDataUEApps_GetSubAgentCommDetail') IS NOT NULL
		DROP TABLE #sRtnDataUEApps_GetSubAgentCommDetail
	IF OBJECT_ID('tempdb..#sLocalCommRtnList') IS NOT NULL
		DROP TABLE #sLocalCommRtnList

END
GO
