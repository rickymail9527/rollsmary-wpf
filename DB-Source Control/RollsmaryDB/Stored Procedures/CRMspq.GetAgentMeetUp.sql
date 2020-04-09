SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/* Terry Info @ 2017-05-31 AM
“MD_FLOOR” = [MD 駐場接觸]
“MD_REP” = [MD原跟進接觸]
呢個是 : Feature #7293 現場客戶接觸記錄系統

“COLD_CALL” = [電話推銷]
呢個是 : rollsmary 而家有的,  戶口 > 代理聯絡管理

“COMP” = [禮遇]
RollsCRM 的 : 送禮/特批
*/
CREATE PROCEDURE [CRMspq].[GetAgentMeetUp]
	/*
		-- 電話推銷
		EXEC [CRMspq].[GetAgentMeetUp] '1000010180','','201701','macau',''

		-- 禮遇
		EXEC [CRMspq].[GetAgentMeetUp] '1000010180','','201705','macau',''
	*/
    @pAgentCodeIn VARCHAR(14) ,
    @pType VARCHAR(10) ,
    @pYearMth VARCHAR(6) ,
    @pLocation VARCHAR(20) ,
    @pCompNo INT
AS
    BEGIN
        SET NOCOUNT ON;
	
        IF @@TRANCOUNT = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	
	--Declare @tmpRtn TABLE  (
	--  RowID			BIGINT,
	--  wType			VARCHAR(50),
	--  wTypeDesc		NVARCHAR(100),
	--	wComment		NVARCHAR(MAX), 
	--	wCrtDt			DATETIME2,
	--	wCrtByName		NVARCHAR(100),
	--	wSubject		NVARCHAR(1000)	
	--)
	--Select * from @tmpRtn

	--return
	

        CREATE TABLE #tmpRtnMeetup
            (
              RowID BIGINT ,
              wType VARCHAR(50) , -- “MD_FLOOR” = [MD 駐場接觸], “MD_REP” = [MD原跟進接觸], “COLD_CALL” = [電話推銷], “COMP” = [禮遇]
              wTypeDesc NVARCHAR(100) ,
              wComment NVARCHAR(MAX) ,
              wCrtDt DATETIME2 ,
              wCrtByName NVARCHAR(100) ,
              wSubject NVARCHAR(1000)
            );

	-- “COMP” = [禮遇]
        INSERT  INTO #tmpRtnMeetup
                ( RowID ,
                  wType ,
                  wTypeDesc ,
                  wComment ,
                  wCrtDt ,
                  wCrtByName ,
                  wSubject
                )
                SELECT  g.RowID ,
                        'COMP' ,
                        N'禮遇' ,
                        g.wRemark ,
                        g.wCrtDt ,
                        uCrt.wName ,
                        wSubject = d.wCName + N' - 送禮'
                FROM    CRM.dbo.eGift g
                        INNER JOIN mCompany mc ON mc.wCompNo = g.wCompNo
                                                  AND mc.wStatus = 'A'
                        LEFT JOIN dbo.mUsr uCrt ON g.wCrtBy = uCrt.RowID
                        LEFT JOIN dbo.mUsr uUpd ON g.wUpdBy = uUpd.RowID
                        LEFT JOIN dbo.mDepartment d ON d.wCode = g.wReqDeptCd
                                                       AND d.wActive = 'A'
                WHERE   g.wStatus = 'A'
                        AND g.wReqAgentCodeIn = @pAgentCodeIn
                        AND ( @pLocation = ''
                              OR @pLocation = mc.wLocation
                            )
                        AND ( @pCompNo = ''
                              OR @pCompNo = g.wCompNo
                            )
                        AND CONVERT(NVARCHAR(6), g.wCrtDt, 112) = @pYearMth;		

	-- “COLD_CALL” = [電話推銷]
        INSERT  INTO #tmpRtnMeetup
                ( RowID ,
                  wType ,
                  wTypeDesc ,
                  wComment ,
                  wCrtDt ,
                  wCrtByName ,
                  wSubject
                )
                SELECT  eac.RowID ,
                        'COLD_CALL' AS wType ,
                        N'電話推銷' AS wTypeDesc ,
                        eac.wRemark ,
                        eac.wCurDateTime ,
                        uCrt.wCName ,
                        ISNULL(md.wCName + ' - ' + meth.wTitle + ' - ' + cat.wTitle, '') AS wSubject
                FROM    dbo.eAgentContact AS eac
                        LEFT JOIN dbo.mUsr AS uCrt ON eac.wCrtBy = uCrt.RowID
                        LEFT JOIN dbo.mDepartment AS md ON md.RowID = eac.wDeptRid
                        LEFT JOIN dbo.mLookUp AS meth ON meth.wCode = eac.wContactMethod
                                                         AND meth.wType = 'AG_CON_METH'
                        LEFT JOIN dbo.mLookUp AS cat ON cat.wCode = eac.wContactCategory
                                                        AND cat.wType = 'AG_CON_CAT'
                WHERE   eac.wAgentCodeIn = @pAgentCodeIn
                        AND CONVERT(NVARCHAR(6), eac.wCurDateTime, 112) = @pYearMth
                        AND eac.wContactMethod = 'PHONE'
                ORDER BY eac.wUpdDt;

	--  “MD_FLOOR” = [MD 駐場接觸], “MD_REP” = [MD原跟進接觸], 系統未做


        SELECT  *
        FROM    #tmpRtnMeetup AS trmd
        WHERE   ( @pType = ''
                  OR wType = @pType
                )
        ORDER BY wCrtDt;

        DROP TABLE #tmpRtnMeetup;	
    END;
GO
