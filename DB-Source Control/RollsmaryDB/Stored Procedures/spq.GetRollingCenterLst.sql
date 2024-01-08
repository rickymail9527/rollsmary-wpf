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
	@pLocation AS VARCHAR(50),
    @pCompNo AS INT,
    @pStartDate AS DATETIME2,
    @pEndDate AS DATETIME2,
    @pRefNo AS VARCHAR(50),
    @pStatus AS CHAR(1),
    @pShowOutStanding AS CHAR(1), -- N = 全部, Y = 有資金來源未用
    @pPageSize INT = 20,
    @pPageNum INT = 1,
    @pCurrCode VARCHAR(3),
    @pRefTranNo AS VARCHAR(15), 
	@pCustomerRID AS BIGINT,
    @pDepositor AS NVARCHAR(50),
	@pSort VARCHAR(200) = NULL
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
		/*
		DECLARE @result TABLE (
			wAgentCode_Display NVARCHAR,
			wCName NVARCHAR,
			wRefNo VARCHAR,
			wCurrCode VARCHAR,
			wRollingKey NUMERIC,
			wType VARCHAR,
			wRolling NUMERIC,
			wSettleCurrCode VARCHAR,
			wStatus VARCHAR,
			wInTime VARCHAR,
			wOutTime VARCHAR,
			wAgentCodeIn VARCHAR,
			wBatchGuid VARCHAR,
			wCompNo INT,
			wUpdDt DATETIME2,
			wUsrId VARCHAR,
			wCustomerRid bigint,
			wDepositor nvarchar(50),
			wIsOneToOneProgram char(1),
			wRecordCount INT,
			wIsHiddenPlay char(1)
		)
		select * FROM @result
		return
		*/
	DECLARE
	@sAgentCodeIn AS VARCHAR(14),
	@sLocation AS VARCHAR(50),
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
	SET @sLocation = ISNULL(@pLocation, '');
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

	--default sorting
    IF ISNULL(@pSort, '') = ''
    BEGIN
        SET @pSort = ( SELECT TOP 1
                                wDefaultSort
                        FROM     mFunctionSort
                        WHERE    wFunctionCd = 'ROLLCENTERLST'
                        )
    END

	;WITH cteRollingOutstanding AS (
		SELECT ercd.wBatchGuid FROM eRollingCentreDtl AS ercd
		--OP#1066 多增加判斷eIOUTran，是否有還清的判斷，只要還清了就不撈出data
		INNER JOIN RollsMary.dbo.eIOUTran AS eiout ON ercd.wRefNo = eiout.wRefNo 
		WHERE (@sShowOutStanding = 'Y' AND  ercd.wStatus = 'O' 
		AND wType IN ('ECHIP_B','EIOU')
		AND (eiout.wTranType LIKE '%O%' AND eiout.wStatus <> 'C') --OP#1066 eIOUTran wStatus 'C'(已還清) 'O'(未還清)
		) OR @sShowOutStanding = 'N'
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
		MAX(CASE WHEN dtl.wType = 'ROLLING' THEN dtl.wCurDateTime ELSE NULL END) AS wOutTime,
		rc.wCustomerRid,
		rc.wDepositor,
		rc.wIsOneToOneProgram,
		ISNULL(rc.wIsHiddenPlay,'N') AS wIsHiddenPlay
		FROM cteRollingCenter_DateFilter df
		INNER JOIN eRollingCentre rc 
		ON df.wBatchGuid = rc.wBatchGuid
		INNER JOIN eRollingCentreDtl dtl WITH (INDEX(PI_eRollingCentreDtl04))
		ON rc.wBatchGuid = dtl.wBatchGuid
		INNER JOIN dbo.mCompany mc
		ON rc.wCompNo = mc.wCompNo
		WHERE rc.wPlayType = 'A'
			AND (@sLocation = ''
				OR mc.wLocation = @sLocation
			)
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
			) AND
			( ISNULL(@pCustomerRID,0)=0
		   	  OR rc.wCustomerRid=@pCustomerRID
			) AND
			( ISNULL(@pDepositor,'')=''
		   	  OR rc.wDepositor=@pDepositor
			)
		GROUP BY rc.wBatchGuid,
		rc.wAgentCodeIn,
		rc.wCurrCode,
		rc.wRefNo,
		rc.wSettleCurrCode,
		rc.wCompNo,
		rc.wUpdBy,
		rc.wUpdDt,
		rc.wCustomerRid,
		rc.wDepositor,
		rc.wIsOneToOneProgram,
		rc.wIsHiddenPlay
	)
	

	SELECT wBatchGuid,
		wAgentCodeIn,
		crcr.wCurrCode,
		wRefNo,
		wSettleCurrCode,
		crcr.wCompNo,
		crcr.wUpdBy,
		crcr.wUpdDt,
		wInTime,
		wOutTime,
		wCustomerRid,
		wDepositor,
		wIsOneToOneProgram,
		crcr.wIsHiddenPlay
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
               FORMAT(MIN(crcrcd.wInTime), 'yyyy-MM-dd HH:mm') AS wInTime,
               FORMAT(MAX(crcrcd.wOutTime), 'yyyy-MM-dd HH:mm') AS wOutTime,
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
			   curr.wCName AS wCurrName,
               COALESCE(crcr.wRollingKey, crcc.wCaptialAmt, 0) AS wRollingKey,
               ISNULL(crcc.wType, '') AS wType,
               ISNULL(crcr.wRolling, 0) AS wRolling,
               rc.wSettleCurrCode,
			   settleCurr.wCName AS wSettleCurrName,
               ISNULL(crcr.wStatus, '') AS wStatus,
			   CASE crcr.wStatus 
					WHEN 'O' THEN 1 
					WHEN 'C' THEN 2
				ELSE
					0
				END AS wStatusSort,
               crcr.wInTime,
               crcr.wOutTime,
               rc.wAgentCodeIn,
               rc.wBatchGuid,
			   rc.wCompNo,
			   comp.wCName AS wCompName,
			   rc.wUpdDt,
			   mUsr.wUsrId,
			   rc.wCustomerRid,
			   rc.wDepositor,
			   rc.wIsOneToOneProgram,
			   rc.wIsHiddenPlay
        FROM #sRollingCenterFilter rc
            LEFT JOIN cteRCRolling crcr
                ON crcr.wBatchGuid = rc.wBatchGuid
            LEFT JOIN mAgent ma
                ON ma.wAgentCodeIn = rc.wAgentCodeIn
            LEFT JOIN cteRCCapital crcc
                ON crcc.wBatchGuid = rc.wBatchGuid
			LEFT JOIN mUsr
                ON mUsr.RowID = rc.wUpdBy
			LEFT JOIN mCurrency curr
			ON rc.wCurrCode = curr.wCurrCode
			LEFT JOIN mCurrency settleCurr
			ON rc.wSettleCurrCode = settleCurr.wCurrCode
			LEFT JOIN mCompany comp
			ON rc.wCompNo = comp.wCompNo
		WHERE
			@sStatus = ' '
			OR @sShowOutStanding = 'Y'
			OR crcr.wStatus = @sStatus
        ),cteCnt
    AS (SELECT COUNT(1) AS wRecordCount
        FROM cteData cd)

    SELECT 
		wAgentCode_Display,
        wCName,
        wRefNo,
        wCurrCode,
        wRollingKey,
        wType,
        wRolling,
        wSettleCurrCode,
        wStatus,
        wInTime,
        wOutTime,
        wAgentCodeIn,
        wBatchGuid,
		wCompNo,
		wUpdDt,
		wUsrId,
		wCustomerRid,
		wDepositor,
		wIsOneToOneProgram,
		wRecordCount,
		cd.wIsHiddenPlay
    FROM cteData cd,
         cteCnt cc
    ORDER BY -- Sort More than one, First Sort = 1, Next Sort > 1
	CASE WHEN CHARINDEX('|wAgentCode_Display_DESC|', @pSort) = 1
			THEN cd.wAgentCode_Display
	END DESC ,
	CASE WHEN CHARINDEX('|wAgentCode_Display|', @pSort)  = 1
			THEN cd.wAgentCode_Display
	END,
		CASE WHEN CHARINDEX('|wCName_DESC|', @pSort)  = 1
			THEN cd.wCName
	END DESC ,
	CASE WHEN CHARINDEX('|wCName|', @pSort)  = 1
			THEN cd.wCName
	END,
	CASE WHEN CHARINDEX('|wRefNo_DESC|',@pSort)  = 1
		THEN cd.wRefNo
	END DESC,
	CASE WHEN CHARINDEX('|wRefNo|', @pSort)  = 1
		THEN cd.wRefNo
	END,
	CASE WHEN CHARINDEX('|wCurrName_DESC|',@pSort)  = 1
		THEN cd.wCurrName
	END DESC,
	CASE WHEN CHARINDEX('|wCurrName|', @pSort)  = 1
		THEN cd.wCurrName
	END,
	CASE WHEN CHARINDEX('|wRollingKey_DESC|',@pSort)  = 1
		THEN cd.wRollingKey
	END DESC,
	CASE WHEN CHARINDEX('|wRollingKey|', @pSort)  = 1
		THEN cd.wRollingKey
	END,
	CASE WHEN CHARINDEX('|wType_DESC|', @pSort)  = 1
		THEN cd.wType
	END DESC,
		CASE WHEN CHARINDEX('|wType|', @pSort)  = 1
		THEN cd.wType
	END,
	CASE WHEN CHARINDEX('|wRolling_DESC|',@pSort)  = 1
		THEN cd.wRolling
	END DESC,
	CASE WHEN CHARINDEX('|wRolling|', @pSort)  = 1
		THEN cd.wRolling
	END,
	CASE WHEN CHARINDEX('|wSettleCurrName_DESC|',@pSort)  = 1
		THEN cd.wSettleCurrName
	END DESC,
	CASE WHEN CHARINDEX('|wSettleCurrName|', @pSort)  = 1
		THEN cd.wSettleCurrName
	END,
	CASE WHEN CHARINDEX('|wStatus_DESC|',@pSort)  = 1
		THEN cd.wStatusSort
	END DESC,
	CASE WHEN CHARINDEX('|wStatus|', @pSort)  = 1
		THEN cd.wStatusSort
	END,
	CASE WHEN CHARINDEX('|wInTime_DESC|',@pSort)  = 1
		THEN cd.wInTime
	END DESC,
	CASE WHEN CHARINDEX('|wInTime|', @pSort)  = 1
		THEN cd.wInTime
	END,
	CASE WHEN CHARINDEX('|wUpdDt_DESC|',@pSort)  = 1
		THEN cd.wUpdDt
	END DESC,
	CASE WHEN CHARINDEX('|wUpdDt|', @pSort)  = 1
		THEN cd.wUpdDt
	END,
	CASE WHEN CHARINDEX('|wCompName_DESC|',@pSort)  = 1
		THEN cd.wCompName
	END DESC,
	CASE WHEN CHARINDEX('|wCompName|', @pSort)  = 1
		THEN cd.wCompName
	END,
	CASE WHEN CHARINDEX('|wIsHiddenPlay_DESC|', @pSort)  = 1
		THEN cd.wIsHiddenPlay
	END DESC,
	CASE WHEN CHARINDEX('|wIsHiddenPlay|', @pSort)  = 1
		THEN cd.wIsHiddenPlay
	END,
	-- Sort  more than one
	CASE WHEN CHARINDEX('|wAgentCode_Display_DESC|', @pSort) > 1
			THEN cd.wAgentCode_Display
	END DESC ,
	CASE WHEN CHARINDEX('|wAgentCode_Display|', @pSort)  > 1
			THEN cd.wAgentCode_Display
	END,
		CASE WHEN CHARINDEX('|wCName_DESC|', @pSort) > 1
			THEN cd.wCName
	END DESC ,
	CASE WHEN CHARINDEX('|wCName|', @pSort)  > 1
			THEN cd.wCName
	END,
	CASE WHEN CHARINDEX('|wRefNo_DESC|',@pSort)  > 1
		THEN cd.wRefNo
	END DESC,
	CASE WHEN CHARINDEX('|wRefNo|', @pSort)  > 1
		THEN cd.wRefNo
	END,
	CASE WHEN CHARINDEX('|wCurrName_DESC|',@pSort)  > 1
		THEN cd.wCurrName
	END DESC,
	CASE WHEN CHARINDEX('|wCurrName|', @pSort)  > 1
		THEN cd.wCurrName
	END,
	CASE WHEN CHARINDEX('|wRollingKey_DESC|',@pSort)  > 1
		THEN cd.wRollingKey
	END DESC,
	CASE WHEN CHARINDEX('|wRollingKey|', @pSort)  > 1
		THEN cd.wRollingKey
	END,
	CASE WHEN CHARINDEX('|wType_DESC|', @pSort)  > 1
		THEN cd.wType
	END DESC,
		CASE WHEN CHARINDEX('|wType|', @pSort)  > 1
		THEN cd.wType
	END,
	CASE WHEN CHARINDEX('|wRolling_DESC|',@pSort) > 1
		THEN cd.wRolling
	END DESC,
	CASE WHEN CHARINDEX('|wRolling|', @pSort)  > 1
		THEN cd.wRolling
	END,
	CASE WHEN CHARINDEX('|wSettleCurrName_DESC|',@pSort) > 1
		THEN cd.wSettleCurrName
	END DESC,
	CASE WHEN CHARINDEX('|wSettleCurrName|', @pSort) > 1
		THEN cd.wSettleCurrName
	END,
	CASE WHEN CHARINDEX('|wStatus_DESC|',@pSort) > 1
		THEN cd.wStatusSort
	END DESC,
	CASE WHEN CHARINDEX('|wStatus|', @pSort) > 1
		THEN cd.wStatusSort
	END,
	CASE WHEN CHARINDEX('|wInTime_DESC|',@pSort) > 1
		THEN cd.wInTime
	END DESC,
	CASE WHEN CHARINDEX('|wInTime|', @pSort) > 1
		THEN cd.wInTime
	END,
	CASE WHEN CHARINDEX('|wUpdDt_DESC|',@pSort) > 1
		THEN cd.wUpdDt
	END DESC,
	CASE WHEN CHARINDEX('|wUpdDt|', @pSort) > 1
		THEN cd.wUpdDt
	END,
	CASE WHEN CHARINDEX('|wCompName_DESC|',@pSort) > 1
		THEN cd.wCompName
	END DESC,
	CASE WHEN CHARINDEX('|wCompName|', @pSort) > 1
		THEN cd.wCompName
	END,
	CASE WHEN CHARINDEX('|wIsHiddenPlay_DESC|', @pSort) > 1
		THEN cd.wCompName
	END DESC,
	CASE WHEN CHARINDEX('|wIsHiddenPlay|', @pSort) > 1
		THEN cd.wIsHiddenPlay
	END

	OFFSET @sPageSize * (@sPageNum - 1) ROWS FETCH NEXT @sPageSize ROWS ONLY;

	IF object_id('tempdb..#sRollingCenterFilter') IS NOT NULL
	DROP TABLE #sRollingCenterFilter
END;














GO
