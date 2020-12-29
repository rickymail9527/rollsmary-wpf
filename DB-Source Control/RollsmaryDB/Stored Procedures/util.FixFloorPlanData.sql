SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[FixFloorPlanData]
(
    /*
   版面：Fix場面平面圖座位有重複或缺少的Data

   EXEC [util].[FixFloorPlanData] 0,'Y'
*/
    @pCompNo INT = 0, --需要處理的CompNo, 0所有
    @pTryRun CHAR(1)  -- Y/N  Y: 不提交，N 提交
)
AS

BEGIN
    --SET NOCOUNT ON;
    --DECLARE @pCompNo INT = 0,   --需要處理的CompNo, 0所有
    --	      @pIsTryRun BIT = 1

    DECLARE @sFloorPlanToFix TABLE
    (
        wCompNo INT,
        wTableCodeIn BIGINT,
        SeatNo INT,
        SeatCount INT
    );
    --查找座位有重複或缺少的數據
    INSERT INTO @sFloorPlanToFix
    (
        wCompNo,
        wTableCodeIn,
        SeatNo,
        SeatCount
    )
    SELECT t.wCompNo,
           t.wTableCodeIn,
           se.SeatNo,
           ISNULL(fp.SeatCount, 0) AS SeatCount
    FROM dbo.mTable t
        LEFT JOIN
        (
            SELECT 1 AS SeatNo
            UNION ALL
            SELECT 2
            UNION ALL
            SELECT 3
            UNION ALL
            SELECT 5
            UNION ALL
            SELECT 6
            UNION ALL
            SELECT 7
            UNION ALL
            SELECT 8
            UNION ALL
            SELECT 9
        ) se
            ON 1 = 1
        LEFT JOIN
        (
            SELECT wRefRID,
                   wObjectId,
                   COUNT(1) SeatCount
            FROM dbo.mFloorPlan
            WHERE wType = 'PLACE_SEAT'
            GROUP BY wRefRID,
                     wObjectId
        ) fp
            ON t.wTableCodeIn = fp.wRefRID
               AND fp.wObjectId = se.SeatNo
        LEFT JOIN
        (
            SELECT wRefRID,
                   COUNT(1) TableCount
            FROM dbo.mFloorPlan
            WHERE wType = 'PLACE_TABLE'
            GROUP BY wRefRID
        ) fp2
            ON t.wTableCodeIn = fp2.wRefRID
    WHERE t.wStatus = 'O'
          AND
          (
              @pCompNo = 0
              OR t.wCompNo = @pCompNo
          )
          AND ISNULL(fp.SeatCount, 0) <> 1
          AND ISNULL(fp2.TableCount, 0) <> 0
    UNION ALL
    SELECT t.wCompNo,
           t.wTableCodeIn,
           0 AS SeatNo,
           ISNULL(fp2.TableCount, 0) AS SeatCount
    FROM dbo.mTable t
        LEFT JOIN
        (
            SELECT wRefRID,
                   COUNT(1) TableCount
            FROM dbo.mFloorPlan
            WHERE wType = 'PLACE_TABLE'
            GROUP BY wRefRID
        ) fp2
            ON t.wTableCodeIn = fp2.wRefRID
    WHERE t.wStatus = 'O'
          AND
          (
              @pCompNo = 0
              OR t.wCompNo = @pCompNo
          )
          AND ISNULL(fp2.TableCount, 0) > 1;
 -- Summary
  SELECT @pTryRun AS TryRun, 'Summary',
  wCompNo,wTableCodeIn,
  CASE WHEN EXISTS(SELECT 1 FROM @sFloorPlanToFix t WHERE t.wCompNo = f.wCompNo AND t.wTableCodeIn = f.wTableCodeIn AND t.SeatCount > 1 )  THEN N'重複Data' ELSE N'' END +
  CASE WHEN EXISTS(SELECT 1 FROM @sFloorPlanToFix t WHERE t.wCompNo = f.wCompNo AND t.wTableCodeIn = f.wTableCodeIn AND t.SeatCount = 0)  THEN N' 少Data' ELSE N'' END 
  FROM @sFloorPlanToFix f
  GROUP BY wCompNo,wTableCodeIn;

    SELECT CASE WHEN SeatCount > 0 THEN N'重複Data' ELSE N'少Data' end,* FROM @sFloorPlanToFix
    IF NOT EXISTS (SELECT 1 FROM @sFloorPlanToFix)
    BEGIN
        PRINT N'---------DATA_OK---------';
        RETURN;
    END;

    BEGIN TRAN;
    DECLARE @sRowID BIGINT,
            @sCompNo INT,
            @sTableCodeIn BIGINT,
            @sSeatNo INT,
            @sSeatCount INT,
            @sLeft INT,
            @sTop INT;

    DECLARE cuFloorPlan CURSOR LOCAL STATIC READ_ONLY FOR
    SELECT *
    FROM @sFloorPlanToFix;

    OPEN cuFloorPlan;
    FETCH NEXT FROM cuFloorPlan
    INTO @sCompNo,
         @sTableCodeIn,
         @sSeatNo,
         @sSeatCount;
    WHILE (@@FETCH_STATUS = 0)
    BEGIN
        IF @sSeatNo = 0
        BEGIN
            --處理table重複
            SELECT @sRowID = MAX(RowID)
            FROM dbo.mFloorPlan
            WHERE wCompNo = @sCompNo
                  AND wRefRID = @sTableCodeIn
                  AND wType = 'PLACE_TABLE';

            DELETE FROM dbo.mFloorPlan
            WHERE wCompNo = @sCompNo
                  AND wRefRID = @sTableCodeIn
                  AND wType = 'PLACE_TABLE'
                  AND RowID < @sRowID;
        END;
        ELSE IF @sSeatCount > 1
        BEGIN
            --處理重複位置
            SELECT @sRowID = MAX(RowID)
            FROM dbo.mFloorPlan
            WHERE wCompNo = @sCompNo
                  AND wRefRID = @sTableCodeIn
                  AND wType = 'PLACE_SEAT'
                  AND wObjectId = @sSeatNo;

            DELETE FROM dbo.mFloorPlan
            WHERE RowID < @sRowID
                  AND wCompNo = @sCompNo
                  AND wRefRID = @sTableCodeIn
                  AND wType = 'PLACE_SEAT'
                  AND wObjectId = @sSeatNo;
        END;
        ELSE IF @sSeatCount = 0
        BEGIN
            --處理缺少的位置 
            IF @sSeatNo = 1
            BEGIN
                SET @sLeft = -28;
                SET @sTop = -27;
            END;
            ELSE IF @sSeatNo = 2
            BEGIN
                SET @sLeft = -55;
                SET @sTop = -17;
            END;
            ELSE IF @sSeatNo = 3
            BEGIN
                SET @sLeft = -75;
                SET @sTop = 2;
            END;
            ELSE IF @sSeatNo = 5
            BEGIN
                SET @sLeft = -85;
                SET @sTop = 31;
            END;
            ELSE IF @sSeatNo = 6
            BEGIN
                SET @sLeft = -85;
                SET @sTop = 61;
            END;
            ELSE IF @sSeatNo = 7
            BEGIN
                SET @sLeft = -76;
                SET @sTop = 90;
            END;
            ELSE IF @sSeatNo = 8
            BEGIN
                SET @sLeft = -56;
                SET @sTop = 112;
            END;
            ELSE IF @sSeatNo = 9
            BEGIN
                SET @sLeft = -28;
                SET @sTop = 122;
            END;

            INSERT INTO dbo.mFloorPlan
            (
                wRefRID,
                wCompNo,
                wType,
                wName,
                wLeft,
                wTop,
                wRotation,
                wStatus,
                wWidth,
                wHeight,
                wUpdBy,
                wUpdDt,
                wObjectId,
                wCageCodeIn
            )
            SELECT TOP 1
                   wRefRID,
                   wCompNo,
                   'PLACE_SEAT' AS wType,
                   NULL AS NAME,
                   @sLeft AS wLeft,
                   @sTop AS wTop,
                   wRotation,
                   'O' AS wStatus,
                   80 AS wWidth,
                   115 AS wHeight,
                   0 AS wUpdBy,
                   GETDATE() AS wUpdDt,
                   @sSeatNo AS wObjectId,
                   wCageCodeIn
            FROM dbo.mFloorPlan
            WHERE wCompNo = @sCompNo
                  AND wRefRID = @sTableCodeIn
                  AND wType = 'PLACE_TABLE';
        END;

        FETCH NEXT FROM cuFloorPlan
        INTO @sCompNo,
             @sTableCodeIn,
             @sSeatNo,
             @sSeatCount;
    END;
    CLOSE cuFloorPlan;
    DEALLOCATE cuFloorPlan;
    IF @pTryRun = 'Y'
    BEGIN
	 	PRINT ' Try Run------------';
        ROLLBACK TRAN;
    END;
    ELSE
    BEGIN
	    PRINT '-----------FIX_SUCCESS------------';
        COMMIT TRAN;
    END;

END;
GO
