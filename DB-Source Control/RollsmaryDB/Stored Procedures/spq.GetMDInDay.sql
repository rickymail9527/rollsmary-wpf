SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDInDay]
(
    @pYearMth AS VARCHAR (6),
    @pMinMeetTarget AS INT,
    @pAgentListXML XML
) AS
BEGIN
BEGIN
    SET NOCOUNT ON;

    DECLARE @sMtnLst TABLE
    (
    	wDate DATE
    );

    DECLARE @sStartDate DATE = '19000101', @sEndDate DATE = '19000131';
    DECLARE @sLoopStart INT = 0, @sLoopCnt INT = DATEDIFF(DAY,@sStartDate,@sEndDate), @sNow DATETIME2 = dbo.fnUTC8Now();
    
    SELECT @sStartDate = (DATEADD(mm, DATEDIFF(mm, 0, @pYearMth + '01'), 0));
    SELECT @sEndDate = (DATEADD(dd, -1, DATEADD(mm, DATEDIFF(mm, 0, @pYearMth + '01') + 1, 0)));

    --SELECT @sStartDate = DATEADD(DAY, 1, DATEADD(MONTH, -1, CAST(@pYearMth + '25' AS DATE)));
    --SELECT @sEndDate = CAST(@pYearMth + '25' AS DATE);
    
    DECLARE @sMinMeetTarget INT = @pMinMeetTarget;
    DECLARE @sDocHandle INT;


    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pAgentListXML
	    
    SELECT
	   *
    INTO #sAgentLst
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)WITH (wAgentCodeIn VARCHAR(14));
    
    DECLARE @sDate1 DATE  = @sStartDate
    DECLARE @sDate2 Date  = DATEADD(day, 1 ,@sStartDate)
    DECLARE @sDate3 Date  = DATEADD(day, 2 ,@sStartDate)
    DECLARE @sDate4 Date  = DATEADD(day, 3 ,@sStartDate)
    DECLARE @sDate5 Date  = DATEADD(day, 4 ,@sStartDate)
    DECLARE @sDate6 Date  = DATEADD(day, 5 ,@sStartDate)
    DECLARE @sDate7 Date  = DATEADD(day, 6 ,@sStartDate)
    DECLARE @sDate8 Date  = DATEADD(day, 7 ,@sStartDate)
    DECLARE @sDate9 Date  = DATEADD(day, 8 ,@sStartDate)
    DECLARE @sDate10 Date = DATEADD(day, 9 ,@sStartDate)
    DECLARE @sDate11 Date = DATEADD(day, 10,@sStartDate)
    DECLARE @sDate12 Date = DATEADD(day, 11,@sStartDate)
    DECLARE @sDate13 Date = DATEADD(day, 12,@sStartDate)
    DECLARE @sDate14 Date = DATEADD(day, 13,@sStartDate)
    DECLARE @sDate15 Date = DATEADD(day, 14,@sStartDate)
    DECLARE @sDate16 Date = DATEADD(day, 15,@sStartDate)
    DECLARE @sDate17 Date = DATEADD(day, 16,@sStartDate)
    DECLARE @sDate18 Date = DATEADD(day, 17,@sStartDate)
    DECLARE @sDate19 Date = DATEADD(day, 18,@sStartDate)
    DECLARE @sDate20 Date = DATEADD(day, 19,@sStartDate)
    DECLARE @sDate21 Date = DATEADD(day, 20,@sStartDate)
    DECLARE @sDate22 Date = DATEADD(day, 21,@sStartDate)
    DECLARE @sDate23 Date = DATEADD(day, 22,@sStartDate)
    DECLARE @sDate24 Date = DATEADD(day, 23,@sStartDate)
    DECLARE @sDate25 Date = DATEADD(day, 24,@sStartDate)
    DECLARE @sDate26 Date = DATEADD(day, 25,@sStartDate)
    DECLARE @sDate27 Date = DATEADD(day, 26,@sStartDate)
    DECLARE @sDate28 Date = DATEADD(day, 27,@sStartDate)
    DECLARE @sDate29 Date = DATEADD(day, 28,@sStartDate)
    DECLARE @sDate30 Date = DATEADD(day, 29,@sStartDate)
    DECLARE @sDate31 Date = DATEADD(day, 30,@sStartDate)
    
    
    WHILE @sLoopStart <= @sLoopCnt
    BEGIN
    	INSERT INTO @sMtnLst ( wDate )
    	VALUES  ( DATEADD(DAY,@sLoopStart,@sStartDate))
    
    	SET @sLoopStart = @sLoopStart + 1
    END
    
    CREATE TABLE #tmpRt (
    wAgentCodeIn varchar(14),
    wInDateTime DATE,
    wOutDateTime DATE
    );
    
    INSERT INTO #tmpRt
            ( wAgentCodeIn ,
              wInDateTime ,
              wOutDateTime
            )
    SELECT ert.wAgentCodeIn,ert.wInDateTime AS wInDateTime, ISNULL(ert.wOutDateTime, @sNow) AS wOutDateTime 
    FROM dbo.eRollTran ert 
    INNER JOIN #sAgentLst AS sal ON sal.wAgentCodeIn = ert.wAgentCodeIn
    WHERE ert.wDate BETWEEN @sStartDate AND @sEndDate
    
    SELECT DISTINCT rt.wAgentCodeIn,sml.wDate 
    INTO #tmpRtDate
    FROM #tmpRt rt
    INNER JOIN @sMtnLst sml
    ON sml.wDate >= rt.wInDateTime
    INNER JOIN #sAgentLst AS sal ON sal.wAgentCodeIn = rt.wAgentCodeIn
    AND sml.wDate <= rt.wOutDateTime    
    
    
    ;WITH cteAgent AS (
    	SELECT DISTINCT wAgentCodeIn FROM #tmpRt tr
    ),cteDate1 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate1
    ),cteDate2 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate2
    ),cteDate3 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate3
    ),cteDate4 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate4
    ),cteDate5 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate5
    ),cteDate6 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate6
    ),cteDate7 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate7
    ),cteDate8 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate8
    ),cteDate9 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate9
    ),cteDate10 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate10
    ),cteDate11 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate11
    ),cteDate12 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate12
    ),cteDate13 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate13
    ),cteDate14 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate14
    ),cteDate15 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate15
    ),cteDate16 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate16
    ),cteDate17 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate17
    ),cteDate18 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate18
    ),cteDate19 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate19
    ),cteDate20 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate20
    ),cteDate21 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate21
    ),cteDate22 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate22
    ),cteDate23 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate23
    ),cteDate24 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate24
    ),cteDate25 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate25
    ),cteDate26 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate26
    ),cteDate27 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate27
    ),cteDate28 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate28
    ),cteDate29 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate29
    ),cteDate30 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate30
    ),cteDate31 AS (
    	SELECT * FROM #tmpRtDate tr WHERE tr.wDate = @sDate31
    )
    
    SELECT ca.wAgentCodeIn
    , 0 AS wMaxCnt
    , 0 AS wMinMeetTarget
    , case when cd1.wAgentCodeIn  is not null then 1 else 0 end cd1
    , case when cd2.wAgentCodeIn  is not null then 1 else 0 end cd2
    , case when cd3.wAgentCodeIn  is not null then 1 else 0 end cd3
    , case when cd4.wAgentCodeIn  is not null then 1 else 0 end cd4
    , case when cd5.wAgentCodeIn  is not null then 1 else 0 end cd5
    , case when cd6.wAgentCodeIn  is not null then 1 else 0 end cd6
    , case when cd7.wAgentCodeIn  is not null then 1 else 0 end cd7
    , case when cd8.wAgentCodeIn  is not null then 1 else 0 end cd8
    , case when cd9.wAgentCodeIn  is not null then 1 else 0 end cd9
    , case when cd10.wAgentCodeIn is not null then 1 else 0 end cd10
    , case when cd11.wAgentCodeIn is not null then 1 else 0 end cd11
    , case when cd12.wAgentCodeIn is not null then 1 else 0 end cd12
    , case when cd13.wAgentCodeIn is not null then 1 else 0 end cd13
    , case when cd14.wAgentCodeIn is not null then 1 else 0 end cd14
    , case when cd15.wAgentCodeIn is not null then 1 else 0 end cd15
    , case when cd16.wAgentCodeIn is not null then 1 else 0 end cd16
    , case when cd17.wAgentCodeIn is not null then 1 else 0 end cd17
    , case when cd18.wAgentCodeIn is not null then 1 else 0 end cd18
    , case when cd19.wAgentCodeIn is not null then 1 else 0 end cd19
    , case when cd20.wAgentCodeIn is not null then 1 else 0 end cd20
    , case when cd21.wAgentCodeIn is not null then 1 else 0 end cd21
    , case when cd22.wAgentCodeIn is not null then 1 else 0 end cd22
    , case when cd23.wAgentCodeIn is not null then 1 else 0 end cd23
    , case when cd24.wAgentCodeIn is not null then 1 else 0 end cd24
    , case when cd25.wAgentCodeIn is not null then 1 else 0 end cd25
    , case when cd26.wAgentCodeIn is not null then 1 else 0 end cd26
    , case when cd27.wAgentCodeIn is not null then 1 else 0 end cd27
    , case when cd28.wAgentCodeIn is not null then 1 else 0 end cd28
    , case when cd29.wAgentCodeIn is not null then 1 else 0 end cd29
    , case when cd30.wAgentCodeIn is not null then 1 else 0 end cd30
    , case when cd31.wAgentCodeIn is not null then 1 else 0 end cd31
    INTO #tmpAgentMth
    FROM cteAgent ca
    LEFT JOIN cteDate1 cd1 ON ca.wAgentCodeIn = cd1.wAgentCodeIn
    LEFT JOIN cteDate2 cd2 ON ca.wAgentCodeIn = cd2.wAgentCodeIn
    LEFT JOIN cteDate3 cd3 ON ca.wAgentCodeIn = cd3.wAgentCodeIn
    LEFT JOIN cteDate4 cd4 ON ca.wAgentCodeIn = cd4.wAgentCodeIn
    LEFT JOIN cteDate5 cd5 ON ca.wAgentCodeIn = cd5.wAgentCodeIn
    LEFT JOIN cteDate6 cd6 ON ca.wAgentCodeIn = cd6.wAgentCodeIn
    LEFT JOIN cteDate7 cd7 ON ca.wAgentCodeIn = cd7.wAgentCodeIn
    LEFT JOIN cteDate8 cd8 ON ca.wAgentCodeIn = cd8.wAgentCodeIn
    LEFT JOIN cteDate9 cd9 ON ca.wAgentCodeIn = cd9.wAgentCodeIn
    LEFT JOIN cteDate10 cd10 ON ca.wAgentCodeIn = cd10.wAgentCodeIn
    LEFT JOIN cteDate11 cd11 ON ca.wAgentCodeIn = cd11.wAgentCodeIn
    LEFT JOIN cteDate12 cd12 ON ca.wAgentCodeIn = cd12.wAgentCodeIn
    LEFT JOIN cteDate13 cd13 ON ca.wAgentCodeIn = cd13.wAgentCodeIn
    LEFT JOIN cteDate14 cd14 ON ca.wAgentCodeIn = cd14.wAgentCodeIn
    LEFT JOIN cteDate15 cd15 ON ca.wAgentCodeIn = cd15.wAgentCodeIn
    LEFT JOIN cteDate16 cd16 ON ca.wAgentCodeIn = cd16.wAgentCodeIn
    LEFT JOIN cteDate17 cd17 ON ca.wAgentCodeIn = cd17.wAgentCodeIn
    LEFT JOIN cteDate18 cd18 ON ca.wAgentCodeIn = cd18.wAgentCodeIn
    LEFT JOIN cteDate19 cd19 ON ca.wAgentCodeIn = cd19.wAgentCodeIn
    LEFT JOIN cteDate20 cd20 ON ca.wAgentCodeIn = cd20.wAgentCodeIn
    LEFT JOIN cteDate21 cd21 ON ca.wAgentCodeIn = cd21.wAgentCodeIn
    LEFT JOIN cteDate22 cd22 ON ca.wAgentCodeIn = cd22.wAgentCodeIn
    LEFT JOIN cteDate23 cd23 ON ca.wAgentCodeIn = cd23.wAgentCodeIn
    LEFT JOIN cteDate24 cd24 ON ca.wAgentCodeIn = cd24.wAgentCodeIn
    LEFT JOIN cteDate25 cd25 ON ca.wAgentCodeIn = cd25.wAgentCodeIn
    LEFT JOIN cteDate26 cd26 ON ca.wAgentCodeIn = cd26.wAgentCodeIn
    LEFT JOIN cteDate27 cd27 ON ca.wAgentCodeIn = cd27.wAgentCodeIn
    LEFT JOIN cteDate28 cd28 ON ca.wAgentCodeIn = cd28.wAgentCodeIn
    LEFT JOIN cteDate29 cd29 ON ca.wAgentCodeIn = cd29.wAgentCodeIn
    LEFT JOIN cteDate30 cd30 ON ca.wAgentCodeIn = cd30.wAgentCodeIn
    LEFT JOIN cteDate31 cd31 ON ca.wAgentCodeIn = cd31.wAgentCodeIn
    
    UPDATE #tmpAgentMth SET cd2 = CASE WHEN cd2 = 0 THEN 0 ELSE cd1 + cd2 END
    UPDATE #tmpAgentMth SET cd3 = CASE WHEN cd3 = 0 THEN 0 ELSE cd2 + cd3 END
    UPDATE #tmpAgentMth SET cd4 = CASE WHEN cd4 = 0 THEN 0 ELSE cd3 + cd4 END
    UPDATE #tmpAgentMth SET cd5 = CASE WHEN cd5 = 0 THEN 0 ELSE cd4 + cd5 END
    UPDATE #tmpAgentMth SET cd6 = CASE WHEN cd6 = 0 THEN 0 ELSE cd5 + cd6 END
    UPDATE #tmpAgentMth SET cd7 = CASE WHEN cd7 = 0 THEN 0 ELSE cd6 + cd7 END
    UPDATE #tmpAgentMth SET cd8 = CASE WHEN cd8 = 0 THEN 0 ELSE cd7 + cd8 END
    UPDATE #tmpAgentMth SET cd9 = CASE WHEN cd9 = 0 THEN 0 ELSE cd8 + cd9 END
    UPDATE #tmpAgentMth SET cd10 = CASE WHEN cd10 = 0 THEN 0 ELSE cd9 + cd10 END
    UPDATE #tmpAgentMth SET cd11 = CASE WHEN cd11 = 0 THEN 0 ELSE cd10 + cd11 END
    UPDATE #tmpAgentMth SET cd12 = CASE WHEN cd12 = 0 THEN 0 ELSE cd11 + cd12 END
    UPDATE #tmpAgentMth SET cd13 = CASE WHEN cd13 = 0 THEN 0 ELSE cd12 + cd13 END
    UPDATE #tmpAgentMth SET cd14 = CASE WHEN cd14 = 0 THEN 0 ELSE cd13 + cd14 END
    UPDATE #tmpAgentMth SET cd15 = CASE WHEN cd15 = 0 THEN 0 ELSE cd14 + cd15 END
    UPDATE #tmpAgentMth SET cd16 = CASE WHEN cd16 = 0 THEN 0 ELSE cd15 + cd16 END
    UPDATE #tmpAgentMth SET cd17 = CASE WHEN cd17 = 0 THEN 0 ELSE cd16 + cd17 END
    UPDATE #tmpAgentMth SET cd18 = CASE WHEN cd18 = 0 THEN 0 ELSE cd17 + cd18 END
    UPDATE #tmpAgentMth SET cd19 = CASE WHEN cd19 = 0 THEN 0 ELSE cd18 + cd19 END
    UPDATE #tmpAgentMth SET cd20 = CASE WHEN cd20 = 0 THEN 0 ELSE cd19 + cd20 END
    UPDATE #tmpAgentMth SET cd21 = CASE WHEN cd21 = 0 THEN 0 ELSE cd20 + cd21 END
    UPDATE #tmpAgentMth SET cd22 = CASE WHEN cd22 = 0 THEN 0 ELSE cd21 + cd22 END
    UPDATE #tmpAgentMth SET cd23 = CASE WHEN cd23 = 0 THEN 0 ELSE cd22 + cd23 END
    UPDATE #tmpAgentMth SET cd24 = CASE WHEN cd24 = 0 THEN 0 ELSE cd23 + cd24 END
    UPDATE #tmpAgentMth SET cd25 = CASE WHEN cd25 = 0 THEN 0 ELSE cd24 + cd25 END
    UPDATE #tmpAgentMth SET cd26 = CASE WHEN cd26 = 0 THEN 0 ELSE cd25 + cd26 END
    UPDATE #tmpAgentMth SET cd27 = CASE WHEN cd27 = 0 THEN 0 ELSE cd26 + cd27 END
    UPDATE #tmpAgentMth SET cd28 = CASE WHEN cd28 = 0 THEN 0 ELSE cd27 + cd28 END
    UPDATE #tmpAgentMth SET cd29 = CASE WHEN cd29 = 0 THEN 0 ELSE cd28 + cd29 END
    UPDATE #tmpAgentMth SET cd30 = CASE WHEN cd30 = 0 THEN 0 ELSE cd29 + cd30 END
    UPDATE #tmpAgentMth SET cd31 = CASE WHEN cd31 = 0 THEN 0 ELSE cd30 + cd31 END
    
    ;WITH cteMaxCnt AS (
    SELECT wAgentCodeIn , MAX(wCnt) AS wMaxCnt,
    MIN(CASE WHEN wCnt >= @sMinMeetTarget THEN CAST(REPLACE(Cnt, 'cd', '') AS INT) ELSE 99999 END) AS wMinMeetTarget --Unable to meet target = 99999
    FROM #tmpAgentMth am
    UNPIVOT (wCnt FOR Cnt IN (
    cd1
    ,cd2
    ,cd3
    ,cd4
    ,cd5
    ,cd6
    ,cd7
    ,cd8
    ,cd9
    ,cd10
    ,cd11
    ,cd12
    ,cd13
    ,cd14
    ,cd15
    ,cd16
    ,cd17
    ,cd18
    ,cd19
    ,cd20
    ,cd21
    ,cd22
    ,cd23
    ,cd24
    ,cd25
    ,cd26
    ,cd27
    ,cd28
    ,cd29
    ,cd30
    ,cd31
    )) AS u
    GROUP BY u.wAgentCodeIn
    )
    
    UPDATE am SET am.wMaxCnt = mc.wMaxCnt,
    am.wMinMeetTarget = mc.wMinMeetTarget
    FROM #tmpAgentMth am
    INNER JOIN  cteMaxCnt mc
    ON am.wAgentCodeIn = mc.wAgentCodeIn
    
    SELECT * FROM #tmpAgentMth --WHERE wAgentCodeIn = '1000010250'
    
    DROP TABLE #tmpAgentMth
    DROP TABLE #tmpRtDate
    DROP TABLE #tmpRt
END
END


GO
