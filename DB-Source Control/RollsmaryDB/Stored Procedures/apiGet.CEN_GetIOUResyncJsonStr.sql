SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[CEN_GetIOUResyncJsonStr] @pRefNo NVARCHAR(MAX)
AS
    BEGIN
     
        DECLARE @_Xml AS XML ,
            @_RefNo VARCHAR(15) ,
            @_LoopStart INT ,
            @_tmpJsonStr NVARCHAR(MAX);
        CREATE TABLE #_ResyncDataSet
            (
              location NVARCHAR(30) ,
              person_code NVARCHAR(20) ,
              person_name NVARCHAR(30) ,
              person_id_type VARCHAR(50) ,
              person_id_no VARCHAR(50) ,
              person_birthdate DATE ,
              marker_refno VARCHAR(15) ,
              [datetime] DATETIME2 ,
              [type] NVARCHAR(30) ,
              currency VARCHAR(3) ,
              amount NUMERIC(18, 4) ,
              outstanding NUMERIC(18, 4)
            );
	
        CREATE TABLE #_RefNoList
            (
              RowId INT IDENTITY(1, 1) ,
              item NVARCHAR(4000) ,
              CONSTRAINT pk_RefNoRowId PRIMARY KEY ( RowId )
            );

        INSERT  #_RefNoList
                ( item
                )
                SELECT  item
                FROM    dbo.fnSplit(@pRefNo, ',');

        CREATE TABLE #_IOUBuffer
            (
              wRowNum BIGINT ,
              [wRefNo] [VARCHAR](15) COLLATE SQL_Latin1_General_CP1_CI_AS ,
              [wCurDateTime] [DATETIME2] NOT NULL ,
              [wTranType] [VARCHAR](5) COLLATE SQL_Latin1_General_CP1_CI_AS
                                       NOT NULL ,
              [wCurrCode] [VARCHAR](3) COLLATE SQL_Latin1_General_CP1_CI_AS
                                       NOT NULL ,
              [wAmount] [NUMERIC](18, 4) NULL ,
              CONSTRAINT pk_IOUBufferRefNo PRIMARY KEY ( wRowNum )
            );
        CREATE TABLE #_IOU
            (
              wRowNum BIGINT ,
              [wRefNo] [VARCHAR](15) COLLATE SQL_Latin1_General_CP1_CI_AS ,
              [wCurDateTime] [DATETIME2] NOT NULL ,
              [wTranType] [VARCHAR](5) COLLATE SQL_Latin1_General_CP1_CI_AS
                                       NOT NULL ,
              [wCurrCode] [VARCHAR](3) COLLATE SQL_Latin1_General_CP1_CI_AS
                                       NOT NULL ,
              [wAmount] [NUMERIC](18, 4) NULL ,
              CONSTRAINT pk_IOURefNo PRIMARY KEY ( wRowNum )
            );
        
        CREATE NONCLUSTERED INDEX IX_IOUCurDateTime
        ON #_IOUBuffer
        ([wCurDateTime] ASC );
        CREATE INDEX IX_RefNo
        ON #_IOUBuffer (wRefNo)
        INCLUDE (wRowNum, wTranType,wCurDateTime,wCurrCode,wAmount);
         
        INSERT  INTO #_IOUBuffer
                ( wRowNum ,
                  wRefNo ,
                  wAmount ,
                  wTranType ,
                  wCurrCode ,
                  wCurDateTime 			
                )
                SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY iou.wCurDateTime ) ,
                        iou.wRefNo ,
                        iou.wAmount ,
                        iou.wTranType ,
                        iou.wCurrCode ,
                        iou.wCurDateTime
                FROM    dbo.eIOUTran iou
                WHERE   iou.wStatus = 'O';

        SET @_LoopStart = 1;
        WHILE EXISTS ( SELECT   RowId ,
                                item
                       FROM     #_RefNoList
                       WHERE    RowId = @_LoopStart )
            BEGIN

                SELECT  @_RefNo = CAST(item AS VARCHAR(15))
                FROM    dbo.fnSplit(@pRefNo, ',')
                WHERE   RowId = @_LoopStart;
               
                INSERT  INTO #_IOU
                        ( wRowNum ,
                          wRefNo ,
                          wAmount ,
                          wTranType ,
                          wCurrCode ,
                          wCurDateTime 			
                        )
                        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY iou.wCurDateTime ) ,
                                iou.wRefNo ,
                                iou.wAmount ,
                                iou.wTranType ,
                                iou.wCurrCode ,
                                iou.wCurDateTime
                        FROM    #_IOUBuffer iou
                        WHERE   iou.wRefNo = @_RefNo;
                WITH    cteIOUReport
                          AS ( SELECT   wRowNum ,
                                        wRefNo ,
                                        wAmount ,
                                        CAST(wAmount AS NUMERIC(18, 4)) AS outstanding ,
                                        [type] = CASE WHEN wTranType LIKE '%O'
                                                      THEN 'ISSUE'
                                                      WHEN wTranType LIKE '%R'
                                                      THEN 'SETTLE'
                                                 END ,
                                        wCurDateTime
                               FROM     #_IOU
                               WHERE    #_IOU.wRowNum = 1
                               UNION ALL
                               SELECT   i.wRowNum ,
                                        i.wRefNo ,
                                        i.wAmount ,
                                        outstanding = CAST(CASE
                                                              WHEN i.wTranType LIKE '%O'
                                                              THEN r.outstanding
                                                              + i.wAmount
                                                              WHEN i.wTranType LIKE '%R'
                                                              THEN r.outstanding
                                                              - i.wAmount
                                                           END AS NUMERIC(18,
                                                              4)) ,
                                        [type] = CASE WHEN i.wTranType LIKE '%O'
                                                      THEN 'ISSUE'
                                                      WHEN i.wTranType LIKE '%R'
                                                      THEN 'SETTLE'
                                                 END ,
                                        i.wCurDateTime
                               FROM     #_IOU i
                                        INNER JOIN cteIOUReport r ON i.wRowNum = r.wRowNum
                                                              + 1
                             )
                    INSERT  INTO #_ResyncDataSet
                            SELECT  c.wCName AS location ,
                                    a.wAgentCode AS person_code ,
                                    a.wCName AS person_name ,
                                    a.wIDType AS person_id_type ,
                                    a.wIDNo AS person_id_no ,
                                    a.wBirthDate AS person_birthdate ,
                                    iou.wRefNo AS marker_refno ,
                                    iou.wCurDateTime AS [datetime] ,
                                    r.[type] ,
                                    iou.wCurrCode AS currency ,
                                    r.wAmount AS amount ,
                                    r.outstanding
                            FROM    cteIOUReport r
                                    INNER JOIN dbo.eIOUTran iou ON iou.wRefNo = r.wRefNo
                                                              AND iou.wCurDateTime = r.wCurDateTime
                                                              AND iou.wStatus = 'O'
                                    LEFT OUTER  JOIN dbo.mAgent a ON a.wAgentCodeIn = iou.wAgentCodeIn
                                                              AND a.wStatus = 'A'
                                    LEFT OUTER	  JOIN dbo.mCompany c ON c.wCompNo = iou.wCompNo
                                                              AND c.wStatus = 'A';
                TRUNCATE TABLE #_IOU;
                SET @_LoopStart = @_LoopStart + 1;
            END;
       

        SET @_Xml = ( SELECT    *
                      FROM      #_ResyncDataSet
                    FOR
                      XML PATH('marker')
                    );
        SELECT  @_tmpJsonStr = dbo.fn_XmlToJson(@_Xml);

        SET @_Xml = ( SELECT    'SUNCITY' AS junket_code ,
                                '<!--Marker-->' AS marker
                    FOR
                      XML PATH('resync_marker_detail')
                    );
        SELECT  @_tmpJsonStr = REPLACE(dbo.fn_XmlToJson(@_Xml),
                                       '"<!--Marker-->"',
                                       '[' + @_tmpJsonStr + ']');


        SELECT  @_tmpJsonStr AS wJsonStr;
      
        IF OBJECT_ID('tempdb..#_ResyncDataSet') IS NOT NULL
            DROP TABLE #_ResyncDataSet;
        IF OBJECT_ID('tempdb..#_RefNoList') IS NOT NULL
            DROP TABLE #_RefNoList;
        IF OBJECT_ID('tempdb..#_IOU') IS NOT NULL
            DROP TABLE #_IOU;
        IF OBJECT_ID('tempdb..#_IOUBuffer') IS NOT NULL
            BEGIN
                DROP INDEX   IX_IOUCurDateTime  ON #_IOUBuffer;
                DROP INDEX    IX_RefNo ON #_IOUBuffer;
                DROP TABLE #_IOUBuffer;
            END;
    END;

   
GO
GRANT EXECUTE ON  [apiGet].[CEN_GetIOUResyncJsonStr] TO [ITUserSU]
GO
