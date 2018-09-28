CREATE PROCEDURE [spq].[GetSMSHotelChange]
    @pHotelChangeRowId BIGINT ,
    @pGuid VARCHAR(50) ,
    @pLangCd VARCHAR(30)
    
-- TEST case
-- EXEC spq.GetSMSHotelChange 10000000001425, 'x222','zh-TW'
--
AS
    BEGIN
        SET NOCOUNT ON;
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        DECLARE @vBookingRoomRowID BIGINT;

        SELECT  @vBookingRoomRowID = wRoomBookingRid
        FROM    dbo.eHotelChange
        WHERE   RowID = @pHotelChangeRowId;
	--SELECT CASE WHEN ISNULL(@pLangCd, '') = '' THEN 'zh-TW' ELSE @pLangCd END;
     
        WITH    cteAdditionExpensesData
                  AS ( SELECT TOP 1
                                @pHotelChangeRowId AS wHotelChangeRid ,			-- Force to join
                                ae.wCurrcode ,
                                ae.wTotalAmt ,
                                ae.wRoomBookingRid ,
                                ae.wExpenseSubtype
                       FROM     dbo.eAdditionalExpense ae
                                INNER JOIN dbo.eActionAffectedTableLog aatl ON aatl.wRefTableName = 'eAdditionalExpense'
                                                                               AND aatl.wNonceToken = @pGuid
                                                                               AND ae.RowID = aatl.wRefRid
                       WHERE    aatl.wRefRid > 0
                     ),
                cteClientMin
                  AS ( SELECT   wRoomBookingRid ,
                                wMinSeqNo = ISNULL(MIN(wSeqNo), -1)
                       FROM     ePassengerDetails pd
                       WHERE    wRoomBookingRid = @vBookingRoomRowID
                                AND wStatus = 'A'
                       GROUP BY wRoomBookingRid
                     ),
                cteClient
                  AS ( SELECT   pd.wRoomBookingRid ,
                                p.wCName ,
                                p.wEName
                       FROM     ePassengerDetails pd
                                INNER JOIN cteClientMin AS cm ON pd.wRoomBookingRid = cm.wRoomBookingRid
                                                                 AND pd.wSeqNo = cm.wMinSeqNo
                                INNER JOIN mPerson p ON pd.wPersonRid = p.RowID
                     ),
                cteSMSSendToPeople
                    AS( SELECT top 1 a.wAgentCodeIn,
                                     wReqByName= CASE WHEN @pLangCd = 'en-gb' THEN u.wName ELSE u.wCName END,
                                     wServiceCounterTel=CASE WHEN ISNULL(u.wPrivateTel, '') <> '' THEN '+' + REPLACE(ISNULL(u.wPrivateTelCountryCode, ''), '+', '') + '-' + ISNULL(u.wPrivateTel, '') ELSE '' END
                          FROM       RollsMary.dbo.mAgent AS a
                                     INNER JOIN RollsMary.dbo.mAgentFollow AS f ON a.wAgentCodeIn = f.wAgentCodeIn AND f.wStatus = 'A'
                                     INNER JOIN RollsMary.dbo.mAgentFollowDtl AS l ON f.RowID = l.wAgentFollowRid AND l.wStatus = 'A'
                                     INNER JOIN RollsMary.dbo.mDepartment AS d ON f.wDeptRid = d.RowID
                                     INNER JOIN RollsMary.dbo.mUsr AS u ON l.wUsrRid = u.RowID
                                     INNER JOIN eBooking b ON b.wReqAgentCodeIn=a.wAgentCodeIn
                                     INNER JOIN eHotelChange hc ON hc.wBookingRid = b.RowID
                          WHERE      a.wAgentType = 'GAMBLERS' AND d.wCode = 'DEVELOP' AND d.wUserLineGrp = '' AND hc.RowID = @pHotelChangeRowId
                    )
            SELECT  hc.RowID ,
                    b.wRefNo ,
                    b.wReqAgentCodeIn ,
                    b.wAsstBooker ,
                    b.wAssBookerTel ,
                    wUseTravelAgency = br.wUseAgencyAllotment,
                    br.wTravelAgencyRid ,
                    b.wCoordinator,
                    b.wUser,
                    b.wIsUser,
                    CASE WHEN ISNULL(ss.wReqByName, '') <> '' THEN ss.wReqByName
                         WHEN b.wReqDepartment = 'DEVELOP' THEN CASE WHEN @pLangCd = 'en-gb' THEN u_req.wName
                                                                     ELSE u_req.wCName
                                                                END
                         ELSE CASE WHEN @pLangCd = 'en-gb' THEN u.wName
                                   ELSE u.wCName
                              END
                    END AS wReqByName ,
                    wReqAgentName = CASE WHEN @pLangCd = 'zh-TW' THEN a_r.wCName
                                         ELSE a_r.wEName
                                    END ,
                    wReqAgentCode_Display = a_r.wAgentCode_Display ,
                    wDebitAgentName = CASE WHEN @pLangCd = 'zh-TW' THEN a_d.wCName
                                           ELSE a_d.wEName
                                      END ,
                    wDebitAgentCode_Display = a_d.wAgentCode_Display ,
                    wApprovalName = CASE WHEN @pLangCd = 'zh-TW' THEN a_a.wCName
                                         ELSE a_a.wEName
                                    END ,
                    wApprovalAgentCode_Display = a_a.wAgentCode_Display ,
                    wChangeType = CASE WHEN hc.wOriStartDate > hc.wNewStartDate THEN 'EARLY'
                                       WHEN hc.wOriStartDate < hc.wNewStartDate THEN 'LATE'
                                       WHEN hc.wNewStartDate > hc.wOriEndDate THEN 'EXTEND'
                                       WHEN hc.wNewStartDate < hc.wOriEndDate THEN 'LEAVE_EARLY'
                                       ELSE ''
                                  END ,
                    hc.wDayOfStay ,
                    hc.wOriStartDate ,
                    hc.wOriEndDate ,
                    hc.wNewStartDate ,
                    hc.wNewEndDate ,
                    DATEDIFF(DAY, hc.wNewStartDate, hc.wNewEndDate) AS wNewDayOfStay ,
                    DATEDIFF(DAY, ( CASE hc.wAction
                                      WHEN 'C' THEN hc.wNewStartDate
                                      WHEN 'RF' THEN hc.wOriStartDate
                                      WHEN 'EX' THEN hc.wOriEndDate
                                      WHEN 'ECI' THEN hc.wNewStartDate
                                      WHEN 'LC' THEN hc.wOriStartDate
                                      WHEN 'ECO' THEN hc.wNewEndDate
                                      ELSE hc.wNewStartDate
                                    END ), ( CASE hc.wAction
                                               WHEN 'C' THEN hc.wNewEndDate
                                               WHEN 'RF' THEN hc.wOriEndDate
                                               WHEN 'EX' THEN hc.wNewEndDate
                                               WHEN 'ECI' THEN hc.wOriStartDate
                                               WHEN 'LC' THEN hc.wNewStartDate
                                               WHEN 'ECO' THEN hc.wOriEndDate
                                               ELSE hc.wNewEndDate
                                             END )) AS wDayOfStayChange ,
                    CASE hc.wAction
                      WHEN 'C' THEN hc.wNewStartDate
                      WHEN 'RF' THEN hc.wOriStartDate
                      WHEN 'EX' THEN hc.wOriEndDate
                      WHEN 'ECI' THEN hc.wNewStartDate
                      WHEN 'LC' THEN hc.wOriStartDate
                      WHEN 'ECO' THEN hc.wNewEndDate
                      ELSE hc.wNewStartDate
                    END AS wCheckInDateChange ,		--入住日期變動
                    CASE hc.wAction
                      WHEN 'C' THEN hc.wNewEndDate
                      WHEN 'RF' THEN hc.wOriEndDate
                      WHEN 'EX' THEN hc.wNewEndDate
                      WHEN 'ECI' THEN hc.wOriStartDate
                      WHEN 'LC' THEN hc.wNewStartDate
                      WHEN 'ECO' THEN hc.wOriEndDate
                      ELSE hc.wNewEndDate
                    END AS wCheckOutDateChange ,		--退房日期變動,					
                    hc.wCurrCode ,
                    wAmount = hc.wAmountChange * ( CASE WHEN hc.wAmountChange < 0 THEN -1
                                                        ELSE 1
                                                   END ) ,
                    br.wGetKeyPasscode ,
                    wRoomName = CASE @pLangCd
                                  WHEN 'zh-TW' THEN hr.wName
                                  WHEN 'ja-JP' THEN hr.wJname
                                  WHEN 'ko-KR' THEN hr.wKname
                                  WHEN 'th-TH' THEN hr.wThname
                                  ELSE hr.wEname
                                END ,
                    wHotelName = CASE @pLangCd
                                   WHEN 'zh-TW' THEN h.wName
                                   WHEN 'ja-JP' THEN h.wJname
                                   WHEN 'ko-KR' THEN h.wKname
                                   WHEN 'th-TH' THEN h.wThname
                                   ELSE h.wEname
                                 END ,
                    wClientName = ISNULL(CASE WHEN @pLangCd = 'zh-TW' THEN c.wCName
                                              ELSE c.wEName
                                         END, '') ,
                    hc.wUpdDt ,
                    wUpdByName = CASE WHEN @pLangCd = 'zh-TW' THEN u.wCName
                                      ELSE u.wName
                                 END ,
                   -- wServiceCounterTel = scc.wTel ,
                    ( CASE WHEN ISNULL(ss.wServiceCounterTel, '') <> '' THEN ss.wServiceCounterTel
                           WHEN b.wReqDepartment = 'DEVELOP' THEN CASE WHEN ISNULL(u_req.wPrivateTel, '') <> '' THEN '+' + REPLACE(ISNULL(u_req.wPrivateTelCountryCode, ''), '+', '') + '-' + ISNULL(u_req.wPrivateTel, '')
                                                                       ELSE ''
                                                                  END
                           ELSE scc.wTel
                      END ) AS wServiceCounterTel ,
                    wServiceCounterName = sc.wSMSName ,
                    br.wRoomNo ,
                    h.wSmsRemark ,
                    ISNULL(cg.wTotalAmt, 0) AS wChargeAmount,
					hc.wGetKeyMethod
            FROM    eHotelChange hc
                    INNER JOIN eBookingRoom br ON hc.wRoomBookingRid = br.RowID
                                                  AND br.wStatus = 'A'
                    --INNER JOIN eBookingHotel bh ON br.wHotelBookingRid = bh.RowID
                    INNER JOIN eBooking b ON hc.wBookingRid = b.RowID
                    LEFT JOIN cteClient c ON br.RowID = c.wRoomBookingRid
                    LEFT JOIN CRM.dbo.mServiceCounter sc ON sc.RowID = b.wDebitCounterRid
                                                            AND sc.wStatus = 'A'
                    LEFT JOIN CRM.dbo.mServiceCounterContact scc ON scc.wSeriverCounterRid = sc.RowID
                                                                    AND scc.wContactType = 'CSSMS'
                    LEFT JOIN mHotelRoom hr ON hr.RowID = br.wHotelRoomRid
                    LEFT JOIN mHotel h ON h.RowID = br.wHotelRid
                    LEFT JOIN RollsMary.dbo.mAgent a_r ON a_r.wAgentCodeIn = b.wReqAgentCodeIn
                    LEFT JOIN RollsMary.dbo.mAgent a_d ON a_d.wAgentCodeIn = b.wDebitAgentCodeIn
                    LEFT JOIN RollsMary.dbo.mAgent a_a ON a_a.wAgentCodeIn = b.wApprovalAgentCodeIn
                    LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = hc.wUpdBy
                    LEFT JOIN cteAdditionExpensesData cg ON cg.wHotelChangeRid = hc.RowID
                    LEFT JOIN RollsMary.dbo.mUsr u_req ON u_req.RowID = b.wReqUserRid
                    LEFT JOIN cteSMSSendToPeople ss ON ss.wAgentCodeIn = b.wReqAgentCodeIn
            WHERE   hc.RowID = @pHotelChangeRowId;
    
    END;