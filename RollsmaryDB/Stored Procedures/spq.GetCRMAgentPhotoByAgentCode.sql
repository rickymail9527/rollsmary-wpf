SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMAgentPhotoByAgentCode]
(
	@pAgentCode		AS nvarchar(20)
)
AS
BEGIN	
	SELECT ap.RowID, ap.wCompNo, ap.wPhoto, ap.wIDCopy, ap.wPassport, ap.wAppForm, ap.wSignature, ap.wUpdBy, ap.wUpdDt, a.wAgentCode
	FROM mAgentPhoto ap
			LEFT JOIN mAgent a ON ap.wAgentCodeIn = a.wAgentCodeIn
	WHERE wAgentCode = @pAgentCode 
		  AND ap.wAppForm IS NOT NULL 
		  AND ap.wIDCopy IS NOT NULL 
		  AND ap.wPassport IS NOT NULL 
		  AND ap.wPhoto IS NOT NULL 
		  AND ap.wSignature IS NOT NULL 
		  AND a.wAgentCode IS NOT NULL ;
END

GO
