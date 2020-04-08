SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
    下數禮遇功能
*/
CREATE PROCEDURE [test].[GetSuggestCompAmount]
    (
      @pAgentCodeIn VARCHAR(14) ,
      @pYearMth VARCHAR(6) ,
      @pCompAmount NUMERIC(18, 4) OUTPUT
    )
AS
    BEGIN

        CREATE TABLE #sCommRate
            (
              [wCompNo] INT ,
              [wCageCodeIn] VARCHAR(14) ,
              [wRollTypeCode] VARCHAR(10) ,
              [wPlayType] VARCHAR(5) ,
              [wChipCode] VARCHAR(10) ,
              [wCurrCode] VARCHAR(3) ,
              [wAgentCodeIn] VARCHAR(14) ,
              [wLvlAgentCodeIn] VARCHAR(14) ,
              [wCommRate] DECIMAL(18, 6) ,
              [wDrinkRate] DECIMAL(18, 6)
            );

        INSERT  INTO #sCommRate
                EXEC [spq].[GetCommRate_Settlement] 0, '', @pYearMth, @pAgentCodeIn, @pAgentCodeIn, '', 'N';

        WITH    cteCurrCodeLst
                  AS ( SELECT   *
                       FROM     dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla
                     ),
                cteAgentFilterData
                  AS ( SELECT   ma.wAgentCodeIn
                       FROM     dbo.mAgent AS ma
                       WHERE    ma.wAgentCodeIn = @pAgentCodeIn
                     ),
                cteAllRollTran
                  AS ( SELECT   RowID ,
                                wAgentCodeIn ,
                                wTranNo ,
                                wInDateTime ,
                                wOutDateTime ,
                                wStatus ,
                                wShowType ,
                                wCardCode
                       FROM     arch.vwRollTran WITH ( NOLOCK )
                       UNION ALL
                       SELECT   RowID ,
                                wAgentCodeIn ,
                                wTranNo ,
                                wInDateTime ,
                                wOutDateTime ,
                                wStatus ,
                                wShowType ,
                                wCardCode
                       FROM     dbo.eRollTran WITH ( NOLOCK )
                     ),
                cteAllRollTranDtl
                  AS ( SELECT   RowID ,
                                wAgentCodeIn ,
                                wTranNo ,
                                wCompNo ,
                                wCageCodeIn ,
                                wSettleInstantTranNo ,
                                wRolling ,
                                wCurrCode ,
                                wFxRate ,
                                wYear ,
                                wMonth ,
                                wSetType ,
                                wTelbSessionID
                       FROM     arch.vwRollTranDtl WITH ( NOLOCK )
                       UNION ALL
                       SELECT   RowID ,
                                wAgentCodeIn ,
                                wTranNo ,
                                wCompNo ,
                                wCageCodeIn ,
                                wSettleInstantTranNo ,
                                wRolling ,
                                wCurrCode ,
                                wFxRate ,
                                wYear ,
                                wMonth ,
                                wSetType ,
                                wTelbSessionID
                       FROM     dbo.eRollTranDtl WITH ( NOLOCK )
                     ),
                cteRollFilterData
                  AS ( SELECT   ert.wTranNo ,
                                ert.wAgentCodeIn
                       FROM     cteAllRollTranDtl AS ertd
                                INNER JOIN cteAgentFilterData ON cteAgentFilterData.wAgentCodeIn = ertd.wAgentCodeIn
                                INNER JOIN cteAllRollTran AS ert ON ert.wTranNo = ertd.wTranNo
                                INNER JOIN dbo.eRollTranDtlRatio AS ertdr ON ertdr.wReferRID = ertd.RowID
                                INNER JOIN cteCurrCodeLst ON cteCurrCodeLst.wCurrCode = ertd.wCurrCode
                       WHERE    ert.wStatus = 'C'
                                AND ISNULL(ert.wShowType, '') IN ( '', 'BX', 'E' )
                                AND ertdr.wRollTypeCode = 'C'
                                AND ertd.wSetType = 'KEY'
                                AND DATEDIFF(MINUTE, ert.wInDateTime, ert.wOutDateTime) >= 180
                                AND ertd.wYear + ertd.wMonth = @pYearMth
                       GROUP BY ert.wTranNo ,
                                ert.wAgentCodeIn
                       HAVING   SUM(ISNULL(ertdr.wRollRatio, 0) * ISNULL(cteCurrCodeLst.wFxRate, ertd.wFxRate)) >= 300000
                     ),
                cteRollingAComm
                  AS ( SELECT   ISNULL(SUM(ISNULL(ertdr.wRollRatio, 0) * ISNULL(cteCurrCodeLst.wFxRate, 0) * ISNULL(scr.wCommRate, 0)), 0) AS wCashComm
                       FROM     cteAllRollTranDtl AS ertd
                                INNER JOIN cteRollFilterData AS ert ON ert.wTranNo = ertd.wTranNo
                                INNER JOIN dbo.eRollTranDtlRatio AS ertdr ON ertdr.wReferRID = ertd.RowID
                                INNER JOIN cteCurrCodeLst ON cteCurrCodeLst.wCurrCode = ertd.wCurrCode
                                LEFT JOIN #sCommRate AS scr ON scr.wCompNo = ertd.wCompNo
                                                               AND scr.wCageCodeIn = ertd.wCageCodeIn
                                                               AND scr.wAgentCodeIn = ertd.wAgentCodeIn
                       WHERE    
                                ISNULL(ertd.wSettleInstantTranNo, '') = ''
		  
                                AND scr.wRollTypeCode = 'C'
                     ),
                cteInstantComm
                  AS ( SELECT   ISNULL(SUM(ISNULL(ertdr.wRollRatio, 0) * ISNULL(estids.wCommRate, 0) * ISNULL(estids.wFxRate, cteCurrCodeLst.wFxRate)), 0) AS wInstantComm
                       FROM     [dbo].[eSettleTranInstantDtlSum] AS [estids]
                                INNER JOIN cteAllRollTranDtl AS ertd ON ertd.wSettleInstantTranNo = estids.wSettleTranNo
                                                                        AND estids.wSettleCompNo = ertd.wCompNo
                                                                        AND ( estids.wSettleCageCodeIn = ertd.wCageCodeIn
                                                                              OR ( ISNULL(estids.wSettleCageCodeIn, '') = '' )
                                                                            )
                                                                        AND ertd.wCurrCode = estids.wCurrCode
                                                                        AND ISNULL(ertd.wTelbSessionID, '') = ISNULL(CAST(estids.wTelbSessionID AS VARCHAR(35)), '')
                                INNER JOIN cteAgentFilterData ON cteAgentFilterData.wAgentCodeIn = ertd.wAgentCodeIn
                                INNER JOIN cteRollFilterData ON cteRollFilterData.wTranNo = ertd.wTranNo
                                INNER JOIN dbo.eRollTranDtlRatio AS ertdr ON ertdr.wReferRID = ertd.RowID
                                                                             AND ertdr.wRollTypeCode = 'C'
                                INNER JOIN cteAllRollTran AS ert ON ert.wTranNo = ertd.wTranNo
                                                                    AND ert.wCardCode = estids.wCardCode
                                INNER JOIN cteCurrCodeLst ON cteCurrCodeLst.wCurrCode = estids.wCurrCode
                       WHERE    estids.wShowType IN ( 'A', 'BX', 'E' )
                                AND estids.wTranType = 'D'
                                AND estids.wRollType = 'C'
                                AND estids.wRolling > 0
                                AND estids.wCommRate > 0
                                AND ertd.wRolling > 0
                                AND ertdr.wRollRatio > 0
		    
                                AND ertd.wYear + ertd.wMonth = @pYearMth    
                     ),
                cteCashCaptialRatio
                  AS ( SELECT   SUM(ISNULL(ertd.wRolling, 0) * cteCurrCodeLst.wFxRate) AS wCapital ,
                                SUM(ISNULL(ertdr.wRollRatio, 0) * cteCurrCodeLst.wFxRate) AS wCashRoll ,
                                CASE WHEN SUM(ertd.wRolling * cteCurrCodeLst.wFxRate) <> 0 THEN ( SUM(ertdr.wRollRatio * cteCurrCodeLst.wFxRate) / SUM(ertd.wRolling * cteCurrCodeLst.wFxRate) )
                                     ELSE 0
                                END AS wCashCaptialRatio
                       FROM     cteAllRollTranDtl AS ertd
                                INNER JOIN cteRollFilterData AS ert ON ert.wTranNo = ertd.wTranNo
                                LEFT JOIN dbo.eRollTranDtlRatio AS ertdr ON ertdr.wReferRID = ertd.RowID
                                INNER JOIN cteCurrCodeLst ON cteCurrCodeLst.wCurrCode = ertd.wCurrCode
                     ),
                cteLossTran
                  AS ( SELECT   SUM(ISNULL(ecwlt.wWinLoss, 0) * cteCurrCodeLst.wFxRate) AS wWinLoss
                       FROM     dbo.eCustWinLossTran AS ecwlt
                                INNER JOIN cteRollFilterData AS ert ON ecwlt.wRollTranNo = ert.wTranNo
                                INNER JOIN dbo.mSettlePeriod AS msp ON msp.wCompNo = ecwlt.wCompNo
                                                                       AND msp.wCageCodeIn = ecwlt.wCageCodeIn
                                                                       AND ecwlt.wDate BETWEEN msp.wStartDate
                                                                                       AND     ecwlt.wEndTime
                                INNER JOIN cteCurrCodeLst ON cteCurrCodeLst.wCurrCode = ecwlt.wCurrCode
                       WHERE    ecwlt.wWinLoss < 0		  
                                AND msp.wYear + msp.wMonth = @pYearMth    
                     ),
                cteCashLoss
                  AS ( SELECT   cteCashCaptialRatio.wCapital ,
                                cteCashCaptialRatio.wCashRoll ,
                                cteCashCaptialRatio.wCashCaptialRatio ,
                                cteLossTran.wWinLoss ,
                                ( cteLossTran.wWinLoss * cteCashCaptialRatio.wCashCaptialRatio ) * -1 AS wCashLoss
                       FROM     cteCashCaptialRatio ,
                                cteLossTran
                     )        
    SELECT	   
            @pCompAmount = ISNULL(( cteCashLoss.wCashLoss - ( cteRollingAComm.wCashComm + cteInstantComm.wInstantComm ) ) * 0.001, 0) /*AS wCompAmount*/
    FROM    cteCashLoss ,
            cteRollingAComm ,
            cteInstantComm;

        DROP TABLE #sCommRate;
    END;


GO
