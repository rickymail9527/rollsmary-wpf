SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [uoa].[spqGetUoRollingByAgent]
(
	-- Exec [uoa].[spqGetUoRollingByAgent] '1000011913', '201506', 's', 0, '',''
	@pAgentCodeIn AS		VARCHAR(18),
    @pYearMth AS			CHAR(6),
    @pMode AS	 		VARCHAR(1), --A for All 個人及下線,P for Person 個人,S for Subordinate 下線
    @pCompNo AS			INT = 0, -- 0 for All
	@pCurrCode			VARCHAR(5), -- '' for all
	@pLocationGrp       VARCHAR(10) -- '' for all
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
        	(@pMode = 'A' OR (@pMode = 'P' AND wAgentCodeIn = @pAgentCodeIn) OR (@pMode = 'S' AND wAgentCodeIn != @pAgentCodeIn))
		GROUP BY 
			wAgentCodein
    )
    --------------------------------------------------------------------------------------------------------------------------------
	--SELECT * FROM cteUnderAgentCodeIn; RETURN;
	SELECT
		ma.wAgentCode, ma.wAgentCodeIn, ma.wCName, 
		case when (@pCurrCode = '' or @pCurrCode = 'HKD') then
			SUM(rtd.wRollingHKD)
		else
			SUM(rtd.wRolling)
		end as wRolling		
	FROM
		eRollTranDtl  rtd
	INNER JOIN dbo.eRollTran ert ON rtd.wTranNo =ert.wTranNo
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
