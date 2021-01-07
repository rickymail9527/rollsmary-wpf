SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCountUpdatedTelebetTranDtl] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;

    --DECLARE @sUseArch VARCHAR(1);
    --SELECT @sUseArch = dbo.fnGetUseArch(@pLatestUpdateTime);
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheTelebetTran VARCHAR(1);

	SET @sTable = 'eTelebetTran';
	SET @sDateTime = @pLatestUpdateTime ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheTelebetTran OUTPUT;
    WITH cteAllTelebetTranDtl
    AS (SELECT RowID,
               wUpdDt,
               wTelebetTranRid,
               wType,
               wSysStatus
        FROM dbo.eTelebetTranDtl AS ettd WITH (NOLOCK)
        UNION ALL
        SELECT RowID,
               wUpdDt,
               wTelebetTranRid,
               wType,
               wSysStatus
        FROM arch.vwTelebetTranDtl AS vttd WITH (NOLOCK)
        WHERE @sUseArcheTelebetTran = 'Y'),
         cteAllTelebetTran
    AS (SELECT RowID,
               wCompNo
        FROM dbo.eTelebetTran AS ett WITH (NOLOCK)
        UNION ALL
        SELECT RowID,
               wCompNo
        FROM arch.vwTelebetTran AS vtt WITH (NOLOCK)
        WHERE @sUseArcheTelebetTran = 'Y')
    SELECT ett.wCompNo,
           COUNT(1) AS wCount,
           MAX(ettd.wUpdDt) AS wUpdDt
    FROM cteAllTelebetTranDtl ettd
        INNER JOIN cteAllTelebetTran ett
            ON ett.RowID = ettd.wTelebetTranRid
    WHERE ettd.wType IN ( 'PLAYEXIT', 'FUND_OUT_PROCESS', 'FUND_OUT', 'EXCHANGE' )
          AND ettd.wUpdDt >= @pLatestUpdateTime
    GROUP BY ett.wCompNo
    ORDER BY MAX(ettd.wUpdDt) DESC;
END;

GO
