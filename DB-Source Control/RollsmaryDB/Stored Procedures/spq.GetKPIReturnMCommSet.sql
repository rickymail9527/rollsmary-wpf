SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	EXEC [spq].[GetReturnMCommSet] '','SR_MANAGER2'
	select * from eReturnMCommSet order by rowid desc

	exec [spq].[GetKPIReturnMCommSet] '201807',''
*/
CREATE PROCEDURE [spq].[GetKPIReturnMCommSet]
    @pYearMth VARCHAR(14) = NULL,
	@pRole VARCHAR(30) = null
AS
    BEGIN
        SET NOCOUNT ON;

        SELECT  
		eRMCS.RowID ,
		eRMCS.wYearMth ,
		eRMCS.wRole,
        eRMCS.wCommRate ,
        eRMCS.wStatus ,
		eRMCS.wUpdBy,
        u.wCName AS wUpdByCName,
        eRMCS.wUpdDt,
		eRMCS.wGroupID
        FROM    
		dbo.eReturnMCommSet eRMCS 
		LEFT JOIN dbo.mUsr u ON eRMCS.wUpdBy = u.RowID
        WHERE   
		(ISNULL(@pYearMth, '') = '' OR eRMCS.wYearMth = @pYearMth) 
		AND (ISNULL(@pRole, '') = '' OR eRMCS.wRole = @pRole) 
	    AND eRMCS.wStatus = 'A'
		AND eRMCS.wKPIType ='RollComm_MD'
		ORDER BY eRMCS.wYearMth desc
    END;
GO
