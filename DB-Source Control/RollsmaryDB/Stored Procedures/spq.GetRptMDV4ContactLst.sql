SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4ContactLst]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN;
    SET NOCOUNT ON;

    WITH cteVIPService AS
    (
        SELECT ROW_NUMBER() OVER (PARTITION BY evs.RowID ORDER BY evsd.wUpdDt DESC) AS RN,
               evs.RowID,
               evs.wRecordDatetime AS wContactDt,
               cat.wTitle + ' - ' + scat.wTitle AS wSubject,
               evsd.wStatus
        FROM dbo.eVIPService AS evs
        INNER JOIN dbo.eVIPServiceDtl AS evsd
            ON evsd.wVIPServiceRid = evs.RowID
        LEFT JOIN dbo.mLookUp AS cat
            ON cat.wType = 'Serv_Catgy'
               AND cat.wCode = evs.wServiceCategory
        LEFT JOIN dbo.mLookUp AS scat
            ON scat.wType = 'Serv_SubCatgy'
               AND scat.wCode = evs.wServiceSubCategory
        WHERE evs.wAgentCodeIn = @pAgentCodeIn
    ),
         cteData AS
    (
        SELECT ect.wDateFrom AS wContactDt,
               ect.wContactTypeName AS wSubject,
               ISNULL(STUFF(
                      (
                          SELECT N'，' + mu.wCName
                          FROM CRM.dbo.eContactTranUsr AS ectu
                          INNER JOIN dbo.mUsr AS mu
                              ON mu.RowID = ectu.wUsrRid
                          WHERE ectu.wContactTranRid = ect.RowID
                                AND ectu.wStatus = 'A'
                          ORDER BY mu.wCName
                          FOR XML PATH('')
                      ),
                      1,
                      1,
                      ''
                           ),
                      ''
                     ) AS wFollowBy,
               IIF(ect.wDeptCd = 'DEVELOP', 'MD', 'VIP') AS wType
        FROM CRM.dbo.eContactTran AS ect
        INNER JOIN CRM.dbo.eContactTranParticipant AS ectp
            ON ectp.wContactTranRid = ect.RowID
        WHERE ect.wDeptCd IN ( 'DEVELOP', 'HOUSEKEEPER' )
              AND ect.wContactStatus IN ( N'FAIL', N'FINISHED', N'INPROGRESS', N'PENDING' )
              AND ect.wStatus = 'A'
              AND ectp.wStatus = 'A'
              AND ectp.wAgentCodeIn = @pAgentCodeIn
        UNION ALL
        SELECT cvs.wContactDt,
               cvs.wSubject,
               ISNULL(STUFF(
                      (
                          SELECT N'，' + mu.wCName
                          FROM dbo.eVIPServiceStaff AS evss
                          INNER JOIN dbo.mUsr AS mu
                              ON mu.RowID = evss.wUsrRID
                          WHERE evss.wTableName = 'eVIPService'
                                AND evss.wTableRid = cvs.RowID
                          FOR XML PATH('')
                      ),
                      1,
                      1,
                      ''
                           ),
                      ''
                     ) AS wFollowBy,
               'VIP' AS wType
        FROM cteVIPService AS cvs
        WHERE cvs.RN = 1
              AND cvs.wStatus <> 'D'
    ),
         cteTopTen AS
    (
        SELECT ROW_NUMBER() OVER (PARTITION BY d.wType ORDER BY d.wContactDt DESC) AS RN,
               *
        FROM cteData AS d
    )
    SELECT ctt.wContactDt,
           ctt.wSubject,
           ctt.wFollowBy,
           ctt.wType
    FROM cteTopTen AS ctt
    WHERE ctt.RN <= 10;
END;

GO
