

CREATE PROCEDURE [CRMspq].[GetAgentFollowUpTeamMemberList] ( 
	/*
		exec CRMspq.GetAgentFollowUpTeamMemberList 1, 99000000010027, 'Y'		
		exec CRMspq.GetAgentFollowUpTeamMemberList 0, 99000000010027, 'N'
	*/	
	@pFollowUpRID BIGINT,
	@pTeamRID BIGINT,
	@pIsInList varchar(1)	-- N= Not in List, Y= In the List
 )
AS
    BEGIN
	    SET NOCOUNT ON;
		if @pIsInList='Y'
		begin
			SELECT  
				d.RowID,
				d.wUsrRID,
				d.wSortSeqNo,
				u.wName,
				u.wCName,
				u.wUsrId,
				u.wSMSOption,
				u.wSMSTel,
				u.wPrivateTel,
				u.wDept
			FROM    
				dbo.eCRMAgentFollowUpDtl d
			LEFT JOIN 
				dbo.mUsr u ON d.wUsrRID = u.RowID
			WHERE   
				d.wFollowUpRID = @pFollowUpRID
		end
		else
		begin
			;with cteActiveLst as (
				SELECT  
					d.wUsrRID,
					d.wSortSeqNo,
					h.wTeamRID
				FROM    
					dbo.eCRMAgentFollowUpDtl d
				INNER JOIN 
					dbo.eCRMAgentFollowUp h on h.RowID=d.wFollowUpRID
				LEFT JOIN 
					dbo.mUsr u ON d.wUsrRID = u.RowID
				WHERE   
					d.wFollowUpRID = @pFollowUpRID
				group by 
					h.wTeamRID, d.wUsrRID, d.wSortSeqNo
			)
			SELECT  
				cast(-1 as bigint) as RowID,
				t.wUsrRID ,
				cast(0 as int) as wSortSeqNo,				
				u.wName ,
				u.wCName ,
				u.wUsrId ,
				u.wSMSOption ,
				u.wSMSTel ,
				u.wPrivateTel ,
				u.wDept
			FROM    
				dbo.eTeamMembers t
			LEFT JOIN 
				dbo.mUsr u ON t.wUsrRID = u.RowID			
			WHERE   
				t.wTeamRID = @pTeamRID
				and t.wUsrRID not in (Select wUsrRID from cteActiveLst)
				AND t.wYearMth = ''
				
		end       
    END;