SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetRolling3MthByLoctionGrp]
(

	/*
	EXEC [dbo].[spqGetRolling3MthByLoctionGrp] '1000010180', '201405'
	*/
	@pAgentCodeIn varchar(14),
    @pYearMth varchar(6)
)
AS
BEGIN

	DECLARE @sPastYearMth1 CHAR(6),
			@sPastYearMth2 CHAR(6),
			@sLastCheckInDate DATETIME2(7)

	SET @sPastYearMth1 = substring(convert(VARCHAR, (dateadd(month, - 1, convert(DATE, @pYearMth + '01'))), 112), 1, 6)
	SET @sPastYearMth2 = substring(convert(VARCHAR, (dateadd(month, - 2, convert(DATE, @pYearMth + '01'))), 112), 1, 6)

	SELECT @sLastCheckInDate = 
		MAX(CASE WHEN rtd.wYear+rtd.wMonth <= @pYearMth AND rtd.wSetType ='KEY' THEN rt.wInDateTime ELSE cast(0 as datetime) END) 
		FROM eRollTranDtl rtd WITH (NOLOCK)
		INNER JOIN eRollTran rt WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo
		WHERE  ISNULL(rt.wShowType,'') in ('','BX','E')
			AND rt.wAgentCodeIn = @pAgentCodeIn
			AND ISNULL(rt.wRefNoBPlay,'') = ''

    ;WITH cteReturnYearMonth AS
    (
		SELECT 
        	TOP 3 wYear, wMonth 
        FROM 
        	mSettlePeriod sp 
        WHERE 
        	@pYearMth >= wYear+wMonth
        GROUP BY 
        	wYear, wMonth 
        ORDER BY 
        	wYear DESC, wMonth DESC
    ),
    cteRolling AS
    (
    	SELECT
			ml.wTitle AS wLocationCName
			,'HKD' AS wCurrCode
        	,SUM(CASE WHEN rtd.wYear + rtd.wMonth = @pYearMth THEN ISNULL(rdr.wRollRatio * rtd.wFxRate * rtd.wFxRateChip, 0) ELSE 0 END) AS wRollingThisMonth
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth = @sPastYearMth1 THEN ISNULL(rdr.wRollRatio * rtd.wFxRate * rtd.wFxRateChip, 0) ELSE 0 END) AS wRollingPrevious1Month
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth = @sPastYearMth2 THEN ISNULL(rdr.wRollRatio * rtd.wFxRate * rtd.wFxRateChip, 0) ELSE 0 END) AS wRollingPrevious2Month
        	,SUM(CASE WHEN rtd.wYear + rtd.wMonth = @pYearMth AND rdr.wRollTypeCode = 'C' THEN ISNULL(rdr.wRollRatio * rtd.wFxRate * rtd.wFxRateChip, 0) ELSE 0 END) AS wRollingCashThisMonth
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth = @sPastYearMth1 AND rdr.wRollTypeCode = 'C' THEN ISNULL(rdr.wRollRatio * rtd.wFxRate * rtd.wFxRateChip, 0) ELSE 0 END) AS wRollingCashPrevious1Month
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth = @sPastYearMth2 AND rdr.wRollTypeCode = 'C' THEN ISNULL(rdr.wRollRatio * rtd.wFxRate * rtd.wFxRateChip, 0) ELSE 0 END) AS wRollingCashPrevious2Month
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth = @pYearMth AND rtd.wSetType ='KEY' THEN 1 ELSE 0 END) AS wCheckInCntThisMonth
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth = @sPastYearMth1 AND rtd.wSetType ='KEY' THEN 1 ELSE 0 END) AS wCheckInCntPrevious1Month
			,SUM(CASE WHEN rtd.wYear + rtd.wMonth = @sPastYearMth2 AND rtd.wSetType ='KEY' THEN 1 ELSE 0 END) AS wCheckInCntPrevious2Month
        FROM
    		eRollTranDtl rtd WITH (NOLOCK)
		INNER JOIN
			eRollTranDtlRatio rdr WITH (NOLOCK) ON rtd.RowID = rdr.wReferRID
        INNER JOIN
			eRollTran rt WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo
        INNER JOIN
    		mCompany mc WITH (NOLOCK) ON rt.wCompNo = mc.wCompNo
		LEFT JOIN 
			mLookup ml ON mc.wLocation = ml.wCode and ml.wType ='COUNTRY'
		WHERE ISNULL(rt.wShowType,'') in ('','BX','E')
			AND rt.wAgentCodeIn = @pAgentCodeIn
			--AND mc.wStatus ='A'
			--AND ISNULL(rt.wRefNoBPlay,'') = ''
			AND rtd.wYear+ rtd.wMonth in (@sPastYearMth1, @sPastYearMth2, @pYearMth)
			AND mc.wCompNo is NOT NULL
			AND isnull(rtd.wSettleInstantTranNo,'')=''			-- Skip 即出交易
		GROUP By ml.wTitle
    )
	SELECT cteRolling.*, @sLastCheckInDate as wLastCheckInDate from cteRolling

END



GO
