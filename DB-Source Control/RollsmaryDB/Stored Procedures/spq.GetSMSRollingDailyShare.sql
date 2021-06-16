SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSRollingDailyShare]
/*轉碼按場日結 - 股東 Send SMS-> SetTransferSMS調用
From [spq].[GetRollingDailyShare] 加入wAgentCodeIn過濾,因為Send SMS時僅傳參考進去Wcf,要根據wAgentCodeIn再Get數據出來 */
--	exec spq.GetSMSRollingDailyShare '',''
	@pAgentCodeIn VARCHAR(14),
	@pDate AS DATETIME
AS
BEGIN
	SET NOCOUNT ON;
	
	--DECLARE @tbl AS table(
	--	wAgentCodeIn	VARCHAR(14) ,
	--	wShareGrp		nvarchar(10),
	--	wDate			DATETIME,
	--	wWrittenLang	VARCHAR(50),
	--	wRolling		DECIMAL(22,4),
	--	wCapitalAmt		DECIMAL(22,4)
	--);

	--SELECT * FROM @tbl;
	--RETURN;

	DECLARE @sDefaultMainCompNo INT
	DECLARE @sDefaultMainCageCode varchar(14)
	DECLARE @sYearMth VARCHAR(6)
	SET @sDefaultMainCompNo= dbo.fnGetMainCompNo(null, null)
	Select @sDefaultMainCageCode = wCageCodeIn from mCage Where wCompNo = @sDefaultMainCageCode And wCageCode ='001'
	--- 
	SELECT @sYearMth = wYear + wMonth FROM mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo And wCageCodeIn = @sDefaultMainCageCode
	and wStartDateTime <= @pDate and wEndDateTime >= @pDate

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
		wGroupHasCapital = 1 ;
	--AND 
	--	wAgentCodeIn = @pAgentCodeIn;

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
		wGroupHasCapital = 1 ;
	--AND 
		--wAgentCodeIn = @pAgentCodeIn;
	--Del 是在一線股東的二線股東的Agent
	DELETE a 
	FROM #tmpAgent a inner join #tmpSecondAgent sa on a.wAgentCodeIn = sa.wAgentCodeIn

	--Insert 二線股東的Agent
	INSERT #tmpAgent 
	SELECT * FROM #tmpSecondAgent

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@sYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)

	SELECT @sYear = LEFT(@sYearMth ,4)
	SELECT @sMonth = RIGHT(@sYearMth, 2)

	--Find Last Capital Date
	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wUpdDt, wCapitalAmt FROM dbo.eCreditTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wUpdDt, wCapitalAmt FROM arch.vwCreditTran AS vct WITH (nolock)
	), cteCreditDate AS(
		SELECT 
			ct.wAgentCodeIn,
			wUpdDt = Max(wUpdDt)
		FROM 
			cteAllCreditTran ct 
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
			cteAllCreditTran ct
		INNER JOIN 
			cteCreditDate c on ct.wAgentCodeIn = c.wAgentCodeIn and ct.wUpdDt = c.wUpdDt
	), 
	cteAllRollTran AS (
		Select RowID, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
	), 
	cteAllRollTranDtl AS (
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wFxRate, wPeriodCodeIn, wDate from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wFxRate, wPeriodCodeIn, wDate from dbo.eRollTranDtl WITH (nolock)
	),
	cteRolling AS (
		SELECT 
			wAgentCodeIn = ta.wLvlAgentCodeIn,
			wRolling = SUM(rtd.wRolling * rtd.wFxRate)
		FROM 
			cteAllRollTranDtl rtd
		INNER JOIN
			#tmpAgent ta on rtd.wAgentCodeIn = ta.wAgentCodeIn
		INNER JOIN 
			mSettlePeriod sp on sp.wPeriodCodeIn = rtd.wPeriodCodeIn
		INNER JOIN
			cteAllRollTran rt ON rtd.wTranNo = rt.wTranNo
		WHERE 
			sp.wYear = @sYear
		AND sp.wMonth = @sMonth
		And
			CONVERT(DATE,rtd.wDate) <= CONVERT(DATE,@pDate)
		AND 
			ISNULL(rt.wShowType,'') in ('','BX','E')
		GROUP BY
			wLvlAgentCodeIn
		HAVING 
			SUM(rtd.wRolling * rtd.wFxRate) != 0
	)
	SELECT 
		wAgentCodeIn		=	cr.wAgentCodeIn ,
		wShareGrp			=	ma.wShareGrp,
		wDate				=	@pDate,
		wWrittenLang		=   ma.wWrittenLang,
		wRolling			=	cr.wRolling,
		wCapitalAmt			=	ISNULL(cc.wCapitalAmt,0)
	FROM 
		cteRolling cr 
	INNER JOIN 
		cteCredit cc on cr.wAgentCodeIn = cc.wAgentCodeIn
	INNER JOIN 
		mAgent ma on cr.wAgentCodeIn = ma.wAgentCodeIn
	WHERE 
		(ma.wAgentCodeIn = @pAgentCodeIn)
	And
		cc.wCapitalAmt != 0
	ORDER BY 
		ma.wShareGrp;
END
GO
