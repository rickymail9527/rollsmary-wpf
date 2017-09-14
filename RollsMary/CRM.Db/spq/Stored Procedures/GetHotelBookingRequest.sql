CREATE PROCEDURE [spq].[GetHotelBookingRequest]
    (
      @pCrtDt DATETIME2 ,
	  @pReqCounterRidXML XML ,
      @pReqAgentCodeIn VARCHAR(14) ,
	  @pRegion VARCHAR(3) ,
	  @pIsRejected CHAR(1) ,
	  @pHotelRequest VARCHAR(20) ,
	  @pNumberOfRoom INT ,
	  @pStartDate DATETIME2 ,
	  @pEndDate DATETIME2 ,
	  @pCounterRid BIGINT ,
      @pStatusXML XML ,
	  @pSort VARCHAR(200) ,
      @pPageSize INT,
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

        DECLARE @vFromCrtDt AS DATETIME2 = '0001-01-01',
				@vToCrtDt AS DATETIME2 = '9999-12-31',
				@vFromStartDate AS DATETIME2 = '0001-01-01',
				@vToStartDate AS DATETIME2 = '9999-12-31',
				@vFromEndDate AS DATETIME2 = '0001-01-01',
				@vToEndDate AS DATETIME2 = '9999-12-31',
				@vCompNo AS INT ,
				@vYearMth AS VARCHAR(6),
				@vReqCounterRidCount AS INT,
				@vStatusCount AS INT;

		DECLARE @vData_ReqCounterRid AS TABLE (
			SelectionItem BIGINT
		);

		DECLARE @vData_Status AS TABLE (
			SelectionItem VARCHAR(3)
		);

		IF CAST(@pReqCounterRidXML AS NVARCHAR(MAX)) != N'<DataSet/>' BEGIN
			INSERT INTO
				@vData_ReqCounterRid(SelectionItem)
			SELECT 
				tmp.value('@SelectionItem', 'BIGINT') AS SelectionItem
			FROM
				@pReqCounterRidXML.nodes('/DataSet/Record') AS T(tmp)
		END

		IF CAST(@pStatusXML AS NVARCHAR(MAX)) != N'<DataSet/>' BEGIN
			INSERT INTO
				@vData_Status(SelectionItem)
			SELECT 
				tmp.value('@SelectionItem', 'VARCHAR(3)') AS SelectionItem
			FROM
				@pStatusXML.nodes('/DataSet/Record') AS T(tmp)
		END

		SET @vReqCounterRidCount = (SELECT COUNT(1) FROM @vData_ReqCounterRid);
		SET @vStatusCount = (SELECT COUNT(1) FROM @vData_Status);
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
		IF @pStartDate IS NOT NULL
		   BEGIN
			   SET @vFromStartDate = @pStartDate;
			   SET @vToStartDate = DATEADD(dd, 1, @pStartDate);
		   END;
		IF @pEndDate IS NOT NULL
		   BEGIN
			   SET @vFromEndDate = @pEndDate;
			   SET @vToEndDate = DATEADD(dd, 1, @pEndDate);
		   END;
		SET @pCounterRid = ISNULL(@pCounterRid, 0);
        SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '||'
                          ELSE @pSort
                     END;
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-gb'));
        SET @pPageSize = ISNULL(@pPageSize, 9999);
        SET @pPageNum = ISNULL(@pPageNum, 1);
		SET @pTaskType = ISNULL(@pTaskType, ''	);

        SELECT  @vCompNo = wRollexCompNo
        FROM    CRM.dbo.mServiceCounter
        WHERE   RowID = @pCounterRid;

        SELECT  @vYearMth = CONCAT(wYear, wMonth)
        FROM    RollsMary.dbo.mSettlePeriod
        WHERE   wCompNo = @vCompNo
                AND RollsMary.dbo.fnUTC8Now() BETWEEN wStartDateTime
                                              AND     wEndDateTime

    -- Insert statements for procedure here
	;
        WITH    cteRollingAmt
                  AS ( SELECT   wAgentCodeIn ,
                                wGroupRollingHKD = SUM(wRollingHKD + wRollingInstantSettledHKD) ,
                                wCompRollingHKD = SUM(CASE WHEN wCompNo = @vCompNo
                                                           THEN wRollingHKD + wRollingInstantSettledHKD
                                                           ELSE 0
                                                      END)
                         FROM    RollsMary.dbo.mAgentBalRollingMth
                        WHERE    wYearMth = @vYearMth
                        GROUP BY wAgentCodeIn
                     ),
				cteHotelRequestDtlSummary 
				  AS ( SELECT	 wHotelRequestRid ,
								 SUM(wTotalProvideRoomQty) AS wTotalProvideRoomQty_Summary
					     FROM	 dbo.eHotelRequestDtl
						GROUP BY wHotelRequestRid
					 ),
			    cteHotelRequestDtl
				  AS ( SELECT	 cd.wHotelRequestRid ,
								 cd.wIsReject ,
								 cds.wTotalProvideRoomQty_Summary
					     FROM	 dbo.eHotelRequestDtl cd
								 INNER JOIN cteHotelRequestDtlSummary cds ON cd.wHotelRequestRid = cds.wHotelRequestRid
						WHERE	 ( @pCounterRid = 0
								   OR @pCounterRid = cd.wCounterRid
								 )
					 ),
                tResult
                  AS ( SELECT
                                ehr.wEventCodeRid ,
                                0 AS wSeqNo ,
                                CAST(ISNULL(ebh.RowID, -1) AS BIGINT) AS wBookingRowID ,
                                ehr.RowID ,
                                ehr.RowID AS wRequestRID ,
                                '' AS wRefNo ,
                                ehr.wRequestNo ,
                                ehr.wReqUserRid ,
                                CASE WHEN @pLangCd = 'en-gb' THEN agnt.wEName
                                     ELSE agnt.wCName
                                END AS wDebitClientName ,
                                ehr.wRegion ,
                                wGroupRollingHKD = ISNULL(r.wGroupRollingHKD, 0),
								wCompRollingHKD = ISNULL(r.wCompRollingHKD, 0),
                                wAgentCodeIn = ehr.wReqAgentCodeIn ,
                                agnt.wAgentCode_Display ,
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
                                ( CASE WHEN ( SELECT COUNT(splitdata) FROM dbo.Split(ehr.wHotelCodeSCV,',')) > 4
                                       THEN ( SELECT STUFF(( SELECT CONCAT(', ', wDistrictCd,' (', CAST(COUNT(wCode) AS VARCHAR(5)), ')')
                                                              FROM dbo.mHotel
                                                              WHERE wCode IN (SELECT splitdata FROM dbo.Split(ehr.wHotelCodeSCV,',') )
                                                              GROUP BY wDistrictCd
															  FOR XML PATH('')), 1, 1, '')
                                            )
                                       ELSE ( SELECT STUFF(( SELECT CONCAT(', ', wName)
									                          FROM dbo.mHotel
                                                              WHERE wCode IN (SELECT splitdata FROM dbo.Split(ehr.wHotelCodeSCV,',') )
                                                              FOR XML PATH('') ), 1, 1, '')
                                            )
                                  END ) AS wHotelRequest ,
                                ehr.wIsAgentHotel ,
                                ehr.wBedType,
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
                                CAST(( CASE WHEN @pTaskType = 'MA'
                                            THEN ( dbo.HasServiceCounterAccessToHotel(@pCounterRid,
                                                              wHotelCodeSCV) )
                                            WHEN @pTaskType = 'MR'
                                            THEN CASE WHEN ehr.wCounterRid = @pCounterRid
                                                      THEN 1
                                                      ELSE 0
                                                 END
                                            ELSE 1
                                       END ) AS BIT) AS wHasAccess ,
                                CASE WHEN ehr.wStatus = 'P'
                                          AND ( ehd.wHotelRequestRid IS NOT NULL )
                                     THEN CAST(1 AS BIT)
                                     ELSE CAST(0 AS BIT)
                                END AS wIsEligibleForReject ,
								ehd.wIsReject AS wIsRejected,
								msc.wName AS wRequestedServiceCounter ,
								rqAgent.wAgentCode_Display AS wReqAgentCode_Display ,
                                CASE WHEN @pLangCd = 'en-gb' THEN rqusr.wName
                                     ELSE rqusr.wCName
                                END AS wReqUserRidByCName
                       FROM     dbo.eHotelRequest ehr
                                INNER JOIN RollsMary.dbo.mAgent agnt ON agnt.wAgentCodeIn = ehr.wReqAgentCodeIn
                                                              --AND agnt.wType = 'AGENT'
                                LEFT JOIN RollsMary.dbo.mUsr usr ON usr.RowID = ehr.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ehr.wCrtBy
                                LEFT JOIN ( SELECT  RowID ,
                                                    wRequestRid ,
                                                    wBookingRid ,
                                                    ROW_NUMBER() OVER ( PARTITION BY wRequestRid ORDER BY RowID ) AS wRecord
                                            FROM    dbo.eBookingHotel
                                            GROUP BY RowID ,
                                                    wRequestRid ,
                                                    wBookingRid
                                          ) ebh ON ebh.wRequestRid = ehr.RowID
                                                   AND ebh.wRecord = 1
                                LEFT JOIN eBooking eb ON eb.RowID = ebh.wBookingRid
                                LEFT JOIN cteRollingAmt r ON ehr.wReqAgentCodeIn = r.wAgentCodeIn
								LEFT JOIN dbo.mServiceCounter msc ON msc.RowID = ehr.wReqCounterRid
								LEFT JOIN [RollsMary].[dbo].[mAgent] rqAgent ON rqAgent.wAgentCodeIn = ehr.wReqAgentCodeIn
								LEFT JOIN [RollsMary].[dbo].[mUsr] rqusr ON rqusr.RowID = ehr.wReqUserRid
								LEFT JOIN @vData_ReqCounterRid v ON v.SelectionItem = ehr.wReqCounterRid
								LEFT JOIN @vData_Status vs ON vs.SelectionItem = ehr.wStatus
								LEFT JOIN cteHotelRequestDtl ehd ON ehd.wHotelRequestRid = ehr.RowID
                       WHERE    1 = ( CASE WHEN @pTaskType = 'MA'
                                           THEN ( dbo.HasServiceCounterAccessToHotel(@pCounterRid,
                                                              wHotelCodeSCV) )
                                           WHEN @pTaskType = 'MR'
                                           THEN CASE WHEN ehr.wCounterRid = @pCounterRid
                                                     THEN 1
                                                     ELSE 0
                                                END
                                           ELSE 1
                                      END )
                                AND ehr.wCounterRid > 0
                                AND ( @pTaskType IS NULL  
									  OR @pTaskType != 'MA'
                                      OR ( @pTaskType = 'MA' AND ebh.RowID IS NOT NULL )
                                    )
								AND ( @vFromCrtDt <= ehr.wCrtDt
									  AND @vToCrtDt >= ehr.wCrtDt
									)
								AND ( @vReqCounterRidCount <= 0 
									  OR v.SelectionItem IS NOT NULL
									)
                                AND ( @pReqAgentCodeIn = ''
                                      OR @pReqAgentCodeIn = eb.wReqAgentCodeIn
                                    )
								AND ( @pRegion = ''
									  OR @pRegion = ehr.wRegion
									)
								AND ( @pIsRejected = ' '
									  OR @pIsRejected = ehd.wIsReject
									)
								AND ( @pHotelRequest = ''
									  OR CHARINDEX(@pHotelRequest, ehr.wHotelCodeSCV) > 0
									)
								AND ( @pNumberOfRoom = 0
									  OR @pNumberOfRoom = ehr.wNumberOfRoom
									)
								AND ( @vFromStartDate <= ehr.wStartDate
									  AND @vToStartDate >= ehr.wEndDate
									)
								AND ( @vFromEndDate <= ehr.wEndDate
									  AND @vToEndDate >= ehr.wEndDate
									)
								AND ( @vStatusCount <= 0 
									  OR vs.SelectionItem IS NOT NULL
									)
				), tCount AS ( 
					SELECT   wRecordCount = COUNT(1) FROM tResult
                )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
            ORDER BY CASE WHEN CHARINDEX('||', @pSort) = 1
                         THEN tResult.wCrtDt
                    END DESC,
					CASE WHEN CHARINDEX('||', @pSort) = 1
                         THEN tResult.wRefNo
                    END DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		   FETCH NEXT @pPageSize ROWS ONLY
		   OPTION (RECOMPILE);
    END;