-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetGroupMarkerInfo_ByAgent]
	@pAgentCodeIn VARCHAR(14),
	@pCompNo INT,
	@pYearMth VARCHAR(6)
AS
	BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
		SET NOCOUNT ON;

		WITH	cteCurrLst
				  AS (
					   SELECT
						fgclbd.wCurr,
						fgclbd.wCName,
						fgclbd.wEName,
						fgclbd.wFxRate,
						fgclbd.wFxRateDivide,
						fgclbd.wToCurr
					   FROM
						dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now()) AS fgclbd
					 ),
				cteCreditAmt
				  AS (
					   SELECT
						ISNULL(SUM(ect.wExtGrpCreditAmt * cteCurrLst.wFxRate), 0) AS wCreditAmt
					   FROM
						dbo.eCreditTran AS ect
						LEFT JOIN cteCurrLst ON cteCurrLst.wCurr = ect.wCurrCode
					   WHERE
						ect.wStatus = 'O'
						AND ect.wAgentCodeIn = @pAgentCodeIn
						--AND ect.wCompNo = @pCompNo
					 ),
				cteWinLoss
				  AS (
					   SELECT
						ISNULL(SUM(ert.wWinLoss * cteCurrLst.wFxRate), 0) AS wWinLoss
					   FROM
						dbo.eRollTran AS ert
						INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
															   AND msp.wYear + msp.wMonth = @pYearMth
															   AND msp.wCageCodeIn = ert.wCageCodeIn
						LEFT JOIN cteCurrLst ON cteCurrLst.wCurr = ert.wCurrCode
					   WHERE
						ert.wShowType = 'BG'
						--AND ert.wCompNo = @pCompNo
						AND ert.wAgentCodeIn = @pAgentCodeIn
					 ),
				cteGroupMarkerAmt
				  AS (
					   SELECT
						ISNULL(SUM(ect.wAmount * ( CASE	WHEN ect.wTranType = 'CS' THEN 1
														ELSE -1
												   END ) * cteCurrLst.wFxRate), 0) AS wGroupMarkerAmt
					   FROM
						dbo.eCapitalTran AS ect
						LEFT JOIN cteCurrLst ON cteCurrLst.wCurr = ect.wCurrCode
					   WHERE
						ect.wType = 'G'
						AND ect.wAgentCodeIn = @pAgentCodeIn
						--AND ect.wCompNo = @pCompNo
					 )
			SELECT
				@pAgentCodeIn AS wAgentCodeIn,
				ma.wAgentCode_Display,
				ma.wAgentCode_Old,
				ma.wCName AS wAgentCName,
				@pCompNo AS wCompNo,
				cteCreditAmt.wCreditAmt,
				cteWinLoss.wWinLoss,
				cteGroupMarkerAmt.wGroupMarkerAmt,
				(cteCreditAmt.wCreditAmt + cteGroupMarkerAmt.wGroupMarkerAmt) AS wRemainCreditAmt
			FROM
				dbo.mAgent AS ma,
				cteCreditAmt,
				cteGroupMarkerAmt,
				cteWinLoss
			WHERE
				ma.wAgentCodeIn = @pAgentCodeIn;

	END;