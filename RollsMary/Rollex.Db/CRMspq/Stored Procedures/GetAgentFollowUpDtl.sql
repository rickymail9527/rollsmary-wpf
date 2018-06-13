
CREATE PROCEDURE [CRMspq].[GetAgentFollowUpDtl]
    (
		/*
			exec CRMspq.GetAgentFollowUpDtl 0
		*/
		@pFollowUpRID bigint		
    )

AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
        SELECT  
			t.wUsrRID ,
			t.wSortSeqNo,
            u.wName as wUsrName,
            u.wCName  as wUsrCName,
            u.wUsrId ,
            u.wSMSOption ,
            u.wSMSTel ,
            u.wPrivateTel ,
            u.wDept
        FROM    
			dbo.eCRMAgentFollowUpDtl t
        INNER JOIN 
			dbo.mUsr u ON t.wUsrRID = u.RowID
        WHERE   
			t.wFollowUpRID = @pFollowUpRID           
              
    END;