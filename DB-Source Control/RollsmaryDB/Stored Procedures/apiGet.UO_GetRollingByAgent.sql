SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetRollingByAgent]
(
	-- Exec [apiGet].[UO_GetRollingByAgent] '1000010180', '201506', 'S', 0, '',''
	-- Exec [apiGet].[UO_GetRollingByAgent] '1000010180', '201206', 'A', 0, 'PHP','philip01'
	@pAgentCodeIn 		VARCHAR(14),
    @pYearMth			VARCHAR(6),
    @pShowType	 		VARCHAR(1),		-- A for All 個人及下線,P for Person 個人,S for Subordinate 下線
    @pCompNo			INT = 0,		-- 0 for All
	@pCurrCode			VARCHAR(3),		-- '' for all
	@pLocationGrp       VARCHAR(15)		-- '' for all
)
AS
BEGIN
	SET NOCOUNT ON;

    DECLARE @sAgentCode nvarchar(20) ,
			@sType NVARCHAR(10)
	SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END
    -- 下線戶口 --------------------------------------------------------------------------------------------------------------------

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pYearMth + '01')

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);							

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;WITH cteUnderAgentCodeIn AS (
		SELECT 
			wAgentCodein 
		FROM 
			mAgentLevel  
		WHERE 
			wLvlAgentCodeIn = @pAgentCodeIn 
		AND 
			((wExpireYearMth >= @pYearMth and wEffectYearMth <= @pYearMth )   or isNull(wExpireYearMth,'') = '') 
        AND
        	(@pShowType = 'A' OR (@pShowType = 'P' AND wAgentCodeIn = @pAgentCodeIn) OR (@pShowType = 'S' AND wAgentCodeIn != @pAgentCodeIn))
		GROUP BY 
			wAgentCodein
    ),
    --------------------------------------------------------------------------------------------------------------------------------
	--SELECT * FROM cteUnderAgentCodeIn; RETURN;
	cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wShowType from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wRollingHKD, wFxRate, wCurrCode, wCompNo, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wRollingHKD, wFxRate, wCurrCode, wCompNo, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT
		ma.wAgentCode, ma.wAgentCodeIn, ma.wCName AS wAgentCName, 
		case when (@pCurrCode = '' or @pCurrCode = 'HKD') then
			SUM(rtd.wRollingHKD)
		else
			SUM(rtd.wRolling)
		end as wRolling		
	FROM
		cteAllRollTranDtl  rtd
	INNER JOIN cteAllRollTran ert ON rtd.wTranNo =ert.wTranNo
	INNER JOIN dbo.mAgent ma ON ert.wAgentCodeIn = ma.wAgentCodeIn
	INNER JOIN cteUnderAgentCodeIn a ON rtd.wAgentCodeIn = a.wAgentCodeIn
	INNER JOIN dbo.mCompany mc ON ert.wCompNo = mc.wCompNo
	WHERE
		rtd.wYear = LEFT(@pYearMth, 4) AND rtd.wMonth = RIGHT(@pYearMth, 2)
    AND
    	(@pCompNo = 0 OR rtd.wCompNo = @pCompNo)
	AND
		(@pCurrCode = '' OR rtd.wCurrCode = @pCurrCode)
	AND
		(@pLocationGrp = '' OR mc.wLocationGrp = @pLocationGrp)
	AND 
			ISNULL(ert.wShowType,'') in ('','BX','E') 
	GROUP BY
		ma.wAgentCode, ma.wCName, ma.wAgentCodeIn
	ORDER BY
       	CASE WHEN ma.wAgentCodeIn = @pAgentCodeIn THEN 0 ELSE 1 END,
        SUM(rtd.wRolling * rtd.wFxRate) DESC


    	
END
GO
GRANT EXECUTE ON  [apiGet].[UO_GetRollingByAgent] TO [ITUserSU]
GO
