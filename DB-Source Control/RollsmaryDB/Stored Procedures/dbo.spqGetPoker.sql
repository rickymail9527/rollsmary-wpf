SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetPoker]
(
	@pTel NVARCHAR(500) = ''
)
AS
--DECLARE @pTel NVARCHAR(500) = '+85245678910'
--exec [dbo].[spqGetPoker] '+85245678910,+85201234567'
BEGIN
SET NOCOUNT ON 
	
	--SELECT  replace(fs.item, '+',''),* FROM dbo.fnSplit(@pTel,',') fs

	--SELECT pa.RowID, Tel
	--FROM SUNERP.dbo.PokerAgent AS pa 

	SELECT Tel
	FROM SUNERP.dbo.PokerAgent AS pa 
	INNER JOIN dbo.fnSplit(@pTel,',') AS fs ON replace(fs.item, '+','') = replace(pa.Tel, '-','')
	GROUP BY pa.Tel

END

GO
