SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedCustExtRoll] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;

    --DECLARE @sUseArch VARCHAR(1);
    --SELECT @sUseArch = dbo.fnGetUseArch(@pLatestUpdateTime);
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheCustExternalRoll VARCHAR(1);

	SET @sTable = 'eCustExternalRoll';
	SET @sDateTime = @pLatestUpdateTime ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCustExternalRoll OUTPUT;

    WITH cteAllCustExternalRoll
    AS (SELECT RowID,
               wCompNo
        FROM dbo.eCustExternalRoll AS ecer WITH (NOLOCK)
        UNION
        SELECT RowID,
               wCompNo
        FROM arch.vwCustExternalRoll AS vcer
        WHERE @sUseArcheCustExternalRoll = 'Y'),
         cteAllCustExternalRollDtl
    AS (SELECT RowID,
               wUpdDt,
               wUpdBy,
               wCustExternalRollRid,
               wSysStatus,
               wType
        FROM dbo.eCustExternalRollDtl AS ecerd WITH (NOLOCK)
        UNION
        SELECT RowID,
               wUpdDt,
               wUpdBy,
               wCustExternalRollRid,
               wSysStatus,
               wType
        FROM arch.vwCustExternalRollDtl AS vcerd WITH (NOLOCK)
        WHERE @sUseArcheCustExternalRoll = 'Y')
    SELECT COUNT(*) AS wCount,
           MAX(ecerd.wUpdDt) AS wUpdDt,
           ecer.wCompNo,
           MAX(mu.wCName) AS wUpdByName
    FROM cteAllCustExternalRollDtl ecerd
        INNER JOIN cteAllCustExternalRoll ecer
            ON ecer.RowID = ecerd.wCustExternalRollRid
        LEFT JOIN dbo.mUsr mu WITH (NOLOCK)
            ON mu.RowID = ecerd.wUpdBy
    WHERE ecerd.wSysStatus <> 'F'
          AND ecerd.wType IN ( 'BUYCHIP' )
          AND ecerd.wUpdDt >= @pLatestUpdateTime
    GROUP BY ecer.wCompNo
    ORDER BY MAX(ecerd.wUpdDt) DESC;

END;
GO
