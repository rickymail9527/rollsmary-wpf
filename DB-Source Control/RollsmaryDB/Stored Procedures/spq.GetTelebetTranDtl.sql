SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTelebetTranDtl] (
	@pRowID BIGINT,
	@pTelebetTranRid BIGINT
	/*
	exec [spq].[GetTelebetTranLst] 41000000010002, null, null, null
	*/
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	;WITH cteAllTelebetTranDtl AS (
		SELECT RowID, wCompNo, wCageCodeIn, wTelebetTranRid, wCurDateTime, wType, wAmount_C, 
		wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, wAmount, wSysStatus, wResponseStatus, wHoldRefNo, wBPlayRefNo, wIOUGuid,
		wGuid, wUpdBy, wUpdDt, wAgentTotCustCurTableBal_HKD, wAgentTotCustCurTableBal_CNY, wAgentTotCustCurTableBal_PHP,wCustCurTableBal
		FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wTelebetTranRid, wCurDateTime, wType, wAmount_C, 
		wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, wAmount, wSysStatus, wResponseStatus, wHoldRefNo, wBPlayRefNo, wIOUGuid,
		wGuid, wUpdBy, wUpdDt, wAgentTotCustCurTableBal_HKD, wAgentTotCustCurTableBal_CNY, wAgentTotCustCurTableBal_PHP,wCustCurTableBal
		FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
	)
	SELECT ettd.RowID ,
           ettd.wCompNo ,
           ettd.wCageCodeIn ,
           ettd.wTelebetTranRid ,
           ettd.wCurDateTime ,
           ettd.wType ,
		   ettd.wAmount_C,
		   ettd.wAmount_S,
		   ettd.wAmount_I,
		   ettd.wAmount_CI,
		   ettd.wAmount_MI,
           ettd.wAmount ,
           ettd.wSysStatus ,
           ettd.wResponseStatus ,
           ettd.wHoldRefNo ,
           ettd.wBPlayRefNo ,
           ettd.wIOUGuid ,
           ettd.wGuid ,
           ettd.wUpdBy ,
           ettd.wUpdDt,
		   ettd.wAgentTotCustCurTableBal_HKD,
		   ettd.wAgentTotCustCurTableBal_CNY,
		   ettd.wAgentTotCustCurTableBal_PHP,
		   ettd.wCustCurTableBal
	FROM cteAllTelebetTranDtl ettd
	WHERE (
			ettd.RowID = @pRowID
			OR @pRowID IS NULL
			)
		AND (
			ettd.wTelebetTranRid = @pTelebetTranRid
			OR @pTelebetTranRid = 0
			OR @pTelebetTranRid IS NULL
			)
	ORDER BY ettd.wCurDateTime DESC 

END
GO
