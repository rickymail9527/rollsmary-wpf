SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetIOUAllowFreeze_ByAgent] @pAgentCodeIn VARCHAR(14)
	,@pLocationGrp VARCHAR(15)
	,@pCurrCode CHAR(3)
	,@pSubsidiary CHAR(1) = 'Y'		-- 下線 OR 指定AGENT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


	WITH cteFilterAgent
	AS (
		SELECT wAgentCodeIn
		FROM dbo.mAgentLevel
		WHERE wLvlAgentCodeIn = @pAgentCodeIn
			AND wExpireYearMth = ''
			AND ((@pSubsidiary = 'Y')
			OR (@pSubsidiary = 'N' AND wAgentCodeIn = @pAgentCodeIn))
		GROUP BY wAgentCodeIn
		)


	SELECT iou.wRefNo
		,ag.wAgentCodeIn
		,ag.wAgentCode_Display
		,ag.wAgentCode_Src
		,ag.wAgentCode_Old
		,ag.wCName
		,iou.wCurrCode
		,iou.wCompNo
		,wCompCName = mc.wCName
		,iou.wMType
		,iou.wOutstanding
		,wFreezedAmt = iou.wFreezeAmt
		,wAmount = iou.wOutstanding - iou.wFreezeAmt
		,wIOURid = iou.wRefRID
		,wIOUType = iou.wMType
		,iou.wTranType
		,iou.wRateType
		,iou.wFxRate
		,iou.wSourceCurrCode
		,iou.wSourceFxRate
	FROM dbo.mAgentIOU iou
	INNER JOIN cteFilterAgent fa
		ON iou.wAgentCodeIn = fa.wAgentCodeIn
	INNER JOIN dbo.mCompany mc
		ON iou.wCompNo = mc.wCompNo
	INNER JOIN dbo.mAgent ag
		ON iou.wAgentCodeIn = ag.wAgentCodeIn
	WHERE (
			mc.wLocationGrp = @pLocationGrp
			OR ISNULL(@pLocationGrp, '') = ''
			)
		AND iou.wCurrCode = @pCurrCode
		AND wOutstanding > wFreezeAmt
END

GO
