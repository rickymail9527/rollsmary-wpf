SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetTranList_ByAdmissionID] (
	/*
		版面：電投轉碼調整 check AdmissionID存不存在
		exec [spq].[GetTelebetTranList_ByAdmissionID] 1
	*/
	@pAdmissionID BIGINT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT tt.RowID, tt.AdmissionID, tt.CurrCode, tt.Ratio
	FROM dbo.TelebetTran tt
	WHERE tt.AdmissionID = @pAdmissionID

END
GO
