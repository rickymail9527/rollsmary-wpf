SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GetOperateDtlSeqNo]
(
	/*
		Select * from mSeqNoOperateDtl
		select * from mcompany
		-----
		Declare @sSeqNo int; exec dbo.spaGetOperateDtlSeqNo '2014/01/09', 'mac01', @sSeqNo output; Select @sSeqNo
		Declare @sSeqNo int; exec dbo.spaGetOperateDtlSeqNo '2014/01/09', 'aust01', @sSeqNo output; Select @sSeqNo
	*/	
    @pDate			AS date,
	@pLocationGrp 	AS varchar(15),
    @rtn			AS INT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sDefaultMainCompNo int, @sRid bigint;
    SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(NULL, @pLocationGrp);
	---
	IF @pDate IS NULL BEGIN
    	SET @pDate = (SELECT TOP 1 wDate FROM eCompShift WHERE wComplete = 0 AND wCompNo = @sDefaultMainCompNo);
    END
    --------------------------------------------------------------------	

    SELECT TOP 1 @rtn = wSeqNo + 1, @sRid = RowID
		FROM dbo.mSeqNoOperateDtl WHERE wCompNo = @sDefaultMainCompNo AND wDate = @pDate ORDER BY wSeqNo desc;
	SET @rtn = ISNULL(@rtn, 1);
  
    IF (@rtn = 1)
    BEGIN
    	INSERT INTO dbo.mSeqNoOperateDtl (wCompNo, wDate, wSeqNo)
			SELECT @sDefaultMainCompNo, @pDate, @rtn;
    END
    ELSE
    BEGIN
    	UPDATE dbo.mSeqNoOperateDtl SET	wSeqNo = @rtn WHERE	RowID = @sRid;
    END
END


GO
