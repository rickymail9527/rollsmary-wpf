SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetTranCheckOutByAdmissionID]
/*
	版面:OP#19874 電投記錄管理V3,上下數Popup

	exec [spq].[GetTelebetTranCheckOutByAdmissionID] 10010000,1,20
*/
    @pAdmissionID BIGINT,
	@pPageNum INT = 1 ,
    @pPageSize INT = 999
AS
BEGIN
    SET NOCOUNT ON;	  	
				
    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
    WITH cteData AS ( 
		SELECT  ttco.AdmissionID,
				ttco.WinLoss,
				mca.wCName AS CageCName
        FROM dbo.TelebetTranCheckOut ttco
		LEFT JOIN RollsMary.dbo.mCage mca ON mca.wCompNo = ttco.CompNo AND mca.wCageCodeIn = ttco.CageCodeIn
        WHERE ttco.AdmissionID = @pAdmissionID
    ),cteCount AS ( 
		SELECT RecordCount = COUNT(*)
        FROM cteData
    )
    SELECT  d.* ,
            c.RecordCount
    FROM    cteData d ,
            cteCount c
    ORDER BY d.CageCName
            OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
		OPTION  ( RECOMPILE );
END;
GO
