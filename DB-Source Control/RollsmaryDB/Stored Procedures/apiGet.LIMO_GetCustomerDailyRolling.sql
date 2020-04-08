SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [apiGet].[LIMO_GetCustomerDailyRolling]
    @pAgentId VARCHAR(14) = '',
    @pStartDateTime DATETIME2(7) 

	--EXEC [apiGet].[LIMO_GetCustomerDailyRolling]'',''

	--2019-08-26 18:50 R#61731,OP#31933, ApiLIMO/V1/GetCustomerDailyRolling(LIMO SYNC JOB)
	--2019-11-20 12:00 R#65638,OP#35277, FEATURE [API] GetCustomerDailyRolling優化
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    DECLARE @sAgentId VARCHAR(14),
        @sStartDateTime DATETIME2(7),
		@sDateLock DATETIME2(7) = DATEADD(MONTH,-3,dbo.fnUTC8Now()) -- Lock sp only can search 3 months ago.

    SET @sAgentId = ISNULL(@pAgentId,'');
    SET @sStartDateTime = CASE WHEN @pStartDateTime = '' THEN @sDateLock ELSE ISNULL(@pStartDateTime,@sDateLock) END;

	--Limo sync SP @pStartDateTime should be update
	;WITH cteRolling AS (
		SELECT  ertd.wAgentCodeIn AS wAgentId,
				( ertd.wYear + ertd.wMonth ) AS wPeriod,
				DATEADD(MONTH,-1,( ertd.wYear + '-' +  ertd.wMonth + '-01' )) AS wLastMth,
				ertd.wDate AS wDate,
				SUM(IIF(mc.wLocationGrp = 'mac01',ertd.wRollingHKD,0)) AS wLocalRolling, --澳門地區轉碼
				SUM(IIF(mc.wLocationGrp = 'mac01',0,ertd.wRollingHKD)) AS wForeignRolling, --除澳門地區外的轉碼
				MAX(CASE WHEN ertd.wRollDateTime > ertd.wUpdDt THEN ertd.wUpdDt ELSE ertd.wRollDateTime end) AS wUpdDatetime
		FROM    dbo.eRollTranDtl ertd WITH (nolock)
		INNER JOIN dbo.eRollTran AS ert WITH (nolock) ON ertd.wTranNo = ert.wTranNo
		LEFT JOIN dbo.mCompany mc ON mc.wCompNo = ertd.wCompNo
		WHERE   ( ertd.wAgentCodeIn = @sAgentId
					OR @sAgentId = ''
				)
				AND (ertd.wRollDateTime > @sStartDateTime
					)
				AND ertd.wDate IS NOT NULL
				AND ( ertd.wYear + ertd.wMonth ) != ''
				AND @sStartDateTime >= @sDateLock
				AND ertd.wSettleInstantTranNo = ''
		GROUP BY ertd.wAgentCodeIn,
				ertd.wDate,
				( ertd.wYear + ertd.wMonth ),
				DATEADD(MONTH,-1,( ertd.wYear + '-' +  ertd.wMonth + '-01' ))
	),cteYearMth AS(
		SELECT cr.wAgentId,cr.wPeriod AS wYearMth
		FROM cteRolling cr
		GROUP BY cr.wAgentId,cr.wPeriod
	),cteMonthRate AS(--月匯率
		SELECT mcp.wYearMth, mcp.wCurrCode, mcp.wToCurrCode, mcp.wFxRate
		FROM cteYearMth ctm
		INNER JOIN RollsMary.dbo.mCurrencyPeriod mcp WITH(NOLOCK) ON mcp.wYearMth = ctm.wYearMth
		WHERE mcp.wToCurrCode = 'HKD' AND mcp.wType IN ('MONTH','DEFAULT')
		GROUP BY mcp.wYearMth, mcp.wCurrCode, mcp.wToCurrCode, mcp.wFxRate
	),cteDetailHKDRollingMth AS(
		--參考sp: [RollsMary].[spq].[GetRptMDV4WinLossMthDtl]
		SELECT cym.wAgentId,cym.wYearMth,
			   SUM(IIF(mc.wLocationGrp = 'mac01',otds.wRolling * (otds.wMutiplyPercentage / 100) *  ISNULL(cmr.wFxRate, (otds.wCustFxRate / otds.wCustFxRateDiv)),0)) AS wLocalRollingMth, --澳門地區轉碼
			   SUM(IIF(mc.wLocationGrp = 'mac01',0,otds.wRolling * (otds.wMutiplyPercentage / 100) *  ISNULL(cmr.wFxRate, (otds.wCustFxRate / otds.wCustFxRateDiv)))) AS wForeignRollingMth --除澳門地區外的轉碼
		FROM opt.eOPTranDtlSection otds WITH(NOLOCK) 
		INNER JOIN dbo.mSettlePeriod msp WITH(NOLOCK) ON msp.wPeriodCodeIn = otds.wPeriodCodeIn
		INNER JOIN cteYearMth cym ON cym.wAgentId = otds.wIntroducer AND cym.wYearMth = (msp.wYear + msp.wMonth)
		LEFT JOIN cteMonthRate cmr ON cmr.wCurrCode = otds.wCustCurrCode AND cmr.wYearMth = cym.wYearMth
		LEFT JOIN dbo.mCompany mc ON mc.wCompNo = otds.wCompNo
		WHERE otds.wStatusPlace = '2' AND
			  otds.wStatusOperate = '11' AND
			  otds.wRolling <> 0
		GROUP BY cym.wAgentId, cym.wYearMth

		UNION ALL

		SELECT cym.wAgentId, cym.wYearMth, 
			   SUM(IIF(mc.wLocationGrp = 'mac01',mabrm.wRollingAPlayHKD_WithoutInstant + mabrm.wRollingBPlayHKD_WithoutInstant + mabrm.wForeignTranHKD,0)) AS wLocalRollingMth, --澳門地區轉碼
			   SUM(IIF(mc.wLocationGrp = 'mac01',0,mabrm.wRollingAPlayHKD_WithoutInstant + mabrm.wRollingBPlayHKD_WithoutInstant + mabrm.wForeignTranHKD)) AS wForeignRollingMth --除澳門地區外的轉碼
		FROM cteYearMth cym
		INNER JOIN RollsMary.dbo.mAgentBalRollingMonth mabrm WITH(NOLOCK) ON mabrm.wAgentCodeIn = cym.wAgentId AND mabrm.wYearMth = cym.wYearMth
		LEFT JOIN dbo.mCompany mc ON mc.wCompNo = mabrm.wCompNo
		GROUP BY cym.wAgentId, cym.wYearMth
	),cteTotalHKDRollingMth AS(
		SELECT cdhrm.wAgentId, cdhrm.wYearMth, SUM(cdhrm.wLocalRollingMth) AS wLocalRollingMth, SUM(cdhrm.wForeignRollingMth) AS wForeignRollingMth
		FROM cteDetailHKDRollingMth cdhrm
		GROUP BY cdhrm.wAgentId, cdhrm.wYearMth
	)

	SELECT
		cr.wAgentId,
		cr.wPeriod,
		cr.wDate,
		ISNULL(cr.wLocalRolling,0) AS wLocalRolling,
		ISNULL(cr.wForeignRolling,0) AS wForeignRolling,
		ISNULL(cthrm.wLocalRollingMth,0) AS wLocalRollingMth,
		ISNULL(cthrm.wForeignRollingMth,0) AS wForeignRollingMth,
		cr.wUpdDatetime,
		SUM(CASE WHEN cr.wDate >= rt.wInDateTime AND cr.wDate <= rt.wOutDateTime THEN 1 ELSE 0 END) AS  wRollHeadCnt,
		SUM(CASE WHEN DATEADD(MONTH,1,cr.wLastMth) <= rt.wInDateTime AND DATEADD(MONTH,2,cr.wLastMth) > rt.wInDateTime THEN 1 ELSE 0 END) AS wRollHeadCnt_Curr,
		SUM(CASE WHEN cr.wLastMth <= rt.wInDateTime AND DATEADD(MONTH,1,cr.wLastMth) > rt.wInDateTime THEN 1 ELSE 0 END) AS wRollHeadCnt_LastMth
	FROM cteRolling cr
	INNER JOIN dbo.eRollTran rt ON cr.wAgentId = rt.wAgentCodeIn AND rt.wInDateTime > cr.wLastMth
	LEFT JOIN cteTotalHKDRollingMth cthrm ON cthrm.wAgentId = cr.wAgentId AND cthrm.wYearMth = cr.wPeriod
	GROUP BY cr.wAgentId,cr.wPeriod,cr.wDate,ISNULL(cr.wLocalRolling,0),ISNULL(cr.wForeignRolling,0),ISNULL(cthrm.wLocalRollingMth,0),ISNULL(cthrm.wForeignRollingMth,0),cr.wUpdDatetime
	ORDER BY cr.wAgentId, cr.wPeriod, cr.wDate
	OPTION	(RECOMPILE)
END;



GO
