SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedCompShift] (@pLatestUpdateTime DATETIME2)
/*
	2019-12-30 fixed截更的時候其他client沒收到截更signalr
*/
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

   -- DECLARE @sUseArch VARCHAR(1);
   -- SELECT @sUseArch = dbo.fnGetUseArch(@pLatestUpdateTime);
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheCompShift VARCHAR(1);

	SET @sTable = 'eCompShift';
	SET @sDateTime = @pLatestUpdateTime ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCompShift OUTPUT;

    WITH cteAllCompShift
    AS (SELECT RowID,
               wCompNo,
			   wCageCodeIn,
               wDate,
               wUpdDt,
               wShift,
               wUpdBy
        FROM dbo.eCompShift AS ect WITH (NOLOCK)
        UNION ALL
        SELECT RowID,
               wCompNo,
			   wCageCodeIn,
               wDate,
               wUpdDt,
               wShift,
               wUpdBy
        FROM arch.vwCompShift AS vct WITH (NOLOCK)
        WHERE @sUseArcheCompShift = 'Y')
    SELECT COUNT(*) AS wCount,
           cs.wCompNo,
		   'cage=' + cs.wCageCodeIn AS wCageCodeIn,
           cs.wDate AS wShiftDate,
           cs.wShift,
           MAX(cs.wUpdDt) AS wUpdDt,
           MAX(u.wCName) AS wUpdByName
    FROM cteAllCompShift cs
        LEFT JOIN mUsr u WITH (NOLOCK)
            ON cs.wUpdBy = u.RowID
    WHERE cs.wUpdDt > @pLatestUpdateTime
    GROUP BY cs.wCompNo,
			 'cage=' + cs.wCageCodeIn,
             cs.wDate,
             cs.wShift;
END;



GO
