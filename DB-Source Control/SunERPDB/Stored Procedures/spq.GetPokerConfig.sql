SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerConfig]
    (	@pRecCode VARCHAR(50),
		@pRecType VARCHAR(30),
		@pLang	VARCHAR(10)

    )
AS 
    BEGIN	  

		SELECT RowID AS LookUpLangRID,
               RecType,
               RecCode,
               Title,
               Lang 
		 FROM dbo.LookUpLang
		 WHERE (RecType=@pRecType OR ISNULL(@pRecType,'')='') AND 
			   (RecCode=@pRecCode OR ISNULL(@pRecCode,'')='') AND
                (Lang=@pLang OR ISNULL(@pLang,'')='')  AND RecStatus='A'
						
    END;




GO
