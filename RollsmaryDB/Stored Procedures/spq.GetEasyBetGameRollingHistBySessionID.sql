SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	OP#15610 電投記錄管理修改PART2
	轉碼數POPUP，顯示此場所有轉碼記錄(即輸錢記錄)

	Sample: EXEC [spq].[GetEasyBetGameRollingHistBySessionID] 752247, 1, 999
*/
CREATE PROCEDURE [spq].[GetEasyBetGameRollingHistBySessionID]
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
                                (wNRefTranAmt / 10000) * -1 AS wTranAmt -- 點數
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
					   AND		ebgh.wBetResult = 'L'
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
