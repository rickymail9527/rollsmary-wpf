DECLARE @sContext_info VARBINARY(128);
SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));
SET CONTEXT_INFO @sContext_info;

WITH    cteData
          AS ( SELECT   maec.wAgentCodeIn,
                        ed.RowID,
                        ed.wRefRID
               FROM     RollsMary_Doc.dbo.eDocument AS ed
                        INNER JOIN RollsMary.dbo.mAgentExt AS maec ON ed.wRefRID = maec.wAgentCodeIn
               WHERE    ed.wRefTable = 'mAgent'
                        AND ed.wType = 'SIGNATURE'
                        AND ed.wCategory = 'AGENT'
                        AND ed.wStatus = 'A'
                        --AND ( wAccAppFormSignRID IS NULL
                        --      OR wAccAppFormSignRID = 0
                        --    )
             )
    SELECT *
	--UPDATE  RollsMary.dbo.mAgentExt
    --SET     wAccAppFormSignRID = Doc.RowID
    FROM    cteData AS Doc
            INNER JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn = Doc.wAgentCodeIn
    WHERE   ( wAccAppFormSignRID IS NULL
              OR wAccAppFormSignRID = 0
            );