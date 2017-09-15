CREATE PROCEDURE [spq].[GetTaskSheetLst]
    (
      @pCompNo INT ,
      @pDepartmentCode VARCHAR(30) ,
      @pRelatedAgentCodeIn VARCHAR(14) ,
      @pDateFrom DATETIME2 ,
      @pDateTo DATETIME2 ,
      @pTaskType VARCHAR(30) ,
      @pStatus CHAR(1) ,
      @pLangCd VARCHAR(30) ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
        SET @pDateFrom = ISNULL(@pDateFrom, '0001-01-01');
        SET @pDateTo = ISNULL(@pDateTo, '9999-12-31');
        WITH    tResult
                  AS ( SELECT   ts.RowID ,
                                ts.wCompNo ,
                                ts.wCounterRid ,
                                ts.wDeptCd AS wDepartment , -- Please do not remove this alias which is used for custom query
                                ts.wUsrRid ,
                                ts.wDate ,
                                ts.wTaskType ,
                                ts.wSubTaskType ,
                                ts.wIsInhouse ,
                                ts.wContent ,
                                ts.wRemark ,
                                ts.wRelateAgentCodeIn ,
                                ts.wRelatedType ,
                                ts.wRelatedRid ,
                                ts.wHasDoc ,
                                ts.wStatus ,
                                ts.wCrtDt ,
                                ts.wUpdDt ,
                                wTaskTypeTitle = tst.wTitle ,
                                wSubTaskTypeTitle = tstSub.wTitle ,
                                CASE WHEN @pLangCd = 'en-GB' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-GB' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName ,
                                ts.wTaskSheetStatus ,
                                sc.wName AS wServiceCounterName ,
                                dbo.fnGetBookingRefNoByRelatedRid(ts.wRelatedType,
                                                              ts.wRelatedRid) AS wRelatedRidByNo ,
                                rAgent.wAgentCode_Display AS wReqAgentCode_Display
                       FROM     dbo.eTaskSheet ts
                                LEFT JOIN dbo.mServiceCounter sc ON sc.RowID = ts.wCounterRid
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ts.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ts.wCrtBy
                                LEFT JOIN dbo.mTaskSheetType tst ON ts.wTaskType = tst.wCode
                                                              AND ts.wDeptCd = tst.wDepartmentCode
                                LEFT JOIN dbo.mTaskSheetType tstSub ON ts.wSubTaskType = tstSub.wCode
                                                              AND tstSub.wParentCode = ts.wTaskType
                                                              AND ts.wDeptCd = tst.wDepartmentCode
                                LEFT JOIN [RollsMary].[dbo].[mAgent] rAgent ON rAgent.wAgentCodeIn = ts.wRelateAgentCodeIn
                       WHERE    ( @pCompNo = 0
                                  OR ts.wCompNo = @pCompNo
                                )
                                AND ( @pRelatedAgentCodeIn = ''
                                      OR ts.wRelateAgentCodeIn = @pRelatedAgentCodeIn
                                    )
                                AND ts.wCrtDt BETWEEN @pDateFrom AND @pDateTo
                                AND ( @pTaskType = ''
                                      OR ts.wTaskType = @pTaskType
                                    )
                                AND ( @pStatus = ' '
                                      OR ts.wStatus = @pStatus
                                    )
                                AND ( @pDepartmentCode = ''
                                      OR ts.wDeptCd = @pDepartmentCode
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
            ORDER BY tResult.wDate DESC ,
                    tResult.wCrtDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS FETCH NEXT @pPageSize
                    ROWS ONLY;
    END;