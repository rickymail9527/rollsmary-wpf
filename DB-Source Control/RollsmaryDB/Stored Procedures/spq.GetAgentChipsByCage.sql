SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentChipsByCage] (
	@pAgentCodeIn AS VARCHAR(14)
	,@pLocationGrp AS VARCHAR(15)
	,@pCurrCode AS VARCHAR(3) = ''
	,@puserRid AS VARCHAR(15)
	)
AS
BEGIN
	SET NOCOUNT ON;

	-- Change ph 01 to ph 02
	IF (ISNULL(@pLocationGrp,'') = 'philip01')
	BEGIN
		SET @pLocationGrp = 'philip02'
	END  

	IF ISNULL(@pCurrCode, '') = ''
	BEGIN
		SELECT TOP 1 @pCurrCode = wCurrCode
		FROM mCompany
		WHERE CASE WHEN wCompNo = 30 THEN 'philip02' ELSE wLocationGrp END = @pLocationGrp
			AND wStatus = 'A'
		ORDER BY wMain DESC
			,wCompNo
	END

	DECLARE @sUserLineGrp NVARCHAR(10) = (
			SELECT wLineGrp
			FROM mUsr
			WHERE RowID = @puserRid
				AND wStatus = 'ACTIVE'
			)
		,@sAgentLineGrp NVARCHAR(10) = (
			SELECT wLineGrp
			FROM mAgent
			WHERE wAgentCodeIn = @pAgentCodeIn
			);

	WITH cteHasRight
	AS (
		SELECT wCompNo
			,clg.wLineGrp
			,clg.wCounterExcludeLineGrp
			,wHasRight = CASE 
				-- CASE 1  太陽城情況, 
				--	1, 因部份內容存卡wLineGrp = '', 但內容存卡太陽城有full access
				--	2, Agent的線頭於該場有櫃檯, 無權限
				-- CASE 2  外線情況
				--  1, Agent Line Grp一定要用User一樣,
				--	2, 讓場地要有外櫃counter
				WHEN @sUserLineGrp = ''
					AND (
						@sAgentLineGrp != ''
						AND ',' + clg.wCounterExcludeLineGrp + ',' LIKE '%,' + @sAgentLineGrp + ',%'
						) THEN 'N' WHEN @sUserLineGrp != ''
					AND @sUserLineGrp = @sAgentLineGrp
					AND ',' + clg.wCounterExcludeLineGrp + ',' NOT LIKE '%,' + @sUserLineGrp + ',%' THEN 'N' ELSE 'Y' END
			,clg.wCageCodeIn
		FROM mCompanyLineGrp clg
		WHERE clg.wHaveCounter = 1
			AND clg.wExpireYearMth = ''
			AND wLineGrp = ''
		)
		,cteAgentBal
	AS (
		SELECT wCompNo
			,wCurrCode
			,wStoreCashChip
			,wHoldChipAmt
			,wChip_Store
			,wChip_Win
			,wCageCodeIn
			,wCounter
			,wChip_S_Cash
			,wChip_S_CashChip
			,wChip_S_Cheque
			,wChip_W_Remittance
			,wChip_W_Comm
			,wChip_W_Win
			,wChip_S_Cash_New
			,wChip_S_CashChip_New
			,wChip_S_Cheque_New
			,wChip_W_Remittance_New
			,wChip_W_Comm_New
			,wChip_W_Win_New
			,wChip_Discount
		FROM mAgentBal WITH (NOLOCK)
		WHERE wAgentCodeIn = @pAgentCodeIn
			AND wCurrCode = @pCurrCode
		)
	SELECT ROW_NUMBER() OVER (
			ORDER BY comp.wSortSeq
			) AS RowID
		,comp.wCompNo
		,comp.wCName AS wCompCName
		,cage.wCName AS wCageCName
		,cage.wCageCodeIn
		,@pAgentCodeIn AS wAgentCodeIn
		,ISNULL(ab.wStoreCashChip, 0) AS wBAmount
		,ISNULL(ab.wHoldChipAmt, 0) AS wBHoldAmount
		,wWithdrawAmt = CAST(0 AS NUMERIC(18, 4))
		,a.wLineGrp
		,hasRight.wHasRight
		,wCurrCode = ISNULL(ab.wCurrCode, @pCurrCode)
		,ISNULL(ab.wChip_Store, 0) AS wBAmount_Store
		,ISNULL(ab.wChip_Win, 0) AS wBAmount_Win

		,ISNULL(ab.wChip_S_Cash, 0) AS wBAmount_S_Cash
		,ISNULL(ab.wChip_S_CashChip, 0) AS wBAmount_S_CashChip
		,ISNULL(ab.wChip_S_Cheque, 0) AS wBAmount_S_Cheque
		,ISNULL(ab.wChip_W_Remittance, 0) AS wBAmount_W_Remittance
		,ISNULL(ab.wChip_W_Comm, 0) AS wBAmount_W_Comm
		,ISNULL(ab.wChip_W_Win, 0) AS wBAmount_W_Win

		,ISNULL(ab.wChip_S_Cash_New, 0) AS wBAmount_S_Cash_New
		,ISNULL(ab.wChip_S_CashChip_New, 0) AS wBAmount_S_CashChip_New
		,ISNULL(ab.wChip_S_Cheque_New, 0) AS wBAmount_S_Cheque_New
		,ISNULL(ab.wChip_W_Remittance_New, 0) AS wBAmount_W_Remittance_New
		,ISNULL(ab.wChip_W_Comm_New, 0) AS wBAmount_W_Comm_New
		,ISNULL(ab.wChip_W_Win_New, 0) AS wBAmount_W_Win_New

		,ISNULL(ab.wCounter,1) AS wCounter
		,CASE WHEN comp.wCompNo = 30 THEN 'philip02' ELSE comp.wLocationGrp END AS wLocationGrp

		,ISNULL(ab.wChip_Discount,0) AS wChip_Discount
	FROM mCage cage
	INNER JOIN mCompany comp
		ON comp.wCompNo = cage.wCompNo
			AND comp.wStatus = 'A'
			AND (CASE WHEN comp.wCompNo = 30 THEN 'philip02' ELSE comp.wLocationGrp END = @pLocationGrp OR ISNULL(@pLocationGrp,'') = '')
	LEFT JOIN cteAgentBal ab
		ON comp.wCompNo = ab.wCompNo
		AND ab.wCageCodeIn = cage.wCageCodeIn
	LEFT JOIN mAgent a WITH (NOLOCK)
		ON a.wAgentCodeIn = @pAgentCodeIn
	LEFT JOIN cteHasRight hasRight
		ON comp.wCompNo = hasRight.wCompNo
		AND hasRight.wCageCodeIn = cage.wCageCodeIn
	WHERE hasRight.wHasRight != 'N'
END



GO
