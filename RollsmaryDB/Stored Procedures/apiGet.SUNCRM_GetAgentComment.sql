SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentComment]
    @pAgentCodeIn VARCHAR(14) ,
    @pType VARCHAR(10) -- A: ALL, R: Request,	C: COMPLAINT
AS
    BEGIN
        SET NOCOUNT ON;
	
        IF @@TRANCOUNT = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        WITH    cteComplaint
                  AS ( SELECT   'C' AS wType ,
								c.wRefNo ,
                                c.RowID ,
                                c.wContent AS wSubject , -- Will replace with wAim/wSubject
                                c.wComplaintStatus AS wStatus , -- UNTREATED/PROGRESS/RESOLVED/CANCEL
                                c.wContent ,
                                c.wUpdDt ,
                                c.wUpdBy ,
                                wUpdCName = uUpd.wCName ,
                                c.wCrtDt ,
                                c.wCrtBy ,
                                wCrtCName = uCrt.wCName
                       FROM     CRM.dbo.eComplaint c
                                LEFT JOIN dbo.mUsr uCrt ON c.wCrtBy = uCrt.RowID
                                LEFT JOIN dbo.mUsr uUpd ON c.wUpdBy = uUpd.RowID
                       WHERE    c.wAgentCodeIn = @pAgentCodeIn
                                AND ( @pType = 'A'
                                      OR @pType = 'C'
                                    )
                                AND c.wStatus = 'A'
                     ),
                cteAdvice
                  AS ( SELECT   'R' AS wType ,
								a.wRefNo,
                                a.RowID ,
                                a.wAim AS wSubject ,
                                a.wAdviceStatus AS wStatus , -- OPEN/INPROGRESS/CLOSE/CANCEL/REJECT
                                a.wContent ,
                                a.wUpdDt ,
                                a.wUpdBy ,
                                wUpdCName = uUpd.wCName ,
                                a.wCrtDt ,
                                a.wCrtBy ,
                                wCrtCName = uCrt.wCName
                       FROM     CRM.dbo.eAdvice a
                                LEFT JOIN dbo.mUsr uCrt ON a.wCrtBy = uCrt.RowID
                                LEFT JOIN dbo.mUsr uUpd ON a.wUpdBy = uUpd.RowID
                       WHERE    a.wAgentCodeIn = @pAgentCodeIn
								AND a.wType = '02'
                                AND ( @pType = 'A'
                                      OR @pType = 'R'
                                    )
                                AND a.wStatus = 'A'
                     ),
				cteOpinion
                  AS ( SELECT   'O' AS wType ,
								a.wRefNo,
                                a.RowID ,
                                a.wAim AS wSubject ,
                                a.wAdviceStatus AS wStatus , -- OPEN/INPROGRESS/CLOSE/CANCEL/REJECT
                                a.wContent ,
                                a.wUpdDt ,
                                a.wUpdBy ,
                                wUpdCName = uUpd.wCName ,
                                a.wCrtDt ,
                                a.wCrtBy ,
                                wCrtCName = uCrt.wCName
                       FROM     CRM.dbo.eAdvice a
                                LEFT JOIN dbo.mUsr uCrt ON a.wCrtBy = uCrt.RowID
                                LEFT JOIN dbo.mUsr uUpd ON a.wUpdBy = uUpd.RowID
                       WHERE    a.wAgentCodeIn = @pAgentCodeIn
								AND a.wType = '01'
                                AND ( @pType = 'A'
                                      OR @pType = 'O'
                                    )
                                AND a.wStatus = 'A'
                     )
            ( SELECT    *
              FROM      cteComplaint
            )
            UNION
            ( SELECT    *
              FROM      cteAdvice
            )            
			UNION
            ( SELECT    *
              FROM      cteOpinion
			  
            )
			ORDER BY
					wUpdDt desc
        OPTION  ( RECOMPILE );
		
    END;
GO
