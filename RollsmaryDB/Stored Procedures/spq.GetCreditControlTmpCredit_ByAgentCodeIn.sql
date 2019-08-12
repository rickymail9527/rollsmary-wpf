SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlTmpCredit_ByAgentCodeIn]
(
	@pAgentCodeIn			VARCHAR(14),
	@pIsAll					CHAR(1) = 'N'


)
AS
BEGIN
	SET NOCOUNT ON;
	
	;WITH cteAllCreditControlTmpCredit AS (
		SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wPeriodCodeIn, wAgentCodeIn, wNoticeDate, wCreditTmpAmt,
		wCreditLimitDate, wCreditMarker, wRemark, wUpdBy, wUpdDt FROM dbo.eCreditControlTmpCredit AS ectc WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wPeriodCodeIn, wAgentCodeIn, wNoticeDate, wCreditTmpAmt,
		-- wCreditLimitDate, wCreditMarker, wRemark, wUpdBy, wUpdDt FROM arch.vwCreditControlTmpCredit AS vctc WITH (nolock)
	), cteTmpCredit AS (
	SELECT 
		ROW_NUMBER() OVER (ORDER BY cca.wCurDateTime DESC) AS wRowID,
		cca.*
		,ag.wCName
		,wUpdByCName = usr.wCName
		
	FROM 
		cteAllCreditControlTmpCredit cca
	INNER JOIN 
		dbo.mAgent ag 
		ON cca.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN
		dbo.mUsr usr
		ON cca.wUpdBy = usr.RowID      
	WHERE cca.wAgentCodeIn = @pAgentCodeIn
	)
	 SELECT
   	*
    FROM
    	cteTmpCredit c
    WHERE 
		@pIsAll = 'Y' OR wRowID <= 10
	ORDER BY
    	c.wCurDateTime DESC	
    
END

GO
