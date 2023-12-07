
CREATE PROCEDURE [spq].[GetCountUpdatedDeptNotification]
    (
	 @pLatestUpdateTime DATETIME2
    )
AS
    BEGIN
	   SET NOCOUNT ON;
	   SET XACT_ABORT ON;

	   SELECT
		  COUNT(*) AS wCount,
		  edn.wCompNo,
		  MAX(edn.wUpdDt) AS wUpdDt
	   FROM
		  dbo.eDeptNotification AS edn
	   WHERE
		  edn.wUpdDt > @pLatestUpdateTime
	   GROUP BY
		  edn.wCompNo;

    END;