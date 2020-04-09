SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[OldspzRecalAgentBal_Old]
(
	/*
		exec [util].[spzRecalAgentBal] 'N'
	*/
	@pUpdate		VARCHAR = 'N'
)
AS
BEGIN
	SET NOCOUNT ON;
	----------------------------------------------------------------------------------------
	-- Skip all trigger
	declare @sContext_info varbinary(128)
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info

	--DECLARE @sRtn TABLE
	-- (
	--	wAgentCodeIn varchar(14),
	--	wCompNo int,
	--	wStoreCashChip numeric(18,6),
	--	wMthInterestAmt numeric(18,6), 
	--	wCapitalAmt numeric(18,6),
	--	wFreezeAmt numeric(18,6),
	--	wYellowAmt numeric(18,6),	
	--	wOperateAmt numeric(18,4),
	--	wHoldChipAmt numeric(18,4),
	--	wCurrCode varchar(3),
	--	wSep nvarchar(5),	
	--	wAgentCodeIn_Cal nvarchar(18),
	--	wCompNo_Cal int,
	--	wCurrCode_Cal nvarchar(5),
	--	wBal_Cal numeric(18,6),
	--	wMthInterestAmt_Cal numeric(18,6), 
	--	wFreezeAmt_Cal numeric(18,6),
	--	wYellowAmt_Cal numeric(18,6),
	--	wCapitalAmt_Cal numeric(18,6),
	--	wHoldChipAmt_Cal numeric(18,4)
	--);

	--SELECT * FROM @sRtn
	----------------------------------------------------------------------------------------
	;WITH cteChipB AS (
		SELECT
			ct.wAgentCodeIn, ct.wCompNo,ct.wCurrCode, SUM(CASE WHEN ct.wTranType='CS' THEN 1 ELSE -1 END * ct.wCashChip ) AS wBal
		FROM
			eChipTran ct WITH (NOLOCK)
		WHERE
			ct.wType = 'B'
		GROUP BY
			ct.wAgentCodeIn, ct.wCompNo,ct.wCurrCode
	), cteChipI AS (
		SELECT
			ct.wAgentCodeIn, ct.wCompNo,ct.wCurrCode, SUM(wCashChip) AS wBal
		FROM
			eChipTran ct WITH (NOLOCK)
		WHERE
			ct.wType = 'I' AND ct.wStatus = 'O' AND ct.wTranType = 'CS'
		GROUP BY
			ct.wAgentCodeIn, ct.wCompNo,ct.wCurrCode
    ), cteCapital AS (
		SELECT
			cap.wAgentCodeIn, cap.wCompNo, cap.wCurrCode,
            wMthInterestAmt = SUM(CASE WHEN wType = 'M' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
            wFreezeAmt = SUM(CASE WHEN wType = 'F' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
            wYellowAmt = SUM(CASE WHEN wType = 'Y' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
            wCapitalAmt = SUM(CASE WHEN (wType = 'S') THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
			wForeignCapitalAmt = SUM(CASE WHEN (wType = 'C') THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
            wHoldChipAmt = SUM(CASE WHEN wType = 'H' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END)
		FROM
			eCapitalTran cap WITH (NOLOCK)
		GROUP BY
			cap.wAgentCodeIn, cap.wCompNo, cap.wCurrCode
	)

    SELECT
    	wAgentCodeIn = ISNULL(ISNULL(ct.wAgentCodeIn, cap.wAgentCodeIn), cti.wAgentCodeIn),
        wCompNo = ISNULL(ISNULL(ct.wCompNo, cap.wCompNo), cti.wCompNo),
		wCurrCode= ISNULL(ISNULL(ct.wCurrCode, cap.wCurrCode), cti.wCurrCode),
        wBal = ROUND(ISNULL(ct.wBal, 0), 4),
        wStoreChip = ISNULL(cti.wBal, 0),
        wMthInterestAmt = ISNULL(cap.wMthInterestAmt,0),
        wFreezeAmt = ISNULL(cap.wFreezeAmt, 0),
        wYellowAmt = ISNULL(cap.wYellowAmt, 0),
        wCapitalAmt = ISNULL(cap.wCapitalAmt, 0),
		wForeignCapitalAmt = ISNULL(cap.wForeignCapitalAmt, 0),
        wHoldChipAmt = ISNULL(cap.wHoldChipAmt, 0)
    INTO
    	#sCalAgentBal
    FROM
    	cteChipB ct
    FULL OUTER JOIN
    	cteChipI cti ON ct.wAgentCodeIn = cti.wAgentCodeIn AND ct.wCompNo = cti.wCompNo AND ct.wCurrCode = cti.wCurrCode
    FULL OUTER JOIN
    	cteCapital cap ON ct.wAgentCodeIn = cap.wAgentCodeIn AND ct.wCompNo = cap.wCompNo AND ct.wCurrCode = cap.wCurrCode

	SELECT 
    	ab.*, wSep = '||', 
		cab.wAgentCodeIn as wAgentCodeIn_Cal, 
		cab.wCompNo as wCompNo_Cal, 
		cab.wCurrCode as wCurrCode_Cal, 
		cab.wBal as wBal_Cal, 
		cab.wMthInterestAmt as wMthInterestAmt_Cal, 
		cab.wFreezeAmt as wFreezeAmt_Cal, 
		cab.wYellowAmt as wYellowAmt_Cal, 
		cab.wCapitalAmt as wCapitalAmt_Cal,
		cab.wForeignCapitalAmt as wForeignCapitalAmt_Cal, 
		cab.wHoldChipAmt as wHoldChipAmt_Cal,
        cab.wStoreChip AS wStoreChip_Cal
    FROM
    	mAgentBal ab WITH (NOLOCK)
    FULL OUTER JOIN 
    	#sCalAgentBal cab ON ab.wAgentCodeIn = cab.wAgentCodeIn AND ab.wCompNo = cab.wCompNo AND ab.wCurrCode = cab.wCurrCode
    WHERE
    	ISNULL(ab.wStoreCashChip, 0) != cab.wBal
    OR
    	ISNULL(ab.wMthInterestAmt, 0) != cab.wMthInterestAmt
    OR
    	ISNULL(ab.wYellowAmt, 0) != cab.wYellowAmt
    OR
    	ISNULL(ab.wCapitalAmt, 0) != cab.wCapitalAmt
	OR
    	ISNULL(ab.wForeignCapitalAmt, 0) != cab.wForeignCapitalAmt
    OR
    	ISNULL(ab.wFreezeAmt, 0) != cab.wFreezeAmt
    OR
    	ISNULL(ab.wHoldChipAmt, 0) != cab.wHoldChipAmt
    OR
    	ISNULL(ab.wStoreChip, 0) != cab.wStoreChip
    OR
    	ab.wAgentCodeIn IS NULL
	ORDER BY 
    	ab.wAgentCodeIn, ab.wCompNo,ab.wCurrCode

	IF (@pUpdate = 'Y') BEGIN
		BEGIN TRY
			BEGIN TRAN
        		SET NOCOUNT OFF;
    			TRUNCATE TABLE mAgentBal;
				INSERT INTO 
            		mAgentBal (wAgentCodeIn, wCompNo, wCurrCode, wStoreCashChip, wMthInterestAmt, wFreezeAmt, wYellowAmt, wCapitalAmt, wHoldChipAmt, wForeignCapitalAmt, wStoreChip) 
				SELECT wAgentCodeIn, wCompNo, wCurrCode, wBal, wMthInterestAmt, wFreezeAmt, wYellowAmt, wCapitalAmt, wHoldChipAmt, wForeignCapitalAmt, wStoreChip FROM #sCalAgentBal;
			COMMIT
		END TRY
		BEGIN CATCH			
			ROLLBACK
		END CATCH						
	END
END


GO
