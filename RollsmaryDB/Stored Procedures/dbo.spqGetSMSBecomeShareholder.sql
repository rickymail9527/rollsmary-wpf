SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetSMSBecomeShareholder]
(
	@pAgentCodeIn varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON;
    
    -- For EDMX
    --SELECT
    --	a.wAgentCode, a.wAgentCode_Old, wAgentCName = a.wCName, a.wSex,
    --    wBDStaff = '', wBDTel = ''
    --FROM
    --	eCreditTran ct
    --INNER JOIN
    --	mAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn
    
    
    
    -- Get CRM BD Staff
    CREATE TABLE #sBDStaff (
    	wAgentCodeIn varchar(14),
        wBDStaff		NVARCHAR(400),
        wBDTel			NVARCHAR(400)
    )
    
    BEGIN TRY
    	IF EXISTS(SELECT * FROM sys.servers WHERE NAME = N'CRM_LINK') BEGIN
			INSERT INTO #sBDStaff (wAgentCodeIn, wBDStaff, wBDTel)
			SELECT
				DISTINCT
				ws.wAgentCodeIn, 
				e.FullName,
				e.MobilePhone
			FROM
				#sWorkingSet ws
			INNER JOIN 
				[CRM_LINK].[CRMLive_MSCRM].[dbo].ContactExtensionBase b ON ws.wAgentCode_Old = b.sc_agentcodeold
			LEFT JOIN 
				[CRM_LINK].[CRMLive_MSCRM].[dbo].SystemUserBase e WITH(NOLOCK) ON b.sc_primaryresponse = e.SystemUserId
            WHERE
            	wAgentCodeIn = @pAgentCodeIn
		END
    END TRY
    BEGIN CATCH
    END CATCH
    
    
    
    SELECT
    	a.wAgentCode, a.wAgentCode_Old, wAgentCName = a.wCName, a.wSex,
        wBDStaff =ISNULL(bd.wBDStaff,''),wBDTel = ISNULL(bd.wBDTel,'')
    FROM
    	eCreditTran ct
    INNER JOIN
    	mAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn
    LEFT JOIN
    	#sBDStaff bd ON ct.wAgentCodeIn = bd.wAgentCodeIn
    WHERE
    	ct.wAgentCodeIn = @pAgentCodeIn AND ct.wStatus = 'O'
    AND
    	(ct.wCapitalAmt > 0 OR ct.wForeignCapitalAmt > 0)
   	

END




GO
