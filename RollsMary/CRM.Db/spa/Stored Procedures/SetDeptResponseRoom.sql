
CREATE PROCEDURE [spa].[SetDeptResponseRoom]
    (
      @pXML XML ,
      @pActionType CHAR(1) , -- I/U/D
      @pMainCompNo INT ,
      @pReturnResultSet CHAR(1) = 'N' ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) = '' OUTPUT 
	)
AS
    BEGIN
        SET NOCOUNT ON;
		--SELECT * from dbo.eDeptRespRoom;
        DECLARE @sThisTableName VARCHAR(50) = 'eDeptRespRoom' ,-- For RowID
            @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT,
            @vNow DATETIME2;
		     
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '',
                @vNow = dbo.fnUTC8Now();
		        
        DECLARE @sReturnRowID TABLE ( RowID BIGINT );
	   
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_SetDeptRespRoomDetails
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			    RowID BIGINT,
				--wRequestNo VARCHAR(30),
				wDeptReqRoomRid bigint,
				wHotelRid bigint,
				wRoomRid bigint,

				wBigBedCount int,
				wTwinBedCount int,
				wSetRoomCount int,

				wDayOfStay int,
				wStartDate date ,
				wEndDate date,

				wStatus varchar(20),
				wRepStatus varchar(20),
				wRemark nvarchar(4000),

				wCrtDt datetime2(7),
				wCrtBy bigint,
				wUpdDt datetime2(7),
				wUpdBy bigint
		  	);

        DECLARE @errorMsg VARCHAR(MAX);	

        IF @pActionType IN ( 'I', 'U' )
            BEGIN
                SELECT  @errorMsg = CASE 
                                         WHEN RTRIM(ISNULL(sec.wRepStatus, '')) = ''
                                         THEN 'Response Status is Missing'
                                    END
                FROM    #sDataSet_SetDeptRespRoomDetails sec;
            END;
        IF @errorMsg <> ''
            THROW 50001, @errorMsg, 1;	

        BEGIN TRY
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF @pActionType = 'I'
                BEGIN

                    --IF EXISTS ( SELECT  1
                    --            FROM    dbo.eDeptReRoom tpy
                    --                    INNER JOIN #sDataSet_SetDeptRespRoomDetails temptpy ON tpy.wRepStatus = temptpy.wRepStatus )
                    --    THROW 50001, 'Request No already exist.', 1;

			-- Set RowID by Sequence
                    UPDATE  #sDataSet_SetDeptRespRoomDetails
                    SET     RowID = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetDeptRespRoomDetails;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spq.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
					
                            UPDATE  #sDataSet_SetDeptRespRoomDetails
                            SET     RowID = @sRowID
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
								
                    INSERT INTO  dbo.eDeptRespRoom
					(
						RowID,
						--wRequestNo,
						wDeptReqRoomRid,
						wHotelRid,
						wRoomRid,
						wBigBedCount,
						wTwinBedCount,
						wSetRoomCount,
						wDayOfStay,
						wStartDate ,
						wEndDate,
						wStatus,
						wRepStatus,
						wRemark,
						wCrtDt,
						wCrtBy,
						wUpdDt,
						wUpdBy
					)
					SELECT  
						RowID,
						--wRequestNo,
						wDeptReqRoomRid,
						wHotelRid,
						wRoomRid,
						wBigBedCount,
						wTwinBedCount,
						wSetRoomCount,
						wDayOfStay,
						wStartDate ,
						wEndDate,
						'A',
						wRepStatus,
						wRemark,
						@vNow,
						wCrtBy,
						@vNow,
						wUpdBy
                     FROM  #sDataSet_SetDeptRespRoomDetails;

                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
						--IF EXISTS ( SELECT  1
      --                              FROM    dbo.mEvent tpy
      --                                      INNER JOIN #sDataSet_SetDeptRespRoomDetails temptpy ON tpy.wRequestNo = temptpy.wRequestNo
      --                                                        AND tpy.RowID <> tpy.RowID )
      --                      THROW 50001, 'Request No already exist.', 1;
                       
					   UPDATE  m
                        SET     

                                --m.wRequestNo=tmp.wRequestNo,
								m.wHotelRid=tmp.wHotelRid,
								m.wRoomRid=tmp.wRoomRid,
								m.wBigBedCount=tmp.wBigBedCount,	
								m.wTwinBedCount=tmp.wTwinBedCount,  
								m.wSetRoomCount=tmp.wSetRoomCount,	
								m.wDayOfStay=tmp.wDayOfStay,
								m.wStartDate=tmp.wStartDate,
								m.wEndDate=tmp.wEndDate,
								m.wStatus=tmp.wStatus,
								m.wRepStatus=tmp.wRepStatus,
								m.wRemark=tmp.wRemark,
								m.wUpdDt=@vNow,
								m.wUpdBy=tmp.wUpdBy
                        FROM    dbo.eDeptRespRoom AS m
                                INNER JOIN #sDataSet_SetDeptRespRoomDetails tmp ON m.RowID = tmp.RowID
                        WHERE   m.RowID = tmp.RowID;

						--例如市場部起了一條record，要求星際酒店1間雙床房，save 了以後，系統自動生成服務部可提供數量記錄，要求數量這時要拿服務部的數據，所以是計算星際酒店
						--之後服務部如果只能提供mgm酒店，職員就要在可提供房數記錄內更改酒店為mgm，這時mgm的要求數量會變為1，而星際酒店則減1，等服務部完成記錄後，mgm完成數量會為1
						IF (SELECT COUNT(1) FROM dbo.eDeptRespRoom AS m
                                INNER JOIN #sDataSet_SetDeptRespRoomDetails tmp ON m.RowID = tmp.RowID
							 WHERE m.RowID = tmp.RowID AND m.wRepStatus = 'COMPLETED' )	> 0
						BEGIN
							DECLARE @dHotelRid BIGINT,@dRoomRid BIGINT,@dRequestNo VARCHAR(30)
							SELECT TOP 1 @dHotelRid=m.wHotelRid,@dRoomRid=m.wRoomRid,@dRequestNo=m.wRequestNo FROM dbo.eDeptRespRoom AS m
                                INNER JOIN #sDataSet_SetDeptRespRoomDetails tmp ON m.RowID = tmp.RowID
							 WHERE m.RowID = tmp.RowID AND m.wRepStatus = 'COMPLETED'

							IF EXISTS(SELECT 1 FROM dbo.eDeptReqRoom WHERE wRequestNo=@dRequestNo) 
								AND NOT EXISTS(SELECT 1 FROM dbo.eDeptReqRoom WHERE wRequestNo=@dRequestNo AND wHotelRid=@dHotelRid AND wRoomRid=@dRoomRid)
							BEGIN
								UPDATE dbo.eDeptReqRoom SET wRespFlag = 'N' WHERE wRequestNo=@dRequestNo
							END
							ELSE IF EXISTS(SELECT 1 FROM dbo.eDeptReqRoom WHERE wRequestNo=@dRequestNo AND wHotelRid=@dHotelRid AND wRoomRid=@dRoomRid)
							BEGIN
								UPDATE dbo.eDeptReqRoom SET wRespFlag = 'Y' WHERE wRequestNo=@dRequestNo
							END
						END

                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN
                            UPDATE  tpy
                            SET     tpy.wStatus = 'T' ,
                                    wUpdDt = @vNow
                            FROM    dbo.eDeptRespRoom AS tpy
                                    INNER JOIN #sDataSet_SetDeptRespRoomDetails tmp ON tpy.RowID = tmp.RowID
                            WHERE   tpy.RowID = tmp.RowID;
                        END;

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

		-- Return RowID affected
            IF @pReturnResultSet = 'Y'
                SELECT  RowID
                FROM    #sDataSet_SetDeptRespRoomDetails;

            --RETURN;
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
	        
	        -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;

        END CATCH;
	
        EXEC sp_xml_removedocument @sDocHandle;

        IF OBJECT_ID('tempdb..#sDataSet_SetDeptRespRoomDetails') IS NOT NULL
            DROP TABLE #sDataSet_SetDeptRespRoomDetails;

    END;