SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMapRemittanceTranLst] (
	@pInJson NVARCHAR(max)
)
AS
BEGIN
	SET NOCOUNT ON;
	
	CREATE TABLE #sGetMapRemittanceTranLst (
		RowID				BIGINT			
		,RefNo				varchar(20)		
		,Location			varchar(30)		
		,CompNo				int				
		,CageCodeIn			varchar(14)		
		,RemittanceDate		Date
		,CrtTimestamp		datetime2(7)	
		,AgentCodeIn		varchar(14)		
		,TranType			varchar(2)		
		,FromCurrCode		varchar(3)		
		,Amt				numeric(18, 4)	
		,FxRate				numeric(12, 6)
		,FxRateDiv			numeric(12, 6)	
		,ToCurrCode			varchar(3)		
		,HandlingRate		numeric(12, 6)	
		,HandlingAmt		numeric(18, 4)	
		,TransferredAmt		NUMERIC(18, 4)	
		,RefundAmt			NUMERIC(18, 4)	
		,RefundHandlingAmt	NUMERIC(18, 4)	
		,RefundedAmt		NUMERIC(18, 4)	
		,Remark				NVARCHAR(1000)	
		,DtlRemark			NVARCHAR(200)
		,ToCageRemark		NVARCHAR(1000)	
		,Store				varchar(14)		
		,IsPriority			char(1)
		,IsCrossStoreCard	CHAR(1)		
		,BatchUUID			varchar(30)	
		,RefundBatchUUID	varchar(30)	
		,RecStatus			int			
		,UpdBy				bigint			
		,UpdDT				datetime2(7)	
		,AuthBy				bigint		
		,ExchangeCageCodeIn	VARCHAR(14)	
		,CanExchange		VARCHAR(1)
		,IsDiffAmt			VARCHAR(1)
		,CrossStoreCardFxRate NUMERIC(12,6)
	
				
	)

	IF (ISNULL(@pInJson,'') <> '')
	BEGIN
		INSERT INTO #sGetMapRemittanceTranLst
		(
			RowID
			,RefNo
			,Location
			,CompNo
			,CageCodeIn
			,RemittanceDate
			,CrtTimestamp
			,AgentCodeIn
			,TranType
			,FromCurrCode
			,Amt
			,FxRate
			,FxRateDiv
			,ToCurrCode
			,HandlingRate
			,HandlingAmt
			,TransferredAmt
			,RefundAmt
			,RefundHandlingAmt
			,RefundedAmt
			,Remark
			,DtlRemark
			,ToCageRemark
			,Store
			,IsPriority
			,IsCrossStoreCard
			,BatchUUID
			,RefundBatchUUID
			,RecStatus
			,UpdBy
			,UpdDT
			,AuthBy
			,ExchangeCageCodeIn
			,CanExchange
			,IsDiffAmt
			,CrossStoreCardFxRate
		)
		SELECT RowID
			,RefNo
			,Location
			,CompNo
			,CageCodeIn
			,RemittanceDate
			,CrtTimestamp
			,AgentCodeIn
			,TranType
			,FromCurrCode
			,Amt
			,FxRate
			,FxRateDiv
			,ToCurrCode
			,HandlingRate
			,HandlingAmt
			,TransferredAmt
			,RefundAmt
			,RefundHandlingAmt
			,RefundedAmt
			,Remark
			,DtlRemark
			,ToCageRemark
			,Store
			,IsPriority
			,IsCrossStoreCard
			,BatchUUID
			,RefundBatchUUID
			,RecStatus
			,UpdBy
			,UpdDT
			,AuthBy
			,ExchangeCageCodeIn
			,CanExchange
			,IsDiffAmt
			,CrossStoreCardFxRate
		FROM OPENJSON (@pInJson) 
		WITH (
			RowID				BIGINT				'$.RowID',
			RefNo				varchar(20)			'$.RefNo',
			Location			varchar(30)			'$.Location',
			CompNo				int					'$.CompNo',
			CageCodeIn			varchar(14)			'$.CageCodeIn',
			RemittanceDate		DATE				'$.RemittanceDate',
			CrtTimestamp		datetime2(7)		'$.CrtTimestamp',
			AgentCodeIn			varchar(14)			'$.AgentCodeIn',
			TranType			varchar(2)			'$.TranType',
			FromCurrCode		varchar(3)			'$.FromCurrCode',
			Amt					numeric(18, 4)		'$.Amt',
			FxRate				numeric(12, 6)		'$.FxRate',
			FxRateDiv			numeric(12, 6)		'$.FxRateDiv',
			ToCurrCode			varchar(3)			'$.ToCurrCode',
			HandlingRate		numeric(12, 6)		'$.HandlingRate',
			HandlingAmt			numeric(18, 4)		'$.HandlingAmt',
			TransferredAmt		numeric(18, 4)		'$.TransferredAmt',
			RefundAmt			numeric(18, 4)		'$.RefundAmt',
			RefundHandlingAmt	numeric(18, 4)		'$.RefundHandlingAmt',
			RefundedAmt			numeric(18, 4)		'$.RefundedAmt',
			Remark				nvarchar(1000)		'$.Remark',
			DtlRemark			nvarchar(200)		'$.DtlRemark',
			ToCageRemark		nvarchar(1000)		'$.ToCageRemark',
			Store				varchar(14)			'$.Store',
			IsPriority			char(1)				'$.IsPriority',
			IsCrossStoreCard	CHAR(1)				'$.IsCrossStoreCard',
			BatchUUID			varchar(30)			'$.BatchUUID',
			RefundBatchUUID		VARCHAR(30)			'$.RefundBatchUUID',
			RecStatus			INT					'$.RecStatus',
			UpdBy				bigint				'$.UpdBy',
			UpdDT				datetime2(7)		'$.UpdDT',
			AuthBy				bigint				'$.AuthBy',
			ExchangeCageCodeIn	VARCHAR(14)			'$.ExchangeCageCodeIn',
			CanExchange			varchar(1)			'$.CanExchange',
			IsDiffAmt			VARCHAR(1)			'$.IsDiffAmt',
			CrossStoreCardFxRate NUMERIC(12,6)      '$.CrossStoreCardFxRate'

		) 
	END
	
	;WITH cteResult AS (
		SELECT rt.RowID,
			   rt.RefNo,
			   rt.Location,
			   rt.CompNo,
			   rt.CageCodeIn,
			   rt.RemittanceDate,
			   rt.CrtTimestamp,
			   rt.AgentCodeIn,
			   rt.TranType,
			   rt.FromCurrCode,
			   rt.Amt,
			   rt.FxRate,
			   rt.FxRateDiv,
			   rt.ToCurrCode,
			   rt.HandlingRate,
			   rt.HandlingAmt,
			   rt.TransferredAmt,
			   rt.RefundAmt,
			   rt.RefundHandlingAmt,
			   rt.RefundedAmt,
			   rt.Remark,
			   rt.DtlRemark,
			   rt.ToCageRemark,
			   rt.Store,
			   rt.IsPriority,
			   rt.IsCrossStoreCard,
			   rt.BatchUUID,
			   rt.RefundBatchUUID,
			   rt.RecStatus,
			   rt.UpdBy,
			   rt.UpdDT,
			   rt.AuthBy,
			   rt.ExchangeCageCodeIn,
			   rt.CanExchange,
			   rt.IsDiffAmt,
			   rt.CrossStoreCardFxRate,
			   			   
			   ma.wAgentCode_Display AS AgentCode_Display,
			   ma.wCName AS CName,
			   ISNULL(mu.wCName,'') AS UpdByCName,
			   ISNULL(muA.wCName,'') AS AuthByCName,
			   CASE WHEN ma.wAgentType = 'GAMBLERS' THEN 'GAMBLER'ELSE 'AGENT' END AS AgentType,
			   ma.wAccountType AS AccountType,
			   ISNULL(ISNULL(rte2.CancelRemark,rte.CancelRemark),'') AS CancelRemark
		FROM #sGetMapRemittanceTranLst rt
		INNER JOIN RollsMary.dbo.mAgent ma
		ON rt.AgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.mUsr mu
		ON rt.UpdBy = mu.RowID
		LEFT JOIN RollsMary.dbo.mUsr muA
		ON rt.AuthBy = muA.RowID
		LEFT JOIN SUNERP.dbo.RemittanceTranExchange rte
		ON rt.BatchUUID = rte.BatchUUID
		LEFT JOIN SUNERP.dbo.RemittanceTranExchange rte2
		ON rt.RefundBatchUUID = rte.BatchUUID
	)

	SELECT rs.RowID,
           rs.RefNo,
           rs.Location,
           rs.CompNo,
           rs.CageCodeIn,
		   rs.RemittanceDate,
           rs.CrtTimestamp,
           rs.AgentCodeIn,
           rs.TranType,
           rs.FromCurrCode,
           rs.Amt,
           rs.FxRate,
           rs.FxRateDiv,
           rs.ToCurrCode,
           rs.HandlingRate,
           rs.HandlingAmt,
           rs.TransferredAmt,
           rs.RefundAmt,
           rs.RefundHandlingAmt,
           rs.RefundedAmt,
           rs.Remark,
           rs.DtlRemark,
		   rs.ToCageRemark,
           rs.Store,
           rs.IsPriority,
		   rs.IsCrossStoreCard,
           rs.BatchUUID,
		   rs.RefundBatchUUID,
           rs.RecStatus,
           rs.UpdBy,
           rs.UpdDT,
           rs.AuthBy,
		   rs.ExchangeCageCodeIn,
           rs.CanExchange,
		   rs.IsDiffAmt,
		   rs.AgentCode_Display,
           rs.CName,
           rs.UpdByCName,
           rs.AuthByCName,
           rs.AgentType,
		   rs.CancelRemark,
		   rs.CrossStoreCardFxRate,
		   al.LabelTitle AS AgentTypeTitle,
		   al.FontColor AS AgentTypeFontColor,
		   al.BackgroundColor AS AgentTypeBackgroundColor,
           rs.AccountType,
		   al2.LabelTitle AS AccountTypeTitle,
		   al2.FontColor AS AccountTypeFontColor,
		   al2.BackgroundColor AS AccountTypeBackgroundColor
	FROM cteResult	rs
	LEFT JOIN dbo.AgentLabel al
	ON rs.AgentType = al.LabelCode
	LEFT JOIN dbo.AgentLabel al2
	ON 'ACCTYPE' + rs.AccountType = al2.LabelCode

	IF OBJECT_ID('tempdb..#sGetMapRemittanceTranLst') IS NOT NULL
    DROP TABLE #sGetMapRemittanceTranLst;

END





















GO
