SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCountUpdatedDeptNotification] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    --DECLARE @sUseArch VARCHAR(1);
    --SELECT @sUseArch = dbo.fnGetUseArch(@pLatestUpdateTime);
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheDeptNotification VARCHAR(1);

	SET @sTable = 'eDeptNotification';
	SET @sDateTime = @pLatestUpdateTime ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheDeptNotification OUTPUT;

    WITH cteAllDeptNotification
    AS (SELECT RowID,
               wCompNo,
               wUpdDt
        FROM dbo.eDeptNotification AS edn WITH (NOLOCK)
        UNION ALL
        SELECT RowID,
               wCompNo,
               wUpdDt
        FROM arch.vwDeptNotification AS vdn WITH (NOLOCK)
        WHERE @sUseArcheDeptNotification = 'Y')
    SELECT COUNT(*) AS wCount,
           edn.wCompNo,
           MAX(edn.wUpdDt) AS wUpdDt
    FROM cteAllDeptNotification AS edn
    WHERE edn.wUpdDt > @pLatestUpdateTime
    GROUP BY edn.wCompNo;

END;

GO
