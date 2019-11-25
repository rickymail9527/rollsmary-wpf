SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetCreditControlAgentStore]
(
	-- Example: EXEC spq.GetCreditControlAgentStore '1000031235'
	@pAgentCodeIn		VARCHAR(14),
	@pIncludeSubsidiary		CHAR(1) = 'N'
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sAgentCodeIn TABLE (
    	wAgentCodeIn VARCHAR(14) NOT NULL PRIMARY KEY
    )

	IF @pIncludeSubsidiary = 'Y' BEGIN
    	-- 直接授信用Only
		WITH cteDirectCredit AS (
			SELECT wAgentCodeIn, wAgentLevel FROM mAgent WHERE wIsDirectCreditAcc = 'Y'
		), cteDirectCreditLevel AS (
		    SELECT 
				al.wAgentCodeIn, wDirectCreditAgentLevel = MAX(dc.wAgentLevel)
			FROM 
				dbo.mAgentLevel al 
			INNER JOIN
				cteDirectCredit dc ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
			WHERE
				al.wExpireYearMth = ''
			GROUP BY 
				al.wAgentCodeIn
		)

		INSERT @sAgentCodeIn (wAgentCodeIn)
		SELECT
			dcal.wAgentCodeIn--, wLvlDirectCreditAgentCodeIn = al.wLvlAgentCodeIn
		FROM
			cteDirectCreditLevel dcal
		INNER JOIN
			dbo.mAgentLevel al ON al.wAgentCodeIn = dcal.wAgentCodeIn AND al.wAgentLevel = dcal.wDirectCreditAgentLevel
		WHERE
			al.wExpireYearMth = '' AND al.wLvlAgentCodeIn = @pAgentCodeIn
    END
    ELSE
    	INSERT INTO @sAgentCodeIn(wAgentCodeIn) SELECT @pAgentCodeIn
    
	;WITH cteComm AS (
	
		-- 未出佣		
		SELECT
			st.wAgentCodeIn, wType = 'C', wCurDateTime = NULL, wCurrCode, wAmount = SUM(wCommissionCutoff), wRemark = '', wSysRemark = '', wIOURefNo = ''
		FROM
			eSettleTran st
		INNER JOIN
    		@sAgentCodeIn fil ON st.wAgentCodeIn = fil.wAgentCodeIn
		WHERE
			wStatus = 'O'
		AND
			wCurDateTime > DateAdd(Month,-6,dbo.fnUTC8Now())
		GROUP BY
			st.wAgentCodeIn, wCurrCode
	),
	cteAllChipTran AS (
		SELECT RowID, wAgentCodeIn, wType, wCurDateTime, wCurrCode, wCashChip, wRemark, wSysRemark, wIOURefNo, wTranType, wStatus FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wType, wCurDateTime, wCurrCode, wCashChip, wRemark, wSysRemark, wIOURefNo, wTranType, wStatus FROM arch.vwChipTran AS vct WITH (nolock) 
	)


    SELECT 
    	d.*, a.wAgentCode, a.wAgentCode_Display, wAmountHKD = wAmount * cur.wFxRate
    FROM (
		-- 存單
		SELECT
			ct.wAgentCodeIn, wType, wCurDateTime, wCurrCode, wAmount = wCashChip, wRemark, wSysRemark, ct.wIOURefNo
		FROM
			cteAllChipTran ct
		INNER JOIN
    		@sAgentCodeIn fil ON ct.wAgentCodeIn = fil.wAgentCodeIn
		WHERE
			wType = 'I' AND wTranType = 'CS' AND wStatus = 'O'
		UNION


		-- 存卡
		SELECT
			ab.wAgentCodeIn, wType = 'B', NULL, wCurrCode, SUM(ab.wStoreCashChip), '', '', ''
		FROM
			mAgentBal ab
		INNER JOIN
    		@sAgentCodeIn fil ON ab.wAgentCodeIn = fil.wAgentCodeIn
		GROUP BY
			ab.wAgentCodeIn, wCurrCode
		UNION

		-- 未出佣
		SELECT wAgentCodeIn, wType, wCurDateTime, wCurrCode, wAmount , wRemark, wSysRemark, wIOURefNo 
		FROM cteComm
		WHERE wAmount > 0

    ) AS d
    INNER JOIN
    	mAgent a ON d.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		dbo.fnGetCurrList('', 'HKD', '', '', '') cur ON d.wCurrCode = cur.wCurr
	


END



GO
