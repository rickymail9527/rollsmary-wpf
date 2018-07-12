/*
	外團系統會計對數報表
*/
CREATE PROCEDURE [spq].[GetRptGroupMarker] (
	 @pAgentCodeIn VARCHAR(14),
	 @pFDate DATE,
	 @pTDate DATE,
	 @pYearMth VARCHAR(6)
	)
AS
	BEGIN
		SET NOCOUNT ON;

		SET @pFDate = ISNULL(@pFDate, CAST('1900-01-01' AS DATE));
		SET @pTDate = ISNULL(@pTDate, dbo.fnUTC8Now());
		
		SELECT
			ert.RowID,
			ert.wCompNo,
			ert.wCageCodeIn,
			ert.wTranNo,
			ert.wDate,
			ert.wInDateTime,
			ert.wOutDateTime,
			ert.wChipCode,
			ert.wAgentCodeIn,
			ert.wCurrCode,
			ert.wCardCode,
			ert.wRolling,
			ert.wRollingKey,
			ert.wTableCheckOutAmt,
			ert.wTips,
			ert.wWinLoss,
			( ert.wWinLoss - ert.wTips ) AS wWinLossBeforeTips,
			ert.wStatus,
			ert.wTableType,
			ert.wShowType,
			ert.wPlayType,
			a.wAgentCodeIn,
			a.wAgentCode,
			a.wCName AS wAgentCName,
			a.wEName AS wAgentEName,
			a.wAgentCode_Display,
			( a.wAgentCode_Display + ert.wCardCode ) AS wAgentCardCodeDisplay,
			mae.wExtGrpProfitRate,
			mc.wCName AS wCompCName,
			mc.wEName AS wCompEName,
			mc2.wCName AS wCageCName,
			mc2.wEName AS wCageEName
		FROM
			dbo.eRollTran AS ert WITH ( NOLOCK )
			INNER JOIN dbo.mSettlePeriod AS msp WITH ( NOLOCK ) ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
																   AND msp.wCageCodeIn = ert.wCageCodeIn
			LEFT JOIN mAgent AS a WITH ( NOLOCK ) ON ert.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN dbo.mAgentExt AS mae WITH ( NOLOCK ) ON mae.wAgentCodeIn = ert.wAgentCodeIn
			LEFT JOIN dbo.mCompany AS mc WITH ( NOLOCK ) ON mc.wCompNo = ert.wCompNo
			LEFT JOIN dbo.mCage AS mc2 WITH ( NOLOCK ) ON mc2.wCageCodeIn = ert.wCageCodeIn
		WHERE
			ert.wShowType = 'BG'
			AND ( ISNULL(@pAgentCodeIn, '') = ''
				  OR ert.wAgentCodeIn = @pAgentCodeIn )
			AND ( ( @pFDate IS NOT NULL
					AND @pTDate IS NOT NULL
					AND ( ert.wDate BETWEEN @pFDate AND @pTDate ) )
				  OR ( @pFDate IS NULL
					   OR @pTDate IS NULL ) )
			AND ( msp.wYear + msp.wMonth = @pYearMth
				  OR ISNULL(@pYearMth, '') = '' );
			
	END;