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
	INSERT INTO @sRtnList(wTableName,wOperateTranDtlRID,wOperateTranRefNo,wRolling)
	SELECT 'eRollTranDtlOperate',rtdo.wOperateTranDtlRID,wOperateTranRefNo,0
	FROM dbo.eRollTranDtlOperate rtdo
	WHERE rtdo.wTranNo = @pRollTranTranNo

	--eRollTran
	INSERT INTO @sRtnList(wTableName,wOperateTranDtlRID,wRolling)
	SELECT 'eRollTran',rtdo.wOperateTranDtlRID,ISNULL(rt.wRolling,0)
	FROM eRollTran rt
	INNER JOIN eRollTranDtlOperate rtdo
		ON rt.wTranNo = rtdo.wTranNo
	WHERE rt.wTranNo = @pRollTranTranNo

	--return
	SELECT *  FROM @sRtnList;
    
END
