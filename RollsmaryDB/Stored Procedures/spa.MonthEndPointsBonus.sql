SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[MonthEndPointsBonus]
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
	   @sMainCompNo INT,
	   @sYearMth	 VARCHAR(6),
	   @sBillion	 NUMERIC(22, 4);

    SET @sBillion = 100000000;
    SET @sMainCompNo = [dbo].[fnGetMainCompNo](-1, 'mac01');
    SET @sYearMth = [dbo].[fnGetNowPeriodYearMonth](@sMainCompNo);

 --   DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sYearMth + '01')

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchRollTran VARCHAR(1);							

	SET @sTable = 'eRollTran';
	SET @sDateTime = @sYearMth + '01';
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)
	
	;WITH cteAllRollTran AS
    (
	   SELECT wTranNo, wShowType FROM arch.vwRollTran WHERE @sUseArchRollTran = 'Y'
	   UNION ALL
	   SELECT wTranNo, wShowType FROM dbo.eRollTran
    ),
	    cteAllRollTranDtl AS
    (
	   SELECT wAgentCodeIn, wRolling, wFxRate, wTranNo, wYear, wMonth, wSettleInstantTranNo FROM arch.vwRollTranDtl WHERE @sUseArchRollTran = 'Y'
	   UNION ALL
	   SELECT wAgentCodeIn, wRolling, wFxRate, wTranNo, wYear, wMonth, wSettleInstantTranNo FROM dbo.eRollTranDtl
    ),
	    cteAgentSoleRolling AS
    (
	   SELECT
		  rtd.wAgentCodeIn,
		  wRolling = ISNULL(SUM(rtd.wRolling * rtd.wFxRate), 0)
	   FROM cteAllRollTranDtl rtd WITH (NOLOCK)
	   INNER JOIN cteAllRollTran rt ON rt.wTranNo = rtd.wTranNo
	   WHERE CONCAT(rtd.wYear, rtd.wMonth) = @sYearMth
		    AND rtd.wSettleInstantTranNo IS NULL
		    AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'E')
	   GROUP BY rtd.wAgentCodeIn
    ),
	    cteOtherLineGrp AS
    (
	   SELECT DISTINCT wLineGrp FROM mCompanyLineGrp cl WHERE cl.wLineGrp != '' AND cl.wExpireYearMth = ''
    ),
	    cteAgentLineRolling AS
    (
	   SELECT
		  a.wAgentCodeIn,
		  wRolling = SUM(r.wRolling) / @sBillion,
		  wRollingSub = SUM(CASE WHEN al.wAgentCodeIn != al.wLvlAgentCodeIn THEN r.wRolling ELSE 0 END) / @sBillion
	   FROM mAgent a
	   INNER JOIN mAgentLevel al ON a.wAgentCodeIn = al.wLvlAgentCodeIn
							  AND al.wExpireYearMth = ''
							  AND (	a.wShareLevel = al.wShareLevel
									OR al.wGroupHasCapital = 0
								 )
	   LEFT JOIN cteOtherLineGrp fil ON a.wLineGrp = fil.wLineGrp
	   LEFT JOIN cteAgentSoleRolling r ON r.wAgentCodeIn = al.wAgentCodeIn
	   WHERE a.wAgentLevel >= 3
		    AND a.wType = 'AGENT'
		    AND fil.wLineGrp IS NULL
	   GROUP BY a.wAgentCodeIn
    )
    SELECT * FROM cteAgentLineRolling;

END;




GO
