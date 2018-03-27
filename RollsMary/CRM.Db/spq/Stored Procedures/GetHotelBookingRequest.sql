CREATE PROCEDURE [spq].[GetHotelBookingRequest]
    (
      @pCrtDt DATETIME2 ,
      @pReqCounterRidXML XML ,
      @pReqAgentCodeIn VARCHAR(14) ,
      @pRegion VARCHAR(3) ,
      @pIsRejected CHAR(1) ,
      @pHotelRequest VARCHAR(20) ,
      @pHotelRequestRid BIGINT,
      @pNumberOfRoom INT ,
      @pStartDate DATETIME2 ,
      @pFromStartDate DATETIME2 ,
      @pToStartDate DATETIME2 ,
      @pCounterRid BIGINT ,
      @pIsAgentHotel CHAR(1) ,
      @pStatusXML XML ,
      @pSort VARCHAR(200) ,
      @pPageSize INT ,
      @pTaskType VARCHAR(10) ,
      @pPageNum INT = 1 ,
      @pLangCd VARCHAR(10)
    )
AS
    BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
        SET NOCOUNT ON;
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        DECLARE @vFromCrtDt AS DATETIME2 = '0001-01-01' ,
            @vToCrtDt AS DATETIME2 = '9999-12-31' ,
            @vCompNo AS INT ,
            @vYearMth AS VARCHAR(6) ,
            @vReqCounterRidCount AS INT ,
            @vStatusCount AS INT;

        DECLARE @vData_ReqCounterRid AS TABLE ( SelectionItem BIGINT );

        DECLARE @vData_Status AS TABLE
            (
              SelectionItem VARCHAR(3)
            );

        IF CAST(@pReqCounterRidXML AS NVARCHAR(MAX)) != N'<DataSet/>'
            BEGIN
                INSERT  INTO @vData_ReqCounterRid
                        ( SelectionItem
                        )
                        SELECT  tmp.value('@SelectionItem', 'BIGINT') AS SelectionItem
                        FROM    @pReqCounterRidXML.nodes('/DataSet/Record') AS T ( tmp );
            END;

        IF CAST(@pStatusXML AS NVARCHAR(MAX)) != N'<DataSet/>'
            BEGIN
                INSERT  INTO @vData_Status
                        ( SelectionItem
                        )
                        SELECT  tmp.value('@SelectionItem', 'VARCHAR(3)') AS SelectionItem
                        FROM    @pStatusXML.nodes('/DataSet/Record') AS T ( tmp );
            END;

        SET @vReqCounterRidCount = ( SELECT COUNT(1)
                                     FROM   @vData_ReqCounterRid
                                   );
        SET @vStatusCount = ( SELECT    COUNT(1)
                              FROM      @vData_Status
                            );
        IF @pCrtDt IS NOT NULL
            BEGIN
                SET @vFromCrtDt = @pCrtDt;
                SET @vToCrtDt = DATEADD(dd, 1, @pCrtDt);
            END;
        SET @pReqAgentCodeIn = ISNULL(@pReqAgentCodeIn, '');
        SET @pRegion = ISNULL(@pRegion, '');
        SET @pIsRejected = ISNULL(@pIsRejected, ' ');
        SET @pHotelRequest = ISNULL(@pHotelRequest, '');
        SET @pNumberOfRoom = ISNULL(@pNumberOfRoom, 0);
        SET @pFromStartDate = ISNULL(@pFromStartDate, '0001-01-01');
        SET @pToStartDate = ISNULL(@pToStartDate, '9999-12-31');
        IF @pStartDate IS NOT NULL
            BEGIN
                SET @pFromStartDate = @pStartDate;
                SET @pToStartDate = DATEADD(dd, 1, @pStartDate);
            END;
        SET @pCounterRid = ISNULL(@pCounterRid, 0);
        SET @pIsAgentHotel = ISNULL(@pIsAgentHotel, ' ');
        SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '||'
                          ELSE @pSort
                     END;
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-gb'));
        SET @pPageSize = ISNULL(@pPageSize, 9999);
        SET @pPageNum = ISNULL(@pPageNum, 1);
        SET @pTaskType = ISNULL(@pTaskType, '');

        SELECT  @vCompNo = wRollexCompNo
        FROM    CRM.dbo.mServiceCounter
        WHERE   RowID = @pCounterRid;

        SET @vCompNo = ISNULL(@vCompNo, 10);
        SELECT  @vYearMth = CONCAT(wYear, wMonth)
        FROM    RollsMary.dbo.mSettlePeriod
        WHERE   wCompNo = @vCompNo
                AND RollsMary.dbo.fnUTC8Now() BETWEEN wStartDateTime
                                              AND     wEndDateTime

    -- Insert statements for procedure here
    ;
        WITH    cteRollingAmt
                  AS ( SELECT   wAgentCodeIn ,
                                wGroupRollingHKD = SUM(wRollingAPlayHKD + wRollingBPlayHKD + wRollingInstantSettledAPlayHKD + wRollingInstantSettledBPlayHKD) ,
                                wCompRollingHKD = SUM(CASE WHEN wCompNo = @vCompNo THEN (wRollingAPlayHKD + wRollingBPlayHKD) - (wRollingInstantSettledAPlayHKD + wRollingInstantSettledBPlayHKD)
                                                           ELSE 0
                                                      END)
                       FROM     RollsMary.dbo.mAgentBalRollingMonth
                       WHERE    wYearMth = @vYearMth
                       GROUP BY wAgentCodeIn
                     ),
                cteHotelRequestDtl
                  AS ( SELECT   wHotelRequestRid ,
                                wTotalProvideRoomQty_Summary = SUM(wTotalProvideRoomQty) ,
                                wThisCounterAllReject = CASE WHEN SUM(CASE WHEN wIsReject = 'Y'
                                                                                AND wCounterRid = @pCounterRid THEN 1
                                                                           ELSE 0
                                                                      END) = SUM(CASE WHEN wCounterRid = @pCounterRid THEN 1
                                                                                      ELSE 0
                                                                                 END)
                                                                  AND SUM(CASE WHEN wCounterRid = @pCounterRid THEN 1
                                                                               ELSE 0
                                                                          END) > 0 THEN 'Y'
                                                             ELSE 'N'
                                                        END ,
                                wRelatedThisCounter = CASE WHEN SUM(CASE WHEN wCounterRid = @pCounterRid THEN 1
                                                                         ELSE 0
                                                                    END) > 0 THEN 'Y'
                                                           ELSE 'N'
                                                      END
                       FROM     dbo.eHotelRequestDtl
                       GROUP BY wHotelRequestRid
                     ),
                cteTaskSheetHotel AS (
                    SELECT 
                        hrd.wHotelRequestRid, hrd.wCounterRid, wCounterName = sc.wName, wHotelName = h.wName, 
                        wResponseRemark = REPLACE((SELECT STUFF(( SELECT CONCAT('|||' , h.wName, N': ', x.wRemark)
                                                                                        FROM    dbo.eTaskSheet x
                                                                                        WHERE   x.RowID = MAX(ts.RowId)
                                                                                      FOR
                                                                                        XML PATH('')
                                                                                      ), 1, 3, '')), '|||', CONCAT(CHAR(10), CHAR(13), CHAR(10), CHAR(13)))
                    FROM 
                        dbo.eTaskSheet ts 
                    INNER JOIN
                        dbo.eHotelRequestDtl hrd ON ts.wRelatedRid = hrd.RowID
                    INNER JOIN
                        dbo.mHotel h ON hrd.wHotelCode = h.wCode
                    INNER JOIN
                        dbo.mServiceCounter sc ON ts.wCounterRid = sc.RowID
                    WHERE 
                        wRelatedType LIKE 'eHotelRequestDtl'
                    GROUP BY
                        hrd.wHotelRequestRid, hrd.wCounterRid, sc.wName, h.wName
                ), 
                cteTaskSheetCounter AS (
                    SELECT 
                        wHotelRequestRid,
                        wResponseRemark = cte.wCounterName + CHAR(10) + CHAR(13) + (SELECT STUFF(( SELECT CONCAT(',' , x.wResponseRemark)
                                                                                        FROM    cteTaskSheetHotel x
                                                                                        WHERE	x.wHotelRequestRid = cte.wHotelRequestRid AND x.wCounterRid = cte.wCounterRid
                                                                                      FOR
                                                                                        XML PATH('')
                                                                                      ), 1, 1, ''))
                    FROM
                        cteTaskSheetHotel cte
                    GROUP BY
                        cte.wHotelRequestRid, cte.wCounterRid, cte.wCounterName), 
                tResult
                  AS ( SELECT   ehr.wEventCodeRid ,
                                0 AS wSeqNo ,
                                --CAST(ISNULL(ebh.RowID, -1) AS BIGINT) AS wBookingRowID ,
                                ehr.RowID ,
                                ehr.RowID AS wRequestRID ,
                                '' AS wRefNo ,
                                ehr.wRequestNo ,
                                ehr.wReqUserRid ,
                                ehr.wRegion ,
                                wGroupRollingHKD = ISNULL(r.wGroupRollingHKD, 0) ,
                                wCompRollingHKD = ISNULL(r.wCompRollingHKD, 0) ,
                                wAgentCodeIn = ehr.wReqAgentCodeIn ,
                                rqAgent.wAgentCode_Display AS wReqAgentCode_Display ,
                                ehr.wNumberOfRoom ,
                                ehr.wDayOfStay ,
                                ehr.wStartDate ,
                                ehr.wDebitAgentCodeIn ,
                                ehr.wReqCustomerRid ,
                                ehr.wReqCounterRid ,
                                ehr.wApprovalAgentCodeIn ,
                                ehr.wDebitCounterRid ,
                                ehr.wAsstBookerEmail ,
                                ehr.wDeptFollwedCd ,
                                ehr.wStaffFollwedRid ,
                                ehr.wStaffTelephone ,
                                ehr.wOwnerAuthTelephone ,
                                ehr.wDebitCustomerRid ,
                                ehr.wReqDepartment ,
                                ehr.wAsstBooker ,
                                ehr.wAssBookerTel ,
                                ehr.wRegion AS wRegionCode ,
                                ehr.wHotelCodeSCV ,
                                ehr.wEndDate ,
                                wHotelRequest = ( SELECT    STUFF(( SELECT  CONCAT(', ', h.wName, '(', SUM(hrd.wTotalProvideRoomQty), ')')
                                                                    FROM    dbo.eHotelRequestDtl hrd
                                                                            INNER JOIN dbo.mHotel h ON hrd.wHotelCode = h.wCode
                                                                    WHERE   hrd.wHotelRequestRid = ehr.RowID
                                                                    GROUP BY h.wName ,
                                                                            hrd.wHotelCode
                                                                  FOR
                                                                    XML PATH('')
                                                                  ), 1, 1, '')
                                                ) ,
                                wHotelRid = ( SELECT    STUFF(( SELECT  CONCAT(', ', h.RowID)
                                                                FROM    dbo.eHotelRequestDtl hrd
                                                                        INNER JOIN dbo.mHotel h ON hrd.wHotelCode = h.wCode
                                                                WHERE   hrd.wHotelRequestRid = ehr.RowID
                                                                GROUP BY h.RowID ,
                                                                        hrd.wHotelCode
                                                              FOR
                                                                XML PATH('')
                                                              ), 1, 1, '')
                                            ) ,
                                ehr.wIsAgentHotel ,
                                ehr.wIsSelectRoom ,
                                ehr.wBedType ,
                                ehr.wRemark ,
                                ehr.wStatus ,
                                ehr.wCrtDt ,
                                ehr.wCrtBy ,
                                ehr.wUpdDt ,
                                ehr.wUpdBy ,
                                CAST(ehd.wTotalProvideRoomQty_Summary AS VARCHAR(5)) + '/' + CAST(ehr.wNumberOfRoom AS VARCHAR(5)) AS wRoomAssigned ,
                                ehr.wLockCounterRid ,
                                CAST(CASE WHEN ( ehr.wLockCounterRid IS NOT NULL
                                                 AND ehr.wLockCounterRid <> 0
                                               ) THEN 'Y'
                                          ELSE 'N'
                                     END AS CHAR(1)) AS wIsLock ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName ,
                                ehr.wCounterRid AS wCounterRid ,
                                CAST(0 AS BIT) AS wIsSelected ,
                                CAST(( CASE WHEN @pTaskType = 'MA' THEN ( dbo.HasServiceCounterAccessToHotel(@pCounterRid, wHotelCodeSCV) )
                                            WHEN @pTaskType = 'MR' THEN CASE WHEN ehr.wCounterRid = @pCounterRid THEN 1
                                                                             ELSE 0
                                                                        END
                                            ELSE 1
                                       END ) AS BIT) AS wHasAccess ,
                                CASE WHEN ehr.wStatus = 'P'
                                          AND ( ehd.wRelatedThisCounter = 'Y'
                                                AND ehd.wThisCounterAllReject = 'N'
                                              ) THEN CAST(1 AS BIT)--加上AND ehd.wThisCounterAllReject='N' 已经拒绝派房的CheckBox就不显示了
                                     ELSE CAST(0 AS BIT)
                                END AS wIsEligibleForReject ,
                                wIsRejected = ehd.wThisCounterAllReject ,
                                msc.wName AS wRequestedServiceCounter ,
                                CASE WHEN @pLangCd = 'en-gb' THEN rqusr.wName
                                     ELSE rqusr.wCName
                                END AS wReqUserRidByCName ,
                                ehr.wUnqualifiedRid ,
                                ehr.wCancelReasonCd ,
                                ehr.wOtherReason ,
                                ehr.wCancelDt ,
                                ehr.wCancelBy ,
                                CASE WHEN @pLangCd = 'en-gb' THEN rqAgent.wEName
                                     ELSE rqAgent.wCName
                                END AS wReqAgentCodeByName,
                                tsc.wResponseRemark
                       FROM     dbo.eHotelRequest ehr
                                INNER JOIN RollsMary.dbo.mAgent rqAgent ON rqAgent.wAgentCodeIn = ehr.wReqAgentCodeIn
                                LEFT JOIN RollsMary.dbo.mUsr usr ON usr.RowID = ehr.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ehr.wCrtBy
                                --LEFT JOIN cteBookingFromRequest ebh ON ebh.wRequestRid = ehr.RowID AND ebh.wRecord = 1
                                LEFT JOIN cteRollingAmt r ON ehr.wReqAgentCodeIn = r.wAgentCodeIn
                                INNER JOIN dbo.mServiceCounter msc ON msc.RowID = ehr.wReqCounterRid
                                LEFT JOIN [RollsMary].[dbo].[mUsr] rqusr ON rqusr.RowID = ehr.wReqUserRid
                                LEFT JOIN @vData_ReqCounterRid v ON v.SelectionItem = ehr.wReqCounterRid
                                LEFT JOIN @vData_Status vs ON vs.SelectionItem = ehr.wStatus
                                LEFT JOIN cteHotelRequestDtl ehd ON ehd.wHotelRequestRid = ehr.RowID
                                LEFT JOIN cteTaskSheetCounter tsc ON tsc.wHotelRequestRid = ehr.RowID
                       WHERE    1 = ( CASE WHEN @pTaskType = 'MA' THEN ( dbo.HasServiceCounterAccessToHotel(@pCounterRid, wHotelCodeSCV) )
                                           WHEN @pTaskType = 'MR' THEN CASE WHEN ehr.wCounterRid = @pCounterRid THEN 1
                                                                            ELSE 0
                                                                       END
                                           ELSE 1
                                      END )
                                AND ehr.wCounterRid > 0
                                AND ( @vFromCrtDt <= ehr.wCrtDt
                                      AND @vToCrtDt >= ehr.wCrtDt
                                    )
                                AND ( @vReqCounterRidCount <= 0
                                      OR v.SelectionItem IS NOT NULL
                                    )
                                AND ( @pReqAgentCodeIn = ''
                                      OR @pReqAgentCodeIn = ehr.wReqAgentCodeIn
                                    )
                                AND ( @pRegion = ''
                                      OR @pRegion = ehr.wRegion
                                    )
                                AND ( @pIsRejected = ' '
                                      OR @pIsRejected = ehd.wThisCounterAllReject
                                    )
                                AND ( @pHotelRequest = ''
                                      OR CHARINDEX(@pHotelRequest, ehr.wHotelCodeSCV) > 0
                                    )
                                AND ( @pNumberOfRoom = 0
                                      OR @pNumberOfRoom = ehr.wNumberOfRoom
                                    )
                                AND ( @pStartDate IS NULL
                                      OR ( @pFromStartDate <= ehr.wStartDate
                                           AND @pToStartDate >= ehr.wStartDate
                                         )
                                    )
                                AND ( @pStartDate IS NOT NULL
                                      OR ( ehr.wStartDate <= @pToStartDate
                                           AND ehr.wEndDate > @pFromStartDate
                                         )
                                    )
                                AND ( @pIsAgentHotel = ' '
                                      OR @pIsAgentHotel = ehr.wIsAgentHotel
                                    )
                                AND ( @vStatusCount <= 0
                                      OR vs.SelectionItem IS NOT NULL
                                    )
                                AND ( @pHotelRequestRid IS NULL OR @pHotelRequestRid = ehr.RowID )
                     ),
                tCount
                  AS ( SELECT   wRecordCount = COUNT(1)
                       FROM     tResult
                     )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
            ORDER BY CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wCrtDt
                     END DESC ,
                    CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wRefNo
                    END DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
           FETCH NEXT @pPageSize ROWS ONLY
            OPTION  ( RECOMPILE );
    END;