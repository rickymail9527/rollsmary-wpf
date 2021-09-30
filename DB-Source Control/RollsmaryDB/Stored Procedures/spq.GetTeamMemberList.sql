SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetTeamMemberList] ( @pTeamRid BIGINT )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;


		--dbml
        --DECLARE @RtnResult TABLE
        --    (
        --      wUsrRID BIGINT ,
        --      wCName NVARCHAR(30) ,
        --      wName NVARCHAR(40) ,
        --      wUsrId VARCHAR(15) ,
        --      wSMSOption CHAR(1) ,
        --      wSMSTel VARCHAR(200) ,
        --      wPrivateTel VARCHAR(200) ,
        --      wDept VARCHAR(15)
        --    );

        --SELECT  *
        --FROM    @RtnResult;
        --RETURN;

    -- Insert statements for procedure here
		;WITH cteAllTeamMembers AS (
			SELECT RowID, wTeamRID, wUsrRID, wStatus, wYearMth, wRole FROM dbo.eTeamMembers AS etm WITH (nolock)
			UNION ALL
			SELECT RowID, wTeamRID, wUsrRID, wStatus, wYearMth, wRole FROM arch.vwTeamMembers AS vtm WITH (nolock)
		)
        SELECT  t.RowID,
				t.wUsrRID ,
                u.wName ,
                u.wCName ,
                u.wUsrId ,
                u.wDept,
				t.wRole
        FROM    cteAllTeamMembers t
                RIGHT JOIN dbo.mUsr u ON t.wUsrRID = u.RowID
        WHERE   t.wTeamRID = @pTeamRid
                AND t.wStatus = 'A'
                AND u.wStatus = 'ACTIVE'
				AND t.wYearMth = '';
    END;

GO
