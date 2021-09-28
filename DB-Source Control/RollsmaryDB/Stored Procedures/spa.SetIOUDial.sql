SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetIOUDial]
    @pXMLIOUDial		XML,
    @pXMLIOUDialDtl		XML,
    @pFlowGuid          UNIQUEIDENTIFIER,
	@pMainCompNo		INT,
    @pNonceToken		VARCHAR(64),
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
AS
BEGIN
    /*
    DECLARE @pXMLIOUDial XML
    DECLARE @pXMLIOUDialDtl XML
    DECLARE @pErrCode INT
    DECLARE @pErrMsg nvarchar(200)
    DECLARE @pFlowGuid UNIQUEIDENTIFIER = NEWID();

    SET @pXMLIOUDial = CONVERT(XML,N'
    <DataSet>
        <Record RowID="0"
            wCurDateTime="2017-08-28T00:00:00"
            wCurrCode="HKD"
            wAmount="1002003"
            wUpdBy="1000000001"
            wGuid="TEST"
            wAgentCodeIn="1000040778"
            />
    </DataSet>
    ')

    SET @pXMLIOUDialDtl = CONVERT(XML,N'
    <DataSet>
        <Record RowID="0"
            wRefRID=""
            wAgentCodeIn="1000040778"
            wKey="xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
            wStatus=""
            wUpdBy="1000000001"/>
    </DataSet>
    ')

    EXEC [spa].[SetIOUDial]
        @pXMLIOUDial = @pXMLIOUDial,
        @pXMLIOUDialDtl = @pXMLIOUDialDtl,
        @pFlowGuid = @pFlowGuid,
        @pMainCompNo = 0,
        @pNonceToken = '',
        @pErrCode = @pErrCode OUTPUT,
        @pErrMsg = @pErrMsg OUTPUT

    SELECT @pErrCode, @pErrMsg
    */

    ----------------------------------------------------------------------------------------------------

    SET NOCOUNT ON

    DECLARE
	        -- @sThisTableName		    VARCHAR(50) = 'mBPlaySet', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRowID					BIGINT = 0,
	        @sDocHandleIOUDial		INT,
	        @sDocHandleIOUDialDtl	INT,
			@sLoopStartIOUDialDtl   INT = 1,
            @sCountIOUDial          INT,
            @sCountIOUDialDtl       INT,
			@sUpdDt					DATETIME2 = dbo.fnUTC8Now()
	        
    DECLARE @sReturnRowID TABLE (
        RowID BIGINT
    )
    --select * from @sReturnRowID
        
    SELECT @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
    
    EXEC sp_xml_preparedocument @sDocHandleIOUDial OUTPUT, @pXMLIOUDial
    EXEC sp_xml_preparedocument @sDocHandleIOUDialDtl OUTPUT, @pXMLIOUDialDtl

    ----------------------------------------------------------------------------------------------------
    
    --eIOUDial
    SELECT
        wRowNum = ROW_NUMBER() OVER(ORDER BY RowID),
        *
    INTO
        #sDataSetIOUDial
    FROM OPENXML (@sDocHandleIOUDial, 'DataSet/Record', 1)
    WITH (
        RowID BIGINT
        ,wCurDateTime DATETIME2
        ,wCurrCode VARCHAR(3)
        ,wAmount NUMERIC(18, 4)
        ,wUpdBy BIGINT
        -- ,wUpdDt DATETIME2(7)
        ,wGuid VARCHAR(30)
        ,wAgentCodeIn VARCHAR(14)
        -- ,RecordState VARCHAR(3)
    )

    --eIOUDialDtl
    SELECT
        wRowNum = ROW_NUMBER() OVER(ORDER BY RowID),
        *
    INTO
        #sDataSetIOUDialDtl
    FROM OPENXML (@sDocHandleIOUDialDtl, 'DataSet/Record', 1)
    WITH (
        RowID bigint,
        wRefRID bigint,
        wAgentCodeIn varchar(14),
        wKey varchar(200),
        wStatus varchar(10),
        wUpdBy bigint
        -- wUpdDt datetime2(7)
    )

    ----------------------------------------------------------------------------------------------------

    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN
        END

        --------------------------------------------------

        SELECT @sRowID = RowID FROM #sDataSetIOUDial WHERE wRowNum = 1

        IF (NULLIF(@sRowID, 0) IS NULL) -- 0 = INSERT, otherwise UPDATE
        BEGIN
            --EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

            INSERT INTO [dbo].[eIOUDial]
                (
                [wCurDateTime]
                ,[wCurrCode]
                ,[wAmount]
                ,[wUpdBy]
                ,[wUpdDt]
                ,[wGuid]
                ,[wAgentCodeIn]
                )
            SELECT
                [wCurDateTime]
                ,[wCurrCode]
                ,[wAmount]
                ,[wUpdBy]
                ,@sUpdDt --[wUpdDt]
                ,[wGuid]
                ,[wAgentCodeIn]
            FROM
                #sDataSetIOUDial
            WHERE
                wRowNum = 1

            SET @sRowID = IDENT_CURRENT('eIOUDial')
        END
        ELSE --UPDATE
        BEGIN
            --EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

            UPDATE
                eioud
            SET
                [wCurDateTime] = tmp.wCurDateTime
                ,[wCurrCode] = tmp.wCurrCode
                ,[wAmount] = tmp.wAmount
                ,[wUpdBy] = tmp.wUpdBy
                ,[wUpdDt] = @sUpdDt
                ,[wGuid] = tmp.wGuid
                ,[wAgentCodeIn] = tmp.wAgentCodeIn
            FROM
                [dbo].[eIOUDial] eioud
            INNER JOIN
                #sDataSetIOUDial tmp ON tmp.wRowNum = 1 AND tmp.RowID = eioud.RowID

            SELECT @sRowID = RowId From #sDataSetIOUDial WHERE wRowNum = 1
        END

        -- debug
        -- SELECT * FROM #sDataSetIOUDialDtl

        --------------------------------------------------

        SET @sLoopStartIOUDialDtl = 1
        SELECT @sCountIOUDialDtl = COUNT(*) FROM #sDataSetIOUDialDtl

        WHILE (@sLoopStartIOUDialDtl <= @sCountIOUDialDtl)
        BEGIN
            DECLARE @sIOUDialDtlRowID BIGINT
            DECLARE @sStatus varchar(10)
            SELECT @sIOUDialDtlRowID = RowID, @sStatus = wStatus FROM #sDataSetIOUDialDtl WHERE wRowNum = @sLoopStartIOUDialDtl

            IF(NULLIF(@sIOUDialDtlRowID, 0) IS NULL)
            BEGIN
                INSERT INTO [dbo].[eIOUDialDtl]
                    (
                    [wRefRID]
                    ,[wAgentCodeIn]
                    ,[wKey]
                    ,[wStatus]
                    ,[wUpdBy]
                    ,[wUpdDt]
                    )
                SELECT
                    @sRowID --[wRefRID]
                    ,[wAgentCodeIn]
                    ,[wKey]
                    ,[wStatus]
                    ,[wUpdBy]
                    ,@sUpdDt --[wUpdDt]
                FROM
                    #sDataSetIOUDialDtl
                WHERE
                    wRowNum = @sLoopStartIOUDialDtl
            END
            ELSE
            BEGIN
                UPDATE
                    eioudd
                SET
                    --[wRefRID] = tmp.wRefRID
                    --[wAgentCodeIn] = tmp.wAgentCodeIn
                    [wKey] = tmp.wKey
                    ,[wStatus] = tmp.wStatus
                    ,[wUpdBy] = tmp.wUpdBy
                    ,[wUpdDt] = @sUpdDt
                FROM
                    [dbo].[eIOUDialDtl] eioudd
                INNER JOIN
                    #sDataSetIOUDialDtl tmp ON tmp.wRowNum = @sLoopStartIOUDialDtl AND tmp.wRefRID = eioudd.wRefRID AND tmp.wAgentCodeIn = eioudd.wAgentCodeIn

                ;

                IF(@sStatus = '1000') --insert empty row
                BEGIN
                    INSERT INTO [dbo].[eIOUDialDtl]
                        (
                        [wRefRID]
                        ,[wAgentCodeIn]
                        ,[wKey]
                        ,[wStatus]
                        ,[wUpdBy]
                        ,[wUpdDt]
                        )
                    SELECT
                        [wRefRID]
                        ,[wAgentCodeIn]
                        ,'' --[wKey]
                        ,'' --[wStatus]
                        ,[wUpdBy]
                        ,@sUpdDt --[wUpdDt]
                    FROM
                        #sDataSetIOUDialDtl
                    WHERE
                        wRowNum = @sLoopStartIOUDialDtl
                END
            END

            SET @sLoopStartIOUDialDtl = @sLoopStartIOUDialDtl + 1
        END

        --------------------------------------------------

        -- Return RowID affected
        SELECT @sRowID AS RowID

        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            COMMIT
        END

    END TRY
    BEGIN CATCH
        DECLARE 
            @sErrorNum INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
        SELECT 
            @sErrorNum = ERROR_NUMBER(),
            @sCatchErrorMessage = ERROR_MESSAGE(),
            @xstate = XACT_STATE(),
            @sProcedureName = OBJECT_NAME(@@PROCID)
        
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
            SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
        
        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
            -- transaction created within this sp
            ROLLBACK;
        END
        
        -- Write Log
        EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
    END CATCH

    EXEC sp_xml_removedocument @sDocHandleIOUDial
    EXEC sp_xml_removedocument @sDocHandleIOUDialDtl
END
GO
