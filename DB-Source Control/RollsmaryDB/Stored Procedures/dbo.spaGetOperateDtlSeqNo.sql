SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spaGetOperateDtlSeqNo]
(
	/*
		Select * from mSeqNoOperateDtl
		select * from mcompany
		-----
		Declare @sSeqNo int; exec dbo.spaGetOperateDtlSeqNo '2014/01/09', 'mac01', @sSeqNo output; Select @sSeqNo
		Declare @sSeqNo int; exec dbo.spaGetOperateDtlSeqNo '2014/01/09', 'aust01', @sSeqNo output; Select @sSeqNo
	*/	
    @pDate AS			date,
	@pLocationGrp	varchar(15),
    @rtn AS				INT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	Declare @sDefaultMainCompNo int, @sRid bigint
    SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @pLocationGrp);
	---
	IF @pDate is null BEGIN
    	SET @pDate = (Select top 1 wDate From eCompShift Where wComplete = 0 And wCompNo = @sDefaultMainCompNo)
    END
    --------------------------------------------------------------------	
    BEGIN TRAN
    SELECT TOP 1 @rtn = wSeqNo + 1, @sRid = RowID
		FROM mSeqNoOperateDtl WHERE wCompNo = @sDefaultMainCompNo And wDate = @pDate ORDER BY wSeqNo desc;
	SET @rtn = isnull(@rtn, 1)
  
    IF (@rtn = 1)
    BEGIN
    	INSERT INTO 
        	mSeqNoOperateDtl (wCompNo, wDate, wSeqNo)
        SELECT
        	@sDefaultMainCompNo, @pDate, @rtn
    END
    ELSE
    BEGIN
    	UPDATE mSeqNoOperateDtl SET
        	wSeqNo = @rtn
        WHERE
        	RowID = @sRid
    END
    COMMIT    
END





GO
