SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--exec [spq].[GetRollingCenterLst] null,10,'1000000001','20171123','20180417','','',20,1
CREATE PROCEDURE [spq].[GetRollingCenterLst]
    /*
		版面:一條龍管理 
	*/
    @pAgentCodeIn AS VARCHAR(14) = NULL,
    @pCompNo AS INT,
    @pStartDate AS DATETIME2,
    @pEndDate AS DATETIME2,
    @pRefNo AS VARCHAR(50),
    @pStatus AS CHAR(1),
    @pShowOutStanding AS CHAR(1), -- N = 全部, Y = 有資金來源未用
    @pPageSize INT = 20,
    @pPageNum INT = 1,
    @pCurrCode VARCHAR(3),
    @pRefTranNo AS VARCHAR(15) 


AS
--DECLARE
--@pAgentCodeIn AS VARCHAR(14) = NULL,
--@pCompNo AS INT = 70,
--@pStartDate AS DATETIME2 = '2019-05-16 08:07:10',
--@pEndDate AS DATETIME2 = '2019-05-18 00:00:00',
--@pRefNo AS VARCHAR(50) = '',
--@pStatus AS CHAR(1) = '',
--@pShowOutStanding AS CHAR(1) = 'N', -- N = 全部, Y = 有資金來源未用
--@pPageSize INT = 20,
--@pPageNum INT = 1,
--@pCurrCode VARCHAR(3) = '',
--@pRefTranNo AS VARCHAR(15) = ''

