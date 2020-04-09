SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSTelbExit]
	(@pAdmissionID AS BIGINT)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @vRolling NUMERIC(18, 4) = 0,
            @vWinLoss NUMERIC(18, 4) = 0,
            @vWithdrawalWin NUMERIC(18, 4) = 0,
            @vWithdrawalCapital NUMERIC(18, 4) = 0,
            @vCapitalStr NVARCHAR(MAX) = '',
            @vCapitalM NUMERIC(18, 4) = 0,
            @vCapitalC NUMERIC(18, 4) = 0;

    SELECT @vWinLoss = SUM(WinLoss)
    FROM dbo.TelebetTranCheckOut
    WHERE AdmissionID = @pAdmissionID;

    SELECT @vRolling = SUM(Rolling)
    FROM dbo.TelebetTranDailySettlement
    WHERE AdmissionID = @pAdmissionID;

	-- 搵離枱數
	DECLARE @sTelebetGameHistAmt TABLE(
		AdmissionID BIGINT,
		CapitalAmt NUMERIC(18,4) DEFAULT 0, 
		CapitalCAmt NUMERIC(18,4) DEFAULT 0,
		CapitalMAmt NUMERIC(18,4) DEFAULT 0, 
		CapitalWCAmt NUMERIC(18,4) DEFAULT 0
	) 

	;WITH cteGameHistSum AS (
		SELECT
			tgh.AdmissionID,
			WinLossAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('BH') THEN tgh.WinlossAmt ELSE 0 END),
			FundInCAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('MFI', 'TFI') THEN ttd.AmountC ELSE 0 END),
			FundInMAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('MFI', 'TFI') THEN ttd.Amount - ttd.AmountC ELSE 0 END),
			FundOutAmt = -1 * SUM(CASE WHEN tgh.TranTypeCd IN ('MFO', 'TFO') THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END)
		FROM dbo.TelebetGameHist tgh
		LEFT JOIN dbo.TelebetTranDtl ttd ON tgh.FundInRID = ttd.RowID
		WHERE tgh.AdmissionID = @pAdmissionID AND 
				tgh.RecStatus = 'A' AND
				tgh.TranTypeCd IN ('MFI','MFO', 'TFI', 'TFO', 'BH') 
		GROUP BY tgh.AdmissionID
	)
	INSERT INTO @sTelebetGameHistAmt
	(
		AdmissionID,
		CapitalAmt,
		CapitalCAmt,
		CapitalMAmt,
		CapitalWCAmt
	)
	SELECT cghs.AdmissionID,
			ISNULL(cghs.FundInCAmt, 0) + ISNULL(cghs.FundInMAmt, 0),
			ISNULL(cghs.FundInCAmt, 0),
			ISNULL(cghs.FundInMAmt, 0),
			ISNULL(cghs.WinLossAmt, 0) - ISNULL(cghs.FundOutAmt, 0)
	FROM cteGameHistSum cghs

	-------------------------------------------------------
	-- 如果 WinC 去到負數, 要調整致扣除本金(優先先扣上一場的WC,如果還不夠扣,需要根據C和M的比例去扣)
	-------------------------------------------------------
	UPDATE
		stgha
	SET
		CapitalAmt = stgha.CapitalAmt + ISNULL(stgha.CapitalWCAmt, 0),
		CapitalCAmt = stgha.CapitalCAmt + (stgha.CapitalWCAmt - ROUND((stgha.CapitalMAmt / stgha.CapitalAmt) * stgha.CapitalWCAmt, 0)), --為了總數是正確的，這樣就不會有誤差
		CapitalMAmt = stgha.CapitalMAmt + ROUND((stgha.CapitalMAmt / stgha.CapitalAmt) * stgha.CapitalWCAmt, 0),
		CapitalWCAmt = 0
	FROM @sTelebetGameHistAmt stgha
	WHERE stgha.CapitalWCAmt < 0;
	--- 

    -- 砌本金 string
    DECLARE @vCursor AS CURSOR;
    SET @vCursor = CURSOR FAST_FORWARD FOR
    SELECT ttd.AmountC / 10000,
           (ttd.AmountCI + ttd.AmountS + ttd.AmountMI) / 10000
    FROM dbo.TelebetTranDtl AS ttd
    WHERE ttd.ActionType IN ( 'TRANSFER_FUND_IN', 'FUND_IN_REQUEST' )
          AND ttd.SysStatus = 'C'
		  AND ttd.AdmissionID = @pAdmissionID
    ORDER BY ttd.CrtTimestamp;
    OPEN @vCursor;
    FETCH NEXT FROM @vCursor
    INTO @vCapitalC,
         @vCapitalM;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF @vCapitalC > 0
            SET @vCapitalStr = CONCAT(@vCapitalStr, FORMAT(@vCapitalC, '0.#'), 'C + ');
        IF @vCapitalM > 0
            SET @vCapitalStr = CONCAT(@vCapitalStr, FORMAT(@vCapitalM, '0.#'), 'M + ');
        FETCH NEXT FROM @vCursor
        INTO @vCapitalC,
             @vCapitalM;
    END;
    CLOSE @vCursor;
    DEALLOCATE @vCursor;
    IF @vCapitalStr <> ''
    BEGIN
        SET @vCapitalStr = SUBSTRING(@vCapitalStr, 0, LEN(@vCapitalStr) - 1);
    END;

	WITH cteAgentLine AS (
		SELECT TOP 1
           ISNULL(a.wAgentCode_Old, '') AS AgentLine
		FROM dbo.TelebetTran                   AS rt
		INNER JOIN RollsMary.dbo.mAgentLevel AS al
			ON rt.AgentCodeIn = al.wAgentCodeIn
			   AND al.wAgentCodeIn = al.wLvlAgentCodeIn
			   AND al.wExpireYearMth = ''
		INNER JOIN RollsMary.dbo.mAgentLevel AS alGrp
			ON al.wShareLevel = alGrp.wShareLevel
			   AND alGrp.wAgentCodeIn = al.wAgentCodeIn
			   AND alGrp.wIsShareGrp = 'Y'
		INNER JOIN RollsMary.dbo.mAgent      AS a
			ON alGrp.wLvlAgentCodeIn = a.wAgentCodeIn
			   AND a.wGroupNo != ''
		WHERE rt.AdmissionID = @pAdmissionID
			  AND al.wExpireYearMth = ''
			  AND alGrp.wExpireYearMth = ''
		ORDER BY alGrp.wAgentLevel DESC
	)
    SELECT ma.wAgentCode_Display AS AgentCode_Display,
           ma.wCName             AS AgentCName,
           tt.AgentCodeIn,
		   cal.AgentLine,
           mc.wTelbCustomerID    AS TelbCustomerID,
           tt.CustomerRID,
           tt.CurrCode,
           @vRolling             AS Rolling,
           @vWinLoss             AS WinLoss,
           -- 離枱 C
           leaveAmt.CapitalCAmt,
           -- 離枱 M
           leaveAmt.CapitalMAmt,
		   -- 離枱 WC
		   leaveAmt.CapitalWCAmt,
           -- 本金
           @vCapitalStr          AS CapitalStr,
           tt.CheckOutDT,
           mu.wCName             AS UpdByCName,
           mu.wUsrId             AS UsrId,
           tt.UpdBy
    FROM dbo.TelebetTran               AS tt
    INNER JOIN RollsMary.dbo.mAgent    AS ma
        ON ma.wAgentCodeIn = tt.AgentCodeIn
    INNER JOIN RollsMary.dbo.mCustomer AS mc
        ON mc.RowID = tt.CustomerRID
    INNER JOIN RollsMary.dbo.mUsr      AS mu
        ON mu.RowID = tt.UpdBy
	INNER JOIN cteAgentLine AS cal ON 1 = 1
	INNER JOIN
		@sTelebetGameHistAmt leaveAmt ON tt.AdmissionID = leaveAmt.AdmissionID
    WHERE tt.AdmissionID = @pAdmissionID;
END;





GO
