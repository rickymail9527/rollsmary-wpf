SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetCapitalTran_ByAgent_Freeze] @pAgentCodeIn VARCHAR(14)
	,@pCurrCode CHAR(3)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	;WITH cteAllCapitalTranFreezeDtl AS (
		SELECT RowID, wIOURefNo, wIOURid, wIOUType, wCurrCode, wFreezeAmt, wSettleAmt, wIOUAgentCodeIn, wAgentCodeIn, wEndDate 
		FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		UNION ALL
		SELECT RowID, wIOURefNo, wIOURid, wIOUType, wCurrCode, wFreezeAmt, wSettleAmt, wIOUAgentCodeIn, wAgentCodeIn, wEndDate 
		FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
	)
	SELECT 
		ag.wAgentCodeIn
		,ag.wAgentCode_Display
		,ag.wCName
		,ctd.wIOURefNo AS wRefNo
		,ctd.wIOURid
		,ctd.wIOUType
		,ctd.wCurrCode
		,ctd.wFreezeAmt - wSettleAmt AS wAmount
	FROM cteAllCapitalTranFreezeDtl ctd
	INNER JOIN dbo.mAgent ag
		ON ctd.wIOUAgentCodeIn = ag.wAgentCodeIn
	WHERE ctd.wAgentCodeIn = @pAgentCodeIn
		AND ISNULL(wEndDate, '') = ''
		AND ctd.wCurrCode = @pCurrCode
END
GO
