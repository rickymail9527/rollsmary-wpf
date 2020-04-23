SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[CheckCanBPlayMaxRatio]
(
	/*
		版面:B數-->B數管理
		
		Remark：R#60058,OP#30229, 股東下線設定 附屬功能 --> B數最高佔成
		如果戶口沒獨立戶口設定，也沒有上下設定，默認是不需要提示的

		2019-08-20 R#61525,OP#32952 股東下線設定 附屬功能 提示優化, 如股東沒有開啟股東下線功能，不提示股東下線相關提示
		2020-01-09 OP#35022, mBPlaySet 加wYearMth 參數過濾

		DECLARE @pXML XML
		SET @pXML=convert(XML,N'<DataSet><Record CompNo="34" CageCodeIn="3400000001" CapitalType="C" CustType="N" PlayType="LIVE" ChipCode="HKDCNYB" CurrCode="CNY" AgentCodeIn="1000050200" Ratio="88"/></DataSet>')

		EXEC [spq].[CheckCanBPlayMaxRatio] @pXML

	*/
	@pXML XML
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sMaxAgentRatio NUMERIC(18,4) = 0,
			@sCompNo INT,
			@sCageCodeIn VARCHAR(14),
			@sCapitalType VARCHAR(15),
			@sCustType CHAR(1),
			@sPlayType VARCHAR(10),
			@sChipCode VARCHAR(10),
			@sCurrCode VARCHAR(3),
			@sLocationGrp VARCHAR(15),
			@sYearMth VARCHAR(6);

	DECLARE @vDataSet_CheckCanBPlayMaxRatio TABLE(
        wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		CapitalType			VARCHAR(15),
		CustType			CHAR(1),
		PlayType			VARCHAR(10),
		ChipCode			VARCHAR(10),
		CurrCode			VARCHAR(3),
        AgentCodeIn			VARCHAR(14),
		Ratio				NUMERIC(18,4),
		PeriodCodeIn        VARCHAR(14)
    );

	INSERT INTO @vDataSet_CheckCanBPlayMaxRatio
	(
		CompNo,
		CageCodeIn,
		CapitalType,
		CustType,
		PlayType,
		ChipCode,
		CurrCode,
	    AgentCodeIn,
		Ratio,
		PeriodCodeIn
	)
	 SELECT
		CompNo			= T.tmp.value('@CompNo', 'INT'),
		CageCodeIn		= T.tmp.value('@CageCodeIn', 'VARCHAR(14)'),  
		CapitalType		= T.tmp.value('@CapitalType', 'VARCHAR(15)'),
		CustType		= T.tmp.value('@CustType', 'CHAR(1)'), 
		PlayType		= T.tmp.value('@PlayType',	'VARCHAR(10)'),
		ChipCode		= T.tmp.value('@ChipCode', 'VARCHAR(10)'), 
		CurrCode		= T.tmp.value('@CurrCode', 'VARCHAR(3)'),
		AgentCodeIn		= T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'), 
		Ratio			= T.tmp.value('@Ratio',	'NUMERIC(18,4)'),
		PeriodCodeIn    = T.tmp.value('@PeriodCodeIn','VARCHAR(14)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)

	SELECT @sCompNo = ds.CompNo,
		   @sCageCodeIn = ds.CageCodeIn,
		   @sCapitalType = ds.CapitalType,
		   @sCustType = ds.CustType,
		   @sPlayType = ds.PlayType,
		   @sChipCode = ds.ChipCode,
		   @sCurrCode = ds.CurrCode
	FROM @vDataSet_CheckCanBPlayMaxRatio ds

	SELECT  @sYearMth = wYear + wMonth FROM RollsMary.[dbo].[mSettlePeriod] sp INNER JOIN @vDataSet_CheckCanBPlayMaxRatio br ON sp.wPeriodCodeIn = br.PeriodCodeIn

	SELECT @sMaxAgentRatio = MAX(mbs.wAgentRatio)
	FROM RollsMary.dbo.mBPlaySet mbs WITH(NOLOCK)
	WHERE mbs.wCompNo = @sCompNo AND 
		  (mbs.wCapitalType = @sCapitalType OR ISNULL(@sCapitalType,'') = '') AND
		  (mbs.wCustType = @sCustType OR ISNULL(@sCustType,'') = '') AND
		  (mbs.wPlayType = @sPlayType OR ISNULL(@sPlayType,'') = '' OR ISNULL(mbs.wPlayType,'ALL') = 'ALL') AND
		  (mbs.wChipCode = @sChipCode OR ISNULL(@sChipCode,'') = '' OR ISNULL(mbs.wChipCode,'') = '') AND
		  (mbs.wCurrCode = @sCurrCode OR ISNULL(@sCurrCode,'') = '' OR ISNULL(mbs.wCurrCode,'') = '') AND
		  mbs.wExpireDate IS NULL
		  AND mbs.wYearMth = @sYearMth

	SELECT @sLocationGrp = mc.wLocationGrp
	FROM RollsMary.dbo.mCompany mc
	WHERE mc.wCompNo = @sCompNo AND 
		  mc.wStatus = 'A'

	;WITH cteProfileTranType_I AS( --有獨立戶口設定的
		SELECT TOP 1 apbpr.AgentCodeIn, CanBPlayMaxRatio
		FROM @vDataSet_CheckCanBPlayMaxRatio ds
		INNER JOIN dbo.AgentProfileBPlayRatio apbpr WITH(NOLOCK) ON apbpr.AgentCodeIn = ds.AgentCodeIn
		INNER JOIN dbo.AgentProfileConditionSet apcs WITH(NOLOCK) ON apcs.AgentCodeIn = ds.AgentCodeIn 
		WHERE (apbpr.CageCodeIn = @sCageCodeIn OR apbpr.CageCodeIn = '') AND
			  (apbpr.CompNo = @sCompNo OR apbpr.CompNo = 0) AND 
			  (apbpr.LocationGrp = @sLocationGrp OR apbpr.LocationGrp = 'all') AND
			  apbpr.RecStatus = 'A' AND
			  apbpr.ProfileTranType = 'I' AND 
			  apcs.RecStatus = 'A' AND
			  apcs.ProfileTranType = 'I' AND 
			  apcs.IsDefaultSetting = 'N' --獨立戶口需要預設條件OFF
		ORDER BY apbpr.BaseLevel DESC
	),cteProfileTranType_D AS( --沒有獨立戶口設定的，需要拿上線的預設
		SELECT TOP 1 ds.AgentCodeIn, apbpr.CanBPlayMaxRatio
		FROM @vDataSet_CheckCanBPlayMaxRatio ds 
		LEFT JOIN cteProfileTranType_I cptti ON cptti.AgentCodeIn = ds.AgentCodeIn
		INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = ds.AgentCodeIn
		INNER JOIN dbo.AgentProfileBPlayRatio apbpr WITH(NOLOCK) ON apbpr.AgentCodeIn = ma.wUpLvlAgentCodeIn
		WHERE cptti.AgentCodeIn IS NULL AND
			  (apbpr.CageCodeIn = @sCageCodeIn OR apbpr.CageCodeIn = '') AND
			  (apbpr.CompNo = @sCompNo OR apbpr.CompNo = 0) AND 
			  (apbpr.LocationGrp = @sLocationGrp OR apbpr.LocationGrp = 'all') AND
			  apbpr.RecStatus = 'A' AND
			  apbpr.ProfileTranType = 'D'
		ORDER BY apbpr.BaseLevel DESC
	),cteCanBPlayMaxRatioAll AS(
		SELECT cptti.AgentCodeIn, cptti.CanBPlayMaxRatio
		FROM cteProfileTranType_I cptti

		UNION 

		SELECT cpttd.AgentCodeIn, cpttd.CanBPlayMaxRatio
		FROM cteProfileTranType_D cpttd
	)

	SELECT ccbpmr.AgentCodeIn, ccbpmr.Ratio, @sMaxAgentRatio AS MaxAgentRatio,
		   ma.wAgentCode AS AgenCode, ma.wCName AS AgentCName, ma.wAgentCode_Display AS AgentCode_Display
	FROM @vDataSet_CheckCanBPlayMaxRatio ccbpmr
	INNER JOIN cteCanBPlayMaxRatioAll ccbpmra WITH(NOLOCK) ON ccbpmra.AgentCodeIn = ccbpmr.AgentCodeIn
	INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = ccbpmr.AgentCodeIn
	INNER JOIN dbo.AgentProfileSet aps WITH(NOLOCK) ON aps.AgentCodeIn = ma.wUpLvlAgentCodeIn --因為是否可以B數最高佔成沒股東的本戶設定，所以直接拿上線，即是股東是否有ON了AppsSetting就可以了
	WHERE ccbpmra.CanBPlayMaxRatio = 'N' AND
		  ccbpmr.Ratio = @sMaxAgentRatio AND
		  aps.EnableAppsSetting = 'Y'
END
GO
