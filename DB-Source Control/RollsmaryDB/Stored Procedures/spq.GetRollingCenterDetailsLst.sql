SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRollingCenterDetailsLst] @pBatchGuidXML AS XML
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;


	--DECLARE @rtnTable TABLE (
	--	[wExchangeCardCode] NVARCHAR(35),
	--	[wTranNo] varchar(14),
	--	[wRollingKey] DECIMAL(22, 4),
	--	[wRolling] DECIMAL(22, 4),
	--	[wStatus] CHAR(1),
	--	[wInDateTime] NVARCHAR(4000),
	--	[wOutDateTime] NVARCHAR(4000),
	--	[wUpdDt] NVARCHAR(4000),
	--	[wUpdBy] NVARCHAR(30),
	--	[wBatchGuid] VARCHAR(30),
	--	[wIsSuspend] CHAR(1),
	--	[wCardStatus] CHAR(1)
	--);
	--SELECT * FROM @rtnTable rt;
	--RETURN;

    DECLARE @sDocHandle INT;
    DECLARE @pBatchGuid VARCHAR(30);

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pBatchGuidXML;
    -- Insert statements for procedure here
    CREATE TABLE #tBatchGuid
    (
        wBatchGuid VARCHAR(30)
    );

    INSERT INTO #tBatchGuid
    SELECT wGuid
    FROM
        OPENXML(@sDocHandle, '/DataSet/Record', 1) WITH (wGuid VARCHAR(30));

    SELECT @pBatchGuid = wGuid
    FROM
        OPENXML(@sDocHandle, '/DataSet/Record', 1) WITH (wGuid VARCHAR(50));


    SELECT DISTINCT
           (ma.wAgentCode_Display + rt.wCardCode) AS wExchangeCardCode,
		   rt.wTranNo,
           rt.wRollingKey,
           rt.wRolling,
           rt.wStatus,
           FORMAT(rt.wInDateTime, 'yyyy-MM-dd HH:mm') AS wInDateTime,
           FORMAT(rt.wOutDateTime, 'yyyy-MM-dd HH:mm') AS wOutDateTime,
           FORMAT(rt.wUpdDt, 'yyyy-MM-dd HH:mm') AS wUpdDt,
           mu.wCName AS wUpdBy,
           rcd.wBatchGuid,
           rcd.wTranType,
           CASE
               WHEN rcd_suspd.RowID IS NULL THEN
                   'N'
               ELSE
                   'Y'
           END AS wIsSuspend,
		   rt.wStatus AS wCardStatus
    FROM eRollingCentreDtl rcd
        INNER JOIN eRollTran rt
            ON rcd.wRefNo = rt.wTranNo
        LEFT JOIN mAgent ma
            ON rt.wAgentCodeIn = ma.wAgentCodeIn
        LEFT JOIN mUsr mu
            ON rt.wUpdBy = mu.RowID
        INNER JOIN #tBatchGuid bg
            ON rcd.wBatchGuid = bg.wBatchGuid
        LEFT JOIN eRollingCentreDtl rcd_suspd
            ON rcd_suspd.wType = 'R_SUSPEND'
               AND rcd_suspd.wStatus = 'O'
               AND rcd_suspd.wBatchGuid = rcd.wBatchGuid
               AND rcd_suspd.wRefNo = rcd.wRefNo
    WHERE rcd.wType = 'ROLLING';


    IF OBJECT_ID('tempdb..#tBatchGuid') IS NOT NULL
        DROP TABLE #tBatchGuid;

    EXEC sp_xml_removedocument @sDocHandle;
END;


GO
