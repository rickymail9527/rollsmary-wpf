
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

	SELECT 
		ag.wAgentCodeIn
		,ag.wAgentCode_Display
		,ag.wCName
		,ctd.wIOURefNo AS wRefNo
		,ctd.wIOURid
		,ctd.wIOUType
		,ctd.wCurrCode
		,ctd.wFreezeAmt - wSettleAmt AS wAmount
	FROM dbo.eCapitalTranFreezeDtl ctd
	INNER JOIN dbo.mAgent ag
		ON ctd.wIOUAgentCodeIn = ag.wAgentCodeIn
	WHERE ctd.wAgentCodeIn = @pAgentCodeIn
		AND ISNULL(wEndDate, '') = ''
		AND ctd.wCurrCode = @pCurrCode
END