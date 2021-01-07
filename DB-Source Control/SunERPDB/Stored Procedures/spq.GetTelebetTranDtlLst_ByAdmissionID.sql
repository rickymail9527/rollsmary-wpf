SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetTranDtlLst_ByAdmissionID] (
	/*
		版面：電投記錄管理V3右手邊Lst
		exec [spq].[GetTelebetTranDtlLst_ByAdmissionID] 1
	*/
	@pAdmissionID BIGINT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	/*
	DECLARE @sResult TABLE(
		RowID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		CrtTimestamp DATETIME2(7),
		ActionType VARCHAR(20),
		Amount NUMERIC(18,4),
		CustCurTableBal NUMERIC(18,4),
		SysStatus CHAR(1),
		ResponseStatus CHAR(1),
		UUID VARCHAR(30),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		CompCName NVARCHAR(30),
		CageCName NVARCHAR(30),
		UpdByCName NVARCHAR(30),
		IsVoid VARCHAR(1),
		AdmissionID BIGINT,
		IsTelebetWalletTranExchange VARCHAR(1)
	)

	SELECT * FROM @sResult RETURN;
	--*/

	CREATE TABLE #tmpResult(
		RowID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		CrtTimestamp DATETIME2(7),
		ActionType VARCHAR(20),
		Amount NUMERIC(18,4),
		CustCurTableBal NUMERIC(18,4),
		SysStatus CHAR(1),
		ResponseStatus CHAR(1),
		UUID VARCHAR(30),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		CompCName NVARCHAR(30),
		CageCName NVARCHAR(30),
		UpdByCName NVARCHAR(30),
		IsVoid VARCHAR(1),
		AdmissionID BIGINT,
		IsTelebetWalletTranExchange VARCHAR(1)
	)

	;WITH cteTelebetTranTableCheckOut AS (
		SELECT ttco.AdmissionID, SUM(ttco.FundInAmt + ttco.WinLoss - ttco.WithdrawalCapital - ttco.WithdrawalWin - ttco.Tips) AS TableCheckOutAmt  
		FROM dbo.TelebetTranCheckOut ttco
		GROUP BY ttco.AdmissionID
	),cteTransferFundInCnt AS( --用於判斷是不是用TelebetWalletTran交易
		SELECT AdmissionID,COUNT(1) AS Cnt
		FROM dbo.TelebetTranDtl ttd
		WHERE ttd.TelbTranVer = 1 AND 
			  ttd.AdmissionID = @pAdmissionID AND 
			  ttd.ActionType = 'TRANSFER_FUND_IN'
		GROUP BY AdmissionID
	)
	INSERT INTO #tmpResult
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    CrtTimestamp,
	    ActionType,
	    Amount,
		CustCurTableBal,
	    SysStatus,
	    ResponseStatus,
	    UUID,
	    UpdBy,
	    UpdDT,
	    CompCName,
	    CageCName,
	    UpdByCName,
	    IsVoid,
	    AdmissionID,
		IsTelebetWalletTranExchange
	)
	SELECT ttd.RowID,
		ttd.CompNo, 
		ttd.CageCodeIn, 
		ttd.CrtTimestamp, 
		ttd.ActionType, 
		(CASE WHEN ttd.ActionType = 'PLAY_EXIT' THEN (ISNULL(ctttco.TableCheckOutAmt,ttd.Amount)) ELSE ttd.Amount END) AS Amount,
		(CASE WHEN ttd.ActionType = 'PLAY_EXIT' THEN (ISNULL(ctttco.TableCheckOutAmt,ttd.Amount)) ELSE tghb.CustCurTableBal END) AS CustCurTableBal,
		ttd.SysStatus, 
		ttd.ResponseStatus,  
		ttd.UUID, 
		ttd.UpdBy, 
		ttd.UpdDT,
		mc.wCName AS CompCName,
		CASE WHEN (ttd.ActionType IN ('EXCHANGE', 'ROLLBACK_EXCHANGE', 'PLAY_EXIT')) THEN '' ELSE mca.wCName END AS CageCName,
		mu.wCName AS UpdByCName,
		(CASE WHEN ISNULL(etc.wRollBackGuid,'') = '' THEN 'N' ELSE 'Y' END) AS IsVoid,
		tt.AdmissionID,
		IIF(tt.TelbTranVer = 2 OR ISNULL(ctfic.Cnt,0) > 0,'Y','N') AS IsTelebetWalletTranExchange --用於判斷是否TelebetWalletTranExchange交易的，因為詳情顯示的內容不同
	FROM dbo.TelebetTran tt
	INNER JOIN dbo.TelebetTranDtl ttd ON ttd.AdmissionID = tt.AdmissionID
	INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = ttd.CompNo
	INNER JOIN RollsMary.dbo.mCage mca ON ttd.CageCodeIn = mca.wCageCodeIn AND mca.wCompNo = mc.wCompNo
	LEFT JOIN RollsMary.dbo.mUsr mu ON tt.UpdBy = mu.RowID
	INNER JOIN RollsMary.dbo.mCustomer c ON tt.CustomerRID = c.RowID
	LEFT JOIN RollsMary.dbo.eTransferCentre etc ON ttd.UUID = etc.wGuid
	LEFT JOIN cteTelebetTranTableCheckOut ctttco ON ctttco.AdmissionID = tt.AdmissionID
	LEFT JOIN dbo.TelebetGameHistBal tghb ON tghb.AdmissionID = tt.AdmissionID
	LEFT JOIN cteTransferFundInCnt ctfic ON ctfic.AdmissionID = tt.AdmissionID 
	WHERE tt.AdmissionID = @pAdmissionID AND
		  ttd.ActionType <> 'ROLLING'
		-- AND ttd.SysStatus <> 'F' -- 2019-04-09 狀態已經加到頁面,所以去掉不批准的Filter

	INSERT INTO #tmpResult
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    CrtTimestamp,
	    ActionType,
	    Amount,
		CustCurTableBal,
	    SysStatus,
	    ResponseStatus,
	    UUID,
	    UpdBy,
	    UpdDT,
	    CompCName,
	    CageCName,
	    UpdByCName,
	    IsVoid,
	    AdmissionID,
		IsTelebetWalletTranExchange
	)
	SELECT ttd.RowID,
		ttd.CompNo, 
		ttd.CageCodeIn, 
		ttd.CrtTimestamp, 
		ttd.ActionType, 
		SUM(ertd.wRolling) AS Amount,
		0 AS CustCurTableBal,
		ttd.SysStatus, 
		ttd.ResponseStatus,  
		ttd.UUID, 
		ttd.UpdBy, 
		ttd.UpdDT,
		mc.wCName AS CompCName,
		mca.wCName AS CageCName,
		N'' AS UpdByCName,
		'N' AS IsVoid,
		tt.AdmissionID,
		'N' AS IsTelebetWalletTranExchange --用於判斷是否TelebetWalletTranExchange交易的，因為詳情顯示的內容不同
	FROM dbo.TelebetTran tt
	INNER JOIN dbo.TelebetTranDtl ttd ON ttd.AdmissionID = tt.AdmissionID
	INNER JOIN dbo.TelebetRollTran trt ON trt.AdmissionID = tt.AdmissionID AND trt.RowID = ttd.RefRID
	INNER JOIN RollsMary.dbo.eRollTranDtl ertd ON ertd.wGuid = trt.UUID AND ertd.wRolling > 0
	INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = trt.CompNo
	INNER JOIN RollsMary.dbo.mCage mca ON mca.wCageCodeIn = trt.CageCodeIn AND mca.wCompNo = mc.wCompNo
	WHERE tt.AdmissionID = @pAdmissionID AND
		  ttd.ActionType = 'ROLLING' 
		  -- and ttd.SysStatus <> 'F' -- 2019-04-09 狀態已經加到頁面,所以去掉不批准的Filter
	GROUP BY ttd.RowID, ttd.CompNo, ttd.CageCodeIn, ttd.CrtTimestamp, ttd.ActionType, ttd.SysStatus,   
			 ttd.ResponseStatus, ttd.UUID, ttd.UpdBy, ttd.UpdDT, mc.wCName, mca.wCName,tt.AdmissionID

	SELECT RowID,
	    CompNo,
	    CageCodeIn,
	    tr.CrtTimestamp,
	    ActionType,
	    Amount,
		CustCurTableBal,
	    SysStatus,
		ResponseStatus,
	    UUID,
	    UpdBy,
	    UpdDT,
	    CompCName,
	    CageCName,
	    UpdByCName,
	    IsVoid,
	    AdmissionID,
		IsTelebetWalletTranExchange
	FROM #tmpResult tr

	IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL
		DROP TABLE #tmpResult

END
GO
