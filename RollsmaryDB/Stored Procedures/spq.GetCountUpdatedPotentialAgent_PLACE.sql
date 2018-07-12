SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedPotentialAgent_PLACE] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON

    --SELECT Count(*) AS wCount,
    --	rt.wCompNo,
    --	MAX(u.wCName) AS wUpdByName
    --FROM eRollTran rt
    --LEFT JOIN mCompany c
    --	ON c.wCompNo = rt.wCompNo
    --LEFT JOIN mUsr u
    --	ON rt.wUpdBy = u.RowID
    --WHERE rt.wStatus = 'O'
    --	AND rt.wIsPotentialAgent = 'Y'
    --	AND ISNULL(rt.wShowType, '') IN ('', 'BX')
    --	AND isnull(wPotentialFollowUpBy, 0) = 0
    --	AND rt.wUpdDt > @pLatestUpdateTime
    --GROUP BY rt.wCompNo
    ;
    WITH cteAllRollTran
    AS (SELECT RowID
        FROM arch.vwRollTran WITH (NOLOCK)
        UNION ALL
        SELECT RowID
        FROM dbo.eRollTran WITH (NOLOCK)),
         cteAllPlaceNotifyTran
    AS (SELECT epnt.wCompNo,
               epnt.wRollTranRID,
               epnt.wCreateBy,
               epnt.wConfirmBy,
               epnt.wUpdDt
        FROM dbo.ePlaceNotifyTran AS epnt WITH (NOLOCK)
        UNION ALL
        SELECT vpnt.wCompNo,
               vpnt.wRollTranRID,
               vpnt.wCreateBy,
               vpnt.wConfirmBy,
               vpnt.wUpdDt
        FROM arch.vwPlaceNotifyTran AS vpnt WITH (NOLOCK))
    SELECT COUNT(*) AS wCount,
           MAX(epnt.wUpdDt) AS wUpdDt,
           epnt.wCompNo,
           MAX(u.wCName) AS wUpdByName
    FROM cteAllPlaceNotifyTran epnt
        LEFT JOIN cteAllRollTran rt WITH (NOLOCK)
            ON epnt.wRollTranRID = rt.RowID
        LEFT JOIN dbo.mCompany c WITH (NOLOCK)
            ON c.wCompNo = epnt.wCompNo
        LEFT JOIN dbo.mUsr u WITH (NOLOCK)
            ON epnt.wCreateBy = u.RowID
    WHERE
        --epnt.wCreateDt > @pLatestUpdateTime
        ----AND rt.wStatus = 'O'
        ----AND ISNULL(rt.wShowType, '') IN ('', 'BX')
        --AND 
        ISNULL(epnt.wConfirmBy, '') = ''
    GROUP BY epnt.wCompNo
    ORDER BY MAX(epnt.wUpdDt) DESC;
END;
GO
