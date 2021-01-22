SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetTranPlayTypeInfoList]
(
/*

		版面: 電投 --> 電投記錄管理 -->電投玩法記錄
		Remark: 
		exec [spq].[GetTelebetWalletTranByRowID] 0
*/
	@pAdmissionID	BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

	SELECT ttpti.RowID, ttpti.AdmissionID, ttpti.PlayType, ttpti.RefNo, tt.SysStatus
	FROM dbo.TelebetTranPlayTypeInfo ttpti WITH(NOLOCK)
	INNER JOIN dbo.TelebetTran tt ON tt.AdmissionID = ttpti.AdmissionID
	WHERE ttpti.AdmissionID = @pAdmissionID

END;
GO
