

CREATE PROCEDURE [CRMspq].[GetTeamMemberList] ( @pTeamRid BIGINT )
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
        SELECT  t.wUsrRID ,
                u.wName ,
                u.wCName ,
                u.wUsrId ,
                u.wSMSOption ,
                u.wSMSTel ,
                u.wPrivateTel ,
                u.wDept
        FROM    dbo.eTeamMembers t
                RIGHT JOIN dbo.mUsr u ON t.wUsrRID = u.RowID
        WHERE   t.wTeamRID = @pTeamRid
                AND t.wStatus = 'A'
                AND u.wStatus = 'ACTIVE';
    END;