SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentCommDrinkDtl_Agent] (
    /*查數易*/
    /*
		exec [spq].[GetAgentCommDrinkDtl_Agent] '1000010180', '201410', 'HKD', ''
		exec [spq].[GetAgentCommDrinkDtl_Agent] '1000031235', '201410', 'HKD', '0'
		exec [spq].[GetAgentCommDrinkDtl_Agent] '1000031235', '201410', 'HKD', '1'
	*/
    @pAgentCodeIn AS VARCHAR(14),
    @pYearMth AS	 VARCHAR(6),
    @pCurrCode AS	 VARCHAR(3),
    @pType AS		 VARCHAR(10)
)
AS
BEGIN
    SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

			DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchAgentCommDrinkDtl VARCHAR(1);

		SET @sTable = 'eAgentCommDrinkDtl';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchAgentCommDrinkDtl OUTPUT;	--varchar(1)

    ;WITH cteALLAgentCommDrinkDtl AS
    (
	   SELECT 
		  eacdd.RowID,
		  eacdd.wCompNo,
		  eacdd.wAgentCodeIn,
		  eacdd.wDnAgentCodeIn,
		  eacdd.wYearMth,eacdd.wRollTypeCode,
		  eacdd.wChipCode,
		  eacdd.wCurr,
		  eacdd.wCommRate,
		  eacdd.wDrinkRate,
		  eacdd.wRollingOrg,
		  eacdd.wCommOrg,
		  eacdd.wDrinkShareOrg,
		  eacdd.wDrinkNonShareOrg,
		  eacdd.wDrinkGrp,
		  eacdd.wIsBonus,
		  eacdd.wIsLocalCapital
	   FROM dbo.eAgentCommDrinkDtl AS eacdd
	   WHERE eacdd.wAgentCodeIn = @pAgentCodeIn
		    AND eacdd.wYearMth = @pYearMth
		    AND eacdd.wCurr = @pCurrCode
		    AND ((  @pType = '')
			    OR (	 @pType = '0'
					 AND eacdd.wDrinkGrp = 0
				  )
			    OR (	 @pType = '1'
					 AND eacdd.wDrinkGrp = 1
			    )
			   )
	   UNION ALL
	   SELECT 
		  vacdd.RowID,
		  vacdd.wCompNo,
		  vacdd.wAgentCodeIn,
		  vacdd.wDnAgentCodeIn,
		  vacdd.wYearMth,vacdd.wRollTypeCode,
		  vacdd.wChipCode,
		  vacdd.wCurr,
		  vacdd.wCommRate,
		  vacdd.wDrinkRate,
		  vacdd.wRollingOrg,
		  vacdd.wCommOrg,
		  vacdd.wDrinkShareOrg,
		  vacdd.wDrinkNonShareOrg,
		  vacdd.wDrinkGrp,
		  vacdd.wIsBonus,
		  vacdd.wIsLocalCapital
	   FROM arch.vwAgentCommDrinkDtl AS vacdd
	   WHERE @sUseArchAgentCommDrinkDtl = 'Y'
	   		AND vacdd.wAgentCodeIn = @pAgentCodeIn
		    AND vacdd.wYearMth = @pYearMth
		    AND vacdd.wCurr = @pCurrCode
		    AND ((  @pType = '')
			    OR (	 @pType = '0'
					 AND vacdd.wDrinkGrp = 0
				  )
			    OR (	 @pType = '1'
					 AND vacdd.wDrinkGrp = 1
			    )
			   )
    )
    SELECT
	   eacdd.RowID,
	   eacdd.wCompNo,
	   mc.wCName AS wCompCName,
	   eacdd.wAgentCodeIn,
	   ma.wAgentCode,
	   ma.wCName AS wAgentCName,
	   eacdd.wDnAgentCodeIn,
	   ma2.wAgentCode AS wDnAgentCode,
	   ma2.wCName AS wDnAgentCName,
	   eacdd.wYearMth,
	   eacdd.wRollTypeCode,
	   mrt.wCName AS wRollTypeCodeCName,
	   eacdd.wChipCode,
	   eacdd.wCurr AS wCurrCode,
	   eacdd.wCommRate,
	   eacdd.wDrinkRate,
	   eacdd.wRollingOrg,
	   eacdd.wCommOrg,
	   eacdd.wDrinkShareOrg,
	   eacdd.wDrinkNonShareOrg,
	   (CASE WHEN (eacdd.wDrinkGrp = 1) THEN N'永利' ELSE N'共通' END) AS wDrinkGrpStr,
	   eacdd.wIsBonus,
	   (CASE WHEN (eacdd.wIsLocalCapital = 'Y') THEN N'是' ELSE N'否' END) AS wIsLocalCapitalStr,
	   cg.wCName AS wCageCName,
	   CASE WHEN (eacdd.wRollingOrg = 0 AND eacdd.wCommOrg > 0) THEN N'POKER' ELSE N'百家樂' END AS wGameType
    FROM cteALLAgentCommDrinkDtl eacdd
    LEFT JOIN dbo.mCompany mc ON mc.wCompNo = eacdd.wCompNo
    LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = eacdd.wAgentCodeIn
    LEFT JOIN dbo.mAgent ma2 ON ma2.wAgentCodeIn = eacdd.wDnAgentCodeIn
    LEFT JOIN dbo.mCage cg ON cg.wCompNo = eacdd.wCompNo
						AND cg.wCageCode = '001'
    LEFT JOIN dbo.mRollType mrt ON mrt.wRollTypeCode = eacdd.wRollTypeCode
							AND mrt.wCompNo = 10
  --  WHERE eacdd.wAgentCodeIn = @pAgentCodeIn
		--AND eacdd.wYearMth = @pYearMth
		--AND eacdd.wCurr = @pCurrCode
		--AND ((  @pType = '')
		--	OR (	  @pType = '0'
		--		  AND eacdd.wDrinkGrp = 0
		--	   )
		--	OR (	  @pType = '1'
		--		  AND eacdd.wDrinkGrp = 1
		--	)
		--    );
END;
GO
