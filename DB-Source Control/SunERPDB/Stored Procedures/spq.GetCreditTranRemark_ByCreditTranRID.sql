SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditTranRemark_ByCreditTranRID]
/*
	Description:
	************
	(批額資料 - 長期批額＋3個月臨時批額記錄) Get

	Remarks: 
	********
	----------------------------
	首次 睇 IsFirst
	CreditAmtHKD 信貸額
	CreditCapitalAmtHKD   臨時公司簽額 / U可簽額
		- URemark = 'CIOU' -> 臨時公司簽額
	CapitalAmtHKD 股本
	ForeignCapitalAmtHKD 海外股本
	MasterCasinoCreditAmtHKD 娛樂場額
	MthInterestAmtHKD 月息
	CreditCapitalPresetAmtHKD 臨時額

	e.g.: 
	信貸額: 1,792公司簽額臨時: -1,735股本: 12,269娛樂場額: -100月息: 26臨時額: 300
	信貸額: 1,784U可簽額: -2,914股本: 12,269娛樂場額: -100月息: 26



	Example Execution:
	******************
	exec spq.GetCreditTranRemark_ByCreditTranRID 10000000031342
	
	

	*/
    @pCreditTranRID		BIGINT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT,  -- RowID of  CreditTranRemark
		CreditTranRID		BIGINT,
		-- 信貸額 Cols
		CurrCode					VARCHAR(3),
		CurrCodeDisplay				NVARCHAR(20),
		CreditAmtHKD				NUMERIC(18,4), 信貸額
		CreditCapitalAmtHKD			NUMERIC(18,4), 臨時公司簽額 / U可簽額
		CapitalAmtHKD				NUMERIC(18,4), 股本
		ForeignCapitalAmtHKD		NUMERIC(18,4), 海外股本
		MasterCasinoCreditAmtHKD	NUMERIC(18,4), 娛樂場額
		MthInterestAmtHKD			NUMERIC(18,4), 月息
		CreditCapitalPresetAmtHKD	NUMERIC(18,4), 臨時額
		URemark						VARCHAR(20), -- null
		IsFirst						CHAR(1),
		RecDate		DATE,
		-- 批額記錄 Cols	
		AmountHKD			NUMERIC(18,4), -- 借貸 (萬) 
		OutstandingHKD		NUMERIC(18,4), -- 總過期欠款
		PenaltyHKD			NUMERIC(18,4), -- 總罰息
		DayPassed			INT,  -- 天期
		Remark				NVARCHAR(500), -- 批額備註
		IsSMS				CHAR(1),-- 發送停M戶口通報 flag
		RecStatus			CHAR(1),
		UpdBy				BIGINT,
		UpdByCName			NVARCHAR(30),
	    UpdDT				DATETIME2(7)

	)
	SELECT * from @sResult  RETURN;
	*/
	
	DECLARE
	@sCreditTranRID		BIGINT = @pCreditTranRID,
	@sYearMth			VARCHAR(6);
	
	SET @sYearMth = convert(VARCHAR(6), dbo.fnUTC8Now(), 112);




	;WITH cteRN AS (
		SELECT
		ROW_NUMBER() OVER (PARTITION BY ect2.wCurrCode ORDER BY ISNULL(ectp.wCreditStartDate, ect.wCreateDate), ect2.wCurDateTime) AS RN,
		ect2.RowID AS CreditTranRID
		FROM RollsMary.dbo.eCreditTran AS ect
		INNER JOIN RollsMary.dbo.eCreditTran AS ect2
			ON ect2.wAgentCodeIn = ect.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.eCreditTranPreset AS ectp 
			ON ectp.wCreditTranRefRID = ect2.RowID
		WHERE 
		ect.RowID = @sCreditTranRID
	)
	,cteData AS (
		SELECT
		ect.RowID AS CreditTranRID,
		ect.wCurrCode AS CurrCode,
		ISNULL(ectp.wCreditStartDate, ect.wCreateDate) AS CreditStartDate,
		ISNULL(ect.wCreditAmt, 0) * fgcla.wFxRate AS CreditAmtHKD,
		(ISNULL(ect.wCreditCapitalAmt, 0) - ISNULL(ectp.wCreditCapitalAmt, 0)) * fgcla.wFxRate AS CreditCapitalAmtHKD,
		ISNULL(ect.wCapitalAmt, 0) * fgcla.wFxRate AS CapitalAmtHKD,
		ISNULL(ect.wForeignCapitalAmt, 0) * fgcla.wFxRate AS ForeignCapitalAmtHKD,
		ISNULL(ect.wMasterCasinoCreditAmt, 0) * fgcla.wFxRate AS MasterCasinoCreditAmtHKD,
		ISNULL(ect.wMthInterestAmt, 0) * fgcla.wFxRate AS MthInterestAmtHKD,
		ISNULL(ectp.wCreditCapitalAmt, 0) * fgcla.wFxRate AS CreditCapitalPresetAmtHKD,
		ect.wURemark AS URemark,
		IIF(crn.RN = 1, 'Y', 'N') AS IsFirst

		FROM RollsMary.dbo.eCreditTran AS ect
		INNER JOIN cteRN crn
			ON crn.CreditTranRID = ect.RowID
		LEFT JOIN RollsMary.dbo.eCreditTranPreset AS ectp 
			ON ectp.wCreditTranRefRID = ect.RowID
		LEFT JOIN RollsMary.dbo.fnGetCurrList_All('', 'HKD', @sYearMth, '') AS fgcla 
			ON fgcla.wCurrCode = ect.wCurrCode
		WHERE 
		ect.RowID = @sCreditTranRID
	
	)
	-- SELECT * FROM cteData
	SELECT
	ctr.RowID,
    ctr.CreditTranRID, 
    cd.CurrCode,
	mc.wCName AS CurrCodeDisplay,
    cd.CreditAmtHKD,
    cd.CreditCapitalAmtHKD,
    cd.CapitalAmtHKD,
    cd.ForeignCapitalAmtHKD,
    cd.MasterCasinoCreditAmtHKD,
    cd.MthInterestAmtHKD,
    cd.CreditCapitalPresetAmtHKD,
    cd.URemark,
    cd.IsFirst,
	cd.CreditStartDate AS RecDate,
    ctr.AmountHKD,
    ctr.OutstandingHKD,
    ctr.PenaltyHKD,
    ctr.DayPassed,
    ctr.Remark,
    ctr.IsSMS,
    ctr.RecStatus,
    ctr.UpdBy,
	ISNULL(mu.wCName,N'') AS UpdByCName,
    ctr.UpdDT

	FROM dbo.CreditTranRemark AS ctr
	INNER JOIN cteData AS cd
		ON cd.CreditTranRID = ctr.CreditTranRID
	LEFT JOIN RollsMary.dbo.mUsr AS mu
		ON mu.RowID = ctr.UpdBy
	LEFT JOIN RollsMary.dbo.mCurrency AS mc ON mc.wCurrCode = cd.CurrCode
	WHERE 
	ctr.CreditTranRID = @sCreditTranRID
	AND
	ctr.RecStatus = 'A'






END
GO
