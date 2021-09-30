SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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
				cteAllCreditTran AS (
					SELECT RowID, wAgentCodeIn, ect.wExtGrpCreditAmt, wCurrCode, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
					-- UNION ALL
					-- SELECT RowID, wAgentCodeIn, wExtGrpCreditAmt, wCurrCode, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
				),
				cteCreditAmt
				  AS (
					   --OP#15770 改為同一用信貸額..但團M X 10
					   SELECT
						ISNULL(SUM(ect.wExtGrpCreditAmt * cteCurrLst.wFxRate), 0) AS wCreditAmt
					   FROM
						cteAllCreditTran AS ect
						LEFT JOIN cteCurrLst ON cteCurrLst.wCurr = ect.wCurrCode
					   WHERE
						ect.wStatus = 'O'
						AND ect.wAgentCodeIn = @pAgentCodeIn
						--AND ect.wCompNo = @pCompNo
					 ),
				cteAllRollTran AS
					(
						Select wAgentCodeIn, wWinLoss, wCageCodeIn, wCurrCode, wPeriodCodeIn, wShowType from arch.vwRollTran WITH (nolock)
						UNION ALL
						Select wAgentCodeIn, wWinLoss, wCageCodeIn, wCurrCode, wPeriodCodeIn, wShowType from dbo.eRollTran WITH (nolock)
					),
				cteWinLoss
				  AS (
					   SELECT
						ISNULL(SUM(ert.wWinLoss * cteCurrLst.wFxRate), 0) AS wWinLoss
					   FROM
						cteAllRollTran AS ert WITH (nolock)
						INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
															   AND msp.wYear + msp.wMonth = @pYearMth
															   AND msp.wCageCodeIn = ert.wCageCodeIn
						LEFT JOIN cteCurrLst ON cteCurrLst.wCurr = ert.wCurrCode
					   WHERE
						ert.wShowType = 'BG'
						--AND ert.wCompNo = @pCompNo
						AND ert.wAgentCodeIn = @pAgentCodeIn
					 ),
				cteAllCapitalTran 
				AS (
						SELECT RowID, wAgentCodeIn, wType, wCurrCode, wAmount, wTranType FROM dbo.eCapitalTran AS ect WITH (nolock)
						UNION ALL
						SELECT RowID, wAgentCodeIn, wType, wCurrCode, wAmount, wTranType FROM arch.vwCapitalTran AS vct WITH (nolock)
				),
				cteGroupMarkerAmt
				  AS (
					   SELECT
						ISNULL(SUM(ect.wAmount * ( CASE	WHEN ect.wTranType = 'CS' THEN 1
														ELSE -1
												   END ) * cteCurrLst.wFxRate), 0) AS wGroupMarkerAmt
					   FROM
						cteAllCapitalTran AS ect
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






GO
