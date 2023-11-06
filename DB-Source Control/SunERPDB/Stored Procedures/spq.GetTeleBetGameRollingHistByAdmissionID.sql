SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTeleBetGameRollingHistByAdmissionID]
	/*
		版面:OP#19874 電投記錄管理V3,轉碼數POPUP，顯示此場所有轉碼記錄(即輸錢記錄)

		exec [spq].[GetTeleBetGameRollingHistByAdmissionID] 10010000,1,20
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
		SELECT  tgh.RowID ,
				ma.wAgentCodeIn AS AgentCodeIn,
				ma.wAgentCode_Display AS AgentCode_Display,
				ma.wCName AS AgentCName,
				mc.wTelbCustomerID AS TelbCustomerID,
				mc.wCustCName AS CustomerCName,
				tgh.TranDateTime,
                tgh.CompNo ,
                tgh.CageCodeIn ,
				mca.wCName AS CageCName,
                tgh.TranTypeCd ,
                (tgh.NNChipAmt / 10000) * -1 AS TranAmt -- 點數
        FROM dbo.TelebetGameHist tgh
		INNER JOIN dbo.TelebetTran tt ON tt.AdmissionID = tgh.AdmissionID
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = tt.AgentCodeIn
		INNER JOIN RollsMary.dbo.mCustomer mc ON mc.RowID = tt.CustomerRID
		LEFT JOIN RollsMary.dbo.mCage mca ON mca.wCageCodeIn = tgh.CageCodeIn
        WHERE tgh.AdmissionID = @pAdmissionID AND		
			  tgh.BetResult = 'L'
    ),cteCount AS ( 
		SELECT RecordCount = COUNT(*)
        FROM cteData
    )
    SELECT  d.* ,
            c.RecordCount
    FROM    cteData d ,
            cteCount c
    ORDER BY d.TranDateTime
            OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
		OPTION  ( RECOMPILE );
END;
GO
