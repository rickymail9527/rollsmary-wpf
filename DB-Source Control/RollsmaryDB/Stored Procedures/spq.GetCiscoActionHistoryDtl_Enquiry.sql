SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCiscoActionHistoryDtl_Enquiry]
/*
	版面：電話記錄查詢 -> 詳情
	EXEC [spq].[GetCiscoActionHistoryDtl_Enquiry] '26366ecc-0475-45c0-b8a7-c1e828225524','',1,9999	
	 EXEC [spq].[GetCiscoActionHistoryDtl_Enquiry]  '7f4149d5-c740-4818-903f-4b8046b315eb','',1,9999	
	Update 2018-06-28 11:49 加入OP#19745 新IVR ACTION流程
*/  @pGuid AS VARCHAR(200) ,
    @pSort AS VARCHAR(200) ,
    @pPageNum AS INT ,
    @pPageSize AS INT
AS
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	
    
    SET @pSort = ISNULL(@pSort, 'DEFAULT');
    SET @pPageSize = ISNULL(@pPageSize, 0);
    SET @pPageNum = ISNULL(@pPageNum, 1);    

    IF @pPageSize <= 0
        SET @pPageSize = 0;

		
    WITH cteAllTelRequest AS (
					SELECT etr.RowID, etr.wKey, etr.wAgentCodeIn, etr.wType, etr.wTelExt_In, etr.wTelExt_Out, etr.wTelNo, etr.wHasIVR, etr.wDuration, etr.wStatus,
					CASE WHEN etr.wType IN ('CLICK_TO_DIAL','CALLER_DISPLAY') THEN 'TEL'
					WHEN etr.wType = 'IVR_PARTIAL' AND ISNULL(etr.wTelNo, '') = '' THEN 'IPAD3BO'
					ELSE 'SUN' END AS wDevice
					FROM dbo.eTelRequest AS etr WITH (nolock)
					UNION ALL
					SELECT vtr.RowID, vtr.wKey, vtr.wAgentCodeIn, vtr.wType, vtr.wTelExt_In, vtr.wTelExt_Out, vtr.wTelNo, vtr.wHasIVR, vtr.wDuration, vtr.wStatus,
					CASE WHEN vtr.wType IN ('CLICK_TO_DIAL','CALLER_DISPLAY') THEN 'TEL'
					WHEN vtr.wType = 'IVR_PARTIAL' AND ISNULL(vtr.wTelNo, '') = '' THEN 'IPAD3BO'
					ELSE 'SUN' END AS wDevice 
					FROM arch.vwTelRequest AS vtr WITH (nolock)
				), 
			cteAllPushData AS (
				SELECT epd.wTarget, epd.wValue, epd.wStatusCode, epd.wDetails, epd.wUpdDt, epd.wKey FROM dbo.ePushData AS epd
				UNION ALL
				SELECT vpd.wTarget, vpd.wValue, vpd.wStatusCode, vpd.wDetails, vpd.wUpdDt, vpd.wKey FROM arch.vwPushData AS vpd
			), cteData
              AS ( SELECT   tr.RowID ,
                            tr.wKey ,
                            tr.wAgentCodeIn ,
                            a.wCName AS wAgentCName ,
                            a.wEName AS wAgentEName ,
							a.wAgentCode_Display,
							tr.wDevice,
                            tr.wType ,
                            tr.wTelExt_In ,
                            tr.wTelExt_Out ,
                            tr.wTelNo ,
                            tr.wHasIVR ,
                            tr.wDuration ,
                            tr.wStatus ,
                            pd.wTarget ,                            
                            pd.wValue ,
                            CASE WHEN pd.wStatusCode = '0006' THEN pd.wDetails ELSE '' END AS wDetails,
                            pd.wStatusCode ,
                            CASE WHEN pd.wStatusCode = '0005' THEN 'Y'
                                 ELSE CASE WHEN pd.wStatusCode IN ( '0006',
                                                              '2000', '2001',
                                                              '2002', '2003',
                                                              '2004', '2005' )
                                           THEN 'N'
                                           ELSE ''
                                      END
                            END AS wIVRResult,
                            pd.wUpdDt
                   FROM     cteAllTelRequest tr
                            LEFT JOIN cteAllPushData pd ON tr.wKey = pd.wKey AND tr.wDevice = 'TEL'
                            LEFT JOIN dbo.mAgent a ON a.wAgentCodeIn = tr.wAgentCodeIn
                                                      AND a.wStatus = 'A'
					WHERE tr.wKey = @pGuid AND tr.wDevice = 'TEL'

					UNION ALL

					--APPS / IPAD3BO
					SELECT   tr.RowID ,
                            tr.wKey ,
                            tr.wAgentCodeIn ,
                            a.wCName AS wAgentCName ,
                            a.wEName AS wAgentEName ,
							a.wAgentCode_Display,
							tr.wDevice,
                            tr.wType ,
                            tr.wTelExt_In ,
                            tr.wTelExt_Out ,
                            tr.wTelNo ,
                            CASE WHEN eaatd.wProcessID = 'RESPONSE_CHECKING_PASS' THEN 'Y' ELSE 'N' END AS wHasIVR ,
                            tr.wDuration ,
                            tr.wStatus ,
                            '' AS wTarget ,                            
                            '' AS wValue ,
                            '' AS wDetails,
							CASE 
								WHEN eaatd.wProcessID = 'REQUEST' THEN '1200'
								WHEN eaatd.wProcessID = 'REQUEST_CHECKING' THEN '0002'
								WHEN eaatd.wProcessID = 'RESPONSE_FAIL' THEN '0006'
								WHEN eaatd.wProcessID = 'RESPONSE_FAIL_IVR' THEN '0006'
								WHEN eaatd.wProcessID = 'RESPONSE_CHECKING_PASS' THEN '0007'
							END AS wStatusCode ,
                            CASE WHEN eaatd.wProcessID = 'RESPONSE_CHECKING_PASS' THEN 'Y' ELSE ''END AS wIVRResult,
                            eaatd.wStartDateTime AS wUpdDt
                   FROM     cteAllTelRequest tr
							INNER JOIN dbo.eApiAuthTran eaat
								ON tr.wKey = eaat.wReferGuid
								   AND tr.wDevice = eaat.wType
							INNER JOIN dbo.eApiAuthTranDtl eaatd
								ON eaat.RowID = eaatd.wRefRowID

                            LEFT JOIN dbo.mAgent a 
							ON a.wAgentCodeIn = tr.wAgentCodeIn
                              AND a.wStatus = 'A'
					WHERE tr.wKey = @pGuid 
					AND tr.wDevice IN ('IPAD3BO','SUN')
					AND eaatd.wProcessID IN (
						'REQUEST',
						'REQUEST_CHECKING',
						'RESPONSE_FAIL' ,
						'RESPONSE_FAIL_IVR',
						'RESPONSE_CHECKING_PASS'
					)

					UNION ALL

					--OP#19745 新IVR ACTION流程 2018-06-28 11:49
					SELECT 	ivr.RowID,
							ivr.wGuid AS wKey,
							ivr.wAgentCodeIn,
							a.wCName AS wAgentCName,
							a.wEName AS wAgentEName,
							a.wAgentCode_Display,
							'TEL' AS wDevice,
							'IVR_VERIFY_TO_PLAY_ACTION' AS wType,
							ivr.wTelExt_In,
							'' AS wTelExt_Out,
							''  AS wTelNo,
							CONVERT(CHAR(1),'') AS wHasIVR,
							0 AS wDuration,
							ivr.wStatus,
							'' AS wTarget,
							'' AS wValue,
							'' AS wDetails,
							'' AS wStatusCode,
							'' AS wIVRResult,
							ivr.wUpdDt
						FROM  dbo.eIVRActionVerifyRequest  ivr LEFT JOIN
                              dbo.mAgent a ON ivr.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A'
						WHERE ivr.wGuid = @pGuid
					
                 ),
            cteCnt
              AS ( SELECT   COUNT(*) AS record_count
                   FROM     cteData cd
                 )
        SELECT  *
        FROM    cteData cd ,
                cteCnt cc
        ORDER BY cd.wUpdDt DESC
                OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS	

	FETCH NEXT @pPageSize ROWS ONLY;
	--WITH RECOMPILE;


    IF OBJECT_ID('tempdb..#sTelRequest') IS NOT NULL
        DROP TABLE #sTelRequest;		
	
    RETURN 0;







GO
