SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTelebetV2TranCount] (
	/*
		exec [spq].[GetTelebetV2TranCount] 30
	*/
	@pCompNo AS INT
	)
AS
BEGIN
	SET NOCOUNT ON
	
	DECLARE @sIsNewFlow VARCHAR(1) = 'N'

	SELECT TOP 1 @sIsNewFlow = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_EASYBET_V2'

	;WITH cteAllTelebetTranDtl AS (
		SELECT RowID, wTelebetTranRid, wType, wSysStatus FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
		UNION ALL
		SELECT RowID, wTelebetTranRid, wType, wSysStatus FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
	), cteAllTelebetTran AS (
		SELECT RowID, wCompNo, wSysStage, wSessionID FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wSysStage, wSessionID FROM arch.vwTelebetTran AS vtt WITH (nolock)
	),
	cteHeader AS (
	SELECT ett.RowID
	FROM cteAllTelebetTran ett
	LEFT JOIN cteAllTelebetTranDtl ettd ON ett.RowID = ettd.wTelebetTranRid AND ettd.wType = 'FUND_OUT'
	WHERE ett.wCompNo = @pCompNo
	AND (ett.wSysStage = (CASE WHEN (@sIsNewFlow = 'Y') THEN '208' ELSE '8' END) OR (ettd.wType = 'FUND_OUT' AND ettd.wSysStatus = 'O'))
	GROUP BY ett.RowID,ett.wSessionID
	)
	SELECT COUNT(ett.RowID) AS wCnt FROM cteHeader ett
	OPTION  ( RECOMPILE );
END
GO
