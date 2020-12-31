SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	外團系統會計對數報表

	EXEC [spq].[GetRptGroupMarker] '',null,null,''
*/
CREATE PROCEDURE [spq].[GetRptGroupMarker] (
    @pAgentCodeIn VARCHAR(14),
    @pFDate	   DATE,
    @pTDate	   DATE,
    @pYearMth	   VARCHAR(6)
)
AS
BEGIN
    SET NOCOUNT ON;

    SET @pFDate = ISNULL(@pFDate, CAST('1900-01-01' AS DATE));
    SET @pTDate = ISNULL(@pTDate, dbo.fnUTC8Now());

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFDate)

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pFDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;With cteAllRollTran AS
	(
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wInDateTime, wOutDateTime, wChipCode, wAgentCodeIn, wCurrCode, wCardCode,
		wRolling, wRollingKey, wTableCheckOutAmt, wTips, wWinLoss, wStatus, wTableType, wShowType, wPlayType, wPeriodCodeIn
		from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wInDateTime, wOutDateTime, wChipCode, wAgentCodeIn, wCurrCode, wCardCode,
		wRolling, wRollingKey, wTableCheckOutAmt, wTips, wWinLoss, wStatus, wTableType, wShowType, wPlayType, wPeriodCodeIn 
		from dbo.eRollTran WITH (nolock)
	)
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
	   (ert.wWinLoss - ert.wTips) AS wWinLossBeforeTips,
	   ert.wStatus,
	   ert.wTableType,
	   ert.wShowType,
	   ert.wPlayType,
	   a.wAgentCodeIn,
	   a.wAgentCode,
	   a.wCName AS wAgentCName,
	   a.wEName AS wAgentEName,
	   a.wAgentCode_Display,
	   (a.wAgentCode_Display + ert.wCardCode) AS wAgentCardCodeDisplay,
	   ISNULL(ISNULL(ISNULL(mgms.wProfitRate,mgms_Curr.wProfitRate),mgms_ALL.wProfitRate),0) AS wExtGrpProfitRate,
	   mc.wCName AS wCompCName,
	   mc.wEName AS wCompEName,
	   mc2.wCName AS wCageCName,
	   mc2.wEName AS wCageEName
    FROM cteAllRollTran AS ert WITH (NOLOCK)
    INNER JOIN dbo.mSettlePeriod AS msp WITH (NOLOCK) ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
											  AND msp.wCageCodeIn = ert.wCageCodeIn
    LEFT JOIN mAgent AS a WITH (NOLOCK) ON ert.wAgentCodeIn = a.wAgentCodeIn
    --LEFT JOIN dbo.mAgentExt AS mae WITH (NOLOCK) ON mae.wAgentCodeIn = ert.wAgentCodeIn
    LEFT JOIN dbo.mCompany AS mc WITH (NOLOCK) ON mc.wCompNo = ert.wCompNo
    LEFT JOIN dbo.mCage AS mc2 WITH (NOLOCK) ON mc2.wCageCodeIn = ert.wCageCodeIn
    LEFT JOIN dbo.mGroupMarkerSet mgms ON ert.wAgentCodeIn = mgms.wAgentCodeIn
								  AND ert.wCompNo = mgms.wCompNo
								  AND ert.wCageCodeIn = mgms.wCageCodeIn
								  AND ert.wCurrCode = mgms.wCurrCode
								  AND mgms.wStatus = 'A'
    LEFT JOIN dbo.mGroupMarkerSet mgms_Curr ON ert.wAgentCodeIn = mgms_Curr.wAgentCodeIn
									  AND mgms_Curr.wCompNo = 0
									  --AND mgms_Curr.wCageCodeIn = ''
									  AND ert.wCurrCode = mgms_Curr.wCurrCode
									  AND mgms_Curr.wStatus = 'A'
    LEFT JOIN dbo.mGroupMarkerSet mgms_ALL ON ert.wAgentCodeIn = mgms_ALL.wAgentCodeIn
									 AND mgms_ALL.wCompNo = 0
									 --AND mgms.wCageCodeIn = ''
									 AND mgms_ALL.wCurrCode = ''
									 AND mgms_ALL.wStatus = 'A'
    WHERE ert.wShowType = 'BG'
		AND (   ISNULL(@pAgentCodeIn, '') = ''
			   OR ert.wAgentCodeIn = @pAgentCodeIn
		    )
		AND ((   @pFDate IS NOT NULL
			    AND @pTDate IS NOT NULL
			    AND (ert.wDate
		BETWEEN @pFDate AND @pTDate
			 )
			)
			OR (	  @pFDate IS NULL
				  OR @pTDate IS NULL
			)
		    )
		AND (   msp.wYear + msp.wMonth = @pYearMth
			   OR ISNULL(@pYearMth, '') = ''
		    );

END;





GO
