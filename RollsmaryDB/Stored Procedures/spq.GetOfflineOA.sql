SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOfflineOA] @pRowID BIGINT
AS
    BEGIN
        SET NOCOUNT ON;
	
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        SELECT  oa.RowID ,
                oa.wOARefNo ,
                oa.wCompNo ,
                oa.wCageCodeIn ,
                oa.wTranType ,
                oa.wIOUType ,
                oa.wDate ,
                oa.wCurDateTime ,
                oa.wShift ,
                oa.wRefNo ,
                oa.wCurrCode ,
                oa.wAmount ,
                oa.wPenaltyRtnAmount ,
                oa.wReturnType ,
                oa.wPeriodCodeIn ,
                oa.wStatus ,
			 oa.wRollSource ,
                oa.wUpdBy ,
                oa.wUpdDt ,
			 oa.wBatchID ,
			 'N' AS RecordState
        FROM    dbo.eOfflineOA oa
        WHERE   oa.RowID = @pRowID;
	   
    END;
GO
