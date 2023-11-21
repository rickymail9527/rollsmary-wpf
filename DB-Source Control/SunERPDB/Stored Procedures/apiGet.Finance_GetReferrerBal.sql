SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetReferrerBal]
(
	/*
	   Finance App
	   30.3 Get Referrer Bal 推薦人戶口概況-存款/回贈結餘

	   EXEC [apiGet].[Finance_GetReferrerBal]  '1000010180', 'macau', 'CNY'
	*/

	@pReferrerID	VARCHAR(14),
	@pLocation		VARCHAR(50) = '',
	@pCurrCode		VARCHAR(3) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE  @sRtnLst AS TABLE
	 ( 
	    RowNum INT IDENTITY(1,1), 
		JsonType VARCHAR(10),         -- 'CURRLST'/'TOTAL'
	    ReferrerID VARCHAR(14),
		TotalAmountHKD  NUMERIC(18,4) NOT NULL,--總存款
		CurrCode VARCHAR(3),          --貨幣
		Amount  NUMERIC(18,4) NOT NULL,        --戶口結餘
		ChipBAmt NUMERIC(18,4) NOT NULL,      --存款結餘
		ChipIAmt NUMERIC(18,4) NOT NULL,       --存單
		MthInterestAmt NUMERIC(18,4) NOT NULL, --月息
		CapitalAmt NUMERIC(18,4) NOT NULL,     --股本
		CommissionAmt NUMERIC(18,4) NOT NULL  --個人佣金
	);

	 --insert CurrLst
	INSERT INTO @sRtnLst  ( 
		JsonType ,
	    ReferrerID ,
		TotalAmountHKD ,
		CurrCode,
		Amount,
		ChipBAmt,
		ChipIAmt,
		MthInterestAmt,
		CapitalAmt ,
		CommissionAmt 
	)
	VALUES
	( 'CURRLST', '1000010180', 0.0000, 'CNY', 10922775.0000, 2162775.0000, 530000.0000, 1000000.0000, 7230000.0000, 0.0000 ), 
	( 'TOTAL', '1000010180', 11808405.4054, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000 )



	SELECT * FROM  @sRtnLst



END







GO
