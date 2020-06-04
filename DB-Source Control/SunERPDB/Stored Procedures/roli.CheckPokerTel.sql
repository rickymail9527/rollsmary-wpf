SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [roli].[CheckPokerTel]
(
	@pTel NVARCHAR(500) = ''
)
AS
--DECLARE @pTel NVARCHAR(500) = '+85245678910'
--exec [roli].[CheckPokerTel] '+85245678910,+85201234567'
BEGIN
SET NOCOUNT ON 
	
	--SELECT  replace(fs.item, '+',''),* FROM dbo.fnSplit(@pTel,',') fs

	/*
		Tel			nvarchar(50)
	*/
	DECLARE @sTel NVARCHAR(500) = @pTel

	SELECT pa.Tel
	FROM SUNERP.dbo.PokerAgent AS pa 
	INNER JOIN dbo.fnSplit(@sTel,',') AS fs ON replace(fs.item, '+','') = replace(pa.Tel, '-','')
	GROUP BY pa.Tel

END

GO
