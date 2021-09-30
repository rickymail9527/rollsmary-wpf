SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetQueProcsVIPBirthdaySMS]
	/*	
		EXEC spa.SetQueProcsVIPBirthdaySMS  --每晚10點執行
	*/
    @pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) = '' OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;
		IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT; 
        DECLARE @vBossXML XML ,
            @vManageXML XML ,
            @vClientXML XML ,
            @sDefaultMainCompNo INT ,
            @vUserId BIGINT ,
            @sNow DATETIME2(7) ;

    
        SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, 'mac01');
	        
        SELECT TOP 1
                @vUserId = RowID
        FROM    mUsr
        WHERE   wUsrId = 'SYSTEM';	
		
        SET @sNow = SYSDATETIME();

            SELECT  @vBossXML = ( SELECT    @sDefaultMainCompNo AS wCompNo ,
                                        'VIP_BIRTHDAY_BOSSSMS' AS wProcsType ,
                                        'spq.GetVIPBirthDayRemind' AS wSpName ,
                                        ( '@pBirthDate='''  + CONVERT(VARCHAR(10), DATEADD(DAY,2,@sNow), 120) + '''' +',@pSendDateTime=''' + CAST(FORMAT(@sNow, 'yyyy-MM-dd') + ' 00:00:00' AS VARCHAR(20)) +'''') AS wSpParam ,
                                        @vUserId AS wUpdBy
                            FOR
                              XML RAW('Record') ,
                                  ROOT('DataSet')
                            ); 

            SELECT  @vManageXML = ( SELECT    @sDefaultMainCompNo AS wCompNo ,
                                        'VIP_BIRTHDAY_MANAGESMS' AS wProcsType ,
                                        'spq.GetVIPBirthDayRemind' AS wSpName ,
                                        ( '@pBirthDate='''  + CONVERT(VARCHAR(10), @sNow, 120) + '''' +',@pSendDateTime=''' + CAST(FORMAT(@sNow, 'yyyy-MM-dd') + ' 00:00:00' AS VARCHAR(20)) +'''') AS wSpParam ,
                                        @vUserId AS wUpdBy
                            FOR
                              XML RAW('Record') ,
                                  ROOT('DataSet')
                            );

            --SELECT  @vClientXML = ( SELECT    @sDefaultMainCompNo AS wCompNo ,
            --                            'VIP_BIRTHDAY_CLIENTSMS' AS wProcsType ,
            --                            'spq.GetVIPBirthDayRemind' AS wSpName ,
            --                            ( '@pBirthDate='''  + CONVERT(VARCHAR(10), @sNow, 120) + '''' +',@pSendDateTime=''' + CAST(FORMAT(@sNow, 'yyyy-MM-dd') + ' 00:00:00' AS VARCHAR(20)) +'''') AS wSpParam ,
            --                            @vUserId AS wUpdBy
            --                FOR
            --                  XML RAW('Record') ,
            --                      ROOT('DataSet')
            --                );
	
       IF @vBossXML IS NOT NULL
       BEGIN
            EXEC [spa].[SetQueProcs] '', @vBossXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;
        IF @pErrCode <> 0
            RAISERROR (@pErrMsg, 16, 1);
       END;
       
       IF @vManageXML IS NOT NULL
       BEGIN
            EXEC [spa].[SetQueProcs] '', @vManageXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;
        IF @pErrCode <> 0
            RAISERROR (@pErrMsg, 16, 1);
       END;

       IF @vClientXML IS NOT NULL
       BEGIN
            EXEC [spa].[SetQueProcs] '', @vClientXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;
        IF @pErrCode <> 0
            RAISERROR (@pErrMsg, 16, 1);
       END;

    END;

GO
