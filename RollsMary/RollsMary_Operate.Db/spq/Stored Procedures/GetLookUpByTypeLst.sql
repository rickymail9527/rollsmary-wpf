
CREATE PROCEDURE [spq].[GetLookUpByTypeLst]
/*
版面:	運營管理Dtl
Remark:  用於Preload		@Preload   function
*/
(
	@pType		VARCHAR(1000) --是一個以 | 隔開的類型列表
)
AS
BEGIN
    SET NOCOUNT ON;
	SELECT RowID, wType, wCode, wSeqNo, wTitle
	FROM mLookUp 
	WHERE wType IN (SELECT item FROM dbo.fnSplit(@pType,'|') WHERE ISNULL(item, '') <> '') AND
	      wActive = 'Y'
END
