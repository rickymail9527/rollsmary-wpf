SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptPitTranRequestApi]
/*
	Description:
	************
	OP# 37481
	場面預約功能報表	


	Remarks: 
	********
	
	Example Execution:
	******************

	exec [spq].[GetRptPitTranRequestApi] NULL, NULL, '' , 0 , '', ''

	*/
    @pStartDT			DATETIME2(7) = NULL,
	@pEndDT				DATETIME2(7) = NULL,
	@pTranType			VARCHAR(20),

	@pCompNo			INT = 0,
	@pCageCodeIn		VARCHAR(14) = '',
	@pAgentCodeIn		VARCHAR(14) = ''
	
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT,
		CageCName			NVARCHAR(30), -- 場館
		CrtTimeStamp		DATETIME2(7), -- 申請時間
		AppointmentDT		DATETIME2(7),-- 預約時間
		AgentCodeIn			VARCHAR(14),
		AgentCode_Display	NVARCHAR(30), -- 戶口
		AgentCName			NVARCHAR(50), -- 戶口姓名
		AuthAgentCodeIn     VARCHAR(14),
		AuthAgentCName		NVARCHAR(50), -- 操作人姓名
		TranTypeTitle		NVARCHAR(50), -- 操作類型
		RoomCName			NVARCHAR(50), -- 位置
		CurrCodeTitle		NVARCHAR(20), -- 貨幣
		Amt					NUMERIC(18, 4), -- 金額
		RecStatusTitle		NVARCHAR(50), -- 狀態
		CancelReason		NvARCHAR(2000), -- 取消原因
		SyncDT				DATETIME2(7), -- 遙遞交帳房時間
		UpdByCName			NVARCHAR(30) -- 經手人

	)

	SELECT *
	FROM @sResult;
	RETURN;
	--*/

	/*
	0.1  declare variables
	0.2  declare tables

	1.1  拎 dbo.PitTranRequest_Api record
	1.2  join table + show result

	*/

	-- 0.1  declare variables
	DECLARE
	@sStartDT			DATETIME2(7) = ISNULL(@pStartDT, '1900-01-01'),
	@sEndDT				DATETIME2(7) = ISNULL(@pEndDT, dbo.fnUTC8Now()),
	@sTranType			VARCHAR(20) = @pTranType, -- 
	@sCompNo			INT = @pCompNo,
	@sCageCodeIn		VARCHAR(14) = @pCageCodeIn,
	@sAgentCodeIn		VARCHAR(14) = @pAgentCodeIn
	

	-- 0.2  declare tables
	CREATE TABLE #sTmpResult(
		RowID				BIGINT,
		CageCodeIn			VARCHAR(14), -- 場館
		CrtTimeStamp		DATETIME2(7), -- 申請時間
		AppointmentDT		DATETIME2(7),-- 預約時間
		AgentCodeIn			VARCHAR(14),
		AuthAgentCodeIn		VARCHAR(14),
		TranType			VARCHAR(20), -- 操作類型
		TableTranRID		BIGINT, -- 位置
		CurrCode			VARCHAR(3), -- 貨幣
		Amt					NUMERIC(18, 4), -- 金額
		RecStatus			CHAR(1), -- 狀態
		CancelReason		NvARCHAR(2000), -- 取消原因
		UpdBy				BIGINT -- 經手人
	)


	-- 1.1  拎 dbo.PitTranRequest_Api record

	INSERT INTO #sTmpResult
	(
	    RowID,
	    CageCodeIn,
	    CrtTimeStamp,
	    AppointmentDT,
	    AgentCodeIn,
		AuthAgentCodeIn,
	    TranType,
	    TableTranRID,
	    CurrCode,
	    Amt,
	    RecStatus,
	    CancelReason,
	    UpdBy
	)
	SELECT
	ptra.RowID,
	ptra.CageCodeIn,
	ptra.CrtTimeStamp,
	ptra.AppointmentDT,
	ptra.AgentCodeIn,
	ptra.AuthAgentCodeIn,
	ptra.TranType,
	ptra.TableTranRID,
	ptra.CurrCode,
	ptra.Amt,
	ptra.RecStatus,
	ptra.CancelReason,
	ptra.UpdBy
	FROM dbo.PitTranRequest_Api ptra
	WHERE
    ptra.AppointmentDT BETWEEN @sStartDT AND @sEndDT
	AND 
	( @sTranType = '' OR ptra.TranType = @sTranType )
	AND
    ( @sCompNo = 0 OR ptra.CompNo = @sCompNo )
	AND
    ( @sCageCodeIn = '' OR  ptra.CageCodeIn = @sCageCodeIn )
	AND
	( @sAgentCodeIn = '' OR  ptra.AgentCodeIn = @sAgentCodeIn )
	

	-- 1.2  join table + show result

	SELECT
	stmpr.RowID,
    mc.wCName AS CageCName,
    stmpr.CrtTimeStamp,
    stmpr.AppointmentDT,
    stmpr.AgentCodeIn,
	ma.wAgentCode_Display AS AgentCode_Display,
	ma.wCName AS AgentCName,
	stmpr.AuthAgentCodeIn,
	ISNULL(ma2.wCName, '') AS AuthAgentCName,
    ISNULL(lui.Title, N'') AS TranTypeTitle,
    ISNULL(mt.wRoomCName, N'') AS RoomCName,
    ISNULL(mcur.wCName, N'') AS CurrCodeTitle,
    stmpr.Amt,
    ISNULL(lui2.Title, N'') AS RecStatusTitle,
    stmpr.CancelReason,
	ptr.CrtTimestamp AS SyncDT,
    ISNULL(mu.wCName, N'')  AS UpdByCName
	FROM #sTmpResult AS stmpr
	INNER JOIN RollsMary.dbo.mCage AS mc
		ON mc.wCageCodeIn = stmpr.CageCodeIn AND mc.wStatus = 'A'
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = stmpr.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgent ma2
		ON ma2.wAgentCodeIn = stmpr.AuthAgentCodeIn
	LEFT JOIN dbo.LookUpItem AS lui
		ON lui.RecType = 'CAGE_QUEUE_REQ' AND lui.RecCode = stmpr.TranType -- trantype
	LEFT JOIN RollsMary.dbo.eTableTran ett
		ON ett.RowID = stmpr.TableTranRID 
	LEFT JOIN RollsMary.dbo.mTable mt
		ON ett.wTableCodeIn = mt.wTableCodeIn
	LEFT JOIN RollsMary.dbo.mCurrency mcur
		ON mcur.wCurrCode = stmpr.CurrCode
	LEFT JOIN dbo.LookUpItem AS lui2
		ON lui2.RecType = 'CAGE_QUEUE_STATUS' AND lui2.RecCode = stmpr.RecStatus -- RecStatus
	LEFT JOIN RollsMary.dbo.mUsr mu
		ON mu.RowID = stmpr.UpdBy
	LEFT JOIN dbo.PitTranRequest ptr
		ON ptr.ImportRID = stmpr.RowID
	ORDER BY stmpr.CrtTimestamp



	IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL
		DROP TABLE #sTmpResult

END
GO
