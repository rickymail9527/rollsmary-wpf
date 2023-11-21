SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OPDB_GetCntValidOpRefNo_SetTransferCentre]
(
    /*
	版面: 綜合理財,綜合借貸,月結出佣,B數結算,RollBack,月息派發
	Remark: RollsMary的 SetTransferCentre 訪問 RollsMary_Operate時用的

	EXEC [apiGet].[OPDB_GetCntValidOpRefNo_SetTransferCentre] 'YTA1002',NULL
	EXEC [apiGet].[OPDB_GetCntValidOpRefNo_SetTransferCentre] 'YTA10029',NULL
	*/
	@pOperateRefNo VARCHAR(20),
	@pCntValidOperateRefNo AS INT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON
	SELECT @pCntValidOperateRefNo = COUNT(*)
	FROM 
		dbo.eOperateTran ot 
		INNER JOIN dbo.eOperateTranDtl otd
		ON ot.RowID = otd.wOperateTranRID				
	WHERE ot.wRefNo = @pOperateRefNo     
		AND (otd.wStatusOperate <= 5 OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1'));

	print(@pCntValidOperateRefNo);

END

GO
