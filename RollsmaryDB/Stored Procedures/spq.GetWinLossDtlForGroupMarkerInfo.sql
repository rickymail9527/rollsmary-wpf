SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*

*/
CREATE PROCEDURE [spq].[GetWinLossDtlForGroupMarkerInfo] (
	 @pAgentCodeIn VARCHAR(14),
	 @pYearMth VARCHAR(6)
	)
AS
BEGIN
	SET NOCOUNT ON

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)
		
	;WITH cteCurrLst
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
				cteAllRollTran 
			AS (
					Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode,
					wAgentCodeIn, wCurrCode, wCardCode, wRolling, wRollingKey, wTableType, wShowType, wCustType, wPlayType, wTips,
					wWinLoss, wStatus, wPeriodCodeIn from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
					UNION ALL
					Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode,
					wAgentCodeIn, wCurrCode, wCardCode, wRolling, wRollingKey, wTableType, wShowType, wCustType, wPlayType, wTips,
					wWinLoss, wStatus, wPeriodCodeIn  from dbo.eRollTran WITH (nolock)
				)
		SELECT
			ert.RowID,
			ert.wCompNo,
			ert.wCageCodeIn,
			ert.wTranNo,
			ert.wDate,
			ert.wInDateTime,
			ert.wOutDateTime,
			ert.wCounter,
			ert.wRollCount,
			ert.wChipCode,
			ert.wAgentCodeIn,
			ert.wCurrCode,
			ert.wCardCode,
			ert.wRolling,
			ert.wRollingKey,
			ert.wTableType,
			ert.wShowType,
			ert.wCustType,
			ert.wPlayType,
			ert.wTips,
			ert.wWinLoss,
			ert.wStatus,
			( ert.wWinLoss * cteCurrLst.wFxRate ) AS wWinLossHKD,
			a.wAgentCodeIn,
			a.wAgentCode,
			a.wCName,
			a.wAgentCode_Display,
			(a.wAgentCode_Display + ert.wCardCode) AS wAgentCardCodeDisplay
		FROM
			cteAllRollTran AS ert
			INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
													AND msp.wYear + msp.wMonth = @pYearMth
													AND msp.wCageCodeIn = ert.wCageCodeIn
			LEFT JOIN cteCurrLst ON cteCurrLst.wCurr = ert.wCurrCode
			LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ert.wCompNo
			LEFT JOIN mAgent a WITH ( NOLOCK ) ON ert.wAgentCodeIn = a.wAgentCodeIn
		WHERE
			ert.wShowType = 'BG'
			AND ert.wAgentCodeIn = @pAgentCodeIn
END
GO
