SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spaGetRowID]
(
	@pCompNo AS			INT,
    @pTableName AS		VARCHAR(50),
    @pNoOfRecord AS		INT = 0 ,
    @rtn AS				BIGINT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
    
	SET @pCompNo = ISNULL(@pCompNo,99)

	Declare @sSyncQ_Filter nvarchar(100), @sSyncQ_LastUpdDt datetime, @sCount int

	DECLARE @sNoOfRecord integer
	-- Create Record if not found
	SET @sNoOfRecord = (CASE WHEN @pNoOfRecord = 0 THEN 1 ELSE @pNoOfRecord END) 
	
	IF @pTableName in ('eRollTran', 'eRollTranDtl', 'eRollTranDtlRatio') 
	begin
		IF (Select COUNT(*) From mSeqNoRollTran Where wCompNo=@pCompNo AND wTableCode=@pTableName) =0
		BEGIN
			Insert into mSeqNoRollTran (wCompNo, wTableCode, wSeqNo)
				Select @pCompNo, @pTableName, (CAST(@pCompNo AS BIGINT) * 100000000)+10000
		END
		--
		UPDATE mSeqNoRollTran SET wSeqNo = wSeqNo + @sNoOfRecord, @rtn = wSeqNo + @sNoOfRecord WHERE wCompNo=@pCompNo AND wTableCode=@pTableName;
	end
	else begin
		IF (Select COUNT(*) From mSeqNo Where wCompNo=@pCompNo AND wTableCode=@pTableName) =0
		BEGIN
			Insert into mSeqNo (wCompNo, wTableCode, wSeqNo, wPrefix)
				Select @pCompNo, @pTableName, (CAST(@pCompNo AS BIGINT) * 100000000)+10000, ''
		END
		--
		UPDATE mSeqNo SET wSeqNo = wSeqNo + @sNoOfRecord, @rtn = wSeqNo + @sNoOfRecord WHERE wCompNo=@pCompNo AND wTableCode=@pTableName;
	end
    -- Add SyncQ	
	--Set @sSyncQ_Filter = 'wCompNo=' + CAST(@pCompNo as nvarchar(5)) + ' And wTableCode=' + '''' + @pTableName + '''' ;
	--Set @sSyncQ_LastUpdDt = getdate();
	--exec spaInsertSyncQ @pCompNo, 'mSeqNo', @sSyncQ_Filter , 0, 0, @sSyncQ_LastUpdDt;
END
GO
GRANT EXECUTE ON  [dbo].[spaGetRowID] TO [acssupport]
GO
