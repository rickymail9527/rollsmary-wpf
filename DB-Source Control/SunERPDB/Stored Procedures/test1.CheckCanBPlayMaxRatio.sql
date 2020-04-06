SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test1].[CheckCanBPlayMaxRatio]
(
	/*
		 ******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
		版面:B數-->B數管理
			 OP#24155,個人化設定Phase 1, [UI] B數設定
		
		Remark：- 封頂數 (放上封頂金額) - 最高佔成 (如果ON左，佢可以做最高佔成，閂左就唔俾, 吾洗比佢set數字...le個係帳房會睇的...) - 永遠偷食下線 (自動放個上線戶口係佔成 果條list)

		DECLARE @pXML XML
		SET @pXML=convert(XML,N'<DataSet><Record CompNo="10" CapitalType="C" CustType="N" PlayType="TEL" ChipCode="HKDCNYA" CurrCode="HKD" AgentCodeIn="1000050200" Ratio="88"/></DataSet>')

		EXEC [spq].[CheckCanBPlayMaxRatio] @pXML

	*/
	@pXML XML
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sMaxAgentRatio NUMERIC(18,4) = 0,
			@sCompNo INT,
			@sCapitalType VARCHAR(15),
			@sCustType CHAR(1),
			@sPlayType VARCHAR(10),
			@sChipCode VARCHAR(10),
			@sCurrCode VARCHAR(3)

	DECLARE @vDataSet_CheckCanBPlayMaxRatio TABLE(
        wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		CompNo				INT,
		CapitalType			VARCHAR(15),
		CustType			CHAR(1),
		PlayType			VARCHAR(10),
		ChipCode			VARCHAR(10),
		CurrCode			VARCHAR(3),
        AgentCodeIn			VARCHAR(14),
		Ratio				NUMERIC(18,4)
    );

	INSERT INTO @vDataSet_CheckCanBPlayMaxRatio
	(
		CompNo,
		CapitalType,
		CustType,
		PlayType,
		ChipCode,
		CurrCode,
	    AgentCodeIn,
		Ratio	
	)
	 SELECT
		CompNo			= T.tmp.value('@CompNo', 'INT'), 
		CapitalType		= T.tmp.value('@CapitalType', 'VARCHAR(15)'),
		CustType		= T.tmp.value('@CustType', 'CHAR(1)'), 
		PlayType		= T.tmp.value('@PlayType',	'VARCHAR(10)'),
		ChipCode		= T.tmp.value('@ChipCode', 'VARCHAR(10)'), 
		CurrCode		= T.tmp.value('@CurrCode', 'VARCHAR(3)'),
		AgentCodeIn		= T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'), 
		Ratio			= T.tmp.value('@Ratio',	'NUMERIC(18,4)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)

	SELECT @sCompNo = ds.CompNo,
		   @sCapitalType = ds.CapitalType,
		   @sCustType = ds.CustType,
		   @sPlayType = ds.PlayType,
		   @sChipCode = ds.ChipCode,
		   @sCurrCode = ds.CurrCode
	FROM @vDataSet_CheckCanBPlayMaxRatio ds

	SELECT @sMaxAgentRatio = MAX(mbs.wAgentRatio)
	FROM RollsMary.dbo.mBPlaySet mbs WITH(NOLOCK)
	WHERE mbs.wCompNo = @sCompNo AND 
		  (mbs.wCapitalType = @sCapitalType OR ISNULL(@sCapitalType,'') = '') AND
		  (mbs.wCustType = @sCustType OR ISNULL(@sCustType,'') = '') AND
		  (mbs.wPlayType = @sPlayType OR ISNULL(@sPlayType,'') = '' OR ISNULL(mbs.wPlayType,'ALL') = 'ALL') AND
		  (mbs.wChipCode = @sChipCode OR ISNULL(@sChipCode,'') = '' OR ISNULL(mbs.wChipCode,'') = '') AND
		  (mbs.wCurrCode = @sCurrCode OR ISNULL(@sCurrCode,'') = '' OR ISNULL(mbs.wCurrCode,'') = '') AND
		  mbs.wExpireDate IS NULL

	SELECT ccbpmr.AgentCodeIn, ccbpmr.Ratio, @sMaxAgentRatio AS MaxAgentRatio,
		   ma.wAgentCode AS AgenCode, ma.wCName AS AgentCName, ma.wAgentCode_Display AS AgentCode_Display
	FROM @vDataSet_CheckCanBPlayMaxRatio ccbpmr
	INNER JOIN dbo.AgentProfileExt ape WITH(NOLOCK) ON ape.AgentCodeIn = ccbpmr.AgentCodeIn
	INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = ccbpmr.AgentCodeIn
	WHERE ape.CanBPlayMaxRatio = 'N' AND
		  ape.RecStatus = 'A' AND
		  ccbpmr.Ratio = @sMaxAgentRatio
END
GO
