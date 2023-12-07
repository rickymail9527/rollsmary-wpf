SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetAgentInfoLog]
    (
		@pRefRID BIGINT,
		@pRefTable VARCHAR(50),
		@pPageSize		       INT = 999,
		@pPageNum		       INT = 1
    )
AS 
    BEGIN	  
	
		SELECT ail.RowID,
               ail.RefTable,
               ail.RefRid,
               ail.RecType,
               ail.RecCode,
               ail.RecMode,
               ail.RecDataType,
               ail.RecString,
               ail.RecString_org,
               ail.CrtBy,
               ail.CrtTimestamp 
		FROM dbo.AgentInfoLog ail
		WHERE ail.RefRid=@pRefRID OR ISNULL(@pRefRID,0)=0 AND
		      ail.RefTable=@pRefTable OR ISNULL(@pRefTable,'')=''
		ORDER BY ail.RowID 
		OFFSET @pPageSize * (@pPageNum - 1) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
			 
    END;	   
GO
