SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMapRemittanceTranHis] (
	@pInJson NVARCHAR(max) 
)
AS
BEGIN
	SET NOCOUNT ON;
	
	CREATE TABLE #sGetMapRemittanceTranHis
	(
		RowID  bigint
		,RefNo  varchar(20)
		,CompNo  int
		,CageCodeIn  varchar(14)
		,RemittanceDate DATE
		,CrtTimestamp  datetime2(7)
		,AgentCodeIn  varchar(14)
		,TranType  varchar(2)
		,FromCurrCode  varchar(3)
		,Amt  numeric(18, 4)
		,FxRate  numeric(12, 6)
		,FxRateDiv  numeric(12, 6)
		,ToCurrCode  varchar(3)
		,HandlingRate  numeric(12, 6)
		,HandlingAmt  numeric(18, 4)
		,TransferredAmt  numeric(18, 4)
	    ,RefundAmt numeric(18, 4)
        ,RefundHandlingAmt numeric(18, 4)
        ,RefundedAmt numeric(18, 4)
	    ,Remark NVARCHAR(1000)
        ,DtlRemark NVARCHAR(200)
		,RecStatus int
		,UpdBy  bigint
		,UpdDT  datetime2(7)
		,AuthBy  bigint
	)

	IF (ISNULL(@pInJson,'') <> '')
	BEGIN
		INSERT INTO #sGetMapRemittanceTranHis
		(
			RowID			
			,RefNo			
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
			,RecStatus
			,UpdBy
			,UpdDT
			,AuthBy
			
		)
		SELECT
			RowID			
			,RefNo			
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
			,RecStatus
			,UpdBy
			,UpdDT
			,AuthBy
		FROM OPENJSON (@pInJson) 
		WITH (
			RowID				BIGINT			　 '$.RowID',
			RefNo				VARCHAR(20)		   '$.RefNo',
			CompNo				INT				   '$.CompNo',
			CageCodeIn			varchar(14)		   '$.CageCodeIn',
			RemittanceDate		DATE			   '$.RemittanceDate',
			CrtTimestamp		datetime2(7)	   '$.CrtTimestamp',
			AgentCodeIn			varchar(14)		   '$.AgentCodeIn',
			TranType			VARCHAR(2)		   '$.TranType',
			FromCurrCode		varchar(3)		   '$.FromCurrCode',
			Amt					NUMERIC(18, 4)	   '$.Amt',
			FxRate				NUMERIC(12, 6)	   '$.FxRate',
			FxRateDiv			NUMERIC(12, 6)	   '$.FxRateDiv',
			ToCurrCode			varchar(3)		   '$.ToCurrCode',
			HandlingRate		numeric(12, 6)	   '$.HandlingRate',
			HandlingAmt			numeric(18, 4)	   '$.HandlingAmt',
			TransferredAmt		numeric(18, 4)	   '$.TransferredAmt',
			RefundAmt			numeric(18, 4)	   '$.RefundAmt',
			RefundHandlingAmt	numeric(18, 4)	   '$.RefundHandlingAmt',
			RefundedAmt 		numeric(18, 4)	   '$.RefundedAmt',
			Remark 				NVARCHAR(1000)	   '$.Remark',
			DtlRemark 			NVARCHAR(200)	   '$.DtlRemark',
			RecStatus			INT				   '$.RecStatus',
			UpdBy				BIGINT			   '$.UpdBy',
			UpdDT				datetime2(7)	   '$.UpdDT',
			AuthBy				bigint			   '$.AuthBy'
				
		) 
	END

		
	SELECT 
		rt.RowID,
        rt.RefNo,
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
        rt.RecStatus,
        rt.UpdBy,
        rt.UpdDT,
        rt.AuthBy
		,ISNULL(mu.wCName,'') AS UpdByCName
		,ISNULL(muA.wCName,'') AS AuthByCName
	FROM #sGetMapRemittanceTranHis rt
	LEFT JOIN RollsMary.dbo.mUsr mu
	ON rt.UpdBy = mu.RowID
	LEFT JOIN RollsMary.dbo.mUsr muA
	ON rt.AuthBy = muA.RowID

	IF OBJECT_ID('tempdb..#sGetMapRemittanceTranHis') IS NOT NULL
    DROP TABLE #sGetMapRemittanceTranHis;

END
















GO
