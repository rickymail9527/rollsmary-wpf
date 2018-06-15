SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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
		;WITH cteAllUsrDepositWithdrawRequest AS (
			SELECT RowID, wCompNo, wCageCodeIn, wCounter, wTranType, wUsrRid, wRefNo, wOrgDate, wAmount, wCurrCode, wFxRate, wRemark,
			wStatus, wIsVoid, wCurDateTime, wUpdBy, wUpdDt
			FROM dbo.eUsrDepositWithdrawRequest AS eudwr WITH (nolock)
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wCounter, wTranType, wUsrRid, wRefNo, wOrgDate, wAmount, wCurrCode, wFxRate, wRemark,
			wStatus, wIsVoid, wCurDateTime, wUpdBy, wUpdDt 
			FROM arch.vwUsrDepositWithdrawRequest AS vudwr WITH (nolock)
		)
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
			cteAllUsrDepositWithdrawRequest AS eudwr
		WHERE
			eudwr.RowID = @pRowID;
	END;
GO
