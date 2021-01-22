SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentReferrer_UserControl] (
	@pRowID BIGINT,
	@pReferrerNo VARCHAR(8)
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE
		@sRowID BIGINT = @pRowID,
		@sReferrerNo VARCHAR(8) = ISNULL(@pReferrerNo,'')

	IF (@sReferrerNo != '' AND @sRowID = '')
	BEGIN
		SELECT TOP 1 @sRowID = rp.RowID FROM dbo.ReferrerProfile rp WHERE rp.RecStatus = 'A' AND rp.ReferrerNo = @sReferrerNo
	END
    

    SELECT RowID, rp.ReferrerNo, rp.ReferrerName, rp.NickName, rp.RecStatus
	FROM dbo.ReferrerProfile rp
	WHERE RecStatus = 'A' 
		AND rp.RowID = @sRowID

END

GO
