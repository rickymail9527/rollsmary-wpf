



CREATE PROCEDURE [CRMspq].[GetAgentMembershipInfo]
    (
      @pAgentCodeIn VARCHAR(14) ,
      @pLineGrp VARCHAR(1)
    )
AS
    BEGIN

	/*
	Related Module:
	2016-07-15 R#18448, OP#749, CRM.Marketing.AgentMembershipInfo 戶口會籍部相關資料管理	mAgentMembershipInfo table
	2016-08-09 R#21054, OP#3226, CRM.Marketing.AgentMembershipInfo 戶口會籍部相關資料管理 改用mAgentExt table
	*/

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	

    -- Insert statements for procedure here
        
        SELECT  mae.wAgentCodeIn ,
                ma.wCName ,
                mae.wDownloadSunCityApp ,
                mae.wSubscribeSunCity ,
                mae.wIntroSunChat ,
                mae.wDoNotDistrubList ,
                mae.wCardValidFrom ,
                mae.wFirstChoiceMessage ,
                mclu.wTitle AS wMessageType ,
                mae.wMembershipClubRemark ,
                ma.wStatus ,
                mae.wUpdBy ,
                mae.wUpdDt
        FROM    dbo.mAgentExt mae
                LEFT JOIN dbo.mAgent ma ON mae.wAgentCodeIn = ma.wAgentCodeIn
                LEFT JOIN dbo.mCRMLookUp mclu ON mclu.wCode = mae.wFirstChoiceMessage
        WHERE   ( @pAgentCodeIn = ''
                  OR @pAgentCodeIn IS NULL
                  OR mae.wAgentCodeIn = @pAgentCodeIn
                ) 
				AND (@pLineGrp = '' OR @pLineGrp IS NULL OR ma.wLineGrp = @pLineGrp)
                AND ma.wStatus = 'A'
                AND ( mae.wFirstChoiceMessage = '0'
                      OR ( mclu.wType = 'MESSAGEMETHOD'
                           AND mclu.wActive = 'Y'
                         )
                    );


				--SELECT  mcami.RowID ,
        --        mcami.wAgentCodeIn ,
        --        ma.wCName ,
        --        mcami.wAutoPayAuthLetter ,
        --        mcami.wDownloadSunCityApp ,
        --        mcami.wSubscribeSunCity ,
        --        mcami.wIntroSunChat ,
        --        mcami.wDoNotDistrubList ,
        --        mcami.wMemberCard ,
        --        mcami.wCardValidFrom ,
        --        mcami.wFirstChoiceMessage ,
        --        mclu.wTitle AS wMessageType ,
        --        mcami.wMembershipClubRemark ,
        --        mcami.wStatus ,
        --        mcami.wUpdBy ,
        --        mcami.wUpdDt
        --FROM    dbo.mCRMAgentMembershipInfo mcami
        --        LEFT JOIN dbo.mAgent ma ON mcami.wAgentCodeIn = ma.wAgentCodeIn
        --        LEFT JOIN dbo.mCRMLookUp mclu ON mclu.wCode = mcami.wFirstChoiceMessage
        --WHERE   ( @pAgentCodeIn = ''
        --          OR @pAgentCodeIn IS NULL
        --          OR mcami.wAgentCodeIn = @pAgentCodeIn
        --        )
        --        AND (@pLineGrp = '' OR @pLineGrp IS NULL OR ma.wLineGrp = @pLineGrp)
        --        AND ma.wStatus = 'A'
        --        AND ( mcami.wFirstChoiceMessage = '0'
        --              OR ( mclu.wType = 'MESSAGEMETHOD'
        --                   AND mclu.wActive = 'Y'
        --                 )
        --            );
				

    END;