SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	CREATE PROCEDURE [apiSet].[OPDB_SetDocument]
	(
	/*版面: WebApiOperateDbInfo 里面調用*/
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
		@pFile			varbinary(max), -- Jay: this parameter makes this sp can only handle single record only
        @pFromRollex	CHAR(1) = 'N',
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		EXEC [spa].[SetDocument] @pXML, @pActionType, @pMainCompNo, @pFile,@pFromRollex,@pErrCode, @pErrCode OUTPUT, @pErrMsg OUTPUT;
	END
GO
