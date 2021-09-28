SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRM_RollTran_Queue]
(
/*svc  wApiName = RollTranInOut / RollTranInOut_Assist的Data
 from  Rollex.svc\Service1.cs -> _apiLog.wApiName == ENUM_API_NAME.RollTranInOut*/

	@pApiName	nvarchar(50) ,--RollTranInOut / RollTranInOut_Assist
	@pReferRID	bigint,  --eRollTran.RowID
	@pQueryStr  nvarchar(100)
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sCnt	int,
			@sTranNo varchar(14),
			@sAgentCodeIn varchar(14),
			@sCompNo		int,
			@sCompName		nvarchar(30),
			@sShareHolder  varchar(14),
			@sCapitalAmt  numeric(22,4);

	DECLARE @tblShareHolder AS table(
		wRowID bigint,
		wShareHolder varchar(14)
	);
	
	-- All RollTran
	;WITH cteAllRollTran AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wCurrCode, wStatus, wInDateTime, wOutDateTime, wCompNo from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wCurrCode, wStatus, wInDateTime, wOutDateTime, wCompNo from dbo.eRollTran WITH (nolock)
	)
	SELECT rt.* INTO #sAllRollTran
	FROM cteAllRollTran rt
	Where RowID = @pReferRID

	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wSetType, wFxRateChip, wRolling, wSeqNo
		from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wSetType, wFxRateChip, wRolling, wSeqNo
		from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT rtd.* INTO #sAllRollTranDtl
	FROM cteAllRollTranDtl rtd WITH (nolock)
	INNER JOIN #sAllRollTran rt WITH (nolock) ON rt.wTranNo = rtd.wTranNo
	Where wSetType = 'KEY'

	SELECT @sCnt = COUNT(*) FROM #sAllRollTran WHERE RowID = @pReferRID;
	IF @sCnt > 0
	BEGIN
		--GET CapitalAmt
		SELECT 	@sTranNo = wTranNo, @sAgentCodeIn = wAgentCodeIn, @sCompNo = wCompNo
			FROM #sAllRollTran
			WHERE RowID = @pReferRID;

		IF ISNULL(@pQueryStr,'1') = '1'
		BEGIN
			SELECT @sCapitalAmt  = SUM(wFxRateChip * wRolling) 
				FROM #sAllRollTranDtl
				WHERE wTranNo = @sTranNo AND wSetType = 'KEY' AND wSeqNo = 1;
		END
		ELSE
		BEGIN
			SELECT @sCapitalAmt  = SUM(wFxRateChip * wRolling) 
				FROM #sAllRollTranDtl
				WHERE wTranNo = @sTranNo AND wSetType = 'KEY';
		END

		--CompName
		SELECT TOP 1 @sCompName = wCName FROM [dbo].[mCompany] WHERE wStatus = 'A' AND wCompNo = @sCompNo;

		--GET shareHolder
		INSERT INTO @tblShareHolder(wRowID,wShareHolder)
			EXEC [spq].[GetUpperShareHolderWithAssistant] @sAgentCodeIn;

		SELECT TOP 1 @sShareHolder = wShareHolder  FROM @tblShareHolder;

	END

	--Return
	SELECT wAgentCodeIn, wCurrCode, wStatus, wInDateTime, wOutDateTime,
			@sShareHolder AS wShareHolder, @sCompName AS wCompName, @sCapitalAmt AS wCapitalAmt
		FROM #sAllRollTran
		WHERE RowID = @pReferRID;

	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran
	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl
END
GO
