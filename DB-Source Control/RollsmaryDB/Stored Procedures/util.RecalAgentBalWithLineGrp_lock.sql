SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RecalAgentBalWithLineGrp_lock]
(
	/*
		exec [util].[RecalAgentBalWithLineGrp_lock] 'N'
	*/
	@pUpdate		VARCHAR = 'N'
)
AS
BEGIN
	SET NOCOUNT ON;


    --SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	declare @sContext_info varbinary(128), @sNow DATETIME2    

	-----------------Lock Transfer Centre-----------------------------

	set @sContext_info = cast('canUpdateSystemTable' as varbinary(128))
	set Context_info @sContext_info

	UPDATE st SET st.wValue = 'Y'
	FROM dbo.mSysTable st 
	WHERE wItemCode = 'RECAL_AGENTBAL_LOCK'
	AND @pUpdate = 'Y'

	----------------------------------------------------------------------------------------
	-- Skip all trigger
	
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info
	SET @sNow=getdate()


	--DECLARE @sRtn TABLE
	-- (
	--	wAgentCodeIn		VARCHAR(14),
	--	wCompNo				INT,
	--	wCageCodeIn			VARCHAR(14),
	--	wCounter			VARCHAR(2),
	--	wStoreCashChip		NUMERIC(18,6),
	--	wMthInterestAmt		NUMERIC(18,6), 
	--	wCapitalAmt			NUMERIC(18,6),
	--	wFreezeAmt			NUMERIC(18,6),
	--	wYellowAmt			NUMERIC(18,6),	
	--	wOperateAmt			NUMERIC(18,4),
	--	wHoldChipAmt		NUMERIC(18,4),
	--	wGroupMarkerAmt		NUMERIC(18,4)
	--	wCurrCode			VARCHAR(3),
	--	wSep				NVARCHAR(5),	
	--	wAgentCodeIn_Cal	nvarchar(18),
	--	wCompNo_Cal			INT,
	--	wCurrCode_Cal		NVARCHAR(5),
	--	wBal_Cal			NUMERIC(18,6),
	--	wMthInterestAmt_Cal	NUMERIC(18,6), 
	--	wFreezeAmt_Cal		NUMERIC(18,6),
	--	wYellowAmt_Cal		NUMERIC(18,6),
	--	wCapitalAmt_Cal		NUMERIC(18,6),
	--	wHoldChipAmt_Cal	NUMERIC(18,4)
	--	wGroupMarkerAmt_Cal	NUMERIC(18,4)
	--);

	--SELECT * FROM @sRtn
	----------------------------------------------------------------------------------------
    CREATE TABLE #sCalAgentBal (
		wAgentCodeIn varchar(14) DEFAULT '' NOT NULL,
		wCompNo int NOT NULL,
		wCageCodeIn VARCHAR(14) NOT NULL,
		wCounter VARCHAR(2) NOT NULL,
		wCurrCode varchar(3) DEFAULT N'HKD' NOT NULL,
		wStoreCashChip numeric(18, 6) DEFAULT 0 NOT NULL,
		wMthInterestAmt numeric(18, 6) DEFAULT 0 NULL,
		wCapitalAmt numeric(18, 6) DEFAULT 0 NULL,
		wForeignCapitalAmt numeric(18, 4) DEFAULT 0 NOT NULL,
		wFreezeAmt numeric(18, 6) DEFAULT 0 NULL,
		wYellowAmt numeric(18, 6) DEFAULT 0 NULL,
		wOperateAmt numeric(18, 4) DEFAULT 0 NULL,
		wHoldChipAmt numeric(18, 4) DEFAULT 0 NULL,
		wGroupMarkerAmt numeric(18, 4) DEFAULT 0 NULL,
		wStoreChip numeric(18, 4) DEFAULT 0 NOT NULL,
		wChip_Store numeric(18, 4) DEFAULT 0 NOT NULL,
		wChip_Win numeric(18, 4) DEFAULT 0 NOT NULL,
		wLineGrp nvarchar(10) DEFAULT '' NOT NULL,
		wChip_S_Cash NUMERIC(18,6) DEFAULT 0 NOT NULL,
		wChip_S_CashChip NUMERIC(18,6) DEFAULT 0 NOT NULL,
		wChip_S_Cheque NUMERIC(18,6) DEFAULT 0 NOT NULL,
		wChip_W_Remittance NUMERIC(18,6) DEFAULT 0 NOT NULL,
		wChip_W_Comm NUMERIC(18,6) DEFAULT 0 NOT NULL,
		wChip_W_Win NUMERIC(18,6) DEFAULT 0 NOT NULL,
		-- new
		wChip_S_Cash_New NUMERIC(18,6) DEFAULT 0 NOT NULL,
		wChip_S_CashChip_New NUMERIC(18,6) DEFAULT 0 NOT NULL,
		wChip_S_Cheque_New NUMERIC(18,6) DEFAULT 0 NOT NULL,
		wChip_W_Remittance_New NUMERIC(18,6) DEFAULT 0 NOT NULL,
		wChip_W_Comm_New NUMERIC(18,6) DEFAULT 0 NOT NULL,
		wChip_W_Win_New NUMERIC(18,6) DEFAULT 0 NOT NULL,
		wChip_Discount NUMERIC(18,6) DEFAULT 0 NOT NULL
    )
	ALTER TABLE #sCalAgentBal ADD PRIMARY KEY NONCLUSTERED (wAgentCodeIn, wCompNo, wCageCodeIn, wCounter, wCurrCode, wLineGrp)

	CREATE TABLE #sAgentCurrCode (
		wAgentCodeIn	VARCHAR(14),
		wCurrCode VARCHAR(3)
	)



    
	PRINT CONCAT('Start Time : ',FORMAT(GETDATE(),'yyyy-MM-dd HH:mm:ss:ffffff'))

	;WITH cteAllChipTran AS (
	   SELECT wAgentCodeIn, wCompNo, wCageCodeIn, wCounter, wCurrCode, wTranType, wCashChip, wStoreType, wType, wStatus FROM dbo.eChipTran AS ect WITH (INDEX(PI_eChipTran08), NOLOCK)
	   UNION ALL
	   SELECT wAgentCodeIn, wCompNo, wCageCodeIn, wCounter, wCurrCode, wTranType, wCashChip, wStoreType, wType, wStatus FROM arch.vwChipTran AS vct WITH (NOLOCK)
	), 
	cteAllCapitalTran AS (
	   SELECT wAgentCodeIn, wCompNo, wCageCodeIn, wCounter, wType, wCurrCode, wTranType, wAmount FROM dbo.eCapitalTran AS ect WITH (INDEX(PI_eCapitalTran04), NOLOCK)
	   UNION ALL
	   SELECT wAgentCodeIn, wCompNo, wCageCodeIn, wCounter, wType, wCurrCode, wTranType, wAmount FROM arch.vwCapitalTran AS vct WITH (NOLOCK)
	), cteChipB AS (
		SELECT
			ct.wAgentCodeIn
			,ct.wCompNo
			,ct.wCageCodeIn
			,ct.wCounter
			,ct.wCurrCode
			--,SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END * ct.wCashChip) AS wBal
			--,SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END * ct.wCashChip * CASE WHEN ISNULL(ct.wStoreType,'STORE_C') = 'STORE_C' THEN 1 ELSE 0 END) AS wChip_Store
			--,SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END * ct.wCashChip * CASE WHEN ISNULL(ct.wStoreType,'STORE_C') = 'WIN' THEN 1 ELSE 0 END) AS wChip_Win
			--,ISNULL(mclg.wLineGrp,'') AS wLineGrp
			,SUM(CASE 
					WHEN ct.wTranType = 'CS'
						THEN 1
					ELSE - 1
					END * ct.wCashChip * CASE 
					WHEN ISNULL(ct.wStoreType, 'STORE_C') IN ('CHIP_DIS')		--交易碼不計算總存卡
						THEN 0
					ELSE 1
					END) AS wBal
			,SUM(CASE 
					WHEN ct.wTranType = 'CS'
						THEN 1
					ELSE - 1
					END * ct.wCashChip * CASE 
					WHEN ISNULL(ct.wStoreType, 'STORE_C') IN ('STORE_C')
						THEN 1
					ELSE 0
					END) AS wChip_S_Cash
			,SUM(CASE 
					WHEN ct.wTranType = 'CS'
						THEN 1
					ELSE - 1
					END * ct.wCashChip * CASE 
					WHEN ISNULL(ct.wStoreType, 'STORE_C') IN ('WIN')
						THEN 1
					ELSE 0
					END) AS wChip_W_Win
			,ISNULL(mclg.wLineGrp, '') AS wLineGrp
			,SUM(CASE 
					WHEN ct.wTranType = 'CS'
						THEN 1
					ELSE - 1
					END * ct.wCashChip * CASE 
					WHEN ISNULL(ct.wStoreType, 'STORE_C') IN ('STORE_CC')
						THEN 1
					ELSE 0
					END) AS wChip_S_CashChip
			,SUM(CASE 
					WHEN ct.wTranType = 'CS'
						THEN 1
					ELSE - 1
					END * ct.wCashChip * CASE 
					WHEN ISNULL(ct.wStoreType, 'STORE_C') IN ('STORE_CH')
						THEN 1
					ELSE 0
					END) AS wChip_S_Cheque
			,SUM(CASE 
					WHEN ct.wTranType = 'CS'
						THEN 1
					ELSE - 1
					END * ct.wCashChip * CASE 
					WHEN ISNULL(ct.wStoreType, 'STORE_C') IN ('WIN_R')
						THEN 1
					ELSE 0
					END) AS wChip_W_Remittance
			,SUM(CASE 
					WHEN ct.wTranType = 'CS'
						THEN 1
					ELSE - 1
					END * ct.wCashChip * CASE 
					WHEN ISNULL(ct.wStoreType, 'STORE_C') IN ('WIN_C')
						THEN 1
					ELSE 0
					END) AS wChip_W_Comm
			-- new
			,SUM(CASE 
					WHEN ct.wTranType = 'CS'
						THEN 1
					ELSE - 1
					END * ct.wCashChip * CASE 
					WHEN ISNULL(ct.wStoreType, 'STORE_C') IN ('STORE_C_N')
						THEN 1
					ELSE 0
					END) AS wChip_S_Cash_New
			,SUM(CASE 
					WHEN ct.wTranType = 'CS'
						THEN 1
					ELSE - 1
					END * ct.wCashChip * CASE 
					WHEN ISNULL(ct.wStoreType, 'STORE_C') IN ('STORE_CC_N')
						THEN 1
					ELSE 0
					END) AS wChip_S_CashChip_New
			,SUM(CASE 
					WHEN ct.wTranType = 'CS'
						THEN 1
					ELSE - 1
					END * ct.wCashChip * CASE 
					WHEN ISNULL(ct.wStoreType, 'STORE_C') IN ('STORE_CH_N')
						THEN 1
					ELSE 0
					END) AS wChip_S_Cheque_New
			,SUM(CASE 
					WHEN ct.wTranType = 'CS'
						THEN 1
					ELSE - 1
					END * ct.wCashChip * CASE 
					WHEN ISNULL(ct.wStoreType, 'STORE_C') IN ('WIN_R_N')
						THEN 1
					ELSE 0
					END) AS wChip_W_Remittance_New
			,SUM(CASE 
					WHEN ct.wTranType = 'CS'
						THEN 1
					ELSE - 1
					END * ct.wCashChip * CASE 
					WHEN ISNULL(ct.wStoreType, 'STORE_C') IN ('WIN_C_N')
						THEN 1
					ELSE 0
					END) AS wChip_W_Comm_New
			,SUM(CASE 
					WHEN ct.wTranType = 'CS'
						THEN 1
					ELSE - 1
					END * ct.wCashChip * CASE 
					WHEN ISNULL(ct.wStoreType, 'STORE_C') IN ('WIN_N')
						THEN 1
					ELSE 0
					END) AS wChip_W_Win_New
			,SUM(CASE 
					WHEN ct.wTranType = 'CS'
						THEN 1
					ELSE - 1
					END * ct.wCashChip * CASE 
					WHEN ISNULL(ct.wStoreType, 'STORE_C') IN ('CHIP_DIS')
						THEN 1
					ELSE 0
					END) AS wChip_Discount
		FROM
			cteAllChipTran ct
		inner JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ct.wAgentCodeIn
		LEFT JOIN dbo.mCompanyLineGrp mclg ON ma.wLineGrp = mclg.wLineGrp AND ct.wCompNo = mclg.wCompNo AND ct.wCageCodeIn = mclg.wCageCodeIn AND mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1
		WHERE 
			ct.wType = 'B'
		GROUP BY
			ct.wAgentCodeIn, ct.wCompNo, ct.wCageCodeIn, ct.wCounter, ct.wCurrCode, isnull(mclg.wLineGrp,'') 
	), cteChipI AS (
		SELECT
			ct.wAgentCodeIn,
			ct.wCompNo,
			ct.wCageCodeIn,
			ct.wCounter,
			ct.wCurrCode,
			SUM(ct.wCashChip) AS wBal,
			ISNULL(mclg.wLineGrp, '') AS wLineGrp
		FROM
			cteAllChipTran ct
		inner JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ct.wAgentCodeIn
		LEFT JOIN dbo.mCompanyLineGrp mclg ON ma.wLineGrp = mclg.wLineGrp AND ct.wCompNo = mclg.wCompNo AND ct.wCageCodeIn = mclg.wCageCodeIn AND mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1
		WHERE
			ct.wType = 'I' AND ct.wStatus = 'O' AND ct.wTranType = 'CS'
		GROUP BY
			ct.wAgentCodeIn, ct.wCompNo, ct.wCageCodeIn, ct.wCounter, ct.wCurrCode, isnull(mclg.wLineGrp,'') 
    ), cteCapital AS (
		SELECT
			cap.wAgentCodeIn, cap.wCompNo, cap.wCageCodeIn, cap.wCounter, cap.wCurrCode,
            wMthInterestAmt = SUM(CASE WHEN cap.wType = 'M' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
            wFreezeAmt = SUM(CASE WHEN cap.wType = 'F' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
            wYellowAmt = SUM(CASE WHEN cap.wType = 'Y' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
            wCapitalAmt = SUM(CASE WHEN (cap.wType = 'S') THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
			wForeignCapitalAmt = SUM(CASE WHEN (cap.wType = 'C') THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
            wHoldChipAmt = SUM(CASE WHEN cap.wType = 'H' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
			wGroupMarkerAmt = SUM(CASE WHEN cap.wType = 'G' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
			ISNULL(mclg.wLineGrp,'') AS wLineGrp
		FROM
			cteAllCapitalTran cap		
		inner JOIN dbo.mAgent ma ON ma.wAgentCodeIn = cap.wAgentCodeIn
		LEFT JOIN dbo.mCompanyLineGrp mclg ON ma.wLineGrp = mclg.wLineGrp AND cap.wCompNo = mclg.wCompNo AND cap.wCageCodeIn = mclg.wCageCodeIn
		AND mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1
		GROUP BY
			cap.wAgentCodeIn, cap.wCompNo, cap.wCageCodeIn, cap.wCounter, cap.wCurrCode, isnull(mclg.wLineGrp,'') 
	), cteFullAgent AS (
		SELECT FullLst.wAgentCodeIn, FullLst.wCompNo, FullLst.wCageCodeIn, FullLst.wCounter, FullLst.wCurrCode, FullLst.wLineGrp 
		FROM(
			SELECT cteChipB.wAgentCodeIn, cteChipB.wCompNo, cteChipB.wCageCodeIn, cteChipB.wCounter, cteChipB.wCurrCode, cteChipB.wLineGrp FROM cteChipB
			UNION
			SELECT cteChipI.wAgentCodeIn, cteChipI.wCompNo, cteChipI.wCageCodeIn, cteChipI.wCounter, cteChipI.wCurrCode, cteChipI.wLineGrp FROM cteChipI      
			UNION
			SELECT cteCapital.wAgentCodeIn, cteCapital.wCompNo, cteCapital.wCageCodeIn, cteCapital.wCounter, cteCapital.wCurrCode, cteCapital.wLineGrp FROM cteCapital      
		) AS FullLst
		GROUP BY FullLst.wAgentCodeIn, FullLst.wCompNo, FullLst.wCageCodeIn, FullLst.wCounter, FullLst.wCurrCode, FullLst.wLineGrp
	)

	INSERT 
    	#sCalAgentBal 
		(wAgentCodeIn, wCompNo, wCageCodeIn, wCounter, wCurrCode, wStoreCashChip, wMthInterestAmt, wCapitalAmt, wForeignCapitalAmt, wFreezeAmt, wYellowAmt, wHoldChipAmt, wGroupMarkerAmt, wStoreChip, wChip_Store, wChip_Win, wLineGrp, wChip_S_Cash, wChip_S_CashChip, wChip_S_Cheque, wChip_W_Remittance, wChip_W_Comm, wChip_W_Win,
		wChip_S_Cash_New, wChip_S_CashChip_New, wChip_S_Cheque_New, wChip_W_Remittance_New, wChip_W_Comm_New, wChip_W_Win_New, wChip_Discount)
    SELECT
    	wAgentCodeIn = fa.wAgentCodeIn,
        wCompNo = fa.wCompNo,
		wCageCodeIn = fa.wCageCodeIn,
		wCounter = fa.wCounter,
		wCurrCode= fa.wCurrCode,
        wBal = ROUND(ISNULL(ct.wBal, 0), 4),
        wMthInterestAmt = ISNULL(cap.wMthInterestAmt,0),
        wCapitalAmt = ISNULL(cap.wCapitalAmt, 0),
		wForeignCapitalAmt = ISNULL(cap.wForeignCapitalAmt, 0),
        wFreezeAmt = ISNULL(cap.wFreezeAmt, 0),
        wYellowAmt = ISNULL(cap.wYellowAmt, 0),
        wHoldChipAmt = ISNULL(cap.wHoldChipAmt, 0),
		wGroupMarkerAmt = ISNULL(cap.wGroupMarkerAmt, 0),
        wStoreChip = ISNULL(cti.wBal, 0),
		wChip_Store = ISNULL(ct.wChip_S_Cash,0)
						+ ISNULL(ct.wChip_S_CashChip,0)
						+ ISNULL(ct.wChip_S_Cheque,0)
						+ ISNULL(ct.wChip_W_Remittance,0)
						-- new
						+ ISNULL(ct.wChip_S_Cash_New,0)
						+ ISNULL(ct.wChip_S_CashChip_New,0)
						+ ISNULL(ct.wChip_S_Cheque_New,0)
						+ ISNULL(ct.wChip_W_Remittance_New,0),
		wChip_Win = ISNULL(ct.wChip_W_Comm,0)
						+ ISNULL(ct.wChip_W_Win,0)
						-- new
						+ ISNULL(ct.wChip_W_Comm_New,0)
						+ ISNULL(ct.wChip_W_Win_New,0),
		wLineGrp = (fa.wLineGrp),
		wChip_S_Cash = ISNULL(ct.wChip_S_Cash,0),
		wChip_S_CashChip = ISNULL(ct.wChip_S_CashChip,0),
		wChip_S_Cheque = ISNULL(ct.wChip_S_Cheque,0),
		wChip_W_Remittance = ISNULL(ct.wChip_W_Remittance,0),
		wChip_W_Comm = ISNULL(ct.wChip_W_Comm,0),
		wChip_W_Win = ISNULL(ct.wChip_W_Win,0),
		-- new
		wChip_S_Cash_New = ISNULL(ct.wChip_S_Cash_New, 0),
		wChip_S_CashChip_New = ISNULL(ct.wChip_S_CashChip_New, 0),
		wChip_S_Cheque_New = ISNULL(ct.wChip_S_Cheque_New, 0),
		wChip_W_Remittance_New = ISNULL(ct.wChip_W_Remittance_New, 0),
		wChip_W_Comm_New = ISNULL(ct.wChip_W_Comm_New, 0),
		wChip_W_Win_New = ISNULL(ct.wChip_W_Win_New, 0),
		wChip_Discount = ISNULL(ct.wChip_Discount, 0)
    FROM
		cteFullAgent fa
	FULL  OUTER JOIN 
    	cteChipB ct ON fa.wAgentCodeIn = ct.wAgentCodeIn AND fa.wCompNo = ct.wCompNo AND fa.wCageCodeIn = ct.wCageCodeIn AND fa.wCounter = ct.wCounter AND fa.wCurrCode = ct.wCurrCode AND ISNULL(fa.wLineGrp,'') = ISNULL(ct.wLineGrp,'')
    FULL OUTER JOIN
    	cteChipI cti ON fa.wAgentCodeIn = cti.wAgentCodeIn AND fa.wCompNo = cti.wCompNo AND fa.wCageCodeIn = cti.wCageCodeIn AND fa.wCounter = cti.wCounter AND fa.wCurrCode = cti.wCurrCode AND ISNULL(fa.wLineGrp,'') = ISNULL(cti.wLineGrp,'')
    FULL OUTER JOIN
    	cteCapital cap ON fa.wAgentCodeIn = cap.wAgentCodeIn AND fa.wCompNo = cap.wCompNo AND fa.wCageCodeIn = cap.wCageCodeIn AND fa.wCounter = cap.wCounter AND fa.wCurrCode = cap.wCurrCode AND ISNULL(fa.wLineGrp,'') = ISNULL(cap.wLineGrp,'')
	WHERE 
		fa.wAgentCodeIn IS NOT NULL

		
	SELECT 
    	ab.*, wSep = '||', 
		cab.wAgentCodeIn as wAgentCodeIn_Cal, 
		cab.wCompNo as wCompNo_Cal, 
		cab.wCageCodeIn AS wCageCodeIn_Cal,
		cab.wCounter AS wCounter_Cal,
		cab.wCurrCode as wCurrCode_Cal, 
		cab.wStoreCashChip as wStoreCashChip_Cal, 
		cab.wMthInterestAmt as wMthInterestAmt_Cal, 
		cab.wCapitalAmt as wCapitalAmt_Cal,
		cab.wForeignCapitalAmt as wForeignCapitalAmt_Cal,
		cab.wFreezeAmt as wFreezeAmt_Cal, 
		cab.wYellowAmt as wYellowAmt_Cal, 
		cab.wOperateAmt as wOperateAmt_Cal,
		cab.wHoldChipAmt as wHoldChipAmt_Cal,
		cab.wGroupMarkerAmt as wGroupMarkerAmt_Cal,
        cab.wStoreChip AS wStoreChip_Cal,
		cab.wChip_Store AS wChip_Store_Cal,
		cab.wChip_Win AS wChip_Win_Cal,
		cab.wLineGrp
		,cab.wChip_S_Cash
		,cab.wChip_S_CashChip
		,cab.wChip_S_Cheque
		,cab.wChip_W_Remittance
		,cab.wChip_W_Comm
		,cab.wChip_W_Win
		-- new
		,cab.wChip_S_Cash_New
		,cab.wChip_S_CashChip_New
		,cab.wChip_S_Cheque_New
		,cab.wChip_W_Remittance_New
		,cab.wChip_W_Comm_New
		,cab.wChip_W_Win_New
		,cab.wChip_Discount
    FROM
    	dbo.mAgentBal ab WITH (NOLOCK)
    FULL OUTER JOIN 
    	#sCalAgentBal cab ON ab.wAgentCodeIn = cab.wAgentCodeIn AND ab.wCompNo = cab.wCompNo AND ab.wCageCodeIn = cab.wCageCodeIn AND ab.wCounter = cab.wCounter AND ab.wCurrCode = cab.wCurrCode AND ab.wLineGrp = cab.wLineGrp
    WHERE
    	ISNULL(ab.wStoreCashChip, 0) != cab.wStoreCashChip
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
    	ISNULL(ab.wGroupMarkerAmt, 0) != cab.wGroupMarkerAmt
    OR
    	ISNULL(ab.wStoreChip, 0) != cab.wStoreChip
	OR
    	ISNULL(ab.wChip_Store, 0) != cab.wChip_Store
	OR
    	ISNULL(ab.wChip_Win, 0) != cab.wChip_Win
	OR
    	ISNULL(ab.wChip_S_Cash, 0) != cab.wChip_S_Cash
	OR
    	ISNULL(ab.wChip_S_CashChip, 0) != cab.wChip_S_CashChip
	OR
    	ISNULL(ab.wChip_S_Cheque, 0) != cab.wChip_S_Cheque
	OR
    	ISNULL(ab.wChip_W_Remittance, 0) != cab.wChip_W_Remittance
	OR
    	ISNULL(ab.wChip_W_Comm, 0) != cab.wChip_W_Comm
	OR
    	ISNULL(ab.wChip_W_Win, 0) != cab.wChip_W_Win
	OR
    	ISNULL(ab.wChip_S_Cash_New, 0) != cab.wChip_S_Cash_New
	OR
    	ISNULL(ab.wChip_S_CashChip_New, 0) != cab.wChip_S_CashChip_New
	OR
    	ISNULL(ab.wChip_S_Cheque_New, 0) != cab.wChip_S_Cheque_New
	OR
    	ISNULL(ab.wChip_W_Remittance_New, 0) != cab.wChip_W_Remittance_New
	OR
    	ISNULL(ab.wChip_W_Comm_New, 0) != cab.wChip_W_Comm_New
	OR
    	ISNULL(ab.wChip_W_Win_New, 0) != cab.wChip_W_Win_New
	OR
    	ISNULL(ab.wChip_Discount, 0) != cab.wChip_Discount
    OR
    	ab.wAgentCodeIn IS NULL
	ORDER BY 
    	ab.wAgentCodeIn, ab.wCompNo, ab.wCageCodeIn, ab.wCounter, ab.wCurrCode, ab.wLineGrp

	
		
	--- Keep Log
	IF (@pUpdate = 'N')BEGIN
	BEGIN TRY
		Insert into dbo.zRecalAgentBalLog
			(wCurDateTime, wIsUpdate, wAgentCodeIn, wCompNo, wCageCodeIn, wCounter, wCurrCode, wStoreCashChip, wMthInterestAmt, wCapitalAmt, wForeignCapitalAmt, wFreezeAmt, 
			 wYellowAmt, wOperateAmt, wHoldChipAmt, wGroupMarkerAmt, wStoreChip, wChip_Store, wChip_Win, wLineGrp, wChip_S_Cash, wChip_S_CashChip, wChip_S_Cheque, wChip_W_Remittance, wChip_W_Comm, wChip_W_Win,
			 wChip_S_Cash_New, wChip_S_CashChip_New, wChip_S_Cheque_New, wChip_W_Remittance_New, wChip_W_Comm_New, wChip_W_Win_New, wChip_Discount)
		Select 
			@sNow, @pUpdate, cab.wAgentCodeIn, cab.wCompNo, cab.wCageCodeIn, cab.wCounter, cab.wCurrCode, cab.wStoreCashChip, cab.wMthInterestAmt, cab.wCapitalAmt, cab.wForeignCapitalAmt, cab.wFreezeAmt, 
			 cab.wYellowAmt, cab.wOperateAmt, cab.wHoldChipAmt, cab.wGroupMarkerAmt, cab.wStoreChip, cab.wChip_Store, cab.wChip_Win, cab.wLineGrp, cab.wChip_S_Cash, cab.wChip_S_CashChip, cab.wChip_S_Cheque, cab.wChip_W_Remittance, cab.wChip_W_Comm, cab.wChip_W_Win,
			 cab.wChip_S_Cash_New, cab.wChip_S_CashChip_New, cab.wChip_S_Cheque_New, cab.wChip_W_Remittance_New, cab.wChip_W_Comm_New, cab.wChip_W_Win_New, cab.wChip_Discount
    	FROM dbo.mAgentBal ab WITH (NOLOCK)
		FULL OUTER JOIN 
    		#sCalAgentBal cab ON ab.wAgentCodeIn = cab.wAgentCodeIn AND ab.wCompNo = cab.wCompNo AND ab.wCageCodeIn = cab.wCageCodeIn AND ab.wCounter = cab.wCounter AND ab.wCurrCode = cab.wCurrCode AND ab.wLineGrp = cab.wLineGrp
		WHERE
    		ISNULL(ab.wStoreCashChip, 0) != cab.wStoreCashChip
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
			ISNULL(ab.wGroupMarkerAmt, 0) != cab.wGroupMarkerAmt
		OR
    		ISNULL(ab.wStoreChip, 0) != cab.wStoreChip
		OR
    		ISNULL(ab.wChip_Store, 0) != cab.wChip_Store
		OR
    		ISNULL(ab.wChip_Win, 0) != cab.wChip_Win
		OR
			ISNULL(ab.wChip_S_Cash, 0) != cab.wChip_S_Cash
		OR
			ISNULL(ab.wChip_S_CashChip, 0) != cab.wChip_S_CashChip
		OR
			ISNULL(ab.wChip_S_Cheque, 0) != cab.wChip_S_Cheque
		OR
			ISNULL(ab.wChip_W_Remittance, 0) != cab.wChip_W_Remittance
		OR
			ISNULL(ab.wChip_W_Comm, 0) != cab.wChip_W_Comm
		OR
			ISNULL(ab.wChip_W_Win, 0) != cab.wChip_W_Win
		OR
			ISNULL(ab.wChip_S_Cash_New, 0) != cab.wChip_S_Cash_New
		OR
			ISNULL(ab.wChip_S_CashChip_New, 0) != cab.wChip_S_CashChip_New
		OR
			ISNULL(ab.wChip_S_Cheque_New, 0) != cab.wChip_S_Cheque_New
		OR
			ISNULL(ab.wChip_W_Remittance_New, 0) != cab.wChip_W_Remittance_New
		OR
			ISNULL(ab.wChip_W_Comm_New, 0) != cab.wChip_W_Comm_New
		OR
			ISNULL(ab.wChip_W_Win_New, 0) != cab.wChip_W_Win_New
		OR
			ISNULL(ab.wChip_Discount, 0) != cab.wChip_Discount
		OR
    		ab.wAgentCodeIn IS NULL
		ORDER BY 
    		ab.wAgentCodeIn, ab.wCompNo, ab.wCageCodeIn, ab.wCounter, ab.wCurrCode, ab.wLineGrp
	END TRY
	BEGIN CATCH	
	END CATCH
	END  
		
	PRINT CONCAT('End Time : ',FORMAT(GETDATE(),'yyyy-MM-dd HH:mm:ss:ffffff'))

	--- Start Update
	IF (@pUpdate = 'Y') BEGIN
		
		BEGIN TRY
			BEGIN TRAN
        		SET NOCOUNT OFF;
				PRINT CONCAT('Start Update Time : ',FORMAT(GETDATE(),'yyyy-MM-dd HH:mm:ss:ffffff'))
				
				--Log---------------------------------------------------------------------------------------------------------------------------------
				Insert into dbo.zRecalAgentBalLog
					(wCurDateTime, wIsUpdate, wAgentCodeIn, wCompNo, wCageCodeIn, wCounter, wCurrCode, wStoreCashChip, wMthInterestAmt, wCapitalAmt, wForeignCapitalAmt, wFreezeAmt, 
					 wYellowAmt, wOperateAmt, wHoldChipAmt, wGroupMarkerAmt, wStoreChip, wChip_Store, wChip_Win, wLineGrp, wChip_S_Cash, wChip_S_CashChip, wChip_S_Cheque, wChip_W_Remittance, wChip_W_Comm, wChip_W_Win,
					 wChip_S_Cash_New, wChip_S_CashChip_New, wChip_S_Cheque_New, wChip_W_Remittance_New, wChip_W_Comm_New, wChip_W_Win_New, wChip_Discount)
				Select 
					@sNow, @pUpdate, cab.wAgentCodeIn, cab.wCompNo, cab.wCageCodeIn, cab.wCounter, cab.wCurrCode, cab.wStoreCashChip, cab.wMthInterestAmt, cab.wCapitalAmt, cab.wForeignCapitalAmt, cab.wFreezeAmt, 
					 cab.wYellowAmt, cab.wOperateAmt, cab.wHoldChipAmt, cab.wGroupMarkerAmt, cab.wStoreChip, cab.wChip_Store, cab.wChip_Win, cab.wLineGrp, cab.wChip_S_Cash, cab.wChip_S_CashChip, cab.wChip_S_Cheque, cab.wChip_W_Remittance, cab.wChip_W_Comm, cab.wChip_W_Win,
					 cab.wChip_S_Cash_New, cab.wChip_S_CashChip_New, cab.wChip_S_Cheque_New, cab.wChip_W_Remittance_New, cab.wChip_W_Comm_New, cab.wChip_W_Win_New, cab.wChip_Discount
    			FROM dbo.mAgentBal ab WITH (NOLOCK)
				FULL OUTER JOIN 
    				#sCalAgentBal cab ON ab.wAgentCodeIn = cab.wAgentCodeIn AND ab.wCompNo = cab.wCompNo AND ab.wCageCodeIn = cab.wCageCodeIn AND ab.wCounter = cab.wCounter AND ab.wCurrCode = cab.wCurrCode AND ab.wLineGrp = cab.wLineGrp
				WHERE
    				ISNULL(ab.wStoreCashChip, 0) != cab.wStoreCashChip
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
					ISNULL(ab.wGroupMarkerAmt, 0) != cab.wGroupMarkerAmt
				OR
    				ISNULL(ab.wStoreChip, 0) != cab.wStoreChip
				OR
    				ISNULL(ab.wChip_Store, 0) != cab.wChip_Store
				OR
    				ISNULL(ab.wChip_Win, 0) != cab.wChip_Win
				OR
					ISNULL(ab.wChip_S_Cash, 0) != cab.wChip_S_Cash
				OR
					ISNULL(ab.wChip_S_CashChip, 0) != cab.wChip_S_CashChip
				OR
					ISNULL(ab.wChip_S_Cheque, 0) != cab.wChip_S_Cheque
				OR
					ISNULL(ab.wChip_W_Remittance, 0) != cab.wChip_W_Remittance
				OR
					ISNULL(ab.wChip_W_Comm, 0) != cab.wChip_W_Comm
				OR
					ISNULL(ab.wChip_W_Win, 0) != cab.wChip_W_Win
				OR
					ISNULL(ab.wChip_S_Cash_New, 0) != cab.wChip_S_Cash_New
				OR
					ISNULL(ab.wChip_S_CashChip_New, 0) != cab.wChip_S_CashChip_New
				OR
					ISNULL(ab.wChip_S_Cheque_New, 0) != cab.wChip_S_Cheque_New
				OR
					ISNULL(ab.wChip_W_Remittance_New, 0) != cab.wChip_W_Remittance_New
				OR
					ISNULL(ab.wChip_W_Comm_New, 0) != cab.wChip_W_Comm_New
				OR
					ISNULL(ab.wChip_W_Win_New, 0) != cab.wChip_W_Win_New
				OR
					ISNULL(ab.wChip_Discount, 0) != cab.wChip_Discount
				OR
    				ab.wAgentCodeIn IS NULL
				ORDER BY 
    				ab.wAgentCodeIn, ab.wCompNo, ab.wCageCodeIn, ab.wCounter, ab.wCurrCode, ab.wLineGrp

				-----------------------------------------------------------------------------------------------------------------------------------

				DELETE ab
				FROM dbo.mAgentBal ab
				LEFT JOIN #sCalAgentBal cal
					ON ab.wAgentCodeIn = cal.wAgentCodeIn
						AND ab.wCompNo = cal.wCompNo
						AND ab.wCageCodeIn = cal.wCageCodeIn
						AND ab.wCounter = cal.wCounter
						AND ab.wCurrCode = cal.wCurrCode
						AND ISNULL(ab.wLineGrp, '') = ISNULL(cal.wLineGrp, '')
				WHERE cal.wAgentCodeIn IS NULL

				INSERT dbo.mAgentBal (
					wAgentCodeIn,
					wCompNo,
					wCageCodeIn,
					wCounter,
					wCurrCode,
					wStoreCashChip,
					wMthInterestAmt,
					wCapitalAmt,
					wForeignCapitalAmt,
					wFreezeAmt,
					wYellowAmt,
					wOperateAmt,
					wHoldChipAmt,
					wGroupMarkerAmt,
					wStoreChip,
					wChip_Store,
					wChip_Win,
					wLineGrp,
					wChip_S_Cash,
					wChip_S_CashChip,
					wChip_S_Cheque,
					wChip_W_Remittance,
					wChip_W_Comm,
					wChip_W_Win,
					wChip_S_Cash_New, 
					wChip_S_CashChip_New, 
					wChip_S_Cheque_New, 
					wChip_W_Remittance_New, 
					wChip_W_Comm_New, 
					wChip_W_Win_New,
					wChip_Discount
					)
				SELECT cal.wAgentCodeIn,
					cal.wCompNo,
					cal.wCageCodeIn,
					cal.wCounter,
					cal.wCurrCode,
					cal.wStoreCashChip,
					cal.wMthInterestAmt,
					cal.wCapitalAmt,
					cal.wForeignCapitalAmt,
					cal.wFreezeAmt,
					cal.wYellowAmt,
					cal.wOperateAmt,
					cal.wHoldChipAmt,
					cal.wGroupMarkerAmt,
					cal.wStoreChip,
					cal.wChip_Store,
					cal.wChip_Win,
					cal.wLineGrp,
					cal.wChip_S_Cash,
					cal.wChip_S_CashChip,
					cal.wChip_S_Cheque,
					cal.wChip_W_Remittance,
					cal.wChip_W_Comm,
					cal.wChip_W_Win,
					cal.wChip_S_Cash_New, 
					cal.wChip_S_CashChip_New, 
					cal.wChip_S_Cheque_New, 
					cal.wChip_W_Remittance_New, 
					cal.wChip_W_Comm_New, 
					cal.wChip_W_Win_New,
					cal.wChip_Discount
				FROM #sCalAgentBal cal
				LEFT JOIN dbo.mAgentBal ab
					ON ab.wAgentCodeIn = cal.wAgentCodeIn
						AND ab.wCompNo = cal.wCompNo
						AND ab.wCageCodeIn = cal.wCageCodeIn
						AND ab.wCounter = cal.wCounter
						AND ab.wCurrCode = cal.wCurrCode
						AND ab.wLineGrp = cal.wLineGrp
				WHERE ab.wAgentCodeIn IS NULL

				UPDATE ab
				SET ab.wStoreCashChip = cal.wStoreCashChip,
					ab.wMthInterestAmt = cal.wMthInterestAmt,
					ab.wCapitalAmt = cal.wCapitalAmt,
					ab.wForeignCapitalAmt = cal.wForeignCapitalAmt,
					ab.wFreezeAmt = cal.wFreezeAmt,
					ab.wYellowAmt = cal.wYellowAmt,
					ab.wOperateAmt = cal.wOperateAmt,
					ab.wHoldChipAmt = cal.wHoldChipAmt,
					ab.wGroupMarkerAmt = cal.wGroupMarkerAmt,
					ab.wStoreChip = cal.wStoreChip,
					ab.wChip_Store = cal.wChip_Store,
					ab.wChip_Win = cal.wChip_Win,
					ab.wChip_S_Cash = cal.wChip_S_Cash,
					ab.wChip_S_CashChip = cal.wChip_S_CashChip,
					ab.wChip_S_Cheque = cal.wChip_S_Cheque,
					ab.wChip_W_Remittance = cal.wChip_W_Remittance,
					ab.wChip_W_Comm = cal.wChip_W_Comm,
					ab.wChip_W_Win = cal.wChip_W_Win,
					ab.wChip_S_Cash_New = cal.wChip_S_Cash_New,
					ab.wChip_S_CashChip_New = cal.wChip_S_CashChip_New,
					ab.wChip_S_Cheque_New = cal.wChip_S_Cheque_New,
					ab.wChip_W_Remittance_New = cal.wChip_W_Remittance_New,
					ab.wChip_W_Comm_New = cal.wChip_W_Comm_New,
					ab.wChip_W_Win_New = cal.wChip_W_Win_New,
					ab.wChip_Discount = cal.wChip_Discount
				FROM dbo.mAgentBal ab
				INNER JOIN #sCalAgentBal cal
					ON ab.wAgentCodeIn = cal.wAgentCodeIn
						AND ab.wCompNo = cal.wCompNo
						AND ab.wCageCodeIn = cal.wCageCodeIn
						AND ab.wCounter = cal.wCounter
						AND ab.wCurrCode = cal.wCurrCode
						AND ab.wLineGrp = cal.wLineGrp
				WHERE ab.wStoreCashChip != cal.wStoreCashChip
					OR ab.wMthInterestAmt != cal.wMthInterestAmt
					OR ab.wCapitalAmt != cal.wCapitalAmt
					OR ab.wForeignCapitalAmt != cal.wForeignCapitalAmt
					OR ab.wFreezeAmt != cal.wFreezeAmt
					OR ab.wYellowAmt != cal.wYellowAmt
					OR ab.wOperateAmt != cal.wOperateAmt
					OR ab.wHoldChipAmt != cal.wHoldChipAmt
					OR ab.wGroupMarkerAmt != cal.wGroupMarkerAmt
					OR ab.wStoreChip != cal.wStoreChip
					OR ab.wChip_Store != cal.wChip_Store
					OR ab.wChip_Win != cal.wChip_Win
					OR ab.wChip_S_Cash <> cal.wChip_S_Cash
					OR ab.wChip_S_CashChip <> cal.wChip_S_CashChip
					OR ab.wChip_S_Cheque <> cal.wChip_S_Cheque
					OR ab.wChip_W_Remittance <> cal.wChip_W_Remittance
					OR ab.wChip_W_Comm <> cal.wChip_W_Comm
					OR ab.wChip_W_Win <> cal.wChip_W_Win
					OR ab.wChip_S_Cash_New <> cal.wChip_S_Cash_New
					OR ab.wChip_S_CashChip_New <> cal.wChip_S_CashChip_New
					OR ab.wChip_S_Cheque_New <> cal.wChip_S_Cheque_New
					OR ab.wChip_W_Remittance_New <> cal.wChip_W_Remittance_New
					OR ab.wChip_W_Comm_New <> cal.wChip_W_Comm_New
					OR ab.wChip_W_Win_New <> cal.wChip_W_Win_New
					OR ab.wChip_Discount <> cal.wChip_Discount

		

					-- UPDATE mAgentBalDtl	 -----------------------------------------------------				
					;WITH cteAgentList AS (
					SELECT DISTINCT scab.wAgentCodeIn FROM #sCalAgentBal AS scab
					)
					INSERT INTO #sAgentCurrCode
					(
						wAgentCodeIn,
						wCurrCode
					)
					SELECT scab.wAgentCodeIn, mc.wCurrCode FROM cteAgentList AS scab
					LEFT JOIN dbo.mCurrency AS mc
					ON 1 = 1
							

					IF (
						SELECT COUNT(1) FROM #sAgentCurrCode sacc
						LEFT JOIN dbo.mAgentBalDtl mabd
						ON sacc.wCurrCode = mabd.wCurrCode
						AND mabd.wAgentCodeIn = sacc.wAgentCodeIn
						WHERE mabd.wAgentCodeIn IS NULL
					) > 0
					BEGIN
						INSERT INTO dbo.mAgentBalDtl
						(
							wAgentCodeIn,
							wCurDateTime,
							wCurrCode,
							wSCC_Bal_before,
							wSCC_Bal_after,
							wBal
						)
						SELECT 
						sacc.wAgentCodeIn AS wAgentCodeIn,
						'2020-07-10 00:00:00.0000000' AS wCurDateTime,
						sacc.wCurrCode AS wCurrCode,
						0 AS wSCC_Bal_before,
						0 AS wSCC_Bal_after,
						0 AS wBal
						FROM #sAgentCurrCode sacc
						LEFT JOIN dbo.mAgentBalDtl mabd
							ON sacc.wCurrCode = mabd.wCurrCode
							AND mabd.wAgentCodeIn = sacc.wAgentCodeIn
						WHERE mabd.wAgentCodeIn IS NULL

					END

					
					;WITH ctea AS (
						SELECT 
						mab.wAgentCodeIn, 
						mab.wCurrCode, 
						SUM(mab.wStoreCashChip) AS wBal,  
						SUM(mab.wChip_S_Cash + mab.wChip_S_CashChip + mab.wChip_S_Cheque + mab.wChip_W_Comm + mab.wChip_W_Remittance + mab.wChip_W_Win) AS wSCC_Bal_Before,
						SUM(mab.wChip_S_Cash_New + mab.wChip_S_CashChip_New + mab.wChip_S_Cheque_New + mab.wChip_W_Comm_New + mab.wChip_W_Remittance_New + mab.wChip_W_Win_New) AS wSCC_Bal_After
						FROM dbo.mAgentBal mab 
						GROUP BY mab.wAgentCodeIn, mab.wCurrCode
					)
					UPDATE dtl SET
					dtl.wCurDateTime = @sNow,
					dtl.wSCC_Bal_before = a.wSCC_Bal_Before,
					dtl.wSCC_Bal_after = a.wSCC_Bal_After,
					dtl.wBal = a.wBal
					FROM dbo.mAgentBalDtl dtl
					INNER JOIN ctea a
					ON dtl.wAgentCodeIn = a.wAgentCodeIn
					AND dtl.wCurrCode = a.wCurrCode
					WHERE dtl.wSCC_Bal_before <> a.wSCC_Bal_Before
					OR dtl.wSCC_Bal_after <> a.wSCC_Bal_After
					OR dtl.wBal <> a.wBal

					--------------------------------------------------------------------------------------------------------

					
				PRINT CONCAT('End Update Time : ',FORMAT(GETDATE(),'yyyy-MM-dd HH:mm:ss:ffffff'))
			COMMIT
		END TRY
		BEGIN CATCH			
			ROLLBACK
			PRINT 'rollback'
		END CATCH						
						
	END


	-----------------UnLock Transfer Centre-----------------------------
	set @sContext_info = cast('canUpdateSystemTable' as varbinary(128))
	set Context_info @sContext_info

	UPDATE st SET st.wValue = 'N'
	FROM dbo.mSysTable st 
	WHERE wItemCode = 'RECAL_AGENTBAL_LOCK'
    -----------------UnLock Transfer Centre-----------------------------

	IF OBJECT_ID('tempdb..#sCalAgent') IS NOT NULL
	DROP TABLE #sCalAgent

	IF OBJECT_ID('tempdb..#sCalAgentBal') IS NOT NULL
    DROP TABLE #sCalAgentBal

	IF OBJECT_ID('tempdb..#sAgentCurrCode') IS NOT NULL
    DROP TABLE #sAgentCurrCode
	
END


GO
