
CREATE PROCEDURE [CRMspq].[GetIsExistsByRowID]
( 
	/*-- 
		exec [CRMspq].[GetIsExistsByRowID] 'mCRMGiftDtl', 10000000010001, 10000000010002		
	*/
	@pTableName		varchar(30),
	@pKeyRID		bigint,
	@pKeyDtlRID		bigint = 0
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sIsExists bit
	SET @sIsExists = 0;
	IF @pTableName='mCRMGiftDtl'
	BEGIN
		IF EXISTS(SELECT RowID FROM dbo.mCRMExpense with (nolock) WHERE wGiftRID=@pKeyRID and wGiftDtlRID=@pKeyDtlRID) BEGIN
			SET @sIsExists = 1;
		END	
		ELSE IF EXISTS(SELECT RowID FROM dbo.mCRMExpenseDtl with (nolock) WHERE wGiftRID=@pKeyRID and wGiftDtlRID=@pKeyDtlRID) BEGIN
			SET @sIsExists = 1;
		END
	END
	select @sIsExists as wIsExists
END