SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetUsrSMSTel_ByUser]
	@pAgentCodeIn VARCHAR(14),
	@pCustomerRid BIGINT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	;WITH cteAllUsrSMSTel AS (
		SELECT RowID, wAgentCodeIn, wCustomerRid, wType, wUserLineGrp, wDialCode, wTel, wSMSGrp, wManageLvlAgentCodeIn, eust.wSeq, wCountryCode , eust.wSunBinding,
		eust.wUpdBy,eust.wUpdDt,eust.wStatus--, eust.wReferrerProfileRID
		FROM dbo.eUsrSMSTel AS eust WITH (nolock)
		WHERE eust.wStatus <> 'T'	AND eust.wSMSGrp<>'SMS_GRP_MTB'
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCustomerRid, wType, wUserLineGrp, wDialCode, wTel, wSMSGrp, wManageLvlAgentCodeIn, wSeq, wCountryCode 
		-- FROM arch.vwUsrSMSTel AS vust WITH (nolock)
	)
	SELECT RowID, wAgentCodeIn, wCustomerRid, wType, wUserLineGrp, wDialCode, wTel, wSMSGrp, wManageLvlAgentCodeIn, wSeq, wCountryCode , wSunBinding,wUpdBy,wUpdDt,wStatus
	FROM cteAllUsrSMSTel 
	WHERE (wAgentCodeIn = @pAgentCodeIn AND ISNULL(@pCustomerRid,'') = '')
	OR (wCustomerRid = @pCustomerRid AND ISNULL(@pAgentCodeIn,'') = '')
	
END


GO
