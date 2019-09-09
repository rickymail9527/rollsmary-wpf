SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOfflineTranLst]
    (
      @pRowID BIGINT ,
      @pCompNo INT
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

        SET @pRowID = ISNULL(@pRowID, 0);
        SET @pCompNo = ISNULL(@pCompNo, 0);

    -- Insert statements for procedure here
        WITH    cteData
                  AS ( SELECT   eot.RowID ,
                                eot.wCompNo ,
                                eot.wCageCodeIn ,
                                eot.wCurDateTime ,
                                eot.wBatchID ,
                                eot.wType ,
                                eot.wStatus ,
                                eot.wGuid ,
						  eot.wIsCompletedTran ,
                                eotd.RowID AS wDtlRowID ,
                                eotd.wType AS wDtlType ,
                                eotd.wParams ,
						  eotd.wParamsUpdate ,
                                eotd.wSeq ,
                                eotd.wStatus AS wDtlStatus ,
                                eotd.wRemark
                       FROM     dbo.eOfflineTran eot
                                INNER JOIN dbo.eOfflineTranDtl eotd ON ( eotd.wTranRID = eot.RowID
                                                              AND eotd.wStatus = 'O'
                                                              )
                       WHERE    eot.wStatus = 'O'
                                AND eot.RowID > @pRowID
                                AND ( @pCompNo = 0
                                      OR eot.wCompNo = @pCompNo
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
            ORDER BY d.RowID ,
                    d.wSeq;
    END;
GO
