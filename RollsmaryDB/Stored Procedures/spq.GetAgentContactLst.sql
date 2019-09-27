SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/*
		版面: CRM Dashboard -> 客戶接觸/禮遇 GridView
		EXEC [spq].[GetAgentContactLst] '1000031235','',1,999
	*/
CREATE PROCEDURE [spq].[GetAgentContactLst]
    @pAgentCodeIn VARCHAR(14) ,
    @pConditionXML AS XML ,
    @pPageNum INT = 1 ,
    @pPageSize INT = 999
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

		/*
		DECLARE @rtn TABLE (
			RowID						BIGINT,
			wAgentCodeIn				VARCHAR(14),
            wCurDateTime				DATETIME2,
            wDeptRid					BIGINT,
            wTeamRid					BIGINT,
            wContactMethod				VARCHAR(10),
            wContactCategory			VARCHAR(20),
            wContactPersonRid			BIGINT,
            wContactNumber				VARCHAR(20),
            wContactLocation			NVARCHAR(100),
            wContactDateTime			DATETIME2,
            wContactContent				NVARCHAR(2000),
            wCurrCode					VARCHAR(3),
            wExpenseAmt					NUMERIC (18,4),
            wTeamShare					VARCHAR(200),
            wDeptShare					VARCHAR(200),
            wRemark						NVARCHAR(2000),
            wStatus						CHAR(1),
            wUpdBy						BIGINT,
            wUpdDt						DATETIME2(7),
            wCrtBy						BIGINT,
			wContactPersonCName			NVARCHAR(30),
			wRecordCount				INT
		)
		SELECT * FROM @rtn r RETURN
		--*/

        DECLARE @cContactDate DATETIME2 ,
            @cContactDateTo DATETIME2 ,
            @cContactMethod VARCHAR(10) ,
            @cContactPersonCName NVARCHAR(30) ,
            @cContactContent NVARCHAR(2000);

        DECLARE @cContactDateCon VARCHAR(20) ,
            @cContactMethodCon VARCHAR(20) ,
            @cContactPersonCNameCon VARCHAR(20) ,
            @cContactContentCon VARCHAR(20);

		/***********************************Search Condition***********************************/
        SELECT  *
        INTO    #sCon
        FROM    dbo.fnGetSearchCondition(@pConditionXML) AS fgsc;

        SELECT  @cContactDate = CAST(sc.wValue AS DATETIME2) ,
                @cContactDateTo = CAST(sc.wValue_TO AS DATETIME2) ,
                @cContactDateCon = sc.wCondition
        FROM    #sCon AS sc
        WHERE   sc.wFieldName = 'wContactDate';
        SELECT  @cContactMethod = CAST(sc.wValue AS VARCHAR(10)) ,
                @cContactMethodCon = sc.wCondition
        FROM    #sCon AS sc
        WHERE   sc.wFieldName = 'wContactMethod';
        SELECT  @cContactPersonCName = CAST(sc.wValue AS NVARCHAR(1000)) ,
                @cContactPersonCNameCon = sc.wCondition
        FROM    #sCon AS sc
        WHERE   sc.wFieldName = 'wContactPersonCName';
        SELECT  @cContactContent = CAST(sc.wValue AS NVARCHAR(200)) ,
                @cContactContentCon = sc.wCondition
        FROM    #sCon AS sc
        WHERE   sc.wFieldName = 'wContactContent';

        SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');

     --   DECLARE @sUseArch VARCHAR(1)
	    --SELECT @sUseArch = dbo.fnGetUseArch(@cContactDate)
		
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchAgentContact VARCHAR(1);

		SET @sTable = 'eAgentContact';
		SET @sDateTime = @cContactDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchAgentContact OUTPUT;	--varchar(1)
	
        ;WITH    cteAgentContact AS (
		  SELECT
			 eac.RowID, eac.wAgentCodeIn, eac.wCurDateTime, eac.wDeptRid, eac.wTeamRid, eac.wContactMethod, eac.wContactCategory, eac.wContactPersonRid,
			 eac.wContactNumber, eac.wContactLocation, eac.wContactDateTime, eac.wContactContent, eac.wCurrCode, eac.wExpenseAmt, eac.wTeamShare, eac.wDeptShare,
			 eac.wRemark, eac.wStatus, eac.wUpdBy, eac.wUpdDt, eac.wCrtBy, eac.wContactStatus
		  FROM dbo.eAgentContact AS eac
		  UNION ALL
		  SELECT
			 vac.RowID, vac.wAgentCodeIn, vac.wCurDateTime, vac.wDeptRid, vac.wTeamRid, vac.wContactMethod, vac.wContactCategory, vac.wContactPersonRid,
			 vac.wContactNumber, vac.wContactLocation, vac.wContactDateTime, vac.wContactContent, vac.wCurrCode, vac.wExpenseAmt, vac.wTeamShare, vac.wDeptShare,
			 vac.wRemark, vac.wStatus, vac.wUpdBy, vac.wUpdDt, vac.wCrtBy, vac.wContactStatus
		  FROM arch.vwAgentContact AS vac WHERE @sUseArchAgentContact = 'Y'
	   ),
	   cteData
                  AS ( SELECT   ac_t.RowID ,
                                ac_t.wAgentCodeIn ,
                                ac_t.wCurDateTime ,
                                ac_t.wDeptRid ,
                                ac_t.wTeamRid ,
                                ac_t.wContactMethod ,
                                ac_t.wContactCategory ,
                                ac_t.wContactPersonRid ,
                                ac_t.wContactNumber ,
                                ac_t.wContactLocation ,
                                ac_t.wContactDateTime ,
                                ac_t.wContactContent ,
                                ac_t.wCurrCode ,
                                ac_t.wExpenseAmt ,
                                ac_t.wTeamShare ,
                                ac_t.wDeptShare ,
                                ac_t.wRemark ,
                                ac_t.wStatus ,
                                ac_t.wUpdBy ,
                                ac_t.wUpdDt ,
                                ac_t.wCrtBy ,
                                ac_t.wContactStatus ,
								u.wCName AS wContactPersonCName
                       FROM     cteAgentContact ac_t
                                LEFT JOIN dbo.mUsr u ON u.RowID = ac_t.wContactPersonRid
                       WHERE    ( @pAgentCodeIn = ''
                                  OR ac_t.wAgentCodeIn = @pAgentCodeIn
                                )
                                AND ac_t.wStatus = 'A'
                                AND ( (@cContactDate IS NULL
                                      OR ( ac_t.wContactDateTime > @cContactDate ))
                                    )
                                AND ( (@cContactDate IS NULL
                                      OR ( ac_t.wContactDateTime <= @cContactDateTo ))
                                    )
                                AND ( @cContactMethod IS NULL
                                      OR ( ac_t.wContactMethod = @cContactMethod )
                                    )
                                AND ( @cContactPersonCName IS NULL
                                      OR ( ( u.wCName = @cContactPersonCName
                                             AND @cContactPersonCNameCon = 'EQUAL'
                                           )
                                           OR ( u.wCName LIKE '%' + @cContactPersonCName + '%'
                                                AND @cContactPersonCNameCon = 'LIKE'
                                              )
                                         )
                                    )
                                AND ( @cContactContent IS NULL
                                      OR ( ( ac_t.wContactContent = @cContactContent
                                             AND @cContactContentCon = 'EQUAL'
                                           )
                                           OR ( ac_t.wContactContent LIKE '%' + @cContactContent + '%'
                                                AND @cContactContentCon = 'LIKE'
                                              )
                                         )
                                    )
                     ),
                cteCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     cteData
                     )
            SELECT  d.* ,
                    c.wRecordCount
            FROM    cteData d ,
                    cteCount c
            ORDER BY d.wContactDateTime DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
    END;

GO
