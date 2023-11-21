SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNKitchen_GetPreferenceOptionLst]
AS
    BEGIN
        SET NOCOUNT ON;
        ------------------------------------------------------------
        --DECLARE @vResult TABLE(
        --    RowID           BIGINT NOT NULL,
        --    wPreferenceCd   VARCHAR(50) NOT NULL, 
        --    wParentCd       VARCHAR(50) NOT NULL,
        --    wIsTextInput    CHAR(1) NOT NULL, 
        --    wAcceptMultiple CHAR(1) NOT NULL, 
        --    wIsOthers       CHAR(1) NOT NULL, 
        --    wCName          NVARCHAR(100) NOT NULL, 
        --    wEName          VARCHAR(100) NOT NULL, 
        --    wSeqNo          INT NOT NULL,
        --    wLevel          INT NOT NULL
        --);
        --SELECT * FROM @vResult;
        ------------------------------------------------------------

        -- 按層級的方式取出樹
        DECLARE @vLevel INT = 1;
        DECLARE @pParentCd NVARCHAR(30) = '02';

        CREATE TABLE #vResult(
            RowID           BIGINT NOT NULL,
            wPreferenceCd   VARCHAR(50) NOT NULL, 
            wParentCd       VARCHAR(50) NOT NULL,
            wIsTextInput    CHAR(1) NOT NULL, 
            wAcceptMultiple CHAR(1) NOT NULL, 
            wIsOthers       CHAR(1) NOT NULL, 
            wCName          NVARCHAR(100) NOT NULL, 
            wEName          VARCHAR(100) NOT NULL, 
            wSeqNo          INT NOT NULL,
            wLevel          INT NOT NULL
        );

        WHILE EXISTS ( SELECT 1 FROM mPreferenceOptions p 
                       LEFT JOIN #vResult r ON r.wPreferenceCd = p.wParentCd 
                       WHERE p.wStatus = 'A' 
                           AND ((@vLevel = 1 AND p.wPreferenceCd = @pParentCd) OR (r.wLevel = @vLevel - 1)))
        BEGIN
            INSERT INTO #vResult(
                RowID, 
                wPreferenceCd, 
                wParentCd, 
                wIsTextInput, 
                wAcceptMultiple, 
                wIsOthers, 
                wCName, 
                wEName, 
                wSeqNo, 
                wLevel
            )
            SELECT 
                p.RowID, 
                p.wPreferenceCd, 
                p.wParentCd, 
                p.wIsTextInput, 
                p.wAcceptMultiple, 
                p.wIsOthers, 
                p.wCName, 
                p.wEName, 
                p.wSeqNo, 
                @vLevel
            FROM mPreferenceOptions p
            LEFT JOIN #vResult r ON r.wPreferenceCd = p.wParentCd
            WHERE p.wStatus = 'A' 
                AND ((@vLevel = 1 AND p.wPreferenceCd = @pParentCd) OR (r.wLevel = @vLevel - 1));

            SET @vLevel = @vLevel + 1;
        END

        SELECT * FROM #vResult;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;
    END
GO
