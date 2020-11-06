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
				eam.Relation,
				eam.CrtBy,
				crt.wCName AS CrtByName, 
				eam.CrtDt,
				eam.UpdBy,
				upd.wCName AS UpdByName,
				eam.UpdDt
        FROM    
			dbo.AgentMDTel eam WITH(NOLOCK)
		LEFT JOIN
			RollsMary.dbo.mUsr crt WITH(NOLOCK)
		ON
			eam.CrtBy = crt.RowID
		LEFT JOIN
			RollsMary.dbo.mUsr upd WITH(NOLOCK)
		ON
			eam.UpdBy = upd.RowID
        WHERE   
			eam.RefRID = @pRefRID
		AND	
			RecStatus = 'A'
		AND 
			(@pType = eam.RecType OR ISNULL(@pType, '') = '')

    END;
GO
