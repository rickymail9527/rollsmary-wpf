SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- 1.15 GetAgentMeetUp

/* Terry Info @ 2017-05-31 AM
“MD_FLOOR” = [MD 駐場接觸]
“MD_REP” = [MD原跟進接觸]
呢個是 : Feature #7293 現場客戶接觸記錄系統

“COLD_CALL” = [電話推銷]
呢個是 : rollsmary 而家有的,  戶口 > 代理聯絡管理

“COMP” = [禮遇]
RollsCRM 的 : 送禮/特批

“MD_CONTACT” = [MD接觸]
*/
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentMeetUpV2]
	/*
		EXEC [apiGet].[SUNCRM_GetAgentMeetUpV2] '1000049328' 
		-- 1000031235
	*/
	--DECLARE
    @pAgentCodeIn VARCHAR(14) --= '1000010290'
AS
    BEGIN
        SET NOCOUNT ON;
	
        IF @@TRANCOUNT = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	
        --DECLARE @tmpRtn TABLE
        --    (
        --      RowID BIGINT ,
        --      wType VARCHAR(50) ,
        --      wCategory NVARCHAR(50) ,
        --      wSubCategory NVARCHAR(50) ,
        --      wAgentType VARCHAR(15) ,
        --      wContactRemark NVARCHAR(3800) ,
        --      wOnSiteRemark NVARCHAR(3800) ,
        --      wUpdDt DATETIME2 ,
        --      wUpdByName NVARCHAR(30) ,
        --      wIsReceived CHAR(1) ,
        --      wFollowByName NVARCHAR(30) ,
        --      wRemark NVARCHAR(2000) ,
        --      wStatus CHAR(1) ,
        --      wMDContactCategory VARCHAR(30) ,
        --      wMDContactOptionName NVARCHAR(50) ,
        --      wMDContactValue VARCHAR(30),
		--		wAbsentRemarkDisplay NVARCHAR(3800) -- added on 20/10/2020
        --    );
        --SELECT  *
        --FROM    @tmpRtn;

        --RETURN;

        CREATE TABLE #tmpRtnMeetup
            (
              RowID BIGINT ,
              wType VARCHAR(50) , -- “MD_FLOOR” = [MD 駐場接觸], “MD_REP” = [MD原跟進接觸], “COLD_CALL” = [電話推銷], “COMP” = [禮遇], “MD_CONTACT” = [MD接觸]
              wCategory NVARCHAR(50) ,
              wSubCategory NVARCHAR(50) ,
              wAgentType VARCHAR(15) ,
              wContactRemark NVARCHAR(3800) ,
              wOnSiteRemark NVARCHAR(3800) ,
              wUpdDt DATETIME2 ,
              wUpdByName NVARCHAR(30) ,
              wIsReceived CHAR(1) ,
              wFollowByName NVARCHAR(30) ,
              wRemark NVARCHAR(2000) ,
              wStatus CHAR(1) ,
              wMDContactCategory VARCHAR(30) ,
              wMDContactOptionName NVARCHAR(50) ,
              wMDContactValue VARCHAR(30),
			  wAbsentRemarkDisplay NVARCHAR(3900)  -- added on 20/10/2020
            );

	   -- “COLD_CALL” = [電話推銷]
        INSERT  INTO #tmpRtnMeetup
                ( RowID ,
                  wType ,
                  wCategory ,
                  wSubCategory ,
                  wAgentType ,
                  wContactRemark ,
                  wOnSiteRemark ,
                  wUpdDt ,
                  wUpdByName ,
                  wIsReceived ,
                  wFollowByName ,
                  wRemark ,
                  wStatus ,
                  wMDContactCategory ,
                  wMDContactOptionName ,
                  wMDContactValue,
				  wAbsentRemarkDisplay  -- added on 20/10/2020
                )
                SELECT  eac.RowID ,
                        'COLD_CALL' AS wType ,
                        ISNULL(cat.wTitle, '') AS wCategory ,
                        '' AS wSubCategory ,
                        '' AS wAgentType ,
                        '' AS wContactRemark ,
                        '' AS wOnSiteRemark ,
                        eac.wUpdDt AS wLastUpDt ,
                        uUpd.wCName AS wUpdByName ,
                        ' ' AS wIsReceived ,
                        '' AS wFollowByName ,
                        wRemark ,
                        eac.wStatus ,
                        '' AS wMDContactCategory ,
                        '' AS wMDContactOptionName ,
                        ' ' AS wMDContactValue,
						N'' AS wAbsentRemarkDisplay  -- added on 20/10/2020
                FROM    dbo.eAgentContact AS eac
                        LEFT JOIN dbo.mLookUp AS cat ON cat.wCode = eac.wContactCategory
                                                        AND cat.wType = 'AG_CON_CAT'
                        LEFT JOIN dbo.mUsr AS uUpd ON eac.wUpdBy = uUpd.RowID
                WHERE   eac.wAgentCodeIn = @pAgentCodeIn;

	   -- “COMP” = [禮遇]
        INSERT  INTO #tmpRtnMeetup
                ( RowID ,
                  wType ,
                  wCategory ,
                  wSubCategory ,
                  wAgentType ,
                  wContactRemark ,
                  wOnSiteRemark ,
                  wUpdDt ,
                  wUpdByName ,
                  wIsReceived ,
                  wFollowByName ,
                  wRemark ,
                  wStatus ,
                  wMDContactCategory ,
                  wMDContactOptionName ,
                  wMDContactValue,
				  wAbsentRemarkDisplay -- added on 20/10/2020
                )
                SELECT  g.RowID ,
                        'COMP' AS wType ,
                        ISNULL(mc.wTitle, '') AS wCategory ,
                        ISNULL(msc.wTitle, '') AS wSubCategory ,
                        '' AS wAgentType ,
                        '' AS wContactRemark ,
                        '' AS wOnSiteRemark ,
                        g.wUpdDt ,
                        uUpd.wCName AS wUpdByName ,
                        g.wIsReceived ,
                        '' AS wFollowByName ,
                        g.wRemark ,
                        g.wStatus ,
                        '' AS wMDContactCategory ,
                        '' AS wMDContactOptionName ,
                        ' ' AS wMDContactValue,
						N'' AS wAbsentRemarkDisplay  -- added on 20/10/2020
                FROM    CRM.dbo.eGift g
                        LEFT JOIN CRM.dbo.mLookUp AS mc ON mc.wCode = g.wType
                                                           AND mc.wType = 'GIFT_TYPE'
                                                           AND mc.wLangCd = 'zh-TW'
                        LEFT JOIN CRM.dbo.mLookUp AS msc ON msc.wCode = g.wSubType
                                                            AND msc.wType = 'GIFT_SUB_TYPE'
                                                            AND msc.wLangCd = 'zh-TW'
                        LEFT JOIN dbo.mUsr uUpd ON uUpd.RowID = g.wUpdBy
                WHERE   g.wReqAgentCodeIn = @pAgentCodeIn;

	   -- “MD_CONTACT” = [MD接觸]
        WITH    cteAllRollTran
                  AS ( SELECT   RowID ,
                                wTranNo ,
                                wAgentCodeIn
                       FROM     arch.vwRollTran WITH ( NOLOCK )
                       UNION ALL
                       SELECT   RowID ,
                                wTranNo ,
                                wAgentCodeIn
                       FROM     dbo.eRollTran WITH ( NOLOCK )
                     )
            INSERT  INTO #tmpRtnMeetup
                    ( RowID ,
                      wType ,
                      wCategory ,
                      wSubCategory ,
                      wAgentType ,
                      wContactRemark ,
                      wOnSiteRemark ,
                      wUpdDt ,
                      wUpdByName ,
                      wIsReceived ,
                      wFollowByName ,
                      wRemark ,
                      wStatus ,
                      wMDContactCategory ,
                      wMDContactOptionName ,
                      wMDContactValue,
					  wAbsentRemarkDisplay  -- added on 20/10/2020
                    )
                    SELECT  rt.RowID ,
                            'MD_CONTACT' AS wType ,
                            '' AS wCategory ,
                            '' AS wSubCategory ,
                            mdcn.wAgentType ,
                            mdcn.wContactRemark ,
                            mdcn.wOnSiteRemark ,
                            mdcn.wUpdDt ,
                            uOnSite.wCName AS wUpdByName ,
                            ' ' AS wIsReceived ,
                            uFlw.wCName AS wFollowByName ,
                            '' AS wRemark ,
                            ' ' AS wStatus ,
                            mdcnd.wCategory AS wMDContactCategory ,
                            mo.wTitle AS wMDContactOptionName ,
                            mdcnd.wValue AS wMDContactValue,
							CASE WHEN mdcn.wAbsentRemark <> '' THEN
								mdcn.wAbsentRemark
							ELSE
								N''
							END AS wAbsentRemarkDisplay  -- added on 20/10/2020
                    FROM    cteAllRollTran AS rt
                            INNER JOIN dbo.eMDContactNotes AS mdcn ON rt.wTranNo = mdcn.wRollTranNo
                            LEFT JOIN dbo.mUsr AS uOnSite ON uOnSite.RowID = mdcn.wOnSiteContactBy
                            LEFT JOIN dbo.mUsr AS uFlw ON uFlw.RowID = mdcn.wFollowBy
                            LEFT JOIN dbo.eMDContactNotesDtl AS mdcnd ON mdcnd.wMDContactNotesRid = mdcn.RowID AND mdcnd.wCategory <> 'MD_IDENTITY'
                            LEFT JOIN dbo.mLookUp AS mo ON mo.wType = mdcnd.wCategory
                                                           AND mo.wCode = mdcnd.wOption
                    WHERE   rt.wAgentCodeIn = @pAgentCodeIn;

		 WITH    cteAllRollTran
                  AS ( SELECT   RowID ,
                                wTranNo ,
                                wAgentCodeIn
                       FROM     arch.vwRollTran WITH ( NOLOCK )
                       UNION ALL
                       SELECT   RowID ,
                                wTranNo ,
                                wAgentCodeIn
                       FROM     dbo.eRollTran WITH ( NOLOCK )
                     )
            INSERT  INTO #tmpRtnMeetup
                    ( RowID ,
                      wType ,
                      wCategory ,
                      wSubCategory ,
                      wAgentType ,
                      wContactRemark ,
                      wOnSiteRemark ,
                      wUpdDt ,
                      wUpdByName ,
                      wIsReceived ,
                      wFollowByName ,
                      wRemark ,
                      wStatus ,
                      wMDContactCategory ,
                      wMDContactOptionName ,
                      wMDContactValue,
					  wAbsentRemarkDisplay  -- added on 20/10/2020
                    )
                    SELECT  rt.RowID ,
                            'MD_CONTACT' AS wType ,
                            '' AS wCategory ,
                            '' AS wSubCategory ,
                            mdcn.wAgentType ,
                            mdcn.wContactRemark ,
                            mdcn.wOnSiteRemark ,
                            mdcn.wUpdDt ,
                            uOnSite.wCName AS wUpdByName ,
                            ' ' AS wIsReceived ,
                            uFlw.wCName AS wFollowByName ,
                            '' AS wRemark ,
                            ' ' AS wStatus ,
                            'MD_IDENTITY' AS wMDContactCategory ,
                            mo.wTitle AS wMDContactOptionName ,
                            mdcn.wAuthIdentity AS wMDContactValue,
							CASE WHEN mdcn.wAbsentRemark <> '' THEN
								mdcn.wAbsentRemark
							ELSE
								N''
							END AS wAbsentRemarkDisplay  -- added on 20/10/2020
                    FROM    cteAllRollTran AS rt
                            INNER JOIN dbo.eMDContactNotes AS mdcn ON rt.wTranNo = mdcn.wRollTranNo
                            LEFT JOIN dbo.mUsr AS uOnSite ON uOnSite.RowID = mdcn.wOnSiteContactBy
                            LEFT JOIN dbo.mUsr AS uFlw ON uFlw.RowID = mdcn.wFollowBy
                            LEFT JOIN dbo.mLookUp AS mo ON mo.wType = 'AUTH_IDENTITY'
                                                           AND mo.wCode = mdcn.wAuthIdentity
                    WHERE   rt.wAgentCodeIn = @pAgentCodeIn;

	   --  “MD_FLOOR” = [MD 駐場接觸], “MD_REP” = [MD原跟進接觸], 系統未做

        SELECT  *
        FROM    #tmpRtnMeetup;
	
        DROP TABLE #tmpRtnMeetup;	
    END;
GO
