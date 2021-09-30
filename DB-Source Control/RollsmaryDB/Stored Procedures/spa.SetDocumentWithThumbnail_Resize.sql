SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****122- eDocument ****/
CREATE PROCEDURE [spa].[SetDocumentWithThumbnail_Resize] (
    /*圖片管理*/
    @pXML		  XML,
    @pActionType CHAR(1),	   -- I/U/D
    @pMainCompNo INT,
    @pMFile	  VARBINARY(MAX), -- M size
    @pSFile	  VARBINARY(MAX), -- S size
    @pFromRollex CHAR(1)		 = 'N',
    @pNonceToken VARCHAR(64),
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @sReturnRowID TABLE (RowID BIGINT);
	--SELECT RowID FROM @sReturnRowID;
	--RETURN

    EXEC RollsMary_Doc.spa.SetDocumentWithThumbnail_Resize
	   @pXML = @pXML,
	   @pActionType = @pActionType,
	   @pMainCompNo = @pMainCompNo,
	   @pMFile = @pMFile,
       @pSFile = @pSFile,
	   @pNonceToken = @pNonceToken,
	   @pErrCode = @pErrCode OUT,
	   @pErrMsg = @pErrMsg OUT;

	SELECT RowID FROM @sReturnRowID;

    IF (@pErrCode <> 0)
	   RAISERROR(@pErrMsg, 16, 1);
END;



GO
