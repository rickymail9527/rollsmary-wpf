CREATE PROCEDURE [spa].[MonthEndPointsBonus]
AS
BEGIN
	SET NOCOUNT ON;
    
    DECLARE
    	@sMainCompNo		INT,
        @sYearMth			VARCHAR(6),
   		@sBillion			NUMERIC(22,4)

	SET @sBillion = 100000000;        
    SET @sMainCompNo = [dbo].[fnGetMainCompNo](-1, 'mac01');
    SET @sYearMth = [dbo].[fnGetNowPeriodYearMonth](@sMainCompNo);
    
	;WITH cteAgentSoleRolling AS (
		SELECT
			rtd.wAgentCodeIn,
			wRolling = ISNULL(SUM(rtd.wRolling * rtd.wFxRate), 0)
		FROM
			eRollTranDtl rtd WITH (NOLOCK)
		INNER JOIN
			eRollTran rt ON rt.wTranNo = rtd.wTranNo
		WHERE
			CONCAT(rtd.wYear, rtd.wMonth) = @sYearMth
		AND
			rtd.wSettleInstantTranNo IS NULL
		AND 
			ISNULL(rt.wShowType,'') in ('','BX')
		GROUP BY
			rtd.wAgentCodeIn
	), cteOtherLineGrp AS (
    	SELECT
        	DISTINCT wLineGrp
        FROM
        	mCompanyLineGrp cl
        WHERE
        	cl.wLineGrp != ''
    	AND
        	cl.wExpireYearMth = ''    
    ), cteAgentLineRolling AS (
		SELECT 
			a.wAgentCodeIn, 
			wRolling = SUM(r.wRolling) / @sBillion,
            wRollingSub = SUM(CASE WHEN al.wAgentCodeIn != al.wLvlAgentCodeIn THEN r.wRolling ELSE 0 END) / @sBillion
		FROM 
			mAgent a
		INNER JOIN
			mAgentLevel al ON a.wAgentCodeIn = al.wLvlAgentCodeIn AND al.wExpireYearMth = '' AND (a.wShareLevel = al.wShareLevel OR al.wGroupHasCapital = 0)
		LEFT JOIN
        	cteOtherLineGrp fil ON a.wLineGrp = fil.wLineGrp
		LEFT JOIN
			cteAgentSoleRolling r ON r.wAgentCodeIn = al.wAgentCodeIn
		WHERE
			a.wAgentLevel >= 3
		AND
			a.wType = 'AGENT'
        AND
        	fil.wLineGrp IS NULL
		GROUP by
			a.wAgentCodeIn
	)
    
    SELECT * FROM cteAgentLineRolling

END