-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetUsrDepositWithdrawRequest_ByRowID] ( @pRowID BIGINT )
AS
	BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
		SET NOCOUNT ON;

    -- Insert statements for procedure here
		SELECT
			eudwr.RowID,
			eudwr.wCompNo,
			eudwr.wCageCodeIn,
			eudwr.wCounter,
			eudwr.wTranType,
			eudwr.wUsrRid,
			eudwr.wRefNo,
			eudwr.wOrgDate,
			eudwr.wAmount,
			eudwr.wCurrCode,
			eudwr.wFxRate,
			eudwr.wRemark,
			eudwr.wStatus,
			eudwr.wIsVoid,
			eudwr.wCurDateTime,
			eudwr.wUpdBy,
			eudwr.wUpdDt
		FROM
			dbo.eUsrDepositWithdrawRequest AS eudwr
		WHERE
			eudwr.RowID = @pRowID;
	END;