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

	;WITH cteAllCapitalTran AS (
		SELECT ectfd.RowID, ectfd.wRefNo, ectfd.wIOURefNo, ectfd.wIOURid, ectfd.wIOUType, ectfd.wCurrCode, ectfd.wAmount, ectfd.wTotSetAmt, ectfd.wAgentCodeIn, ectfd.wStatus, mai.wAgentCodeIn AS wIOUAgentCodeIn
		FROM dbo.eCapitalTran AS ectfd WITH (nolock)
		INNER JOIN dbo.mAgentIOU mai  WITH (nolock)
		ON ectfd.wIOURefNo = mai.wRefNo
		WHERE ectfd.wStatus = 'O' AND ectfd.wTranType = 'CS' AND ectfd.wType = 'F'
		--UNION ALL
		--SELECT RowID, wIOURefNo, wIOURid, wIOUType, wCurrCode, wFreezeAmt, wSettleAmt, wIOUAgentCodeIn, wAgentCodeIn, wEndDate 
		--FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
	)
	SELECT 
		ag.wAgentCodeIn
		,ag.wAgentCode_Display
		,ag.wCName
		,ag.wAgentCode_Src
		,ag.wAgentCode_Old
		,ctd.wIOURefNo
		,ctd.wRefNo
		,ctd.wIOURid
		,ctd.wIOUType
		,ctd.wCurrCode
		,ctd.wAmount - wTotSetAmt AS wAmount
	FROM cteAllCapitalTran ctd
	INNER JOIN dbo.mAgent ag
		ON ctd.wIOUAgentCodeIn = ag.wAgentCodeIn
	WHERE ctd.wAgentCodeIn = @pAgentCodeIn
		AND ctd.wCurrCode = @pCurrCode
END

GO
