create PROCEDURE [spa].[GetSeqNo]
(
    @pItemCode	 AS		VARCHAR(50),
    @pNoOfRecord AS		INT = 0 ,
    @rtn AS				BIGINT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	Declare @sCount int

	DECLARE @sNoOfRecord integer
	SET @sNoOfRecord = (CASE WHEN @pNoOfRecord = 0 THEN 1 ELSE @pNoOfRecord END) 
	
	IF (Select COUNT(*) From SysSeqNo Where wItemCode=@pItemCode) =0 begin
		Insert into SysSeqNo (wItemCode, wSeqNo) values ( @pItemCode, @pNoOfRecord)
	end
	else begin
		update SysSeqNo set wSeqNo += @sNoOfRecord, @rtn = wSeqNo + @sNoOfRecord 
			where wItemCode = @pItemCode 
	end
END