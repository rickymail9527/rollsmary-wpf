SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPreferenceOptionsLst]
    @pStatus CHAR(1) ,
    @pPreferenceCd VARCHAR(50) ,
    @pLangCd VARCHAR(10) ,
    @pPageNum INT = 1 ,
    @pPageSize INT = 999
AS
    BEGIN
        SET NOCOUNT ON;	  	
		
		DECLARE
		@sStatus CHAR(1) = @pStatus,
		@sPreferenceCd VARCHAR(50) = @pPreferenceCd ,
		@sLangCd VARCHAR(10) = @pLangCd,
		@sPageNum INT = @pPageNum ,
		@sPageSize INT = @pPageSize
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

        SET @sLangCd = UPPER(ISNULL(@sLangCd, ''));
	
        WITH    cteData
                  AS ( SELECT   po_t.RowID ,
                                po_t.wPreferenceCd ,
                                po_t.wParentCd ,
                                po_t.wIsTextInput ,
                                po_t.wAcceptMultiple ,
                                po_t.wIsOthers ,
                                po_t.wIsNegative ,
                                po_t.wEName AS wPreferenceEName ,
                                po_t.wCName AS wPreferenceCName ,
                                po_t.wSeqNo ,
                                po_t.wStatus ,
                                po_t.wCrtDt ,
                                po_t.wCrtBy ,
                                po_t.wUpdDt ,
                                po_t.wUpdBy ,
                                'N' AS RecordState
                       FROM     dbo.mPreferenceOptions po_t
                       WHERE    ( @sPreferenceCd = ''
                                  OR po_t.wPreferenceCd = @sPreferenceCd
                                  OR po_t.wParentCd = @sPreferenceCd
                                )
                                AND ( @sStatus = ' '
                                      OR po_t.wStatus = @sStatus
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
            ORDER BY d.wPreferenceCd ,
                    d.wSeqNo DESC
                    OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS
	FETCH NEXT @sPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
    END;

GO
