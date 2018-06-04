SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE  PROCEDURE [apiGet].[OP_CheckCompanyCompNo]
(
	/*
	版面:營運場地記錄	
	Remark: 用於檢查mCompany 中是否已綁定場地 		@   function

	DECLARE @pReturn BIT 
	EXEC [apiGet].[OP_CheckCompanyCompNo] '265',@pReturn OUTPUT
	SELECT @pReturn
	*/	
	@pCode VARCHAR(30),
    @pReturn AS	BIT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;			
	SET @pReturn = 0;

		IF ISNULL(@pCode,'')<>'' BEGIN

			--返回有綁定的條目
			SELECT @pReturn = COUNT(0)
				FROM dbo.mLookUp AS m 
				LEFT JOIN dbo.mCompany AS c ON  m.wCode = c .wCompNo  AND c.wStatus = 'A'			
			WHERE  wType='OPERATESITE' 
			AND  c.RowID IS NOT NULL
			AND wCode = @pCode


		END

	RETURN
END





GO
