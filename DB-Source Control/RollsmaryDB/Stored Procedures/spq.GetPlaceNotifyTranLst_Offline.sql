SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPlaceNotifyTranLst_Offline] (
/*
	版面:		場面管理->現金確認
	Remark:
	exec [spq].[GetPlaceNotifyTranLst] 10
*/
	@pCompNo BIGINT = 0
	)
AS
BEGIN
	SET NOCOUNT ON;

	;With cteAllWriteRollTran AS
	(
		Select RowID, wCardCode, wStatus, wInDateTime, wTranNo from RollsMary_Offline.arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wCardCode, wStatus, wInDateTime, wTranNo from RollsMary_Offline.dbo.eRollTran WITH (nolock)
	), cteAllReadRollTran AS
	(
		Select vrt.RowID, vrt.wCardCode, vrt.wStatus, vrt.wInDateTime, vrt.wTranNo from RollsMary.arch.vwRollTran vrt WITH (nolock)
		LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo
		WHERE wrt.wTranNo IS NULL
		UNION ALL
		Select ert.RowID, ert.wCardCode, ert.wStatus, ert.wInDateTime, ert.wTranNo from RollsMary.dbo.eRollTran ert WITH (nolock)
		LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
		WHERE wrt.wTranNo IS NULL
	), cteAllRollTran AS
	(
		Select RowID, wCardCode, wStatus, wInDateTime from cteAllWriteRollTran
		UNION ALL
		Select RowID, wCardCode, wStatus, wInDateTime from cteAllReadRollTran
	),
	cteAllPlaceNotifyTran AS (
		  SELECT epnt.RowID, epnt.wRollTranRID, epnt.wCompNo, epnt.wType, epnt.wAgentCodeIn, epnt.wDescrption, epnt.wAmount, epnt.wCurDateTime, epnt.wCreateBy,
		  epnt.wUpdDt, epnt.wConfirmBy, epnt.wConfirmDt FROM RollsMary.dbo.ePlaceNotifyTran AS epnt
		  UNION ALL
		  SELECT vpnt.RowID, vpnt.wRollTranRID, vpnt.wCompNo, vpnt.wType, vpnt.wAgentCodeIn, vpnt.wDescrption, vpnt.wAmount, vpnt.wCurDateTime, vpnt.wCreateBy,
		  vpnt.wUpdDt, vpnt.wConfirmBy, vpnt.wConfirmDt FROM RollsMary.arch.vwPlaceNotifyTran AS vpnt
	)
	SELECT epnt.RowID, epnt.wRollTranRID, ma.wCName, ma.wEName, ma.wAgentCode_Display + ISNULL(ert.wCardCode,'') AS wAgentCode_Display, epnt.wCompNo, epnt.wType, epnt.wAgentCodeIn, ert.wInDateTime, epnt.wDescrption, epnt.wAmount, epnt.wCurDateTime, epnt.wCreateBy, 
	mu.wCName AS wCreateCName, epnt.wUpdDt, epnt.wConfirmBy, epnt.wConfirmDt 
	FROM cteAllPlaceNotifyTran epnt
	INNER JOIN cteAllRollTran ert ON epnt.wRollTranRID = ert.RowID
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = epnt.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu ON epnt.wCreateBy = mu.RowID
	WHERE epnt.wCompNo = @pCompNo
	AND ISNULL(epnt.wConfirmBy,'') = ''
	AND ert.wStatus = 'O'
	ORDER BY ert.wInDateTime DESC
END

GO