BEGIN

    SET NOCOUNT ON;

	DECLARE
	@sAgentCodeIn AS VARCHAR(14),
	@sCompNo AS INT,
	@sStartDate AS DATETIME2,
	@sEndDate AS DATETIME2,
	@sRefNo AS VARCHAR(50),
	@sStatus AS CHAR(1),
	@sShowOutStanding AS CHAR(1),
	@sPageSize INT = 20,
	@sPageNum INT = 1,
	@sCurrCode VARCHAR(3),
	@sRefTranNo AS VARCHAR(15) 

    SET @sAgentCodeIn = ISNULL(@pAgentCodeIn, '');
    SET @sCompNo = ISNULL(@pCompNo, 0);
    SET @sStartDate = ISNULL(@pStartDate, '0001-01-01');
    SET @sEndDate = ISNULL(@pEndDate, '9999-12-31');
    SET @sRefNo = ISNULL(@pRefNo, '');
    SET @sStatus = ISNULL(@pStatus, 'O');
    SET @sShowOutStanding = ISNULL(@pShowOutStanding, 'Y'); 
    SET @sPageSize = ISNULL(@pPageSize, 20);
    SET @sPageNum = ISNULL(@pPageNum, 1);
    SET @sCurrCode = ISNULL(@pCurrCode, '');
    SET @sRefTranNo = ISNULL(@pRefTranNo, '');


	WITH cteRollingOutstanding AS (
		SELECT wBatchGuid FROM eRollingCentreDtl 
		WHERE (@sShowOutStanding = 'Y' AND  wStatus = 'O' 
		AND wType IN (
		'ECHIP_B'
		,'EIOU'
		)) OR @sShowOutStanding = 'N'
	),cteRollingCenter_DateFilter AS (
		SELECT DISTINCT ercd.wBatchGuid 
		FROM dbo.eRollingCentreDtl ercd WITH (INDEX(PI_eRollingCentreDtl04))
		INNER JOIN cteRollingOutstanding  os
		ON os.wBatchGuid = ercd.wBatchGuid
		WHERE ercd.wCurDateTime >= @sStartDate 
			AND ercd.wCurDateTime <= @sEndDate
	),cteRollingCenter AS (
		SELECT rc.wBatchGuid ,     
		rc.wAgentCodeIn,
		rc.wCurrCode,
		rc.wRefNo,       
		rc.wSettleCurrCode,
		rc.wCompNo,
		rc.wUpdBy,
		rc.wUpdDt,
		MIN(CASE WHEN dtl.wType = 'ROLLING' THEN NULL ELSE dtl.wCurDateTime END) AS wStartTime,
		MIN(CASE WHEN dtl.wType = 'ROLLING' THEN dtl.wCurDateTime ELSE NULL END) AS wInTime,
		MAX(CASE WHEN dtl.wType = 'ROLLING' THEN dtl.wCurDateTime ELSE NULL END) AS wOutTime
		FROM cteRollingCenter_DateFilter df
		INNER JOIN eRollingCentre rc 
		ON df.wBatchGuid = rc.wBatchGuid
		INNER JOIN eRollingCentreDtl dtl WITH (INDEX(PI_eRollingCentreDtl04))
		ON rc.wBatchGuid = dtl.wBatchGuid
		WHERE rc.wPlayType IN ('A','P')
			AND (
				@sCompNo = 0
				OR rc.wCompNo = @sCompNo
			)
			AND
			(
				@sAgentCodeIn = ''
				OR rc.wAgentCodeIn = @sAgentCodeIn
			)			
			AND
			(
				@sRefNo = ''
				OR rc.wRefNo = @sRefNo
			)
			AND
			(
				@sCurrCode = ''
				OR rc.wCurrCode = @sCurrCode
			)
			AND
			(
				@sRefTranNo = ''
				OR dtl.wRefNo LIKE @sRefTranNo + '%'
			)
		GROUP BY rc.wBatchGuid,
		rc.wAgentCodeIn,
		rc.wCurrCode,
		rc.wRefNo,
		rc.wSettleCurrCode,
		rc.wCompNo,
		rc.wUpdBy,
		rc.wUpdDt
	)
	

	SELECT wBatchGuid,
		wAgentCodeIn,
		wCurrCode,
		wRefNo,
		wSettleCurrCode,
		wCompNo,
		wUpdBy,
		wUpdDt,
		wInTime,
		wOutTime
	INTO #sRollingCenterFilter
		FROM cteRollingCenter crcr
		WHERE
			ISNULL(crcr.wInTime, crcr.wStartTime) >= @sStartDate
			AND ISNULL(crcr.wOutTime, '0001-01-01') <= @sEndDate

	;WITH cteRCCapital
    AS (SELECT crcd.wBatchGuid,
               SUM(crcd.wAmount) AS wCaptialAmt,
               STUFF(
               (
                   SELECT ', ' + (CASE
                                      WHEN cType.wType IN ('CASH','CASH_CHIP','ECHIP_B') THEN
                                          N'現金'
                                      WHEN cType.wType IN ('EIOU','ESPIOU') THEN
                                          'Marker'
                                  END
                                 )
                   FROM eRollingCentreDtl cType
                   WHERE cType.wBatchGuid = crcd.wBatchGuid
                   GROUP BY (CASE
                                 WHEN cType.wType IN ('CASH','CASH_CHIP','ECHIP_B')  THEN
                                     N'現金'
                                 WHEN cType.wType IN ('EIOU','ESPIOU') THEN
                                     'Marker'
							END
                            )
                   ORDER BY (CASE
                                 WHEN cType.wType IN ('CASH','CASH_CHIP','ECHIP_B')  THEN
                                     N'現金'
                                 WHEN cType.wType IN ('EIOU','ESPIOU') THEN
                                     'Marker'
                             END
                            ) DESC
                   FOR XML PATH('')
               ),
               1,
               1,
               ''
                    ) AS wType
        FROM eRollingCentreDtl crcd
		INNER JOIN #sRollingCenterFilter cf
		ON crcd.wBatchGuid = cf.wBatchGuid
        WHERE crcd.wType IN ( 'CASH', 'CASH_CHIP', 'ECHIP_B', 'EIOU', 'ESPIOU' ) 
		AND crcd.wStatus <> 'V'
        GROUP BY crcd.wBatchGuid),
         cteRCRollingDetail
    AS (SELECT rcd.wBatchGuid,
               rcd.wRefNo,
               rcd_out.wStatus AS wStatus,
               MIN(rcd.wCurDateTime) AS wInTime,
               MAX(rcd.wCurDateTime) AS wOutTime
        FROM #sRollingCenterFilter cf
		INNER JOIN dbo.eRollingCentreDtl rcd
		ON cf.wBatchGuid = rcd.wBatchGuid
		LEFT JOIN eRollTran rcd_out
		ON rcd.wRefNo = rcd_out.wTranNo
        WHERE rcd.wType = 'ROLLING' 
		AND rcd.wStatus <> 'V' 
        GROUP BY rcd.wBatchGuid,
                 rcd.wRefNo,
				 rcd_out.wStatus),
         cteRCRolling
    AS (SELECT crcrcd.wBatchGuid,
               MAX(   CASE
                          WHEN crcrcd.wStatus = 'O' THEN
                              'O'
                          ELSE
                              'C'
                      END
                  ) AS wStatus,
               SUM(   CASE
                          WHEN crcrcd.wStatus = 'C' THEN
                              1
                          ELSE
                              0
                      END
                  ) AS wCompleteCnt,
               COUNT(1) AS wRowCnt,
               FORMAT(MIN(crcrcd.wInTime), 'yyyy-MM-dd hh:mm') AS wInTime,
               FORMAT(MAX(crcrcd.wOutTime), 'yyyy-MM-dd hh:mm') AS wOutTime,
               SUM(rt.wRollingKey) AS wRollingKey,
               SUM(rt.wRolling) AS wRolling
        FROM cteRCRollingDetail crcrcd
            LEFT JOIN eRollTran rt
                ON rt.wTranNo = crcrcd.wRefNo
        GROUP BY crcrcd.wBatchGuid),
         cteData
    AS (SELECT ma.wAgentCode_Display,
               ma.wCName,
               rc.wRefNo,
               rc.wCurrCode,
               COALESCE(crcr.wRollingKey, crcc.wCaptialAmt, 0) AS wRollingKey,
               ISNULL(crcc.wType, '') AS wType,
               ISNULL(crcr.wRolling, 0) AS wRolling,
               rc.wSettleCurrCode,
               ISNULL(crcr.wStatus, '') AS wStatus,
               crcr.wInTime,
               crcr.wOutTime,
               rc.wAgentCodeIn,
               rc.wBatchGuid,
			   rc.wCompNo,
			   rc.wUpdDt,
			   mUsr.wUsrId
        FROM #sRollingCenterFilter rc
            LEFT JOIN cteRCRolling crcr
                ON crcr.wBatchGuid = rc.wBatchGuid
            LEFT JOIN mAgent ma
                ON ma.wAgentCodeIn = rc.wAgentCodeIn
            LEFT JOIN cteRCCapital crcc
                ON crcc.wBatchGuid = rc.wBatchGuid
			LEFT JOIN mUsr
                ON mUsr.RowID = rc.wUpdBy
		WHERE
			@sStatus = ' '
			OR @sShowOutStanding = 'Y'
			OR crcr.wStatus = @sStatus
        ),cteCnt
    AS (SELECT COUNT(1) AS wRecordCount
        FROM cteData cd)
    SELECT cd.*,
           wRecordCount
    FROM cteData cd,
         cteCnt cc
    ORDER BY cd.wUpdDt DESC OFFSET @sPageSize * (@sPageNum - 1) ROWS FETCH NEXT @sPageSize ROWS ONLY;

	IF object_id('tempdb..#sRollingCenterFilter') IS NOT NULL
	DROP TABLE #sRollingCenterFilter
END;













GO
