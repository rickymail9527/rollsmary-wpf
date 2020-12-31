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
*/
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentMeetUp]
	/*
		EXEC [apiGet].[SUNCRM_GetAgentMeetUp] '1000031235'
	*/
    @pAgentCodeIn VARCHAR(14)
AS
    BEGIN
        SET NOCOUNT ON;
	
        IF @@TRANCOUNT = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	
		--DECLARE	@tmpRtn TABLE (
		--	 RowID BIGINT,
		--	 wCategory VARCHAR(50),
		--	 wCrtDt DATETIME2,
		--	 wCrtByName NVARCHAR(100),
		--	 wUpdDt DATETIME2,
		--	 wUpdByName NVARCHAR(200),
		--	 wSubject NVARCHAR(1000),
		--	 wMeetUpStatus VARCHAR(30) ,
		--	 wStatus VARCHAR(10)
		--	);
		--SELECT
		--	*
		--FROM
		--	@tmpRtn;

		--RETURN;
	

        CREATE TABLE #tmpRtnMeetup
            (
              RowID BIGINT ,
              wCategory VARCHAR(50) , -- “MD_FLOOR” = [MD 駐場接觸], “MD_REP” = [MD原跟進接觸], “COLD_CALL” = [電話推銷], “COMP” = [禮遇]
              wCrtDt DATETIME2 ,
              wCrtByName NVARCHAR(100) ,
              wUpdDt DATETIME2 ,
              wUpdByName NVARCHAR(200) ,
              wSubject NVARCHAR(1000) ,
              wMeetUpStatus NVARCHAR(30) ,
              wStatus VARCHAR(10)
            );

	-- “COMP” = [禮遇]
        INSERT  INTO #tmpRtnMeetup
                ( RowID ,
                  wCategory ,
                  wCrtDt ,
                  wCrtByName ,
                  wUpdDt ,
                  wUpdByName ,
                  wSubject ,
                  wMeetUpStatus ,
                  wStatus
                )
                SELECT  g.RowID ,
                        'COMP' ,
                        g.wCrtDt ,
                        uCrt.wName ,
                        g.wUpdDt ,
                        uUpd.wCName ,
                        wMeetUpStatus = CASE WHEN g.wIsReceived = 'Y' THEN 'RECEIVED'
                                             ELSE 'READY'
                                        END ,
                        wSubject = d.wCName + N' - 送禮' ,
                        g.wStatus
                FROM    CRM.dbo.eGift g
                        LEFT JOIN dbo.mUsr uCrt ON g.wCrtBy = uCrt.RowID
                        LEFT JOIN dbo.mUsr uUpd ON g.wUpdBy = uUpd.RowID
                        LEFT JOIN RollsMary.dbo.mDepartment d ON g.wReqDeptCd = d.wCode AND d.wActive = 'A' AND d.wUserLineGrp = ''
                WHERE   g.wStatus = 'A'
                        AND g.wReqAgentCodeIn = @pAgentCodeIn;

		-- “COLD_CALL” = [電話推銷]
        INSERT  INTO #tmpRtnMeetup
                ( RowID ,
                  wCategory ,
                  wCrtDt ,
                  wCrtByName ,
                  wUpdDt ,
                  wUpdByName ,
                  wSubject ,
                  wMeetUpStatus ,
                  wStatus
                )
                SELECT  eac.RowID ,
                        'COLD_CALL' AS wType ,
                        eac.wCurDateTime AS wCrtDt ,
                        uCrt.wCName AS wCrtByName ,
                        eac.wUpdDt AS wLastUpDt ,
                        uUpd.wCName AS wUpdByName ,
                        ISNULL(md.wCName + ' - ' + meth.wTitle + ' - ' + cat.wTitle, '') AS wSubject ,
                        wMeetUpStatus = '' ,
                        'PENDING'
                FROM    dbo.eAgentContact AS eac
                        LEFT JOIN dbo.mUsr AS uCrt ON eac.wCrtBy = uCrt.RowID
                        LEFT JOIN dbo.mUsr AS uUpd ON eac.wUpdBy = uUpd.RowID
                        LEFT JOIN dbo.mDepartment AS md ON md.RowID = eac.wDeptRid
                        LEFT JOIN dbo.mLookUp AS meth ON meth.wCode = eac.wContactMethod
                                                         AND meth.wType = 'AG_CON_METH'
                        LEFT JOIN dbo.mLookUp AS cat ON cat.wCode = eac.wContactCategory
                                                        AND cat.wType = 'AG_CON_CAT'
                WHERE   eac.wAgentCodeIn = @pAgentCodeIn;

	--  “MD_FLOOR” = [MD 駐場接觸], “MD_REP” = [MD原跟進接觸], 系統未做


        SELECT  *
        FROM    #tmpRtnMeetup;
	
        DROP TABLE #tmpRtnMeetup;	
    END;
GO
