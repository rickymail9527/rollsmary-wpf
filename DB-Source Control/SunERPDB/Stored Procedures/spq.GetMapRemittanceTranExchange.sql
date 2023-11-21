SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMapRemittanceTranExchange] (
	@pInJson NVARCHAR(max) 
)
AS
BEGIN
	SET NOCOUNT ON;
	
	CREATE TABLE #sGetMapRemittanceTranExchange
	(

		 RowID bigint
		 ,RefNo varchar(20)
		 ,Location varchar(30)
		 ,CompNo int
		 ,CageCodeIn varchar(14)
		 ,RemittanceDate DATE
		 ,CrtTimestamp datetime2(7)
		 ,AgentCodeIn varchar(14)
		 ,TranType varchar(2)
		 ,FromCurrCode varchar(3)
		 ,Amt numeric(18, 4)
		 ,FxRate numeric(12, 6)
		 ,FxRateDiv numeric(12, 6)
		 ,ToCurrCode varchar(3)
		 ,HandlingRate numeric(12, 6)
		 ,HandlingAmt numeric(18, 4)
		 ,TransferredAmt numeric(18, 4)
		 ,RefundAmt numeric(18, 4)
		 ,RefundHandlingAmt numeric(18, 4)
		 ,RefundedAmt numeric(18, 4)
		 ,Remark nvarchar(500)
		 ,DtlRemark nvarchar(500)
		 ,ToCageRemark nvarchar(1000)
		 ,Store varchar(14)
		 ,IsPriority char(1)
		 ,RecStatus char(1)
		 ,UpdBy bigint
		 ,UpdDT datetime2(7)
		 ,AuthBy BIGINT
         ,IsCrossStoreCard CHAR(1)
		 ,CrossStoreCardFxRate NUMERIC(12,6)
		 ,BatchUUID varchar(30)
		 ,RefundBatchUUID VARCHAR(30)
		 
		 ,BatchRowID BIGINT
		 ,CrtTimestampSync datetime2(7)
		 ,UUID varchar(30)
		 ,UpdByExchange bigint
		 ,UpdDtExchange datetime2(7)
		 ,AuthByExchange bigint
		 ,ResponseStatus varchar(1)
		 ,RecStatusExchange varchar(1)
		 ,CancelRemark NVARCHAR(500)
		 ,ReservedBy BIGINT
		 ,RecordCount int

	)	     


	IF (ISNULL(@pInJson,'') <> '')
	BEGIN
		INSERT INTO #sGetMapRemittanceTranExchange
		(
			RowID,
			RefNo,
			Location,
			CompNo,
			CageCodeIn,
			RemittanceDate,
			CrtTimestamp,
			AgentCodeIn,
			TranType,
			FromCurrCode,
			Amt,
			FxRate,
			FxRateDiv,
			ToCurrCode,
			HandlingRate,
			HandlingAmt,
			TransferredAmt,
			RefundAmt,
			RefundHandlingAmt,
			RefundedAmt,
			Remark,
			DtlRemark,
			ToCageRemark,
			Store,
			IsPriority,
			RecStatus,
			UpdBy,
			UpdDT,
			AuthBy,
			IsCrossStoreCard,
			CrossStoreCardFxRate,
			BatchUUID,
			RefundBatchUUID,
				
			BatchRowID,		
			CrtTimestampSync,
			UUID,
			UpdByExchange,
			UpdDtExchange,
			AuthByExchange,
			ResponseStatus,
			RecStatusExchange,
			CancelRemark,
			ReservedBy,
			RecordCount
		)
		SELECT
			RowID,
			RefNo,
			Location,
			CompNo,
			CageCodeIn,
			RemittanceDate,
			CrtTimestamp,
			AgentCodeIn,
			TranType,
			FromCurrCode,
			Amt,
			FxRate,
			FxRateDiv,
			ToCurrCode,
			HandlingRate,
			HandlingAmt,
			TransferredAmt,
			RefundAmt,
			RefundHandlingAmt,
			RefundedAmt,
			Remark,
			DtlRemark,
			ToCageRemark,
			Store,
			IsPriority,
			RecStatus,
			UpdBy,
			UpdDT,
			AuthBy,
			IsCrossStoreCard,
			CrossStoreCardFxRate,
			BatchUUID,
			RefundBatchUUID,
			
			BatchRowID,	
			CrtTimestampSync,
			UUID,
			UpdByExchange,
			UpdDtExchange,
			AuthByExchange,
			ResponseStatus,
			RecStatusExchange,
			CancelRemark,
			ReservedBy,
			RecordCount
		FROM OPENJSON (@pInJson) 
		WITH (
			RowID bigint						'$.RowID'
			,RefNo varchar(20)					'$.RefNo'
			,Location varchar(30)				'$.Location'
			,CompNo int							'$.CompNo'
			,CageCodeIn varchar(14)				'$.CageCodeIn'
			,RemittanceDate DATE				'$.RemittanceDate'
			,CrtTimestamp datetime2(7)			'$.CrtTimestamp'
			,AgentCodeIn varchar(14)			'$.AgentCodeIn'
			,TranType varchar(2)				'$.TranType'
			,FromCurrCode varchar(3)			'$.FromCurrCode'
			,Amt numeric(18, 4)					'$.Amt'
			,FxRate numeric(12, 6)				'$.FxRate'
			,FxRateDiv numeric(12, 6)			'$.FxRateDiv'
			,ToCurrCode varchar(3)				'$.ToCurrCode'
			,HandlingRate numeric(12, 6)		'$.HandlingRate'
			,HandlingAmt numeric(18, 4)			'$.HandlingAmt'
			,TransferredAmt numeric(18, 4)		'$.TransferredAmt'
			,RefundAmt numeric(18, 4)			'$.RefundAmt'
			,RefundHandlingAmt numeric(18, 4)	'$.RefundHandlingAmt'
			,RefundedAmt numeric(18, 4)			'$.RefundedAmt'

			,Remark nvarchar(500)				'$.Remark'
			,DtlRemark nvarchar(500)			'$.DtlRemark'
			,ToCageRemark nvarchar(1000)		'$.ToCageRemark'

			,Store varchar(14)					'$.Store'
			,IsPriority char(1)					'$.IsPriority'
			,RecStatus char(1)					'$.RecStatus'
			,UpdBy bigint						'$.UpdBy'
			,UpdDT datetime2(7)					'$.UpdDT'
			,AuthBy bigint						'$.AuthBy'
			,IsCrossStoreCard CHAR(1)			'$.IsCrossStoreCard'
			,CrossStoreCardFxRate NUMERIC(12,6)	'$.CrossStoreCardFxRate'
			,BatchUUID varchar(30)				'$.BatchUUID'
			,RefundBatchUUID varchar(30)		'$.RefundBatchUUID'
			
			,BatchRowID BIGINT					'$.BatchRowID'
			,CrtTimestampSync datetime2(7)		'$.CrtTimestampSync'
			,UUID varchar(30)					'$.UUID'
			,UpdByExchange bigint				'$.UpdByExchange'
			,UpdDtExchange datetime2(7)			'$.UpdDtExchange'
			,AuthByExchange bigint				'$.AuthByExchange'
			,ResponseStatus varchar(1)			'$.ResponseStatus'
			,RecStatusExchange varchar(1)		'$.RecStatusExchange'
			,RecStatus varchar(1)				'$.RecStatus'
			,CancelRemark NVARCHAR(500)			'$.CancelRemark'
			,ReservedBy BIGINT					'$.ReservedBy'
			,RecordCount INT					'$.RecordCount'
				
		); 
	END

	SELECT 
		re.RowID,
		re.RefNo,
		re.Location,
		re.CompNo,
		re.CageCodeIn,
		re.RemittanceDate,
		re.CrtTimestamp,
		re.AgentCodeIn,
		re.TranType,
		re.FromCurrCode,
		re.Amt,
		re.FxRate,
		re.FxRateDiv,
		re.ToCurrCode,
		re.HandlingRate,
		re.HandlingAmt,
		re.TransferredAmt,
		re.RefundAmt,
		re.RefundHandlingAmt,
		re.RefundedAmt,

		re.Remark,
		re.DtlRemark,
		
		ToCageRemark = 
		
		CASE WHEN RecStatus = 3 THEN 
			CAST(CONVERT(REAL, (re.Amt / 10000)) AS VARCHAR(20)) + N'萬由' 
			+ CASE WHEN re.TranType = 'CS' THEN ma2.wAgentCode_Display ELSE ma.wAgentCode_Display END + N'轉帳到' 
			+ CASE WHEN re.TranType = 'CS' THEN ma.wAgentCode_Display ELSE ma2.wAgentCode_Display END + CHAR(13)+CHAR(10)
			+ re.ToCageRemark
		ELSE 
			CAST(CONVERT(REAL, (re.RefundedAmt / 10000)) AS VARCHAR(20)) + N'萬由' 
			+ CASE WHEN re.TranType = 'CS' THEN ma.wAgentCode_Display ELSE ma2.wAgentCode_Display END + N'轉帳到' 
			+ CASE WHEN re.TranType = 'CS' THEN ma2.wAgentCode_Display ELSE ma.wAgentCode_Display END + CHAR(13)+CHAR(10)
			+ re.ToCageRemark
		END,

		re.Store,
		re.IsPriority,
		re.RecStatus,
		re.UpdBy,
		re.UpdDT,
		re.AuthBy,
		re.IsCrossStoreCard,
		re.CrossStoreCardFxRate,
		re.BatchUUID,
		re.RefundBatchUUID,

		re.BatchRowID,
        re.CrtTimestampSync,
        re.UUID,
        re.UpdByExchange,
        re.UpdDtExchange,
        re.AuthByExchange,

        re.ResponseStatus,
        re.RecStatusExchange,
		re.CancelRemark,
		re.ReservedBy,

		ma.wAgentCode_Display AS AgentCode_Display,
		ma.wCName AS CName,

		ISNULL(mu.wCName,'') AS UpdByCName,
		ISNULL(muA.wCName,'') AS AuthByCName,
		ISNULL(muex.wCName,'') AS UpdByExchangeCName,
		ISNULL(muAex.wCName,'') AS AuthByExchangeCName,
		ISNULL(muRex.wCName,'') AS ReservedByCName,

		FmAgentCodeIn = CASE WHEN (re.TranType = 'CS' AND re.RecStatus = 3) OR (re.TranType = 'CR' AND re.RecStatus = 7) THEN ma2.wAgentCodeIn ELSE ma.wAgentCodeIn END,
		FmAgentCode_Display = CASE WHEN (re.TranType = 'CS' AND re.RecStatus = 3) OR (re.TranType = 'CR' AND re.RecStatus = 7) THEN ma2.wAgentCode_Display ELSE ma.wAgentCode_Display END,
		FmCName = CASE WHEN (re.TranType = 'CS' AND re.RecStatus = 3) OR (re.TranType = 'CR' AND re.RecStatus = 7) THEN ma2.wCName ELSE ma.wCName END,
		ToAgentCodeIn = CASE WHEN (re.TranType = 'CS' AND re.RecStatus = 3) OR (re.TranType = 'CR' AND re.RecStatus = 7) THEN ma.wAgentCodeIn ELSE ma2.wAgentCodeIn END,
		ToAgentCode_Display = CASE WHEN (re.TranType = 'CS' AND re.RecStatus = 3) OR (re.TranType = 'CR' AND re.RecStatus = 7) THEN ma.wAgentCode_Display ELSE ma2.wAgentCode_Display END,
		ToCName = CASE WHEN (re.TranType = 'CS' AND re.RecStatus = 3) OR (re.TranType = 'CR' AND re.RecStatus = 7) THEN ma.wCName ELSE ma2.wCName END,

		RecordCount

	FROM #sGetMapRemittanceTranExchange re
	INNER JOIN RollsMary.dbo.mAgent ma
	ON re.AgentCodeIn = ma.wAgentCodeIn
	INNER JOIN RollsMary.dbo.mAgent ma2
	ON re.Store = ma2.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu
	ON re.UpdBy = mu.RowID
	LEFT JOIN RollsMary.dbo.mUsr muex
	ON re.UpdByExchange = muex.RowID
	LEFT JOIN RollsMary.dbo.mUsr muA
	ON re.AuthBy = muA.RowID
	LEFT JOIN RollsMary.dbo.mUsr muAex
	ON re.AuthByExchange = muAex.RowID
	LEFT JOIN RollsMary.dbo.mUsr muRex
	ON re.ReservedBy = muRex.RowID

	ORDER BY re.UpdDT desc


	IF OBJECT_ID('tempdb..#sGetMapRemittanceTranExchange') IS NOT NULL
    DROP TABLE #sGetMapRemittanceTranExchange;

END




























GO
