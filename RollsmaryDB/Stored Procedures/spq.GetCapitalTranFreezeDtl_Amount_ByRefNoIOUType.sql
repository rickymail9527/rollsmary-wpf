SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCapitalTranFreezeDtl_Amount_ByRefNoIOUType]
(
		/*舊版：Wcf.cs->GetECapitalTranFreezeDtlByRefNoIouType & Marker->MarkerDtl.xaml.cs._loCapitalTranFreezeDtl_Completed
		  table: eCapitalTranFreezeDtl
		  use by MarkerDtlViewModel 借貸管理
			*/
	@pRefNo   VARCHAR(15) ,
	@pIOUType VARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON;
	;WITH cteAllCapitalTranFreezeDtl AS (
		SELECT RowID, wFreezeAmt, wSettleAmt, wIOURefNo, wIOUType FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		UNION ALL
		SELECT RowID, wFreezeAmt, wSettleAmt, wIOURefNo, wIOUType  FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
	),
	    cteResult AS(
		SELECT SUM(ISNULL(wFreezeAmt,0)) AS wFreezeAmount, SUM(ISNULL(wSettleAmt,0)) AS wSettleAmount, wIOURefNo
			FROM cteAllCapitalTranFreezeDtl
			WHERE wIOURefNo = @pRefNo AND wIOUType = @pIOUType
			GROUP BY wIOURefNo
		)
		SELECT wFreezeAmount, wSettleAmount, (wFreezeAmount - wSettleAmount) AS wRemainFreezeAmount, wIOURefNo
			FROM cteResult;
END

GO
