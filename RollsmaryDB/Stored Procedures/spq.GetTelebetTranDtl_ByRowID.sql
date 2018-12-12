SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTelebetTranDtl_ByRowID] (
	@pRowID BIGINT
	/*
	exec [spq].[GetTelebetTranLst] 41000000010002, null, null, null
	*/
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sIsNewFlow VARCHAR(1) = 'N'

	SELECT TOP 1 @sIsNewFlow = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_EASYBET_V2'

	;WITH cteBPlayTranAgent AS (
		SELECT ebpta.wBPlayTranRID,
			SUM(ebpta.wRatio) AS wRatio
		FROM dbo.eBPlayTranAgent ebpta
		GROUP BY ebpta.wBPlayTranRID
	), cteAllTelebetTranDtl AS (
		SELECT RowID, wCompNo, wCageCodeIn, wTelebetTranRid, wCurDateTime, wType, wAmount, wSysStatus, wResponseStatus,
		wHoldRefNo, wBPlayRefNo, wIOUGuid, wGuid, wUpdBy, wUpdDt, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI,
		wAgentTotCustCurTableBal_HKD, wAgentTotCustCurTableBal_CNY, wAgentTotCustCurTableBal_PHP, wCustCurTableBal
		FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wTelebetTranRid, wCurDateTime, wType, wAmount, wSysStatus, wResponseStatus,
		wHoldRefNo, wBPlayRefNo, wIOUGuid, wGuid, wUpdBy, wUpdDt, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI,
		wAgentTotCustCurTableBal_HKD, wAgentTotCustCurTableBal_CNY, wAgentTotCustCurTableBal_PHP, wCustCurTableBal
		FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
	), cteAllTelebetTran AS (
		SELECT RowID, wSessionID, wCurrCode, wRatio, wCustomerRid FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wSessionID, wCurrCode, wRatio, wCustomerRid FROM arch.vwTelebetTran AS vtt WITH (nolock)
	)
	SELECT ettd.RowID ,
           ettd.wCompNo ,
           ettd.wCageCodeIn ,
           ettd.wTelebetTranRid ,
           ettd.wCurDateTime ,
           ettd.wType ,
           ettd.wAmount ,
           ettd.wSysStatus ,
           ettd.wResponseStatus ,
           ettd.wHoldRefNo ,
           ettd.wBPlayRefNo ,
           ettd.wIOUGuid ,
           ettd.wGuid ,
           ettd.wUpdBy ,
           ettd.wUpdDt,
		   ettd.wAmount_C,
		   ettd.wAmount_S,
		   ettd.wAmount_I,
		   ettd.wAmount_CI,
		   ettd.wAmount_MI,
		   ett.wSessionID,
		   ett.wCurrCode,
		   ISNULL(cur.wFxRate,1) AS wFxRate,
		   ISNULL(cur.wFxRateDivide,1) AS wFxRateDivide,
		   mc.wTelbBPlayRatio,
		   (CASE WHEN (@sIsNewFlow = 'Y') AND ISNULL(ettd.wBPlayRefNo,'') = '' THEN  ISNULL(ett.wRatio,0) ELSE ISNULL(ebta.wRatio, 0) END) AS wBPlayRatio,
		   (CASE WHEN (@sIsNewFlow = 'Y') AND ISNULL(ettd.wBPlayRefNo,'') = '' THEN  ISNULL(ett.wRatio,0) ELSE (CASE WHEN ebt.wIsMaxIOU = 'Y' THEN ebta.wRatio ELSE 0 END) END) AS wBPlayRatioHold,
		   ISNULL(ett.wRatio,0) AS wBPlayRatioHold,
		   ettd.wAgentTotCustCurTableBal_HKD,
		   ettd.wAgentTotCustCurTableBal_CNY,
		   ettd.wAgentTotCustCurTableBal_PHP,
		   ettd.wCustCurTableBal
	FROM cteAllTelebetTranDtl ettd
	INNER JOIN cteAllTelebetTran ett ON ett.RowID = ettd.wTelebetTranRid
	INNER JOIN dbo.mCustomer mc ON mc.RowID = ett.wCustomerRid
	LEFT JOIN dbo.fnGetCurrList_All('', 'HKD', '', '') AS cur ON ett.wCurrCode = cur.wCurrCode
	LEFT JOIN dbo.eBPlayTran ebt ON ebt.wRefNo = ettd.wBPlayRefNo
	LEFT JOIN cteBPlayTranAgent ebta ON ebta.wBPlayTranRID = ebt.RowID
	WHERE ettd.RowID = @pRowID
	ORDER BY ettd.wCurDateTime DESC 

END
GO
