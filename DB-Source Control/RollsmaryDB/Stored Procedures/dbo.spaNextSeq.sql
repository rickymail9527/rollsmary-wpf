SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spaNextSeq]
(
@pCompNo int, @pTableCode nvarchar(50), @pSeqNo bigint output
)
	AS
	BEGIN
	declare @sStartSeq bigint = 1001
	if not exists (select * from mSeqNo where wCompNo = @pCompNo and wTableCode = @pTableCode) begin
		insert into mSeqNo (wCompNo, wTableCode, wSeqNo)
		values (@pCompNo, @pTableCode, @sStartSeq)
		set @pSeqNo = @sStartSeq 
	end
	else begin
		update mSeqNo set wSeqNo += 1, @pSeqNo = wSeqNo + 1
		where wCompNo = @pCompNo and wTableCode = @pTableCode
	end
	
	end




GO
