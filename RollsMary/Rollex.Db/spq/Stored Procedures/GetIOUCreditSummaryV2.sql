
CREATE PROCEDURE [spq].[GetIOUCreditSummaryV2] (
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
	 @pCurrCode AS VARCHAR(3) = '',
	 @pRollSource AS VARCHAR(15) = ''
	)
AS
	BEGIN
		SET NOCOUNT ON;

		DECLARE
			@sCreditDay INT,
			@sPenaltyRate NUMERIC(18, 4);
	--------------------------------------------------------------------------------------	
		DECLARE
			@sCurrCode VARCHAR(3),
			@sRollSource VARCHAR(15),
			@sEnable CHAR(1);

		SELECT @sEnable = dbo.fnGetSysTableValue('GETCREDITDAYBYRSNCC', 0, '');

		IF (@sEnable = 'N')
		BEGIN
		    RETURN;
		END

		SELECT TOP 1
			@sCurrCode = wCurrCode
		FROM
			mCompany
		WHERE
			wLocation = @pLocation;

	-- Find Individual Setting for Agent First
		SELECT
			@sCreditDay = s.wCreditDay,
			@sPenaltyRate = s.wPenaltyRate
		FROM
			eIOUPenaltySet s
			INNER JOIN mCompany mc ON s.wCompNo = mc.wCompNo
									  AND mc.wLocationGrp = @pLocationGrp
		WHERE
			s.wType = 'I'
			AND s.wAgentCodeIn = @pAgentCodeIn
			AND ( s.wCurrCode = @pCurrCode
				  OR s.wCurrCode = '' )
			AND ( s.wRollSource = @pRollSource
				  OR s.wRollSource = '' )
			AND s.wStatus = 'O';

	-- Find Default Setting of Share base on agentlevel seq (change search method at 20150619 marco)
		IF ( @sCreditDay IS NULL
			 OR @sPenaltyRate IS NULL )
			SELECT TOP 1
				@sCreditDay = ( CASE WHEN ps.wAgentCodeIn_Share = @pAgentCodeIn THEN ps.wCreditDay_Share
									 ELSE ps.wCreditDay
								END ),
				@sPenaltyRate = ( CASE WHEN ps.wAgentCodeIn_Share = @pAgentCodeIn THEN ps.wPenaltyRate_Share
									   ELSE wPenaltyRate
								  END )
			FROM
				mAgentLevel v
				INNER JOIN mAgent a ON a.wAgentCodeIn = v.wLvlAgentCodeIn
				INNER JOIN eIOUPenaltySet ps ON ps.wType = 'D'
												AND ps.wAgentCodeIn_Share = v.wLvlAgentCodeIn
				INNER JOIN mCompany mc ON ps.wCompNo = mc.wCompNo
										  AND mc.wLocationGrp = @pLocationGrp
			WHERE
				v.wAgentCodeIn = @pAgentCodeIn
				AND v.wExpireYearMth = ''
				AND ( ps.wCurrCode = @pCurrCode
					  OR ps.wCurrCode = '' )
				AND ( ps.wRollSource = @pRollSource
					  OR ps.wRollSource = '' )
				AND ps.wStatus = 'O'
			ORDER BY
				v.wAgentLevel,
				ps.wCurDateTime DESC;

	-- Find Default Setting of Share Group (change search method at 20150619 marco)
		IF ( @sCreditDay IS NULL
			 OR @sPenaltyRate IS NULL )
			SELECT TOP 1
				@sCreditDay = ( CASE WHEN ps.wAgentCodeIn_Share = @pAgentCodeIn THEN ps.wCreditDay_Share
									 ELSE ps.wCreditDay
								END ),
				@sPenaltyRate = ( CASE WHEN ps.wAgentCodeIn_Share = @pAgentCodeIn THEN ps.wPenaltyRate_Share
									   ELSE wPenaltyRate
								  END )
			FROM
				mAgentLevel v
				INNER JOIN mAgent a ON a.wAgentCodeIn = v.wLvlAgentCodeIn
				INNER JOIN eIOUPenaltySet ps ON ps.wType = 'D'
												AND ps.wAgentCodeIn_Group = v.wLvlAgentCodeIn
												AND ps.wAgentCodeIn_Share = a.wRelateAgentCodeIn
				INNER JOIN mCompany mc ON ps.wCompNo = mc.wCompNo
										  AND mc.wLocationGrp = @pLocationGrp
			WHERE
				v.wAgentCodeIn = @pAgentCodeIn
				AND v.wExpireYearMth = ''
				AND v.wIsShareGrp = 'Y'
				AND v.wShareLevel = (
									  SELECT
										wShareLevel
									  FROM
										mAgent
									  WHERE
										wAgentCodeIn = @pAgentCodeIn
									)
				AND ( ps.wCurrCode = @pCurrCode
					  OR ps.wCurrCode = '' )
				AND ( ps.wRollSource = @pRollSource
					  OR ps.wRollSource = '' )
				AND ps.wStatus = 'O'
			ORDER BY
				v.wAgentLevel,
				ps.wCurDateTime DESC;

