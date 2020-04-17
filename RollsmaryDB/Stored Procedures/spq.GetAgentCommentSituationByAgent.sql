SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/*
		版面: CRM Dashboard -> 投訴，意見，戶口跟進事件 概況
		EXEC [spq].[GetAgentCommentSituationByAgent] '1000031235'
	*/
CREATE PROCEDURE [spq].[GetAgentCommentSituationByAgent]
    @pAgentCodeIn VARCHAR(14)
AS
    BEGIN
        SET NOCOUNT ON;	

		/*DBML
		DECLARE @rtn TABLE (
			wComplaintCnt		INT,
			wAdviceCnt	INT
		)
		SELECT * FROM @rtn r RETURN
		--*/
		Declare @ComplaintCnt INT,
				@AdviceCnt INT


		Select @ComplaintCnt = Count(*)
		FROM CRM.dbo.eComplaint c
		WHERE c.wAgentCodeIn = @pAgentCodeIn
		AND c.wComplaintStatus = 'UNTREATED'

		Select @AdviceCnt = Count(*)
		FROM CRM.dbo.eAdvice a
		WHERE a.wAgentCodeIn = @pAgentCodeIn
		AND a.wType = '01'
		AND a.wAdviceStatus = 'OPEN'
	
		Select @ComplaintCnt AS wComplaintCnt, @AdviceCnt AS wAdviceCnt

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
					
END;
GO
