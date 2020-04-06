SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetCardCodeV2]
(
    @pCompNo AS INT,
    @pAgentCodeIn AS VARCHAR(14),
    @pType AS VARCHAR(10),
    @pRefNo AS VARCHAR(20),
    @pUsingCardCodeXML AS XML
--,@pPrefix AS VARCHAR(10) 
)
AS
BEGIN
    --SET NOCOUNT ON added to prevent extra result sets from
    --interfering with SELECT statements.
    SET NOCOUNT ON;

    --exec [spq].[GetCardCode] 30, '1000048634', '', ''

    --SELECT 
    --CAST('' AS NVARCHAR(10)) AS wCardCode,
    --CAST('' as char(1)) as wIsNewCode
    --RETURN 

    ----------------------------------------------------
    ------- Ａ數：Ａ－＞Ｚ，Ｂ數： Ｘａ－＞Ｘｚ， 營運： Ｙａ－＞Ｙｚ
    ----------------------------------------------------

    CREATE TABLE #sCardCodeList
    (
        wCompNo INT,
        wCardCode NVARCHAR(10),
        RowID BIGINT,
        wCardCode_Len INT,
        wGameType CHAR(1)
    );

    DECLARE @sDocHandle INT;
    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pUsingCardCodeXML;

    INSERT INTO #sCardCodeList
    SELECT wCompNo,
           wCardCode,
           RowID,
           LEN(REPLACE(wCardCode, 'R', '')) AS wCardCode_Len,
           CASE WHEN wCardCode LIKE '%Y' THEN 'Y' ELSE ISNULL(wGameType, '') END
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            wCompNo INT,
            wCardCode NVARCHAR(10),
            RowID BIGINT,
            wCardCode_Len INT,
            wGameType CHAR(1)
        );


    WITH cteAllRollTran
    AS (SELECT RowID,
               wAgentCodeIn,
               wCompNo,
               wCardCode,
               wRefNoOperate,
               wRefNoForeign,
               wRefNoBPlay,
               wTelbSessionID,
               wStatus
        FROM dbo.eRollTran WITH (NOLOCK))

    INSERT INTO #sCardCodeList
    SELECT rt.wCompNo,
           rt.wCardCode,
           rt.RowID,
           LEN(REPLACE(rt.wCardCode, 'R', '')) AS wCardCode_Len,
           CASE
               WHEN ISNULL(rt.wRefNoOperate, '') != '' THEN
                   'Y'
               WHEN ISNULL(rt.wRefNoForeign, '') != '' THEN
                   'F'
               WHEN ISNULL(rt.wRefNoBPlay, '') != '' THEN
                   'X'
               WHEN ISNULL(rt.wTelbSessionID, '') != '' THEN
                   'T'
               ELSE
                   ''
           END AS wGameType
    FROM cteAllRollTran rt
    WHERE rt.wCompNo = @pCompNo
          AND rt.wAgentCodeIn = @pAgentCodeIn
          AND rt.wStatus = 'O';


    SELECT TOP 1
           mc.wCardCode,
           'Y' AS wIsNewCode
    FROM mRollCardCombo mc
        LEFT JOIN #sCardCodeList sc
            ON mc.wCardCode = sc.wCardCode
    WHERE sc.wCardCode IS NULL
          AND
          (
              (
                  @pType = 'APLAY_CNY'
                  AND mc.wCardCode LIKE '%R'
				  AND mc.wCardCode NOT IN  ('R','Y','X','T','F')
              )
              OR
              (
                  @pType <> 'APLAY_CNY'
                  AND mc.wCardCode NOT LIKE '%R'
				  AND mc.wCardCode NOT IN  ('Y','X','T','F')
              )
          )
		  AND (
				(
					@pType = 'BPLAY'
					AND mc.wCardCode LIKE '%X'
					AND mc.wCardCode != 'AX'
					)
				OR (
					@pType = 'BPLAY_CNY'
					AND mc.wCardCode LIKE '%RX'
					AND mc.wCardCode != 'ARX'
					)
				OR (
					@pType NOT IN ('BPLAY','BPLAY_CNY')
					AND mc.wCardCode NOT LIKE '%X%'
					)
				)
		  AND (
			  (mc.wCardCode NOT LIKE '%Y%' AND @pType NOT IN ('OPERATE','OPERATE_R')) 
			  OR (@pType = 'OPERATE' AND mc.wCardCode LIKE '%Y' AND mc.wCardCode != 'Y') 
			  OR (@pType = 'OPERATE_R' AND mc.wCardCode LIKE '%RY' AND mc.wCardCode <> 'RY')
		  )
		  AND mc.wCardCode NOT LIKE '%Z%'
    ORDER BY mc.RowId;

    IF OBJECT_ID('tempdb..#sCardCodeList') IS NOT NULL
        DROP TABLE #sCardCodeList;

END;







GO
