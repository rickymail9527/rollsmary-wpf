SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetCapitalTran_ByAgent_Store] @pAgentCodeIn VARCHAR(14)
	,@pLocationGrp VARCHAR(15)
	,@pCurrCode CHAR(3)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SET @pLocationGrp = CASE WHEN @pLocationGrp = 'philip01' THEN 'philip02' ELSE @pLocationGrp END 

	;WITH cteAllCapitalTran AS (
		SELECT RowID, wAmount, wCurrCode, wCompNo, wCageCodeIn, wCounter, wType, wTranType, wAgentCodeIn
		FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAmount, wCurrCode, wCompNo, wCageCodeIn, wCounter, wType, wTranType, wAgentCodeIn 
		FROM arch.vwCapitalTran AS vct WITH (nolock)
	)
	SELECT ct.wCompNo
		,mc.wCName AS  wCompCName
		,SUM(ct.wAmount * CASE WHEN wTranType = 'CS' THEN 1 ELSE - 1 END) AS wAmount
		,ct.wCurrCode
		--,mc.wCName AS wCompCName
		,mc2.wCName AS wCageCName
		,ct.wCageCodeIn
		,ct.wCounter
	FROM cteAllCapitalTran ct
	INNER JOIN dbo.mCompany mc
		ON ct.wCompNo = mc.wCompNo
	INNER JOIN dbo.mCage AS mc2 ON mc2.wCageCodeIn = ct.wCageCodeIn
	WHERE ct.wType IN ('S','C')
		AND ct.wAgentCodeIn = @pAgentCodeIn
		AND ct.wCurrCode = @pCurrCode
		AND CASE WHEN mc.wLocationGrp = 'philip01' THEN 'philip02' ELSE mc.wLocationGrp END = @pLocationGrp
	GROUP BY ct.wCompNo
		,mc.wCName
		,mc2.wCName
		,ct.wCageCodeIn
		,ct.wCounter
		,ct.wCurrCode
END
GO
