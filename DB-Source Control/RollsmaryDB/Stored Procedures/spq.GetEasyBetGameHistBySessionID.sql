SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	OP#15610 電投記錄管理修改PART2
	點數POPUP，顯示此場所有點數的浮動記錄

	Sample: EXEC [spq].[GetEasyBetGameHistBySessionID] 752718, 1, 20
*/
CREATE PROCEDURE [spq].[GetEasyBetGameHistBySessionID]
    @pSessionID BIGINT,
	@pPageNum INT = 1 ,
    @pPageSize INT = 999
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
        WITH    cteData
                  AS ( SELECT   ebgh.RowID ,
								ma.wAgentCodeIn,
								ma.wAgentCode_Display,
								ma.wCName AS wAgentCName,
								mcu.wTelbCustomerID,
								mcu.wCustCName AS wCustomerCName,
								ebgh.wTranDateTime,
                                ebgh.wCompNo ,
                                ebgh.wCageCodeIn ,
								mca.wCName AS wCageCName,
                                ebgh.wTranType ,
                                CASE WHEN ebgh.wTranType IN ('GRN','GRR','FOR') THEN ebgh.wTranType ELSE ebgh.wBetResult END AS wBetResult,
                                (wTranAmt + wNRefTranAmt) / 10000 AS wTranAmt, -- 點數
								(wBalAmt + wNRefBalAmt) / 10000 AS wBalAmt -- 結存
                       FROM     telb.eEasyBetGameHist ebgh
					   INNER JOIN dbo.eTelebetTran ett
							ON ett.wSessionID = ebgh.wSessionID
					   INNER JOIN dbo.mAgent ma
							ON ma.wAgentCodeIn = ett.wAgentCodeIn
					   INNER JOIN dbo.mCustomer mcu
						    ON mcu.RowID = ett.wCustomerRid
					   LEFT JOIN dbo.mCage mca
							ON mca.wCageCodeIn = ebgh.wCageCodeIn
                       WHERE    ebgh.wSessionID = @pSessionID
					   AND		ebgh.wTranType in ('BH','FOR','GRN','GRR')
					   AND		ebgh.wBetResult <> 'T'
                     ),
				cteCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     cteData
                     )
            SELECT  d.* ,
                    c.wRecordCount
            FROM    cteData d ,
                    cteCount c
            ORDER BY d.wTranDateTime
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
    END;
GO
