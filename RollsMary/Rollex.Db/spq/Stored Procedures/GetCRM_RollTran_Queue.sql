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
	
	SELECT @sCnt = COUNT(*) FROM [dbo].[eRollTran] WHERE RowID = @pReferRID;
	IF @sCnt > 0
	BEGIN
		--GET CapitalAmt
		SELECT 	@sTranNo = wTranNo, @sAgentCodeIn = wAgentCodeIn, @sCompNo = wCompNo
			FROM [dbo].[eRollTran] 
			WHERE RowID = @pReferRID;

		IF ISNULL(@pQueryStr,'1') = '1'
		BEGIN
			SELECT @sCapitalAmt  = SUM(wFxRateChip * wRolling) 
				FROM [dbo].[eRollTranDtl] 
				WHERE wTranNo = @sTranNo AND wSetType = 'KEY' AND wSeqNo = 1;
		END
		ELSE
		BEGIN
			SELECT @sCapitalAmt  = SUM(wFxRateChip * wRolling) 
				FROM [dbo].[eRollTranDtl] 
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
		FROM [dbo].[eRollTran] 
		WHERE RowID = @pReferRID;

END
