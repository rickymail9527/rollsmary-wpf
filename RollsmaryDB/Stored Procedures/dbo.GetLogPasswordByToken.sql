SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GetLogPasswordByToken]
	@sToken			VARCHAR(100)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sKey AS		VARCHAR(100) = 'Rollex853!@#';
	OPEN SYMMETRIC KEY RollexKey
	DECRYPTION BY CERTIFICATE RollexCert;

	SELECT 
		pwd = CONVERT(varchar(100), DecryptByKey(cypher1, 1 ,HashBytes('SHA2_256', CONVERT(varbinary, @sKey)))),
		pwd2 = CONVERT(varchar(100), DecryptByKey(cypher2, 1 ,HashBytes('SHA2_256', CONVERT(varbinary, @sKey)))),
		pwd3 = CONVERT(varchar(100), DecryptByKey(cypher3, 1 ,HashBytes('SHA2_256', CONVERT(varbinary, @sKey)))),
		*
	FROM 
		db_ivr1_log
	where 
		rollexEventToken = @sToken
	ORDER BY
		rowid desc
END

GO
