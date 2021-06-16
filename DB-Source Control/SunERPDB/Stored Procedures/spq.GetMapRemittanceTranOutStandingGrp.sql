SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMapRemittanceTranOutStandingGrp] (
	@pInJson NVARCHAR(max)
)
AS
BEGIN
	SET NOCOUNT ON;
	
	CREATE TABLE #sGetMapRemittanceTranOutStandingGrp (
		[RowID] BIGINT,
		[AgentCodeIn] VARCHAR(14),
		[IsPriority] CHAR(1),
		[RecStatus] INT,
		[TranType] VARCHAR(2),
		[Amt] DECIMAL(18, 4),
		[CurrCode] VARCHAR(3),
		[BatchUUID] VARCHAR(30),
		[RefundBatchUUID] VARCHAR(30),
		[CrtTimestamp] DATETIME2,
		[TtlAmtCR] DECIMAL(18, 4),
		[TtlAmtCS] DECIMAL(18, 4)
	
				
	)

	IF (ISNULL(@pInJson,'') <> '')
	BEGIN
		INSERT INTO #sGetMapRemittanceTranOutStandingGrp
		(
			RowID,
			AgentCodeIn,
			IsPriority,
			RecStatus,
			TranType,
			Amt,
			CurrCode,
			BatchUUID,
			RefundBatchUUID,
			CrtTimestamp,
			TtlAmtCR,
			TtlAmtCS 
		)
		SELECT RowID,
           AgentCodeIn,
           IsPriority,
           RecStatus,
           TranType,
           Amt,
           CurrCode,
		   BatchUUID,
		   RefundBatchUUID,
		   CrtTimestamp,
           TtlAmtCR,
           TtlAmtCS 
		FROM OPENJSON (@pInJson) 
		WITH (
			RowID				BIGINT			'$.RowID',
			RowID				BIGINT			'$.RowID',
			AgentCodeIn			VARCHAR(14)		'$.AgentCodeIn',
			IsPriority			CHAR(1)			'$.IsPriority',
			RecStatus			INT				'$.RecStatus',
			TranType			VARCHAR(2)		'$.TranType',
			Amt					DECIMAL(18, 4)	'$.Amt',
			CurrCode			VARCHAR(3)		'$.CurrCode',
			BatchUUID			VARCHAR(30)		'$.BatchUUID',
			RefundBatchUUID		VARCHAR(30)		'$.RefundBatchUUID',
			CrtTimestamp		DATETIME2		'$.CrtTimestamp',
			TtlAmtCR			DECIMAL(18 , 4) '$.TtlAmtCR',
			TtlAmtCS			DECIMAL(18 , 4) '$.TtlAmtCS'	

		) 
	END
	
	SELECT rt.RowID,
            rt.AgentCodeIn,
            rt.IsPriority,
            rt.RecStatus,
            rt.TranType,
            rt.Amt,
            rt.CurrCode,
			rt.BatchUUID,
			rt.RefundBatchUUID,
            rt.TtlAmtCR,
            rt.TtlAmtCS,
			ISNULL(ISNULL(rte2.CancelRemark,rte.CancelRemark),'') AS CancelRemark,
			ma.wAgentCode_Display AS AgentCode_Display,
			ma.wCName AS CName  			   
	FROM #sGetMapRemittanceTranOutStandingGrp rt
	INNER JOIN RollsMary.dbo.mAgent ma
	ON rt.AgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN SUNERP.dbo.RemittanceTranExchange rte
	ON rt.BatchUUID = rte.BatchUUID
	LEFT JOIN SUNERP.dbo.RemittanceTranExchange rte2
	ON rt.RefundBatchUUID = rte.BatchUUID
	ORDER BY rt.IsPriority DESC, rt.CrtTimestamp

	IF OBJECT_ID('tempdb..#sGetMapRemittanceTranOutStandingGrp') IS NOT NULL
    DROP TABLE #sGetMapRemittanceTranOutStandingGrp;

END
























GO
