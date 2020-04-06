SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetIIS]
	-- Add the parameters for the stored procedure here
    @pXML XML ,
    @pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) = '' OUTPUT
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        DECLARE @sBeginTranCount INT = 0 ,
            @sDocHandle INT;;

	   --SELECT * FROM [dbo].[mIIS];
	   --DECLARE @sReturnRowID TABLE ( RowID BIGINT );
	   --SELECT * FROM @sReturnRowID;
			
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_SetIIS
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
    WITH (
		  RowID	BIGINT,
		  wAddress	VARCHAR(50),
		  wHQ	CHAR(1),
		  wMaster	CHAR(1),
		  wSlave	CHAR(1),
		  wStatus	CHAR(1),
		  wIsOnline	CHAR(1),
		  wLastCheckDateTime	DATETIME2(7),
		  wLastOfflineDateTime	DATETIME2(7),
		  wSignalRURL NVARCHAR(3000)
    );

        BEGIN TRY

            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            UPDATE  mi
            SET     mi.wIsOnline = tmp.wIsOnline ,
                    mi.wLastCheckDateTime = tmp.wLastCheckDateTime ,
                    mi.wLastOfflineDateTime = tmp.wLastOfflineDateTime
            FROM    dbo.mIIS mi
                    INNER JOIN #sDataSet_SetIIS tmp ON mi.RowID = tmp.RowID;

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
			
            SELECT  @sErrorNum = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate = XACT_STATE() ,
                    @sProcedureName = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0
                AND ( @xstate = 1
                      OR @xstate = -1
                    )
                BEGIN
				-- transaction created within this sp
                    ROLLBACK;
                END;
        END CATCH;

        EXEC sp_xml_removedocument @sDocHandle;

        IF OBJECT_ID('tempdb..#sDataSet_SetIIS') IS NOT NULL
            DROP TABLE #sDataSet_SetIIS;
    END;

GO
