SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[UO_GetFreezePenaltySummary]
    (
      /*	
		4.6 凍結罰息明細  WebAPI.UO
		exec ApiGet.UO_GetFreezePenaltySummary '1000044632', 'HKD', 'A'
	*/@pAgentCodeIn VARCHAR(14) ,
      @pCurrCode VARCHAR(3) = '' ,
      @pShowType VARCHAR(1) = ''		-- 'A'= All, 'P'=Personal, 'S'=Sub-Agent
    )
AS
    BEGIN
        SET NOCOUNT ON;

	--dbml
	
 --       DECLARE @sRtnLst AS TABLE
 --           (
 --             wAgentCode NVARCHAR(40) ,
 --             wAgentCodeIn VARCHAR(14) ,
 --             wCName NVARCHAR(60) ,
 --             wIOUAgentCode NVARCHAR(40) ,
 --             wIOUAgentCodeIn VARCHAR(14) ,
 --             wIOUCName NVARCHAR(60) ,
 --             wRefNo VARCHAR(30) ,
	--		  wCurrCode_TT VARCHAR(50),
 --             wCurrCode VARCHAR(3) ,
 --             wNetFreezeAmt NUMERIC(18, 4) ,
 --             wNetFreezePenaltyAmt NUMERIC(18, 4)
 --           );
	--select * from  @sRtnLst
	--RETURN;
	
	



        WITH    cteFreezePenaltyAmt
                  AS ( SELECT   ectfd.wAgentCodeIn ,
                                ectfd.wIOUAgentCodeIn ,
                                ectfd.wIOURefNo AS wRefNo ,
                                ectfd.wCurrCode ,
                                SUM(ISNULL(ectfd.wFreezeAmt, 0)
                                    - ISNULL(ectfd.wSettleAmt, 0)) AS wNetFreezeAmt
                       FROM     dbo.eCapitalTranFreezeDtl AS ectfd
                       WHERE    ( ( @pShowType = 'P'
                                    AND ectfd.wAgentCodeIn = @pAgentCodeIn
                                    AND ectfd.wIOUAgentCodeIn = @pAgentCodeIn
                                  )
                                  OR ( @pShowType = 'S'
                                       AND ectfd.wAgentCodeIn = @pAgentCodeIn
                                       AND ectfd.wIOUAgentCodeIn != @pAgentCodeIn
                                     )
                                  OR ( @pShowType = 'A'
                                       AND ectfd.wAgentCodeIn = @pAgentCodeIn
                                     )
                                )
                                AND ( @pCurrCode = ''
                                      OR ectfd.wCurrCode = @pCurrCode
                                    )
                       GROUP BY ectfd.wIOUAgentCodeIn ,
                                ectfd.wAgentCodeIn ,
                                ectfd.wIOURefNo ,
                                ectfd.wCurrCode
                     ),
                cteFreezePenaltyInterestAmt
                  AS ( SELECT   eipadt.wAgentCodeIn ,
                                eip.wRefNo ,
                                eipadt.wCurrCode ,
                                SUM(ISNULL(eipadt.wAmount, 0)
                                    - ISNULL(eipadt.wTotSettleAmt, 0)) AS wNetFreezePenaltyAmt
                       FROM     dbo.eIOUPenaltyAgentDtlTran AS eipadt
                                LEFT JOIN dbo.eIOUPenalty AS eip ON eip.RowID = eipadt.wPenaltyRID
                       WHERE    eip.wStatus = 'O'
                                AND eip.wActionType != 'ADJ'
                                AND eipadt.wAgentCodeIn = @pAgentCodeIn
                                AND ( @pCurrCode = ''
                                      OR eipadt.wCurrCode = @pCurrCode
                                    )
                       GROUP BY eipadt.wAgentCodeIn ,
                                eip.wRefNo ,
                                eipadt.wCurrCode
                     )
            SELECT  ma.wAgentCode AS wIOUAgentCode ,
                    ma.wAgentCodeIn AS wIOUAgentCodeIn ,
                    ma.wCName AS wIOUCName ,
                    ma2.wAgentCode ,
                    ma2.wAgentCodeIn ,
                    ma2.wCName ,
                    cfpa.wRefNo ,
					'TT_CURRENCY' as wCurrCode_TT,
                    cfpa.wCurrCode ,
                    ISNULL(cfpa.wNetFreezeAmt, 0) AS wNetFreezeAmt ,
                    ISNULL(cfpia.wNetFreezePenaltyAmt, 0) AS wNetFreezePenaltyAmt
            FROM    cteFreezePenaltyAmt cfpa
                    LEFT JOIN cteFreezePenaltyInterestAmt cfpia ON cfpia.wAgentCodeIn = cfpa.wAgentCodeIn
                                                              AND cfpia.wCurrCode = cfpa.wCurrCode
                                                              AND cfpia.wRefNo = cfpa.wRefNo
                    LEFT JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = cfpa.wIOUAgentCodeIn
                    LEFT JOIN dbo.mAgent AS ma2 ON ma2.wAgentCodeIn = cfpa.wAgentCodeIn
            WHERE   cfpia.wNetFreezePenaltyAmt != 0;
                    
	



    END;





GO