--------------------------------------------------------------------------------------------------------------------------------------------------------

		WITH	cteAgentBal
				  AS (
					   SELECT
						wAgentCodeIn,
						SUM(wStoreCashChip) AS wStoreCashChip,
						SUM(wMthInterestAmt) AS wMthInterestAmt,
						SUM(wCapitalAmt) AS wCapitalAmt,
						SUM(wYellowAmt) AS wYellowAmt
					   FROM
						mAgentBal mab WITH ( NOLOCK )
						INNER JOIN mCompany mc ON mab.wCompNo = mc.wCompNo
					   WHERE
						mab.wCurrCode = (
										  SELECT TOP 1
											wCurrCode
										  FROM
											mCompany
										  WHERE
											wLocation = @pLocation
										)
						AND mc.wLocationGrp = @pLocationGrp
					   GROUP BY
						wAgentCodeIn
					 )
			SELECT
				credit.wCreditDay,
				CONVERT(NUMERIC(18, 4), credit.wPercent) AS wPercent,
				ISNULL(creditSum.total + ISNULL(ab.wMthInterestAmt, 0), 0) AS wCreditAll,
				ISNULL(creditSum.cageTotal, 0) AS wCreditCage,
				CONVERT(NUMERIC(18, 4), ISNULL(iou.total, 0)) AS wIOUAll,
				CONVERT(NUMERIC(18, 4), ISNULL(iou.cageTotal, 0)) AS wIOUCage
			FROM
				(
				  SELECT
					@pAgentCodeIn AS wAgentCodeIn,
					ISNULL(@sCreditDay, -1) AS wCreditDay,
					ISNULL(@sPenaltyRate, 1) AS wPercent
				) AS credit
				LEFT JOIN (
							SELECT
								wAgentCodeIn,
								SUM(wCreditAmt + wCapitalAmt) AS total,
								SUM(CASE WHEN wCageCodeIn = @pCageCodeIn THEN wCreditAmt + wCapitalAmt + wMthInterestAmt
										 ELSE 0
									END) AS cageTotal
							FROM
								eCreditTran ec
								LEFT JOIN (
											SELECT
												*
											FROM
												dbo.fnGetCurrList('', 'HKD', '', '', '')
										  ) cp ON ec.wCurrCode = cp.wCurr
							WHERE
								wAgentCodeIn = @pAgentCodeIn
								AND wStatus = 'O'
							GROUP BY
								wAgentCodeIn
						  ) AS creditSum ON credit.wAgentCodeIn = creditSum.wAgentCodeIn
				LEFT JOIN cteAgentBal ab ON ab.wAgentCodeIn = credit.wAgentCodeIn
				LEFT JOIN (
							SELECT
								wAgentCodeIn,
								SUM(wAmountHKD - wTotSetAmtHKD) AS total,
								SUM(CASE WHEN wCageCodeIn = @pCageCodeIn THEN wAmountHKD - wTotSetAmtHKD
										 ELSE 0
									END) AS cageTotal
							FROM
								eIOUTran
							WHERE
								RIGHT(wTranType, 1) = 'O'
								AND wStatus = 'O'
								AND wAgentCodeIn = @pAgentCodeIn
								AND wCurrCode = @sCurrCode
							GROUP BY
								wAgentCodeIn
						  ) AS iou ON credit.wAgentCodeIn = iou.wAgentCodeIn;
	END;