SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollTranDtlOperateByTranNo]
	/*
		版面:場面管理-->離場輸贏
		Remark:這個sp是RollsMary的SetPlaceQuitRollTran分Operate db的時候加上的
	*/
	@pRollTranTranNo VARCHAR(18)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sDocHandle	INT

	DECLARE @sRtnList TABLE(
		wTableName   NVARCHAR(30),
	    wOperateTranDtlRID	BIGINT,
		wOperateTranRefNo VARCHAR (20),
		wRolling NUMERIC (22, 4)
	);

	--eRollTranDtlOperate
	With cteAllRollTranDtlOperate AS (
		SELECT wTranNo, wOperateTranDtlRID, wOperateTranRefNo FROM dbo.eRollTranDtlOperate AS ertdo
		UNION ALL
		SELECT wTranNo, wOperateTranDtlRID, wOperateTranRefNo FROM arch.vwRollTranDtlOperate AS ertdo
     )
	INSERT INTO @sRtnList(wTableName,wOperateTranDtlRID,wOperateTranRefNo,wRolling)
	SELECT 'eRollTranDtlOperate',rtdo.wOperateTranDtlRID,wOperateTranRefNo,0
	FROM cteAllRollTranDtlOperate rtdo
	WHERE rtdo.wTranNo = @pRollTranTranNo

	--eRollTran
	;With cteAllRollTran AS
	(
		Select RowID, wTranNo, wRolling from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wRolling from dbo.eRollTran WITH (nolock)
	),
	cteAllRollTranDtlOperate AS (
		SELECT wTranNo, wOperateTranDtlRID FROM dbo.eRollTranDtlOperate AS ertdo
		UNION ALL
		SELECT wTranNo, wOperateTranDtlRID FROM arch.vwRollTranDtlOperate AS vrtdo
     )
	INSERT INTO @sRtnList(wTableName,wOperateTranDtlRID,wRolling)
	SELECT 'eRollTran',rtdo.wOperateTranDtlRID,ISNULL(rt.wRolling,0)
	FROM cteAllRollTran rt WITH (nolock)
	INNER JOIN cteAllRollTranDtlOperate rtdo
		ON rt.wTranNo = rtdo.wTranNo
	WHERE rt.wTranNo = @pRollTranTranNo

	--return
	SELECT *  FROM @sRtnList;
    
END
GO
