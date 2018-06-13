SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPreferenceOptions] @pRowID BIGINT
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
        SELECT  po_t.RowID ,
                po_t.wPreferenceCd ,
                po_t.wParentCd ,
                po_t.wIsTextInput ,
                po_t.wAcceptMultiple ,
                po_t.wIsOthers ,
                po_t.wIsNegative ,
                po_t.wCName ,
                po_t.wEName ,
                po_t.wSeqNo ,
                po_t.wStatus ,
                po_t.wCrtDt ,
                po_t.wCrtBy ,
                po_t.wUpdDt ,
                po_t.wUpdBy ,
                'N' AS RecordState
        FROM    dbo.mPreferenceOptions po_t
        WHERE   @pRowID = po_t.RowID;                                                 
    END;
GO
