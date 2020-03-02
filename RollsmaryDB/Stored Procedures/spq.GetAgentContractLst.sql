SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentContractLst]
    @pAgentCodeIn VARCHAR(14) ,
    @pStatus CHAR(1) ,
    @pLangCd VARCHAR(10) ,
    @pSizeType VARCHAR(1) = 'O',
    @pPageNum INT = 1 ,
    @pPageSize INT = 999
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;                

        WITH    cteData
                  AS ( SELECT   ac_t.RowID ,
                                ac_t.wDocumentRid ,
                                ac_t.wAgentCodeIn ,
                                ac_t.wContractType ,
                                doc.wCompNo ,
                                doc.wCageCodeIn ,
                                doc.wRefTable ,
                                doc.wRefRID ,
                                doc.wFileDataStreamID ,
                                doc.wFileData ,
                                doc.wDocName ,
                                doc.wDocExt ,
                                doc.wType ,
                                doc.wCategory ,
                                doc.wDesc ,
						  doc.wGuid,
						  doc.wSizeType,
                                ac_t.wAccompaniedBy ,
                                CASE WHEN @pLangCd = 'en-gb' THEN u_a.wName
                                     ELSE u_a.wCName
                                END AS wAccompaniedName ,
                                ac_t.wCompleteDt ,
                                ac_t.wStatus ,
                                ac_t.wCrtBy ,
                                CASE WHEN @pLangCd = 'en-gb' THEN u_c.wName
                                     ELSE u_c.wCName
                                END AS wCrtName ,
                                ac_t.wCrtDt ,
                                ac_t.wUpdBy ,
                                CASE WHEN @pLangCd = 'en-gb' THEN u_u.wName
                                     ELSE u_u.wCName
                                END AS wUpdName ,
                                ac_t.wUpdDt ,
                                'N' AS RecordState
                       FROM     dbo.mAgentContract ac_t
                                INNER JOIN RollsMary_Doc.dbo.eDocument doc ON doc.RowID = ac_t.wDocumentRid
                                LEFT JOIN mUsr u_c ON doc.wUpdBy = u_c.RowID
                                LEFT JOIN mUsr u_u ON doc.wUpdBy = u_u.RowID
                                LEFT JOIN mUsr u_a ON ac_t.wAccompaniedBy = u_a.RowID
                       WHERE    ac_t.wAgentCodeIn = @pAgentCodeIn
                                AND ( @pStatus = ' '
                                      OR ac_t.wStatus = @pStatus
                                    )
                                AND doc.wRefRID = @pAgentCodeIn
                                AND doc.wCategory = 'AGENT'
                                -- AND doc.wStatus = 'A' -- 中止的也要顯示
                                AND doc.wType NOT IN ( 'CC_DOC', 'ASSET',
                                                       'CONTRACT', 'RECORD' )
						  AND (doc.wSizeType = ISNULL(@pSizeType, 'O') OR ISNULL(doc.wGuid,'') = '')
                     ),
                cteCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     cteData
                     )
            SELECT  d.* ,
                    c.wRecordCount
            FROM    cteData d ,
                    cteCount c
            ORDER BY d.wUpdDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
    END;
GO
