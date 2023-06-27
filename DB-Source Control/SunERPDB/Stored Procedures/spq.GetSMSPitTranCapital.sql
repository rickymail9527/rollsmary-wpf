SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSPitTranCapital]
(
    @pPitTranRID AS BIGINT,
    @pUUID AS       VARCHAR(30)
)
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteData AS
    (
        SELECT ptc.SeqNo,
               ptc.RecType,
			   ptc.LeaveAction											  AS LeaveActionCode,
               ISNULL(lui.Title, '')                                      AS LeaveAction,
               SUM(ptc.Amt)                                               AS Amt,
			   ptc.AmtType												  AS DisplayTypeCode,
               IIF(ptc.RecType = 'CAPITAL', pctm.Title, IIF(lui2.RecCode = 'NIL', '', lui2.Title)) AS DisplayType,
               'NEW'                                                      AS RecCat,
			   ptc.CrtTimestamp
        FROM dbo.PitTranCapital             AS ptc
        LEFT JOIN dbo.LookUpItem AS pctm
            ON pctm.RecCode = ptc.AmtType
               AND pctm.RecType = 'SMS_PIT_CAPITAL_TYPE'
        LEFT JOIN dbo.LookUpItem            AS lui
            ON lui.RecCode = ptc.LeaveAction
               AND lui.RecType = 'SMS_PIT_LEAVE_ACTION'
        LEFT JOIN dbo.LookUpItem            AS lui2
            ON lui2.RecCode = ptc.AmtType
               AND lui2.RecType = 'SMS_PIT_LEAVE_TYPE'
        WHERE ptc.PitTranRID = @pPitTranRID
              AND
              (
                  ptc.UUID = @pUUID
                  OR
                  (
                      ptc.UUID < @pUUID
                      AND ptc.RecStatus = 'A'
                  )
                  OR
                  (
                      ptc.VoidUUID > @pUUID
					  AND ptc.UUID < @pUUID
                      AND ptc.RecStatus = 'T'
                  )
              )
              AND
              (
                  ptc.RecType = 'CAPITAL'
                  AND ptc.IsAddCapital = 'Y'
                  OR ptc.RecType = 'LEAVE'
              )
        GROUP BY ISNULL(lui.Title, ''),
                 IIF(ptc.RecType = 'CAPITAL', pctm.Title, IIF(lui2.RecCode = 'NIL', '', lui2.Title)),
                 ptc.SeqNo,
                 ptc.RecType,
                 ptc.LeaveAction,
                 ptc.AmtType,
                 ptc.CrtTimestamp
        UNION ALL
        SELECT ptc.SeqNo,
               ptc.RecType,
			   ptc.LeaveAction											  AS LeaveActionCode,
               ISNULL(lui.Title, '')                                      AS LeaveAction,
               SUM(ptc.Amt)                                               AS Amt,
			   ptc.AmtType												  AS DisplayTypeCode,
               IIF(ptc.RecType = 'CAPITAL', pctm.Title, IIF(lui2.RecCode = 'NIL', '', lui2.Title)) AS DisplayType,
               'OLD'                                                      AS RecCat,
			   ptc.CrtTimestamp
        FROM dbo.PitTranCapital             AS ptc
        LEFT JOIN dbo.LookUpItem AS pctm
            ON pctm.RecCode = ptc.AmtType
               AND pctm.RecType = 'SMS_PIT_CAPITAL_TYPE'
        LEFT JOIN dbo.LookUpItem            AS lui
            ON lui.RecCode = ptc.LeaveAction
               AND lui.RecType = 'SMS_PIT_LEAVE_ACTION'
        LEFT JOIN dbo.LookUpItem            AS lui2
            ON lui2.RecCode = ptc.AmtType
               AND lui2.RecType = 'SMS_PIT_LEAVE_TYPE'
        WHERE ptc.PitTranRID = @pPitTranRID
              AND
              (
                  (
                      ptc.UUID < @pUUID
                      AND ptc.RecStatus = 'A'
                  )
                  OR
                  (
                      ptc.VoidUUID >= @pUUID
                      AND ptc.UUID < @pUUID
                      AND ptc.RecStatus = 'T'
                  )
              )
              AND
              (
                  ptc.RecType = 'CAPITAL'
                  AND ptc.IsAddCapital = 'Y'
                  OR ptc.RecType = 'LEAVE'
              )
        GROUP BY ISNULL(lui.Title, ''),
                 IIF(ptc.RecType = 'CAPITAL', pctm.Title, IIF(lui2.RecCode = 'NIL', '', lui2.Title)),
                 ptc.SeqNo,
                 ptc.RecType,
                 ptc.LeaveAction,
                 ptc.AmtType,
                 ptc.CrtTimestamp
    )
    SELECT d.SeqNo,
           d.RecType,
		   d.LeaveActionCode,
           d.LeaveAction,
           CAST(d.Amt / 10000 AS NUMERIC(18, 4)) AS Amt,
		   d.DisplayTypeCode,
           d.DisplayType,
           d.RecCat
    FROM cteData AS d
    ORDER BY d.RecCat,
             d.RecType,
			 d.CrtTimestamp,
             d.SeqNo;
END;







GO
