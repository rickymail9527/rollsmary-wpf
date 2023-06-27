SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSQueProcs]
    /*
	版面：Queue
	下次執行時，會將上次@pCurrDateTime的值傳給@pPrevDateTime
	exec [spq].[GetSMSQueProcs] NULL, NULL
*/
    @pPrevDateTime DATETIME2,
	@pSMSTypeCSV	VARCHAR(MAX) = '',
    @pCurrDateTime DATETIME2 OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    /*
    --For dbml return
    DECLARE @sRtn AS TABLE
    (
        RowID        BIGINT NOT NULL,
        CompNo       INT,
        SMSType VARCHAR(50),
        ReferRID     BIGINT,
        UUID         VARCHAR(30),
        JsonRequest  NVARCHAR(MAX),
        JsonContent  NVARCHAR(MAX),
        RecStatus    VARCHAR(1),
        CrtDT        DATETIME2,
        CrtBy        BIGINT,
        UpdDT        DATETIME2,
        UpdBy        BIGINT,
        Response     NVARCHAR(MAX),
        Priority     INT,
        ActionDT     DATETIME2
    );
    SELECT *
    FROM @sRtn;
    RETURN;
    --End for return
    --*/

    SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
    BEGIN TRANSACTION;
    SET @pCurrDateTime = dbo.fnUTC8Now();

    CREATE TABLE #sRtn
    (
        RowID       BIGINT NOT NULL,
        CompNo      INT,
        SMSType     VARCHAR(50),
        ReferRID    BIGINT,
        UUID        VARCHAR(30),
        JsonRequest NVARCHAR(MAX),
        JsonContent NVARCHAR(MAX),
        RecStatus   VARCHAR(1),
        CrtDT       DATETIME2,
        CrtBy       BIGINT,
        UpdDT       DATETIME2,
        UpdBy       BIGINT,
        Response    NVARCHAR(MAX),
        Priority    INT,
        ActionDT    DATETIME2
    );

    CREATE TABLE #sMoveTableSet
    (
        RowID BIGINT NOT NULL
    );

	-- Special Handling for 'H', 'E' SMS
	BEGIN
		UPDATE sqp
		SET sqp.RecStatus = 'O',
			sqp.UpdDT = DATEADD(SECOND, 5, GETDATE()),
			sqp.ActionDT = DATEADD(SECOND, 5, GETDATE())
		FROM dbo.SMSQueProcs                     AS sqp
		INNER JOIN dbo.PitTran                   AS pt
			ON pt.RowID = sqp.ReferRID
		INNER JOIN RollsMary.dbo.eMDContactNotes AS emcn
			ON emcn.wRollTranNo = pt.RollTranNo
		WHERE sqp.RecStatus IN ( 'H', 'E' )
			  AND
			  (
				  ISNULL(emcn.wOnSiteContactBy, 0) <> 0
				  OR ISNULL(emcn.wIsAbsent, 'Y') <> 'Y'
			  )
			  AND sqp.SMSType IN ( 'PITTRAN', 'PITTRAN_TRIP' )
			  AND sqp.UpdDT > @pPrevDateTime
			  AND @pPrevDateTime IS NOT NULL; -- Don't run at first time

		-- 未接觸
		UPDATE vdssqp
		SET vdssqp.RecStatus = 'E',
			vdssqp.ActionDT = DATEADD(MINUTE, IIF(DATEPART(HOUR, ert.wOutDateTime) BETWEEN 0 AND 7, 240, 120), ert.wOutDateTime)
		FROM dbo.SMSQueProcs              AS vdssqp
		INNER JOIN dbo.PitTran                  AS pt
			ON pt.RowID = vdssqp.ReferRID
		INNER JOIN RollsMary.dbo.eRollTran      AS ert
			ON ert.wTranNo = pt.RollTranNo
		LEFT JOIN RollsMary.dbo.eMDContactNotes AS emcn WITH (READCOMMITTEDLOCK)
			ON emcn.wRollTranNo = pt.RollTranNo
		WHERE pt.RecStatus <> 'D'
			  AND ert.wStatus = 'C'
			  AND
			  (
				  ISNULL(emcn.wOnSiteContactBy, 0) = 0
				  AND ISNULL(emcn.wIsAbsent, 'Y') = 'Y'
			  )
			  AND vdssqp.RecStatus IN ( 'H' )
			  AND vdssqp.SMSType IN ( 'PITTRAN', 'PITTRAN_TRIP' )
			  AND vdssqp.UpdDT > @pPrevDateTime
			  AND @pPrevDateTime IS NOT NULL; -- Don't run at first time
	END;

    INSERT INTO #sRtn
    (
        RowID,
        CompNo,
        SMSType,
        ReferRID,
        UUID,
        JsonRequest,
        JsonContent,
        RecStatus,
        CrtDT,
        CrtBy,
        UpdDT,
        UpdBy,
        Response,
        Priority,
        ActionDT
    )
    SELECT ep.RowID,
           ep.CompNo,
           ep.SMSType,
           ep.ReferRID,
           ep.UUID,
           ep.JsonRequest,
           ep.JsonContent,
           ep.RecStatus,
           ep.CrtDT,
           ep.CrtBy,
           @pCurrDateTime,
           ep.UpdBy,
           ep.Response,
           ep.Priority,
           ep.ActionDT
    FROM dbo.SMSQueProcs AS ep WITH (NOLOCK)
    WHERE ep.RecStatus IN ( 'O', 'E' )
		AND
		ep.FailCount < 10
		AND 
			(@pSMSTypeCSV = '' OR @pSMSTypeCSV LIKE '%' + ep.SMSType + '%')
          AND
          (
              (
                  (ep.UpdDT > @pPrevDateTime)
                  OR (@pPrevDateTime IS NULL)
                  OR (ep.UpdDT = ep.CrtDT)
				  OR ep.FailCount > 0 
                  --OR (ep.UpdDT < DATEADD(SECOND, -30, dbo.fnUTC8Now())) -- re try interval
              )
              AND ep.ActionDT <= @pCurrDateTime
			  --AND ((ep.FailCount > 0 AND DATEADD(MINUTE, POWER(2,ep.FailCount - 1), ep.UpdDT) < @pCurrDateTime) OR ep.FailCount = 0)
			  AND ((ep.FailCount > 0 AND DATEADD(MINUTE, IIF(ep.FailCount < 4, FailCount, 5), ep.UpdDT) < @pCurrDateTime) OR ep.FailCount = 0)
          );

    UPDATE dbo.SMSQueProcs
    SET UpdDT = @pCurrDateTime
    WHERE RowID IN
          (
              SELECT RowID FROM #sRtn
          );

    INSERT INTO #sMoveTableSet
    (
        RowID
    )
    SELECT RowID
    FROM dbo.SMSQueProcs
    WHERE RecStatus = 'C';


    INSERT INTO dbo.SMSQueProcsDone
    (
        CompNo,
        SMSType,
        ReferRID,
        UUID,
        JsonRequest,
        JsonContent,
        RecStatus,
        CrtDT,
        CrtBy,
        UpdDT,
        UpdBy,
        OrigRowID,
        Response,
        Priority,
        ActionDT,
		FailCount
    )
    SELECT CompNo,
           SMSType,
           ReferRID,
           UUID,
           JsonRequest,
           JsonContent,
           RecStatus,
           CrtDT,
           CrtBy,
           UpdDT,
           UpdBy,
           RowID,
           Response,
           Priority,
           ActionDT,
		   FailCount
    FROM dbo.SMSQueProcs
    WHERE RowID IN
          (
              SELECT RowID FROM #sMoveTableSet
          );

    DELETE dbo.SMSQueProcs
    WHERE RowID IN
          (
              SELECT RowID FROM #sMoveTableSet
          );

    COMMIT;

    SELECT *
    FROM #sRtn
    ORDER BY Priority,
             CrtDT;

    DROP TABLE #sRtn;
    DROP TABLE #sMoveTableSet;
END;


GO
