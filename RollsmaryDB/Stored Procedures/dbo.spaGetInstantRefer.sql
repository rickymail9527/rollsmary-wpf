SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spaGetInstantRefer]
(
	/*
		Declare @sRtn varchar(6)
		exec dbo.spaGetInstantRefer 40, @sRtn output
		select @sRtn
	*/
	@pCompNo AS			INT,
    @rtn AS				varchar(6) output
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNoOfRecord integer, @sTableName varchar(50), @sRefNoLen int
	SET @sTableName = 'INSTANTREFNO';
	set @sRefNoLen =6
	-- Create Record if not found
	SET @sNoOfRecord = 1
	IF isnull((Select COUNT(*) From mSeqNo Where wCompNo=@pCompNo AND wTableCode=@sTableName),0) =0
	BEGIN
		Insert into mSeqNo (wCompNo, wTableCode, wSeqNo, wPrefix)
			Select @pCompNo, @sTableName, 10, ''			
	END
	ELSE
	BEGIN
		update mSeqNo Set wSeqNo =10 WHERE wCompNo=@pCompNo AND wTableCode=@sTableName and wSeqNo >= 999999
	END
	-- the minimum len of number is @sRefNoLen, eg. 000013
	UPDATE mSeqNo SET wSeqNo = wSeqNo + @sNoOfRecord, 
			@rtn = wPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(varchar(6), wSeqNo + @sNoOfRecord))), '') +
								Convert(varchar(6), wSeqNo + @sNoOfRecord)
		WHERE wCompNo=@pCompNo AND wTableCode=@sTableName;
	
END




GO
