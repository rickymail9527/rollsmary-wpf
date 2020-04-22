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
                eam.RefRID,
                eam.RecType,
                eam.DialCode,
                eam.Tel,
                eam.Seq,
				eam.CountryCode,
				eam.Relation
        FROM    dbo.AgentMDTel eam
        WHERE   eam.RefRID = @pRefRID
		AND (@pType = eam.RecType OR ISNULL(@pType, '') = '')

    END;
GO
