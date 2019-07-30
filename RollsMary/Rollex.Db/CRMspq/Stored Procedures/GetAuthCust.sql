



CREATE PROCEDURE [CRMspq].[GetAuthCust]
    (
      @pLineGrp VARCHAR(1) ,
      @pAgentCodeIn VARCHAR(14) 
    )
AS
    BEGIN

	
		/*
			Date: 2016-07-19
			版面: 客人/授權人喜好記錄管理
		*/


	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
		--dbml
        --DECLARE @RtnResult TABLE
        --    (
        --      wRole CHAR(1) NOT NULL ,
        --      RowID BIGINT NOT NULL ,
        --      wCName NVARCHAR(30) NOT NULL ,
        --      wEName NVARCHAR(40) NOT NULL 
        --    );

        --SELECT  *
        --FROM    @RtnResult;
        --RETURN;


        SELECT  *
        FROM    ( SELECT    'C' AS wRole ,
                            mc.RowID ,
                            mc.wCustCName AS wCName ,
                            mc.wCustEName AS wEName
                  FROM      dbo.mCustomer mc
                  WHERE     mc.wStatus = 'A'
                            AND mc.wAgentCodeIn IN (
                            SELECT  RowID
                            FROM    mAgent
                            WHERE   wStatus = 'A'
                                    AND ( @pLineGrp = ''
                                          OR wLineGrp = @pLineGrp
                                        ) )
                            AND ( @pAgentCodeIn = ''
                                  OR @pAgentCodeIn IS NULL
                                  OR mc.wAgentCodeIn = @pAgentCodeIn
                                )
                  UNION
                  SELECT    'A' AS wRole ,
                            ma.RowID ,
                            ma.wCName ,
                            ma.wEName
                  FROM      dbo.mAgent ma
                  WHERE     ma.wType = 'AUTH'
                            AND ma.wStatus = 'A'
                            AND ( @pLineGrp = ''
                                  OR ma.wLineGrp = @pLineGrp
                                )
                            AND ( @pAgentCodeIn = ''
                                  OR @pAgentCodeIn IS NULL
                                  OR ma.wUpLvlAgentCodeIn = @pAgentCodeIn
                                  OR ma.wAgentCodeIn = @pAgentCodeIn
                                )
                ) AS aoc;
					
    END;