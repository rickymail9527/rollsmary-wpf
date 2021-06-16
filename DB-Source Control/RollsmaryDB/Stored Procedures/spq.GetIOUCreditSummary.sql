SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUCreditSummary] (
	/*
	舊版：dbo.sp.GetIOUCreditSummary
    by MarkerDtlViewModel 借貸管理
	-- exec spq.GetIOUCreditSummary '1000010180', '1000000001'	-- AA1 (Share)
	-- exec spq.GetIOUCreditSummary '1000010249', '1000000001'	-- AAB122 (DownLine)
	-- exec spq.GetIOUCreditSummary '4000019399', '1000000001'	-- AA18 (Individual)

	
	exec spqGetIOUCreditSummary '3300020022', '8000000001', 'macau', 'mac01'	-- FA1
	exec spqGetIOUCreditSummary '2100010364', '1000000001', 'macau', 'mac01'
	exec spqGetIOUCreditSummary '2100010364', '3100000001', 'australia', 'aust01'
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pCageCodeIn AS VARCHAR(14),
	@pLocation AS VARCHAR(50) = 'macau',
	@pLocationGrp AS VARCHAR(15) = 'mac01',
	@pCurrCode AS VARCHAR(3) = ''
	) 
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sCreditDay INT,
		@sPenaltyRate NUMERIC(18, 4)
	--------------------------------------------------------------------------------------	
	DECLARE @sCurrCode VARCHAR(3)

	SELECT TOP 1 @sCurrCode = wCurrCode
	FROM mCompany
	WHERE wLocation = @pLocation

	-- Find Individual Setting for Agent First
	;WITH cteAllIOUPenaltySet AS (
		 SELECT RowID, wCreditDay, wPenaltyRate, wCompNo, wType, wAgentCodeIn FROM dbo.eIOUPenaltySet AS eips WITH (nolock)
		 UNION ALL
		 SELECT RowID, wCreditDay, wPenaltyRate, wCompNo, wType, wAgentCodeIn FROM arch.vwIOUPenaltySet AS vips WITH (nolock)
     )
	SELECT @sCreditDay = s.wCreditDay,
		@sPenaltyRate = s.wPenaltyRate
	FROM cteAllIOUPenaltySet s
	INNER JOIN mCompany mc
		ON s.wCompNo = mc.wCompNo
			AND mc.wLocationGrp = @pLocationGrp
	WHERE s.wType = 'I'
		AND s.wAgentCodeIn = @pAgentCodeIn

	-- Find Default Setting of Share base on agentlevel seq (change search method at 20150619 marco)
	IF (
			@sCreditDay IS NULL
			OR @sPenaltyRate IS NULL
			)
	     WITH cteAllIOUPenaltySet AS (
			SELECT RowID, wAgentCodeIn_Share, wCreditDay_Share, wCreditDay,wPenaltyRate, wType, wCompNo, wCurDateTime, wPenaltyRate_Share
			FROM dbo.eIOUPenaltySet AS eips WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn_Share, wCreditDay_Share, wCreditDay,wPenaltyRate, wType, wCompNo, wCurDateTime, wPenaltyRate_Share 
			FROM arch.vwIOUPenaltySet AS vips WITH (nolock)
		)
		SELECT TOP 1 @sCreditDay = (
				CASE WHEN ps.wAgentCodeIn_Share = @pAgentCodeIn THEN ps.wCreditDay_Share ELSE ps.wCreditDay 
					END
				),
			@sPenaltyRate = (
				CASE WHEN ps.wAgentCodeIn_Share = @pAgentCodeIn THEN ps.wPenaltyRate_Share ELSE wPenaltyRate 
					END
				)
		FROM mAgentLevel v
		INNER JOIN magent a
			ON a.wAgentCodeIn = v.wLvlAgentCodeIn
		INNER JOIN cteAllIOUPenaltySet ps
			ON ps.wType = 'D'
				AND ps.wAgentCodeIn_Share = v.wLvlAgentCodeIn
		INNER JOIN mCompany mc
			ON ps.wCompNo = mc.wCompNo
				AND mc.wLocationGrp = @pLocationGrp
		WHERE v.wAgentCodeIn = @pAgentCodeIn
			AND v.wExpireYearMth = ''
		ORDER BY v.wAgentlevel, ps.wCurDateTime desc

	-- Find Default Setting of Share Group (change search method at 20150619 marco)
	IF (
			@sCreditDay IS NULL
			OR @sPenaltyRate IS NULL
			)

	     WITH cteAllIOUPenaltySet AS (
			SELECT RowID, wAgentCodeIn_Share, wCreditDay_Share, wCreditDay, wPenaltyRate, wPenaltyRate_Share, wType, 
			wAgentCodeIn_Group, wCompNo, wCurDateTime
			FROM dbo.eIOUPenaltySet AS eips WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn_Share, wCreditDay_Share, wCreditDay, wPenaltyRate, wPenaltyRate_Share, wType, 
			wAgentCodeIn_Group, wCompNo, wCurDateTime 
			FROM arch.vwIOUPenaltySet AS vips WITH (nolock)
		)
		SELECT TOP 1 @sCreditDay = (
				CASE WHEN ps.wAgentCodeIn_Share = @pAgentCodeIn THEN ps.wCreditDay_Share ELSE ps.wCreditDay 
					END
				),
			@sPenaltyRate = (
				CASE WHEN ps.wAgentCodeIn_Share = @pAgentCodeIn THEN ps.wPenaltyRate_Share ELSE wPenaltyRate 
					END
				)
		FROM mAgentLevel v
		INNER JOIN magent a
			ON a.wAgentCodeIn = v.wLvlAgentCodeIn
		INNER JOIN cteAllIOUPenaltySet ps
			ON ps.wType = 'D'
				AND ps.wAgentCodeIn_Group = v.wLvlAgentCodeIn
				AND ps.wAgentCodeIn_Share = a.wRelateAgentCodeIn
		INNER JOIN mCompany mc
			ON ps.wCompNo = mc.wCompNo
				AND mc.wLocationGrp = @pLocationGrp
		WHERE v.wAgentCodeIn = @pAgentCodeIn
			AND v.wExpireYearMth = ''
			AND v.wIsShareGrp = 'Y'
			AND v.wShareLevel = (
				SELECT wShareLevel
				FROM mAgent
				WHERE wAgentCodeIn = @pAgentCodeIn
				)
		ORDER BY v.wAgentlevel, ps.wCurDateTime desc

	-- 改做介面處理
	-- IF CNY, default CreditDay to 20, start at 09/30/2015 8:00
	--IF (@pCurrCode = 'CNY')
	--BEGIN
	--	SET @sCreditDay = 20
	--END
			/* -- Check setting more than one
		select s.wcompno, s.wAgentCodeIn_Group, s.wAgentCodeIn_Share, a.wAgentCode, a1.wAgentCode , a.wAgentCode_Old, count(*)
			from eIOUPenaltySet s
			left join magent a on a.wAgentCodeIn=s.wAgentCodeIn_Group
			left join magent a1 on a1.wAgentCodeIn=s.wAgentCodeIn_Share
			Where s.wType='D'
			Group by s.wcompno, s.wAgentCodeIn_Group, s.wAgentCodeIn_Share, a.wAgentCode, a1.wAgentCode  , a.wAgentCode_Old
			having count(*) > 1
	*/
			/* Old Search Method
		-- Find Default Setting For Share
		IF (@sCreditDay is null or @sPenaltyRate is null)	
			Select @sCreditDay = s.wCreditDay_Share, @sPenaltyRate = s.wPenaltyRate_Share From eIOUPenaltySet s 
			INNER JOIN mCompany mc ON s.wCompNo = mc.wCompNo AND mc.wLocationGrp = @pLocationGrp
				Where s.wType='D' And s.wAgentCodeIn_Share=@pAgentCodeIn
		-- Find Default Setting For Share Group
		IF (@sCreditDay is null or @sPenaltyRate is null)	
			Select Top 1 @sCreditDay = s.wCreditDay, @sPenaltyRate = s.wPenaltyRate From eIOUPenaltySet s
				inner Join 
					(Select wLvlAgentCodeIn From mAgentLevel v Where wAgentCodeIn=@pAgentCodeIn And wIsShareGrp='Y' 
						And wShareLevel=(Select wShareLevel From mAgent Where wAgentCodeIn=@pAgentCodeIn) And wExpireYearMth='') v
				on v.wLvlAgentCodeIn=s.wAgentCodeIn_Group
				INNER JOIN mCompany mc ON s.wCompNo = mc.wCompNo AND mc.wLocationGrp = @pLocationGrp
				Where wType='D'
	*/
			--------------------------------------------------------------------------------------	
			;

	WITH cteAllIOUTran AS (
		  SELECT RowID, wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wCageCodeIn, wTranType, wStatus, wCurrCode FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wCageCodeIn, wTranType, wStatus, wCurrCode FROM arch.vwIOUTran AS vit WITH (nolock)
	),
	cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCreditAmt, wCapitalAmt, wCageCodeIn, wMthInterestAmt, wCurrCode, wStatus
		FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCreditAmt, wCapitalAmt, wCageCodeIn, wMthInterestAmt, wCurrCode, wStatus 
		-- FROM arch.vwCreditTran AS vct WITH (nolock)
	),
	cteAgentBal
	AS (
		SELECT wAgentCodeIn,
			SUM(wStoreCashChip) AS wStoreCashChip,
			SUM(wMthInterestAmt) AS wMthInterestAmt,
			SUM(wCapitalAmt) AS wCapitalAmt,
			SUM(wYellowAmt) AS wYellowAmt
		FROM mAgentBal mab WITH (NOLOCK)
		INNER JOIN mCompany mc
			ON mab.wCompNo = mc.wCompNo
		WHERE mab.wCurrCode = (
				SELECT TOP 1 wCurrCode
				FROM mCompany
				WHERE wLocation = @pLocation
				)
			AND mc.wLocationGrp = @pLocationGrp
		GROUP BY wAgentCodeIn
		)
	SELECT credit.wCreditDay,
		CONVERT(NUMERIC(18, 4), credit.wPercent) AS wPercent,
		isnull(creditSum.total + ISNULL(ab.wMthInterestAmt, 0), 0) AS wCreditAll,
		isnull(creditSum.cageTotal, 0) AS wCreditCage,
		CONVERT(NUMERIC(18, 4), isnull(iou.total, 0)) AS wIOUAll,
		CONVERT(NUMERIC(18, 4), isnull(iou.cageTotal, 0)) AS wIOUCage
	FROM (
		SELECT @pAgentCodeIn AS wAgentCodeIn,
			isnull(@sCreditDay, -1) AS wCreditDay,
			isnull(@sPenaltyRate, 1) AS wPercent
		) AS credit
	LEFT JOIN (
		SELECT wAgentCodeIn,
			SUM(wCreditAmt + wCapitalAmt) AS total,
			SUM(CASE WHEN wCageCodeIn = @pCageCodeIn THEN wCreditAmt + wCapitalAmt + wMthInterestAmt ELSE 0 END) 
			AS cageTotal
		FROM cteAllCreditTran ec
		LEFT JOIN (
			SELECT *
			FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
			) cp
			ON ec.wCurrCode = cp.wCurr
		WHERE wAgentCodeIn = @pAgentCodeIn
			AND wStatus = 'O'
		GROUP BY wAgentCodeIn
		) AS creditSum
		ON credit.wAgentCodeIn = creditSum.wAgentCodeIn
	LEFT JOIN cteAgentBal ab
		ON ab.wAgentCodeIn = credit.wAgentCodeIn
	LEFT JOIN (
		SELECT wAgentCodeIn,
			SUM(wAmountHKD - wTotSetAmtHKD) AS total,
			SUM(CASE WHEN wCageCodeIn = @pCageCodeIn THEN wAmountHKD - wTotSetAmtHKD ELSE 0 END) AS cageTotal
		FROM cteAllIOUTran
		WHERE RIGHT(wTranType, 1) = 'O'
			AND wStatus = 'O'
			AND wAgentCodeIn = @pAgentCodeIn
			AND wCurrCode = @sCurrCode
		GROUP BY wAgentCodeIn
		) AS iou
		ON credit.wAgentCodeIn = iou.wAgentCodeIn
END


GO
