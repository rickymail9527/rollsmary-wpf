SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsCustwinlossOpenSMSCRM]
    @pRollTranRowID BIGINT
AS
BEGIN

    SET NOCOUNT ON;
	IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT; 
    DECLARE
	   @sRowID   BIGINT		 = 0,
	   @sSpParam NVARCHAR(MAX),
	   @sNow	   DATETIME2	 = dbo.fnUTC8Now(),
	   @sCompNo  INT,
       @sAgentCodeIn VARCHAR(14);

    SELECT @sCompNo=wCompNo, @sAgentCodeIn=wAgentCodeIn FROM dbo.eRollTran WHERE RowID=@pRollTranRowID;

	SELECT RowID
	INTO #sRollTran 
	FROM dbo.eRollTran WHERE wCompNo=@sCompNo AND wAgentCodeIn=@sAgentCodeIn AND wStatus='O'

    IF NOT EXISTS(SELECT 1 FROM #sRollTran WHERE RowID <> @pRollTranRowID)
    BEGIN
            EXEC spa.GetRowID @sCompNo, 'eQueProcs', @sRowID OUTPUT;

            SET @sSpParam = '@pAgentCodeIn=''' + @sAgentCodeIn+ ''', @pCompNo='+ CAST(@sCompNo AS VARCHAR(10)) ;
                
            IF (
                	SELECT COUNT(1)
                	FROM dbo.eQueProcs AS eqp(NOLOCK)
                	WHERE eqp.wProcsType = 'CUSTWINLOSSOPENSMSCRM'
                		AND eqp.wSpName = 'spa.SetCustwinlossOpenSMSCRM'
                		AND eqp.wSpParam = @sSpParam
                		AND eqp.wStatus = 'O'
                	) = 0
            BEGIN
                INSERT INTO dbo.eQueProcs (
                	RowID,
                	wCompNo,
                	wProcsType,
                	wSpName,
                	wSpParam,
                	wStatus,
                	wCrtDt,
                	wCrtBy,
                	wUpdDt,
                	wUpdBy,
                	wResponse,
                	wPriority
                	)
                VALUES (
                	@sRowID, -- RowID - bigint
                	@sCompNo, -- wCompNo - int
                	'CUSTWINLOSSOPENSMSCRM', -- wProcsType - varchar(50)
                	'spa.SetCustwinlossOpenSMSCRM', -- wSpName - varchar(50)
                	@sSpParam, -- wSpParam - nvarchar(max)
                	'O', -- wStatus - varchar(1)
                	@sNow, -- wCrtDt - datetime2(7)
                	1000000000, -- wCrtBy - bigint
                	@sNow, -- wUpdDt - datetime2(7)
                	1000000000, -- wUpdBy - bigint
                	N'', -- wResponse - nvarchar(max)
                	5 -- wPriority - int
                	);
	        END;
            
    END;

	if object_id('tempdb..#sRollTran') is not null
		DROP TABLE #sRollTran

END;



GO
