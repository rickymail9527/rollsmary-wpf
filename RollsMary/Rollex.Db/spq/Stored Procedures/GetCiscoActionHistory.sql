
CREATE PROCEDURE [spq].[GetCiscoActionHistory]
    @pAgentCode AS NVARCHAR(20),
    @pTelExt_In AS VARCHAR(10),
    @pIsSuccess AS VARCHAR(1),
    @pDateFrom AS DATE,
    @pDateTo AS DATE,
    @pSort AS VARCHAR(200),
    @pPageNum AS INT,
    @pPageSize AS INT
AS
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    SET @pAgentCode = ISNULL(@pAgentCode, '');
    SET @pTelExt_In = ISNULL(@pTelExt_In, '');
    SET @pIsSuccess = ISNULL(@pIsSuccess, '');
    SET @pDateFrom = ISNULL(@pDateFrom, CAST('1900-01-01' AS DATE));
    SET @pDateTo = ISNULL(@pDateTo, CAST('1900-01-01' AS DATE));    
    
    SET @pSort = ISNULL(@pSort, 'DEFAULT');
    SET @pPageSize = ISNULL(@pPageSize, 0);
    SET @pPageNum = ISNULL(@pPageNum, 1);    

    IF @pPageSize <= 0
        SET @pPageSize = 0;

    WITH    cteRawData
              AS ( SELECT   a.wAgentCode AS agent_code,
                            a.wCName AS agent_name,
                            tr.wTelExt_In AS call_in_ext,
                            tr.wTelExt_Out AS call_out_ext,
                            pd.wStatusCode AS status_code,
                            pd.wUpdDt AS status_datetime,
                            CASE WHEN CHARINDEX(pd.wStatusCode, '|0005|0007|0015|') <> 0 THEN 'Y'
                                 ELSE 'N'
                            END AS is_success,
                            a.wLang1 AS lang,
                            lul.wTitle AS action_name,
                            tr.wKey AS request_guid,
                            tr.wTelNo AS telno,
                            tr.wHasIVR AS has_requested_ivr,
                            pd.wValue AS request_data
                            --pd.wDetails AS request_details
                   FROM     dbo.eTelRequest tr
                   INNER JOIN dbo.ePushData pd
                   ON       tr.wKey = pd.wKey
                            AND ( @pTelExt_In = ''
                                  OR tr.wTelExt_In = @pTelExt_In )
                            AND ( @pDateFrom = '1900-01-01'
                                  OR pd.wUpdDt >= @pDateFrom )
                            AND ( @pDateTo = '1900-01-01'
                                  OR pd.wUpdDt < DATEADD(DAY, 1, @pDateTo) )
                   INNER JOIN dbo.mAgent a
                   ON       tr.wAgentCodeIn = a.wAgentCodeIn
                            AND ( @pAgentCode = ''
                                  OR a.wAgentCode = @pAgentCode
                                  OR a.wAgentCode_Src = @pAgentCode
                                  OR a.wAgentCode_Old = @pAgentCode
                                  OR a.wAgentCode_Display = @pAgentCode )
                   LEFT JOIN dbo.mLookUpLang lul
                   ON       lul.wType = 'CISCO_STATUS'
                            AND lul.wCode = pd.wStatusCode),
            cteData
              AS ( SELECT   *
                   FROM     cteRawData crd
                   WHERE    @pIsSuccess = ''
                            OR crd.is_success = @pIsSuccess),
            cteCnt
              AS ( SELECT   COUNT(*) AS record_count
                   FROM     cteData cd)
        SELECT  *
        FROM    cteData cd,
                cteCnt cc
        ORDER BY cd.status_datetime DESC
                OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS

		    FETCH NEXT @pPageSize ROWS ONLY;
    RETURN 0;