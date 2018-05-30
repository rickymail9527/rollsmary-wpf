SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [apiGet].[SUN_GetAgentNetPointInHKD]
(	
	/*
	SUN Apps 2016, 
	1.13   Get Agent Net Point In HKD
	列出戶口概況-折算成HKD
	exec [apiGet].[SUN_GetAgentNetPointInHKD] '1000010180','201609'
	*/
	@pAgentCodeIn varchar(14),
	@pYearMth varchar(6)=''
)
AS
BEGIN

	SET NOCOUNT ON

	--FOR DBML
	/*
	declare  @sRtnLst as TABLE
	(
    	wAgentCodeIn			VARCHAR(14),						-- 戶口
		wCurrCode				VARCHAR(3),							-- 貨幣
		wNetPoint				NUMERIC(18,4) default 0,			-- 積分餘額
	);
	select * from @sRtnLst
	return
	*/

    DECLARE
    	@sAgentCodeIn varchar(14)

	declare @sRtnList as TABLE
	(
    	wAgentCodeIn			VARCHAR(14),
		wCurrCode				VARCHAR(3),
		wNetPoint				NUMERIC(18,4) default 0
	)

	CREATE TABLE #sPointTable (
		wAgentCodeIn	  VARCHAR(14),
	   wAgentCode_Display NVARCHAR(30),
	   wCName			  NVARCHAR(30),
	   wType			  VARCHAR(20),
	   wLocationGrp	  VARCHAR(15),
	   wCurrCode		  VARCHAR(3),
	   wAmount_Share	  DECIMAL(18, 4),
	   wAmount_NonShare	  DECIMAL(18, 4)
	);

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @sCutOffDate Datetime
	Declare @pYear varchar(4),@pMonth varchar(2)

	-- GET AgentCodeIn
    SET @sAgentCodeIn = @pAgentCodeIn

	-- User Assigned YYYYMM
	--If @pYearMth !=''
	If @pYearMth !='' and @pYearMth!=CONVERT(varchar(6),Getdate(), 112)
	begin
		Set @sCutOffDate= dateadd(day, -1, dateadd(month, 1, convert(datetime, @pYearMth+'01', 112)))
	end
	else
	begin
		-- Get Current Date of Shift
		Set @sCutOffDate = CONVERT(date, Getdate())
	end

	SET @sYearMth = convert(varchar(4),Year(@sCutOffDate)) + right('0' + cast(month(@sCutOffDate) as varchar(2)),2);
	
	set @pYear = convert(varchar(4),Year(@sCutOffDate))
	set @pMonth = right('0' + cast(month(@sCutOffDate) as varchar(2)),2)

	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10),
			@sLineGrp NVARCHAR(10)

	 SELECT 
		@sAgentCode = ma.wAgentCode,
		@sType = ma.wType,
		@sLineGrp = ma.wLineGrp
	FROM dbo.mAgent ma WITH (NOLOCK) 
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

	IF (@sType != 'AGENT') BEGIN
	SELECT @sAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WITH (NOLOCK) WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	END

	if isnull(@sAgentCode,'')=''		-- Return No Record
	begin
		SELECT * FROM @sRtnList		
		return 
	end

	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate        
	--exec [spq].[GetCurrList] '', 'HKD', '', ''
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', @pYearMth, '')

	INSERT INTO #sPointTable
		   ( wAgentCodeIn,
			wAgentCode_Display,
			wCName,
			wType,
			wLocationGrp,
			wCurrCode,
			wAmount_Share,
			wAmount_NonShare )
	EXEC [spq].[GetAgentPointExp] @pAgentCodeIn, @pYearMth, ''
	---------------------------------------------------------------------------------------------------------------------
	
    -- 下線戶口 (不包直接授信)--------------------------------------------------------------------------------------------------------------------

	Create table #sNetPoint (
		wAgentCodeIn		VARCHAR(14),
		wSharePoint			NUMERIC(18, 4) DEFAULT(0),
		wNonSharePoint		NUMERIC(18, 4) DEFAULT(0),
		wShareBFExp  		NUMERIC(18, 4) DEFAULT(0),
		wNonShareBFExp		NUMERIC(18, 4) DEFAULT(0),
		wShareCurrentExp	NUMERIC(18, 4) DEFAULT(0),
		wNonShareCurrentExp NUMERIC(18, 4) DEFAULT(0),
		wNonShareNetPoint	NUMERIC(18, 4) DEFAULT(0),
		wShareNetPoint		NUMERIC(18, 4) DEFAULT(0)
	)

	UPDATE p SET p.wAmount_Share = p.wAmount_Share * -1, p.wAmount_NonShare = p.wAmount_NonShare * -1
	FROM #sPointTable p
	WHERE p.wType = 'FREE_POINT'

	--積分餘額 (Ref. To [apiGet].[SUN_GetAgentPoint])
	---------------------------------------------------
	insert into #sNetPoint 
			(wAgentCodeIn, wSharePoint, wNonSharePoint, wShareBFExp, wNonShareBFExp, wShareCurrentExp, wNonShareCurrentExp, wNonShareNetPoint, wShareNetPoint)		
	SELECT @pAgentCodeIn AS wAgentCodeIn,
		--共用積分(共用) wSharePoint
		sum((CASE WHEN  spt.wType in ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT','BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT') THEN spt.wAmount_Share ELSE 0 END) * curr.wFxRate_Mth ) AS wShare,		
		--永利積分 wNonSharePoint
		sum((CASE WHEN spt.wType in ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT','BF_POINT','CURRENT_POINT', 'CUR_TELB_POINT') THEN spt.wAmount_NonShare ELSE 0 END) * curr.wFxRate_Mth ) AS wNonShare,				
		--欠前消費(共用)	 wShareBFExp
		sum((CASE WHEN spt.wType IN ('BF_EXP', 'BF_EXP_CARD' ) THEN spt.wAmount_Share ELSE 0 END) * curr.wFxRate_Mth ) AS wBFExp_Share,
		--欠前消費(永利) wNonShareBFExp
		sum((CASE WHEN spt.wType IN ('BF_EXP', 'BF_EXP_CARD' ) THEN spt.wAmount_NonShare ELSE 0 END) * curr.wFxRate_Mth ) AS wBFExp_NonShare,
		--本月消費(共用) wShareCurrentExp
		sum((CASE WHEN spt.wType IN ('CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP', 'FREE_POINT' ) THEN spt.wAmount_Share ELSE 0 END) * curr.wFxRate_Mth ) AS wCurExp_Share,
		--本月消費(永利) wNonShareCurrentExp
		sum((CASE WHEN spt.wType IN ('CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP', 'FREE_POINT' ) THEN spt.wAmount_NonShare ELSE 0 END) * curr.wFxRate_Mth ) AS wCurExp_NonShare,
		0 as wNonShareNetPoint, 
		0 as wShareNetPoint							  				  		
	FROM #sPointTable spt
	INNER JOIN #tmpCurrRate curr
		ON spt.wCurrCode = curr.wCurrCode
	WHERE
		spt.wType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT',
									   'BF_EXP', 'BF_EXP_CARD' , 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP', 'FREE_POINT'
									   )

	-- Update Net. Balance
	update s set
		s.wShareNetPoint =s.wSharePoint - s.wShareCurrentExp -s.wShareBFExp,
		s.wNonShareNetPoint =s.wNonSharePoint - s.wNonShareCurrentExp -s.wNonShareBFExp	
	from #sNetPoint s

	--Return Result Table
	------------------------------------------------------------------------------

	insert into  @sRtnList
				(wAgentCodeIn,wCurrCode,wNetPoint)
		SELECT  
				np.wAgentCodeIn,
				'HKD' AS wCurrCode,
				ISNULL((np.wShareNetPoint + wNonShareNetPoint),0)
		FROM 
			#sNetPoint AS np
	-- Return
	Select 
		wAgentCodeIn,wCurrCode,wNetPoint
	from 
		@sRtnList
	--SELECT  
	--			i.wAgentCodeIn,
	--			i.wCapitalAmt,
	--			i.wMthInterestAmt,
	--			i.wCreditAmt,
	--			i.wCreditCapitalAmt,
	--			i.wMasterCasinoCreditAmt,
	--			i.wCreditAmtForeign,
	--			i.wCreditAmtYellow
	--FROM #sIOU i

		
	IF OBJECT_ID('tempdb..#sNetPoint') IS NOT NULL
		DROP TABLE #sNetPoint
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
	IF OBJECT_ID('tempdb..#sPointTable') IS NOT NULL
		DROP TABLE #sPointTable

END
GO
