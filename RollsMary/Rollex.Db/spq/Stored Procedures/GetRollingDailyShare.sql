CREATE PROCEDURE [spq].[GetRollingDailyShare]
(
	@pDate AS				DATETIME,
    @pLineGrp AS			NVARCHAR(10) = ''
	/*
		版面:其他-->轉碼按場日結-->分類為股東的Lst

		exec spqGetRollingDailyShare '2013-01-31', '', ''
		exec spqGetRollingDailyShare '2014-04-01', ''
		exec spqGetRollingDailyShare '201201', '', ''
		exec spqGetRollingDailyShare '2013-07-31', ''
		exec spqGetRollingDailyShare '201202', '', ''
		exec spqGetRollingDailyShare '201302', '', ''
		exec spqGetRollingDailyShare '201301', '', ''
		exec spqGetRollingDailyShare '201202', '', ''
		
	*/
)
AS
BEGIN
	SET NOCOUNT ON

	--Declare  @Rtn table(
	--	wAgentCodeIn		varchar(14),
	--	wShareGrp			NVARCHAR(10),
	--	wAgentCode_Display	NVARCHAR(30),
	--	wTelSMS_Roll		NVARCHAR(200),
	--	wDate				DATETIME,
	--	wAgentName			NVARCHAR(30),
	--  wWrittenLang		VARCHAR(50),
	--	wRolling			NUMERIC(22,4),
	--	wCapitalAmt			NUMERIC(18,4),
	--	wIsSelected			NVARCHAR(1)

	--);
	--SELECT * FROM @Rtn
	--RETURN;

	DECLARE @sDefaultMainCompNo INT, @sDefaultMainCageCodeIn varchar(12)
	DECLARE @sYearMth VARCHAR(6)
	SET @sDefaultMainCompNo= dbo.fnGetMainCompNo(null, null)
	Select @sDefaultMainCageCodeIn = wCageCodeIn From mCage Where wCompNo = @sDefaultMainCompNo and wCageCode ='001'
	--- 
	SELECT @sYearMth = wYear + wMonth FROM mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo 
				and wCageCodeIn = @sDefaultMainCageCodeIn and wStartDateTime <= @pDate and wEndDateTime >= @pDate

	--Get 一線股東的Agent
	SELECT wLvlAgentCodeIn,wAgentCodeIn
	INTO #tmpAgent
	FROM 
		mAgentLevel
	WHERE 
		(wEffectYearMth <= @sYearMth AND (wExpireYearMth = '' OR wExpireYearMth <= @sYearMth))
	And
		wShareLevel = 1
	And 
		wGroupHasCapital = 1 

	--Get 二線股東的Agent
	SELECT wLvlAgentCodeIn,wAgentCodeIn
	INTO #tmpSecondAgent
	FROM 
		mAgentLevel
	WHERE 
		(wEffectYearMth <= @sYearMth AND (wExpireYearMth = '' OR wExpireYearMth <= @sYearMth))
	And
		wShareLevel = 2
	And 
		wGroupHasCapital = 1 
	--Del 是在一線股東的二線股東的Agent
	DELETE a 
	FROM #tmpAgent a inner join #tmpSecondAgent sa on a.wAgentCodeIn = sa.wAgentCodeIn

	--Insert 二線股東的Agent
	INSERT #tmpAgent 
	SELECT * FROM #tmpSecondAgent

	--Find Last Capital Date
	;WITH cteCreditDate AS(
		SELECT 
			ct.wAgentCodeIn,
			wUpdDt = Max(wUpdDt)
		FROM 
			eCreditTran ct 
		INNER JOIN 
			#tmpAgent at on ct.wAgentCodeIn = at.wAgentCodeIn
		WHERE
			 at.wLvlAgentCodeIn = at.wAgentCodeIn
		And
			CONVERT(DATE,wUpdDt) <= CONVERT(DATE,@pDate)
		GROUP BY 
			ct.wAgentCodeIn
	),
	cteCredit AS(
		SELECT 
			ct.wAgentCodeIn,
			wCapitalAmt 
		FROM 
			eCreditTran ct
		INNER JOIN 
			cteCreditDate c on ct.wAgentCodeIn = c.wAgentCodeIn and ct.wUpdDt = c.wUpdDt
	),
	cteRolling AS (
		SELECT 
			wAgentCodeIn = ta.wLvlAgentCodeIn,
			wRolling = SUM(rtd.wRolling * rtd.wFxRate)
		FROM 
			eRollTranDtl rtd
		INNER JOIN
			#tmpAgent ta on rtd.wAgentCodeIn = ta.wAgentCodeIn
		INNER JOIN 
			mSettlePeriod sp on sp.wPeriodCodeIn = rtd.wPeriodCodeIn
		INNER JOIN
			eRollTran rt ON rtd.wTranNo = rt.wTranNo
		WHERE 
			sp.wYear + sp.wMonth = @sYearMth
		And
			CONVERT(DATE,rtd.wDate) <= CONVERT(DATE,@pDate)
		AND 
			ISNULL(rt.wShowType,'') in ('','BX')
		GROUP BY
			wLvlAgentCodeIn
		HAVING 
			SUM(rtd.wRolling * rtd.wFxRate) != 0
	)
	SELECT 
		wAgentCodeIn		=	cr.wAgentCodeIn ,
		wShareGrp			=	ma.wShareGrp,
		wAgentCode_Display	=	ma.wAgentCode_Display,
		wTelSMS_Roll		=	ma.wTelSMS_Roll,
		wDate				=	@pDate,
		wAgentName			=	ma.wCName,
		wWrittenLang		=   ma.wWrittenLang,
		wRolling			=	cr.wRolling,
		wCapitalAmt			=	ISNULL(cc.wCapitalAmt,0),
		wIsSelected			=	'Y'
	FROM 
		cteRolling cr 
	INNER JOIN 
		cteCredit cc on cr.wAgentCodeIn = cc.wAgentCodeIn
	INNER JOIN 
		mAgent ma on cr.wAgentCodeIn = ma.wAgentCodeIn
	WHERE 
		(@pLineGrp IN (ma.wLineGrp,ma.wViewGrp) OR (@pLineGrp = '')) --2017-05-04  R#31119 加上wViewGrp處理
	And
		cc.wCapitalAmt != 0
	ORDER BY 
		ma.wShareGrp
	
END