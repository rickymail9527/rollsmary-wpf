SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSRecovery]
(
    @pReferRidLst AS XML,
    @pType AS        VARCHAR(50),
    @pFmDateTime AS  DATETIME2,
    @pToDateTime AS  DATETIME2,
    @pIsRecovered AS CHAR(1)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sRtn TABLE
	(
	    RowID            BIGINT,
	    wReferRid        BIGINT,
	    wType            VARCHAR(50),
	    wCurDateTime     DATETIME2(7),
	    wIsRecovered     CHAR(1),
	    wRecoverDateTime DATETIME2(7),
		wJsonRequest	 NVARCHAR(MAX),
	    wJsonContent     NVARCHAR(MAX)
	);
	--SELECT *
	--FROM @sRtn AS sr;
	--RETURN;

    SELECT d.Col.value('@wReferRid', 'BIGINT') AS wReferRid
    INTO #sReferRidLst
    FROM @pReferRidLst.nodes('DataSet/Record') AS d(Col);

    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

    SELECT esr.RowID,
           esr.wReferRid,
           esr.wType,
           esr.wCurDateTime,
           esr.wIsRecovered,
           esr.wRecoverDateTime,
		   esr.wJsonRequest,
           esr.wJsonContent
    FROM dbo.eSMSRecovery AS esr
    WHERE esr.wCurDateTime
          BETWEEN ISNULL(@pFmDateTime, CAST('1900-01-01' AS DATETIME2(7))) AND ISNULL(@pToDateTime, @sNow)
          AND
          (
              ISNULL(@pType, '') = ''
              OR esr.wType = @pType
          )
          AND
          (
              ISNULL(@pIsRecovered, '') = ''
              OR esr.wIsRecovered = @pIsRecovered
          )
          AND
          (
              esr.wReferRid IN
              (
                  SELECT srrl.wReferRid FROM #sReferRidLst AS srrl
              )
              OR
              (
                  SELECT COUNT(1) FROM #sReferRidLst AS srrl2
              ) = 0
          );

    IF OBJECT_ID('tempdb..#sReferRidLst') IS NOT NULL
        DROP TABLE #sReferRidLst;
END;



GO
