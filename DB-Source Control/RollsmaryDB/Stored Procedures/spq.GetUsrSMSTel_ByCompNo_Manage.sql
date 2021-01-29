SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetUsrSMSTel_ByCompNo_Manage]
	@pSMSGrp varchar(50)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	;WITH cteAllUsrSMSTel AS (
		SELECT RowID, wAgentCodeIn, wCustomerRid, wType, wUserLineGrp, wDialCode, wTel, wSMSGrp, wManageLvlAgentCodeIn, wSeq--, wReferrerProfileRID 
		FROM dbo.eUsrSMSTel AS eust WITH (nolock)
		WHERE eust.wStatus <> 'T'
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCustomerRid, wType, wUserLineGrp, wDialCode, wTel, wSMSGrp, wManageLvlAgentCodeIn, wSeq 
		-- FROM arch.vwUsrSMSTel AS vust WITH (nolock)
	)
	SELECT * 
	FROM cteAllUsrSMSTel 
	WHERE cteAllUsrSMSTel.wSMSGrp = @pSMSGrp
	
END


GO
