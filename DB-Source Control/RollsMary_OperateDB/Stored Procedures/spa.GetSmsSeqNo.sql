SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[GetSmsSeqNo]
(
    @pYear AS			INT = 0,
    @pMonth AS			INT = 0,
	@pRoomId AS			INT,
    @pTel AS			VARCHAR(100),
    @rtn AS				BIGINT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
    IF ISNULL(@pMonth,0) = 0 BEGIN
    	SET @pMonth = MONTH(GETDATE());
    END
    
    SET @rtn = ISNULL((SELECT TOP 1 wSeqNo FROM mSeqNoSMSDtl WHERE wYear = @pYear AND wMonth=@pMonth AND wRoomId = @pRoomId AND wTel = @pTel ORDER BY wSeqNo), 0) + 1;
    
    IF (@rtn = 1)
    BEGIN
    	INSERT INTO mSeqNoSMSDtl (wRoomId, wTel, wYear, wMonth, wSeqNo)
			SELECT @pRoomId, @pTel, @pYear, @pMonth, @rtn;
    END
    ELSE
    BEGIN
    	UPDATE mSeqNoSMSDtl SET	wSeqNo = @rtn WHERE	wYear = @pYear AND wMonth = @pMonth AND wRoomId = @pRoomId AND wTel = @pTel;
    END    
END


GO
