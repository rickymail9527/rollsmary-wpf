SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetAgentFollowTeamMember]
    (
      @TeamMember TeamMember READONLY ,
      @wAgentCodeIn NVARCHAR(255) ,
      @YearMonth VARCHAR(255)
    )
RETURNS @t_final_result TABLE ( result NVARCHAR(MAX) )
AS
    BEGIN
--Create TYPE TeamMember AS TABLE (Team varchar(255) , Member nvarchar(255), YearMonth nvarchar(255))

        DECLARE @Result NVARCHAR(255);
        SET @Result = '';

        DECLARE @Team NVARCHAR(255);
        SET @Team = '';
        DECLARE @Member NVARCHAR(255);
        SET @Member = '';

        DECLARE db_cursor CURSOR
        FOR
            SELECT  Team ,
                    Member
            FROM    @TeamMember
            WHERE   YearMonth = @YearMonth
                    AND wAgentCodeIn = @wAgentCodeIn;
        OPEN db_cursor;  
        FETCH NEXT FROM db_cursor INTO @Team, @Member; 
        WHILE @@FETCH_STATUS = 0
            BEGIN  
                SET @Result += @Team + ':' + @Member; 
                FETCH NEXT FROM db_cursor INTO @Team, @Member;  
            END; 

        CLOSE db_cursor;  
        DEALLOCATE db_cursor; 

        INSERT  INTO @t_final_result
        VALUES  ( @Result );

        RETURN;

    END;
GO
