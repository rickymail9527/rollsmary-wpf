SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec [spq].[GetRoveTran] 10000000019186

CREATE PROCEDURE [spq].[GetRoveTran]
	@pRowID BIGINT
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteAllRoveTran AS (
	   SELECT ert.RowID, ert.wCompNo, ert.wAgentCodeIn, ert.wTranNo, ert.wCurDateTime, ert.wUpdBy, ert.wUpdDt, ert.wAuthBy, ert.wStatus, ert.wIsVoid, ert.wDate, ert.wRovePlayerRowId, ert.wRoveAgentRowId, 
			ert.wSourceOfFund, ert.wOtherSourceOfFund, ert.wRemark, ert.wStaffNo, ert.wReviewedBy, ert.wReviewedByStaffNo, ert.wReviewedByStaffTitle, ert.wReviewDate, ert.wReportNo, 
			ert.wHasThirdParty FROM dbo.eRoveTran AS ert
	--    UNION ALL
	--    SELECT vrt.RowID, vrt.wCompNo, vrt.wAgentCodeIn, vrt.wTranNo, vrt.wCurDateTime, vrt.wUpdBy, vrt.wUpdDt, vrt.wAuthBy, vrt.wStatus, vrt.wIsVoid, vrt.wDate, vrt.wRovePlayerRowId, vrt.wRoveAgentRowId, 
	-- 		vrt.wSourceOfFund, vrt.wOtherSourceOfFund, vrt.wRemark, vrt.wStaffNo, vrt.wReviewedBy, vrt.wReviewedByStaffNo, vrt.wReviewedByStaffTitle, vrt.wReviewDate, vrt.wReportNo, 
	-- 		vrt.wHasThirdParty FROM arch.vwRoveTran AS vrt
     )
	SELECT rt.RowID, rt.wCompNo, rt.wAgentCodeIn, rt.wTranNo, rt.wCurDateTime, rt.wUpdBy, rt.wUpdDt, rt.wAuthBy, rt.wStatus, rt.wIsVoid, rt.wDate, rt.wRovePlayerRowId, rt.wRoveAgentRowId, 
			rt.wSourceOfFund, rt.wOtherSourceOfFund, rt.wRemark, rt.wStaffNo, rt.wReviewedBy, rt.wReviewedByStaffNo, rt.wReviewedByStaffTitle, rt.wReviewDate, rt.wReportNo, 
			rt.wHasThirdParty
	FROM cteAllRoveTran AS rt
	WHERE rt.RowID = @pRowID
END

GO
