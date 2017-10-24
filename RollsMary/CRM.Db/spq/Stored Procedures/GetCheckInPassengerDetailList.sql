CREATE PROCEDURE [spq].[GetCheckInPassengerDetailList]
    (
      @pwType VARCHAR(25) = 'CS' ,
      @pwStatus VARCHAR(10) ,
      @pwLangCd VARCHAR(10) = 'en-gb' ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1           
    )
AS
    BEGIN          
        SET NOCOUNT ON;           

        IF @pwType = 'CS'
            BEGIN
                WITH    tResult
                          AS ( SELECT   ROW_NUMBER() OVER ( ORDER BY pd.RowID ) AS wSeqNo ,
                                        eb.wRefNo + '-' + RIGHT('000'
                                                              + CAST(( pd.wSeqNo ) AS VARCHAR(3)),
                                                              3) AS wBookingRefNo ,
                                        pd.wSeqNo AS wPassengerSeqNo ,
                                        ISNULL(pd.wCost, 0) AS wCost ,
                                        eb.wRefNo wRefNo ,
                                        eb.wApprovalAgentCodeIn ,
                                        eb.wDebitAgentCodeIn ,
                                        eb.wReqCustomerRid ,
                                        p.wAgentCodeIn wAccount ,
                                        p.wCName ,
                                        p.wGender ,
                                        [dbo].[fnGetDocDetailsByPassengerDetailRid](pd.RowID,
                                                              'ID_NO',
                                                              @pwLangCd) wPersonTravelDocNo ,
                                        ISNULL(pd.wOrderNo, '') AS WOrderNo ,
                                        pd.RowID ,
                                        pd.wBookingRid ,
                                        pd.wCheckInServiceBookingRid ,
                                        pd.wAirTicketGroupBookingRid ,
                                        pd.wAirTicketBookingRid ,
                                        pd.wClientTicketNo ,
                                        pd.wAirlineId ,
                                        --pd.wDepartFlightNo ,
										ecis.wFlightNo AS wDepartFlightNo,
                                        pd.wTakeOffDt ,
                                        --pd.wDestination ,
										CASE WHEN @pwLangCd = 'en-gb'
                                             THEN mA.wCode+','+ mA.wEName+','+lup.wTitle
                                             ELSE mA.wCode+','+mA.wCName+','+lup.wTitle
                                        END AS wDestination ,	
                                        pd.wPrivatePlaneBookingId ,
                                        pd.wClientBookingId ,
                                        wAgentCodeIn = pd.wRequesterAcc ,
                                        pd.wPersonRid ,
                                        pd.wPersonTravelDocRid ,
                                        pd.wRemark ,
                                        pd.wPassengerBookingStatus AS wStatus ,
                                        pd.wCrtBy ,
                                        pd.wCrtDt ,
                                        pd.wUpdDt ,
                                        pd.wUpdBy ,
                                        pd.wType ,
                                        pd.wRefRid ,
                                        pd.wIsValidDateLessThanSixMnth ,
                                        eb.wCancelReasonCd wChangeOrderStatus ,
                                        eb.wReqAgentCodeIn ,
                                        p.wNationality ,
                                        [dbo].[fnGetDocDetailsByPassengerDetailRid](pd.RowID,
                                                              'ID_TYPE',
                                                              @pwLangCd) wIDType ,
                                        etc.wTicCollPoint ,
                                        etc.wIsCollected ,
                                        eb.wReqDepartment AS wReqDepartment ,
                                        eb.wReqCounterRid AS wServiceCounter ,
                                        ecis.wTicketCollectionRid ,
                                        ecis.wBookingDateRid ,
                                        ecis.wServiceCounterRid ,
                                        eb.wDebitDt ,
                                        eb.wExpDt ,
                                        pd.wCancelDt ,
                                        pd.wCancelDebitDt ,
                                        pd.wCancelReasonCd ,
                                        pd.wOtherReason ,
                                        eb.wDebitCounterRid AS wDebitServiceCounter ,
                                        SC.wName AS wDebitServiceCounterName ,
                                        daAgent.wAgentCode_Display ,
                                        CASE WHEN @pwLangCd = 'en-gb'
                                             THEN daAgent.wEName
                                             ELSE daAgent.wCName
                                        END AS wDebitAccountName ,
                                        CASE WHEN @pwLangCd = 'en-gb'
                                             THEN dcAgent.wEName
                                             ELSE dcAgent.wCName
                                        END AS wDebitClientName ,
                                        CASE WHEN @pwLangCd = 'en-gb'
                                             THEN mUpdUsr.wName
                                             ELSE mUpdUsr.wCName
                                        END AS wUpdByUser
                               FROM     dbo.ePassengerDetails pd
                                        INNER JOIN dbo.eBooking eb ON eb.RowID = pd.wBookingRid
                                                              AND pd.wStatus = 'A'
                                        INNER JOIN dbo.eBookingCheckInService ecis ON ecis.wBookingRid = pd.wBookingRid
     --INNER JOIN dbo.eBookingAirTicket ebat ON ebat.wBookingRid = pd.wAirTicketGroupBookingRid          
                                        LEFT JOIN dbo.mPerson p ON p.RowID = pd.wPersonRid
                                        INNER JOIN dbo.mLookUp luphts ON luphts.wCode = pd.wStatus
                                                              AND luphts.wType = 'COMMON_STATUS'
                                                              AND luphts.wLangCd = @pwLangCd
                                        INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid
                                        INNER JOIN [RollsMary].[dbo].[mAgent] dcAgent ON dcAgent.wAgentCodeIn = pd.wRequesterAcc
                                        INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = pd.wRequesterAcc
                                        LEFT JOIN dbo.eTicketCollection etc ON etc.wBookingRid = pd.wBookingRid
                                        LEFT JOIN RollsMary.dbo.[mUsr] (NOLOCK) mUpdUsr ON [mUpdUsr].RowID = pd.[wUpdBy]
										LEFT JOIN dbo.mAirport mA on mA.RowID= ecis.wDestination
										INNER JOIN mLookUp lup ON lup.wCode = mA.wCity
                                          AND lup.wType = 'CITY' AND lup.wLangCd = @pwLangCd
                               WHERE    pd.wType = @pwType
                                        AND pd.wType != ''
                                        AND ( @pwStatus = ''
                                              OR @pwStatus IS NULL
                                              OR @pwStatus = pd.wPassengerBookingStatus
                                            )
                             ),
                        tCount
                          AS ( SELECT   wRecordCount = COUNT(*)
                               FROM     tResult
                             )
                    SELECT  tResult.* ,
                            wRecordCount
                    FROM    tResult ,
                            tCount
                    ORDER BY wCrtDt DESC
                            OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS          
     FETCH NEXT @pPageSize ROWS ONLY;          
            END;
        ELSE
            IF @pwType = 'PICKUPSERVICE'
                BEGIN
                    WITH    tResult
                              AS ( SELECT   ROW_NUMBER() OVER ( ORDER BY pd.RowID ) AS wSeqNo ,
                                            eb.wRefNo + '-' + RIGHT('000'
                                                              + CAST(( pd.wSeqNo ) AS VARCHAR(3)),
                                                              3) AS wBookingRefNo ,
                                            pd.wSeqNo AS wPassengerSeqNo ,
                                            ISNULL(pd.wCost, 0) AS wCost ,
                                            eb.wRefNo wRefNo ,
                                            eb.wApprovalAgentCodeIn ,
                                            eb.wDebitAgentCodeIn ,
                                            eb.wReqCustomerRid ,
                                            p.wAgentCodeIn wAccount ,
                                            p.wCName ,
                                            p.wGender ,
                                            [dbo].[fnGetDocDetailsByPassengerDetailRid](pd.RowID,
                                                              'ID_NO',
                                                              @pwLangCd) wPersonTravelDocNo ,
                                            ISNULL(pd.wOrderNo, '') AS WOrderNo ,
                                            pd.RowID ,
                                            pd.wBookingRid ,
                                            pd.wCheckInServiceBookingRid ,
                                            pd.wAirTicketGroupBookingRid ,
                                            pd.wAirTicketBookingRid ,
                                            pd.wClientTicketNo ,
                                            pd.wAirlineId ,
                                            pd.wDepartFlightNo ,
                                            pd.wTakeOffDt ,
                                            pd.wDestination ,
                                            pd.wPrivatePlaneBookingId ,
                                            pd.wClientBookingId ,
                                            wAgentCodeIn = pd.wRequesterAcc ,
                                            pd.wPersonRid ,
                                            pd.wPersonTravelDocRid ,
                                            pd.wRemark ,
                                            pd.wPassengerBookingStatus AS wStatus ,
                                            pd.wCrtBy ,
                                            pd.wCrtDt ,
                                            pd.wUpdDt ,
                                            pd.wUpdBy ,
                                            pd.wType ,
                                            pd.wRefRid ,
                                            pd.wIsValidDateLessThanSixMnth ,
                                            eb.wCancelReasonCd wChangeOrderStatus ,
                                            eb.wReqAgentCodeIn ,
                                            p.wNationality ,
                                            [dbo].[fnGetDocDetailsByPassengerDetailRid](pd.RowID,
                                                              'ID_TYPE',
                                                              @pwLangCd) wIDType ,
                                            '' wTicCollPoint ,
                                            '' wIsCollected ,
                                            eb.wReqDepartment AS wReqDepartment ,
                                            eb.wReqCounterRid AS wServiceCounter ,
                                            CAST(0 AS BIGINT) AS wTicketCollectionRid ,
                                            CAST(0 AS BIGINT) AS wBookingDateRid ,
                                            CAST(0 AS BIGINT) AS wServiceCounterRid ,
                                            eb.wDebitDt ,
                                            eb.wExpDt ,
                                            pd.wCancelDt ,
                                            pd.wCancelDebitDt ,
                                            pd.wCancelReasonCd ,
                                            pd.wOtherReason ,
                                            eb.wDebitCounterRid AS wDebitServiceCounter ,
                                            SC.wName AS wDebitServiceCounterName ,
                                            daAgent.wAgentCode_Display ,
                                            CASE WHEN @pwLangCd = 'en-gb'
                                                 THEN daAgent.wEName
                                                 ELSE daAgent.wCName
                                            END AS wDebitAccountName ,
                                            CASE WHEN @pwLangCd = 'en-gb'
                                                 THEN dcAgent.wEName
                                                 ELSE dcAgent.wCName
                                            END AS wDebitClientName ,
                                            CASE WHEN @pwLangCd = 'en-gb'
                                                 THEN mUpdUsr.wName
                                                 ELSE mUpdUsr.wCName
                                            END AS wUpdByUser
                                   FROM     dbo.ePassengerDetails pd
                                            INNER JOIN dbo.eBooking eb ON eb.RowID = pd.wBookingRid
                                                              AND pd.wStatus = 'A'
                                            INNER JOIN dbo.eBookingPickUpService ecis ON ecis.wBookingRid = pd.wBookingRid
                                            LEFT JOIN dbo.mPerson p ON p.RowID = pd.wPersonRid
                                            INNER JOIN dbo.mLookUp luphts ON luphts.wCode = pd.wStatus
                                                              AND luphts.wType = 'COMMON_STATUS'
                                                              AND luphts.wLangCd = @pwLangCd
                                            INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid
                                            INNER JOIN [RollsMary].[dbo].[mAgent] dcAgent ON dcAgent.wAgentCodeIn = pd.wRequesterAcc
                                            INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = pd.wRequesterAcc
                                            INNER JOIN RollsMary.dbo.[mUsr] (NOLOCK) mUpdUsr ON [mUpdUsr].RowID = pd.[wUpdBy]
                                   WHERE    pd.wType = @pwType
                                            AND pd.wType != ''
                                            AND ( @pwStatus = ''
                                                  OR @pwStatus IS NULL
                                                  OR @pwStatus = pd.wPassengerBookingStatus
                                                )
                                 ),
                            tCount
                              AS ( SELECT   wRecordCount = COUNT(*)
                                   FROM     tResult
                                 )
                        SELECT  tResult.* ,
                                wRecordCount
                        FROM    tResult ,
                                tCount
                        ORDER BY wCrtDt DESC
                                OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS          
		 FETCH NEXT @pPageSize ROWS ONLY; 
                END;

    END;