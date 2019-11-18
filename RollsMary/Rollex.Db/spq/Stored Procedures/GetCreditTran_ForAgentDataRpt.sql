CREATE PROCEDURE spq.GetCreditTran_ForAgentDataRpt
	(
	  @pAgentCodeIn VARCHAR(14)
	)
AS
	BEGIN

		SELECT
			ect.wCreateDate,
			mc.wCName AS wCurrency,
			ect.wCreditAmtDiff,
			ect.wCapitalAmtDiff,
			ect.wMthInterestAmtDiff,
			ect.wCreditCapitalAmtDiff,
			ect.wMasterCasinoCreditAmtDiff,
			ect.wCashLoanAmtDiff,
			ect.wCreditAmtYellowDiff,
			ect.wCreditAmtForeignDiff,
			ect.wURemarkDiff,
			ect.wCreditYellow_TypeDiff,
			ect.wCreditForeign_TypeDiff
		FROM
			dbo.eCreditTran AS ect
			LEFT JOIN dbo.mCurrency AS mc
			ON mc.wCurrCode = ect.wCurrCode
		WHERE
			ect.wAgentCodeIn = @pAgentCodeIn
		ORDER BY
			ect.wCreateDate DESC;
	END;