SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcs]
    @pProcsType VARCHAR(50) ,
    @pSpParamXML XML ,
    @pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) OUTPUT
AS
    BEGIN
		--dbml
		--DECLARE @RtnResult AS TABLE(
		--	pProcsType VARCHAR(50),
		--	pSpParamXML XML, 
	 --   	RowId	INT
		-- )
		-- SELECT * FROM @RtnResult
		-- RETURN

        DECLARE @sRowID BIGINT = 0 ,
            @vUserId BIGINT = 1000000000,
            @vDocHandle INT ,
            @vSpName VARCHAR(50) ,
            @vSpParam NVARCHAR(MAX) ,
			@sCurrDateTime DATETIME2 = dbo.fnUTC8Now(),
            @pMainCompNo INT = 0;

        BEGIN TRY
            --SELECT TOP 1
            --        @vUserId = RowID
            --FROM    mUsr
            --WHERE   wUsrId = 'SYSTEM';

            DECLARE @pCompMainNo INT,
				@pYearMth VARCHAR(6) = ''
				
            DECLARE @sAgentCodeIn VARCHAR(14);
            DECLARE @sDate DATETIME;
			DECLARE @sRefNo VARCHAR(15);
			----------------------------------------------------------------------------
			IF @pProcsType = 'OPERATETABLEHISSMS' --OP#19876,營運 (OP#19876, [OpsMAN] 營運管理層報數群訊息)
			BEGIN
				DECLARE @sIsShift VARCHAR(1)

				EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
				DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
				FOR
				SELECT wRefNo,wIsShift FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (wRefNo VARCHAR(15),wIsShift VARCHAR(1));

				OPEN vRecCursor;
				FETCH NEXT FROM vRecCursor
				INTO @sRefNo,@sIsShift;
				WHILE @@FETCH_STATUS = 0
				BEGIN
					SET @pMainCompNo = 10;
					SET @pCompMainNo = 10;
					SET @vSpName = 'spa.GenOperateTableHis';
					SET @vSpParam = '@pRefNo=''' + @sRefNo + '''' +
									',@pIsShift=''' + @sIsShift + ''''

					EXEC spa.GetRowID @pCompMainNo, 'eQueProcs', @sRowID OUTPUT;

					SET @sCurrDateTime = dbo.fnUTC8Now();

					INSERT INTO eQueProcs (   RowID,
										wCompNo,
										wProcsType,
										wSpName,
										wSpParam,
										wStatus,
										wCrtBy,
										wCrtDt,
										wUpdBy,
										wUpdDt
									)
					VALUES (
							@sRowID,
							@pCompMainNo,
							@pProcsType,
							@vSpName,
							@vSpParam,
							'O',
							@vUserId,
							@sCurrDateTime,
							1000000000,
							@sCurrDateTime
						);

					FETCH NEXT FROM vRecCursor
					INTO @sRefNo,@sIsShift;
				END;

				CLOSE vRecCursor;
				DEALLOCATE vRecCursor;

			END;
		    ELSE IF (@pProcsType IN('OPSTOTALWINLOSSROLLINGBYDATESMS','READYTO_OPSTOTALWINLOSSROLLINGBYDATESMS')) --OP#20207   OPSMAN 營運總匯SMS 6/29 , OP#20440 OPSMAN SMS 的發送次序調整 等發送完Detail再發送Total
			BEGIN
				/*	SELECT @sXML = (SELECT @sThisDayStartDateTime AS wThisDayStartDateTime,
							@sThisDayEndDateTime AS wThisDayEndDateTime,
							@sThisMonthStartDateTime AS wThisMonthStartDateTime,
							@sThisMonthEndDateTime AS wThisMonthEndDateTime,
							'ByDate' AS wType*/
				DECLARE @sThisDayStartDateTime DATETIME2(7),
					    @sThisDayEndDateTime DATETIME2(7),
						@sType  VARCHAR(10);

 
 				EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;

				SELECT TOP 1  @sThisDayStartDateTime = wThisDayStartDateTime,
						@sThisDayEndDateTime = wThisDayEndDateTime,
						@sType = wType 
						FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (wThisDayStartDateTime DATETIME2(7), 
										wThisDayEndDateTime DATETIME2(7), wType VARCHAR(10));

				SET @pMainCompNo = 10;
				SET @pCompMainNo = 10;
				--OP#20440 OPSMAN SMS 的發送次序調整 等發送完Detail再發送Total
				SET @vSpName = CASE WHEN @pProcsType = 'READYTO_OPSTOTALWINLOSSROLLINGBYDATESMS'
				                        THEN 'spa.GenReadyTo_OpsTotalWinLossRollingByDate'
									ELSE 'spa.GenOpsTotalWinLossRollingByDate' END;

				SET @vSpParam = '@pThisDayStartDateTime=''' + CONVERT(VARCHAR(30), @sThisDayStartDateTime, 21) + '''' +
							',@pThisDayEndDateTime=''' + CONVERT(VARCHAR(30), @sThisDayEndDateTime, 21) + '''' +
							',@pType=''' + @sType + ''''

				EXEC spa.GetRowID @pCompMainNo, 'eQueProcs', @sRowID OUTPUT;

					INSERT INTO eQueProcs (   RowID,
										wCompNo,
										wProcsType,
										wSpName,
										wSpParam,
										wStatus,
										wCrtBy,
										wCrtDt,
										wUpdBy,
										wUpdDt
									)
					VALUES (
							@sRowID,
							@pCompMainNo,
							@pProcsType,
							@vSpName,
							@vSpParam,
							'O',
							@vUserId,
							@sCurrDateTime,
							1000000000,
							@sCurrDateTime
						);
			END			
		  -- Others 
            ELSE
                BEGIN
					DECLARE @sRowNum BIGINT = 0;

                    EXEC sp_xml_preparedocument @vDocHandle OUTPUT,
                        @pSpParamXML;

                
                    SELECT  RowId = CAST(0 AS BIGINT) ,
                            RowNum = ROW_NUMBER() OVER ( ORDER BY wCompNo ) ,
                            *
                    INTO    #sInsert
                    FROM    OPENXML (@vDocHandle, 'DataSet/Record', 1) WITH (
						wCompNo INT, wProcsType VARCHAR(50), wSpName VARCHAR(50), wSpParam NVARCHAR(MAX), wUpdBy BIGINT
					);
            
                    WHILE EXISTS ( SELECT 1
                                    FROM   #sInsert
                                    WHERE  RowId = 0 )
                        BEGIN
                            SELECT TOP 1
                                    @sRowNum = RowNum
                            FROM    #sInsert
                            WHERE   RowId = 0;
                
                            EXEC spa.GetRowID 99,
                                'eQueProcs',
                                @sRowID OUTPUT;
                            UPDATE  #sInsert
                            SET     RowId = @sRowID
                            WHERE   RowNum = @sRowNum;
                        END;
					
					SET @sCurrDateTime = dbo.fnUTC8Now();

                    INSERT  eQueProcs
                            ( RowID ,
                                wCompNo ,
                                wProcsType ,
                                wSpName ,
                                wSpParam ,
                                wStatus ,
                                wCrtBy ,
                                wCrtDt ,
                                wUpdBy ,
                                wUpdDt
                            )
                            SELECT  RowId ,
                                    wCompNo ,
                                    wProcsType ,
                                    wSpName ,
                                    wSpParam ,
                                    'O' ,
                                    wUpdBy ,
                                   @sCurrDateTime ,
                                    wUpdBy ,
                                   @sCurrDateTime
                            FROM    #sInsert;

                    DROP TABLE #sInsert;     
                END;
			----------------------------------------------------------------------------

            SET @pErrCode = 0;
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
                                  @sCatchErrorMessage,
                                  CONVERT(VARCHAR, ERROR_LINE()));

	 --   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
	 --       ROLLBACK;
		--END

	    -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;

        EXEC sp_xml_removedocument @vDocHandle;

    END;


GO
