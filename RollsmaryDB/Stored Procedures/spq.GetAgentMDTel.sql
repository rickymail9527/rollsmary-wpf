SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentMDTel] ( 
	@pRefRID BIGINT,
	@pType VARCHAR(10)
	)
AS
    BEGIN
        SET NOCOUNT ON;
	
        SELECT  eam.RowID,
                eam.wRefRID,
                eam.wType,
                eam.wDialCode,
                eam.wTel,
                eam.wSeq,
				eam.wCountryCode,
				eam.wRelation
        FROM    dbo.eAgentMDTel eam
        WHERE   eam.wRefRID = @pRefRID
		AND (@pType = eam.wType OR @pType = '')

    END;
GO
