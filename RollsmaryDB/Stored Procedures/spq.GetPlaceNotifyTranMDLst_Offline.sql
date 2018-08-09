SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPlaceNotifyTranMDLst_Offline] (
/*
	版面:		場面管理->客戶接待確認
	Remark:
	exec [spq].[GetPlaceNotifyTranLst] 10
*/

	@pCompNo BIGINT
	)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAllWriteRollTran AS
	(
		SELECT RowID, wTranNo, wCardCode, wStatus, wInDateTime, wOutDateTime FROM RollsMary_Offline.arch.vwRollTran WITH (NOLOCK)
		UNION ALL
		SELECT RowID,wTranNo, wCardCode, wStatus, wInDateTime, wOutDateTime FROM RollsMary_Offline.dbo.eRollTran WITH (NOLOCK)
	),
	cteAllReadRollTran AS
	(
		SELECT vrt.RowID, vrt.wTranNo, vrt.wCardCode, vrt.wStatus, vrt.wInDateTime, vrt.wOutDateTime 
		FROM RollsMary.arch.vwRollTran vrt WITH (NOLOCK)
		LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo
		WHERE wrt.wTranNo IS NULL
		UNION ALL
		SELECT ert.RowID, ert.wTranNo, ert.wCardCode, ert.wStatus, ert.wInDateTime, ert.wOutDateTime 
		FROM RollsMary.dbo.eRollTran ert WITH (NOLOCK)
		LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
		WHERE wrt.wTranNo IS NULL
	),
	cteAllRollTran AS
	(
		SELECT * FROM cteAllWriteRollTran
		UNION ALL
		SELECT * FROM cteAllReadRollTran
	),
	cteAllMDContactNotes AS (
		  SELECT emcn.wFollowBy, emcn.wAgentType, emcn.wRollTranNo FROM RollsMary.dbo.eMDContactNotes AS emcn
		  UNION ALL
		  SELECT vmcn.wFollowBy, vmcn.wAgentType, vmcn.wRollTranNo FROM RollsMary.arch.vwMDContactNotes AS vmcn
	),
	cteAllPlaceNotifyTran AS (
		  SELECT epnt.RowID, epnt.wRollTranRID, epnt.wCompNo, epnt.wType, epnt.wAgentCodeIn, epnt.wDescrption, epnt.wAmount, epnt.wCurDateTime, epnt.wCreateBy,
		  epnt.wUpdDt, epnt.wConfirmBy, epnt.wConfirmDt FROM RollsMary.dbo.ePlaceNotifyTran AS epnt
		  UNION ALL
		  SELECT vpnt.RowID, vpnt.wRollTranRID, vpnt.wCompNo, vpnt.wType, vpnt.wAgentCodeIn, vpnt.wDescrption, vpnt.wAmount, vpnt.wCurDateTime, vpnt.wCreateBy,
		  vpnt.wUpdDt, vpnt.wConfirmBy, vpnt.wConfirmDt FROM RollsMary.arch.vwPlaceNotifyTran AS vpnt
	)
	SELECT epnt.RowID, epnt.wRollTranRID, ma.wCName, ma.wEName, ma.wAgentCode_Display + ISNULL(ert.wCardCode,'') AS wAgentCode_Display, epnt.wCompNo, epnt.wType, epnt.wAgentCodeIn, ert.wInDateTime, epnt.wDescrption, epnt.wAmount, epnt.wCurDateTime, epnt.wCreateBy, 
	mu.wCName AS wCreateCName, epnt.wUpdDt, epnt.wConfirmBy, epnt.wConfirmDt ,md.wFollowBy,md.wAgentType,mdUsr.wCName AS wFollowByCName
	FROM cteAllPlaceNotifyTran epnt
	INNER JOIN cteAllRollTran ert ON epnt.wRollTranRID = ert.RowID
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = epnt.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu ON epnt.wCreateBy = mu.RowID
	LEFT JOIN cteAllMDContactNotes AS md ON  ert.wTranNo = md.wRollTranNo
	LEFT JOIN RollsMary.dbo.mUsr AS mdUsr ON md.wFollowBy = mdUsr.RowID
	WHERE epnt.wCompNo = @pCompNo
	AND (ert.wStatus IN ( 'O' ,'C'))	-- eRollTran 離場後 wStatus = 'C'
	AND epnt.wType = 'M' --2017-07-04 R#34189,OP#7293 現金條件改用市場部條件輸入,wType = M表示市場部戶口
	AND ert.wInDateTime <= GETDATE()
	AND (ert.wOutDateTime IS NULL OR DATEADD(HOUR,2,ert.wOutDateTime)>= GETDATE()) ----2017-07-04 R#34189,OP#7293 現金條件改用市場部條件輸入,在開始入場時間和離場后兩個小時內才select出來
	ORDER BY ert.wInDateTime DESC
END

GO
