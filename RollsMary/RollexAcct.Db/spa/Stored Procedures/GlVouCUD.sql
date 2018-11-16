-- Generate on: November-07-12, 5:20:32 PM

------------------------------------------------------------------------------------------------------------------------
-- Prepared By:    kelvin
-- Procedure Name: [spa].[GlVouDM]
-- Date November-07-12
------------------------------------------------------------------------------------------------------------------------
--REGION Data Manipulation
CREATE PROCEDURE [spa].[GlVouCUD]
    @pVou XML ,
    @pVouDtl XML ,
--	@pVouImage varbinary(max),
    @pVouImage XML ,
    @pSessionInfo NVARCHAR(255) ,
    @pRtnCode INT OUTPUT ,
    @pErrMessage NVARCHAR(2000) OUTPUT
AS 
    SET NOCOUNT ON 
    SET XACT_ABORT ON  

--declare @vVou as xml
--set @vVou = '<DataSet><Record RowId="10" VouId="20"></Record><Record RowId="11" VoudId="20"></Record></DataSet>'
		
    BEGIN TRY
    --declare @vDocHandle int, @vDocHandle2 int
        DECLARE @vDocHandleVou INT ,
            @vDocHandleVouDtl INT ,
            @vDocHandleVouImage INT 

        DECLARE @vProc NVARCHAR(50) = '[spa].[GlVouDM]'

        DECLARE @vKey BIGINT ,
            @vCheck INT ,
            @vNow DATETIME = GETDATE()

        DECLARE @vAllowCreate INT ,
            @vAllowRead INT ,
            @vAllowUpdate INT ,
            @vAllowDelete INT ,
            @wRecordState INT
            
        DECLARE @vToken VARCHAR(50) ,
            @vServerId VARCHAR(50) ,
            @vSessionUserId INT ,
            @vSessionTime DATETIME ,
            @vSessionCulture VARCHAR(10)	

        DECLARE @key INT ,
            @vCount INT ,
            @vVouItem VARCHAR(50)

        DECLARE @keyList TABLE ( wKeyCol BIGINT )

        DECLARE @RowID BIGINT ,
            @wVouIdHdr INT ,
            @wVouPrefix VARCHAR(10) ,
            @wVouYearMth VARCHAR(6) ,
            @wVouNo VARCHAR(4) ,
            @wVouDate DATETIME ,
            @wRemark NVARCHAR(MAX) ,
            @wUpdBy BIGINT ,
            @wUpdDt DATETIME,
			@wLocationGrp nvarchar(15)

        DECLARE @wVouIdDtl INT ,
			@wVouDtlId INT , 
            @wCompNo INT ,
            @wDeptCode VARCHAR(25) ,
            @wAcctCode VARCHAR(25) ,
            @wShare TINYINT ,
            @wRefNo NVARCHAR(25) ,
            @wVouDesc NVARCHAR(50) ,
			@wEventCode NVARCHAR(50) ,
            @wBalType CHAR(1) ,
            @wVouAmt DECIMAL(18, 10) ,
            @wCurrCode VARCHAR(5) ,
            @wCurrRate DECIMAL(18, 10) ,
            @wVouAmtMain DECIMAL(18, 10) ,
            @wIsAutoGen CHAR(1)

        DECLARE @wVouIdImg INT ,
            @wVouDtlIdImg INT ,
            @wImageId INT ,
            @wData VARCHAR(MAX)            

        DECLARE @wOldVouYearMth VARCHAR(6) ,
            @wOldVouIdDtl INT ,
			@wOldVouDtlId INT,
            @wOldCompNo INT ,
            @wOldDeptCode VARCHAR(25) ,
            @wOldAcctCode VARCHAR(25) ,
            @wOldShare TINYINT ,
            @wOldRefNo NVARCHAR(25) ,
            @wOldVouDesc NVARCHAR(50) ,
			@wOldEventCode NVARCHAR(50) ,
            @wOldBalType CHAR(1) ,
            @wOldVouAmt DECIMAL(18, 10) ,
            @wOldCurrCode VARCHAR(5) ,
            @wOldCurrRate DECIMAL(18, 10) ,
            @wOldVouAmtMain DECIMAL(18, 10)
 
        EXEC sp_xml_preparedocument @vDocHandleVou OUTPUT, @pVou
        EXEC sp_xml_preparedocument @vDocHandleVouDtl OUTPUT, @pVouDtl
        EXEC sp_xml_preparedocument @vDocHandleVouImage OUTPUT, @pVouImage

        DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
        FOR
            SELECT  RowID ,
                    wVouId ,
                    wVouPrefix ,
                    wVouYearMth ,
                    wVouNo ,
                    wVouDate ,
                    wRemark ,
                    wUpdBy ,
                    wUpdDt ,
                    wRecordState,
					wLocationGrp
            FROM    OPENXML (@vDocHandleVou, 'DataSet/Record', 1)
                WITH (
                RowID BIGINT '@RowID', wVouId INT '@wVouId', wVouPrefix VARCHAR(10) '@wVouPrefix', wVouYearMth VARCHAR(6) '@wVouYearMth', 
                wVouNo VARCHAR(4) '@wVouNo', wVouDate DATETIME '@wVouDate', wRemark NVARCHAR(MAX) '@wRemark', wUpdBy BIGINT '@wUpdBy',
                wUpdDt DATETIME '@wUpdDt', wRecordState INT '@wRecordState', wLocationGrp nvarchar(15) '@wLocationGrp'
                )

        DECLARE vRecCursorDtl CURSOR LOCAL FAST_FORWARD
        FOR
            SELECT  RowID ,
                    wVouId ,
					wVouDtlId,
                    wCompNo ,
                    wDeptCode ,
                    wAcctCode ,
                    wShare ,
                    wRefNo ,
                    wVouDesc ,
					wEventCode ,
                    wBalType ,
                    wVouAmt ,
                    wCurrCode ,
                    wCurrRate ,
                    wVouAmtMain ,
                    wUpdBy ,
                    wUpdDt ,
                    wRecordState ,
                    wIsAutoGen--, wVouImage
            FROM    OPENXML (@vDocHandleVouDtl, 'DataSet/Record', 1)
                WITH (
                RowID BIGINT '@RowID', wVouId INT '@wVouId', wVouDtlId INT '@wVouDtlId', wCompNo INT '@wCompNo', wDeptCode VARCHAR(25) '@wDeptCode', wAcctCode VARCHAR(25) '@wAcctCode',
                wShare TINYINT '@wShare', wRefNo NVARCHAR(25) '@wRefNo', wVouDesc NVARCHAR(50) '@wVouDesc', wEventCode NVARCHAR(50) '@wEventCode', wBalType CHAR(1) '@wBalType', wVouAmt DECIMAL(18,6) '@wVouAmt',
                wCurrCode VARCHAR(5) '@wCurrCode', wCurrRate DECIMAL(18,6) '@wCurrRate', wVouAmtMain DECIMAL(18,6) '@wVouAmtMain', wUpdBy BIGINT '@wUpdBy', wUpdDt DATETIME '@wUpdDt',
                wRecordState INT '@wRecordState', wIsAutoGen CHAR(1) '@wIsAutoGen'
                ) 
		
        DECLARE vRecCursorImage CURSOR LOCAL FAST_FORWARD
        FOR
            SELECT  RowID ,
                    wVouId ,
                    wVouDtlId ,
                    wImageId ,
                    wData ,
                    wUpdBy ,
                    wUpdDt ,
                    wRecordState
            FROM    OPENXML (@vDocHandleVouImage, 'DataSet/Record', 1)
			WITH
				(
				RowID BIGINT '@RowID', wVouId INT '@wVouIdImg', wVouDtlId INT '@wVouDtlIdImg', wImageId INT '@wImageId', wData VARCHAR(MAX) '@wData',
				wUpdBy BIGINT '@wUpdBy', wUpdDt DATETIME '@wUpdDt', wRecordState INT '@wRecordState'
				)          
				
				     
    /* Validation section
    set @pRtnCode=0
    open vRecCursor
    fetch next from vRecCursor into @RowID,@wVouId,@wVouPrefix,@wVouYear,@wVouMonth,@wVouNo,@wVouDate,@wRemark,@wVouImage,@wUpdBy,@wUpdDt,@wRecordState
    while @@fetch_status = 0 begin
        -- INSERT
        if @wRecordState=0 and @vAllowCreate=1 begin
        end
        -- UPDATE
        if @wRecordState=1 and @vAllowUpdate=1 begin
        end
        --  DELETE
        if @wRecordState=2 and @vAllowDelete=1 begin            
        end
        fetch next from vRecCursor into @RowID,@wVouId,@wVouPrefix,@wVouYear,@wVouMonth,@wVouNo,@wVouDate,@wRemark,@wVouImage,@wUpdBy,@wUpdDt,@wRecordState
    end     
    close vRecCursor
    if @pRtnCode <> 0 return -1
    */

	    DECLARE @vLogInfo NVARCHAR(MAX)

		-- for testing
		--set @vLogInfo = convert(nvarchar(max), @pVou )
		--exec spa.WriteErrorLog @vProc, @vLogInfo, @pRtnCode output, @pErrMessage output

		--set @vLogInfo = convert(nvarchar(max), @pVouDtl )
		--exec spa.WriteErrorLog @vProc, @vLogInfo, @pRtnCode output, @pErrMessage output

        SET @vAllowRead = 1;
        SET @vAllowCreate = 1;
        SET @vAllowDelete = 1;
        SET @vAllowUpdate = 1; 

        BEGIN TRANSACTION
    
	-- process Voucher Header

        OPEN vRecCursor
        FETCH NEXT FROM vRecCursor 
		INTO @RowID, @wVouIdHdr, @wVouPrefix, @wVouYearMth, @wVouNo, @wVouDate,
            @wRemark, @wUpdBy, @wUpdDt, @wRecordState, @wLocationGrp
        CLOSE vRecCursor
        DEALLOCATE vRecCursor

        --SELECT  @RowID ,
        --        @wVouIdHdr ,
        --        @wVouPrefix ,
        --        @wVouYearMth ,
        --        @wVouNo ,
        --        @wVouDate ,
        --        @wRemark ,
        --        @wUpdBy ,
        --        @wUpdDt ,
        --        @wRecordState

	-- Insert 
        IF @wRecordState = 0
            AND @vAllowCreate = 1 
            BEGIN
		
                SET @vVouItem = 'vou' + @wVouYearMth
                EXEC spa.GetSeqNo @vVouItem, 1, @wVouNo OUTPUT
                EXEC spa.GetSeqNo 'VouId', 1, @wVouIdHdr OUTPUT

                INSERT  INTO [dbo].[GlVou]
                        ( wVouId ,
                          wVouPrefix ,
                          wVouYearMth ,
                          wVouNo ,
                          wVouDate ,
                          wRemark ,
                          wUpdBy ,
                          wUpdDt,
						  wLocationGrp
                        )
                VALUES  ( @wVouIdHdr ,
                          @wVouPrefix ,
                          @wVouYearMth ,
                          @wVouNo ,
                          @wVouDate ,
                          @wRemark ,
                          @wUpdBy ,
                          @vNow,
						  @wLocationGrp
                        )
            END
    -- UPDATE
        IF @wRecordState = 1
            AND @vAllowUpdate = 1 
            BEGIN
                SELECT  @wOldVouYearMth = wVouYearMth
                FROM    dbo.GlVou 
				where   wvouid = @wVouIdHdr 

				if @wOldVouYearMth <> @wVouYearMth begin
					SET @vVouItem = 'vou' + @wVouYearMth
					EXEC spa.GetSeqNo @vVouItem, 1, @wVouNo OUTPUT
				end
									
                UPDATE  [dbo].[GlVou]
                SET     [wVouPrefix] = @wVouPrefix ,
						wVouYearMth = @wVouYearMth,
						wVouNo = @wVouNo,
                        [wVouDate] = @wVouDate ,
                        [wRemark] = @wRemark ,
			--[wVouImage] = @pVouImage,
                        [wUpdBy] = @wUpdBy ,
                        [wUpdDt] = @vNow
                WHERE   wVouId = @wVouIdHdr 
            END
            
    --  DELETE
        IF @wRecordState = 2
            AND @vAllowDelete = 1 
            BEGIN            
                DELETE  FROM [dbo].[GlVou]
                WHERE   wVouId = @wVouIdHdr 
            END

	-- process Voucher Detail (GlCoa amount)
        OPEN vRecCursorDtl
        FETCH NEXT FROM vRecCursorDtl INTO @RowID, @wVouIdDtl, @wVouDtlId, @wCompNo,
            @wDeptCode, @wAcctCode, @wShare, @wRefNo, @wVouDesc, @wEventCode, @wBalType,
            @wVouAmt, @wCurrCode, @wCurrRate, @wVouAmtMain, @wUpdBy, @wUpdDt,
            @wRecordState, @wIsAutoGen
        WHILE @@fetch_status = 0 
            BEGIN
        
        -- INSERT
                IF @wRecordState = 0
                    AND @vAllowCreate = 1 
                    BEGIN
                        INSERT  INTO GlVouDtl
                                ( wVouId , 
								  wVouDtlId,
                                  wCompNo ,
                                  wDeptCode ,
                                  wAcctCode ,
                                  wShare ,
                                  wRefNo ,
                                  wVouDesc ,
								  wEventCode ,
                                  wBalType ,
                                  wVouAmt ,
                                  wCurrCode ,
                                  wCurrRate ,
                                  wVouAmtMain ,
                                  wUpdBy ,
                                  wUpdDt ,
                                  wIsAutoGen
                                )
                        VALUES  ( @wVouIdHdr ,
								  @wVouDtlId,
                                  @wCompNo ,
                                  @wDeptCode ,
                                  @wAcctCode ,
                                  @wShare ,
                                  @wRefNo ,
                                  @wVouDesc ,
								  @wEventCode ,
                                  @wBalType ,
                                  @wVouAmt ,
                                  @wCurrCode ,
                                  @wCurrRate ,
                                  @wVouAmtMain ,
                                  @wUpdBy ,
                                  @vNow ,
                                  @wIsAutoGen
                                )

			-- update coa balance

                        EXEC spa.BalUpdate 'add', @wVouYearMth, @wCompNo,
                            @wDeptCode, @wAcctCode, @wVouIdHdr, @wBalType,
                            @wVouAmt, @wCurrCode, @wCurrRate, @wVouAmtMain,
                            @wUpdBy, @wLocationGrp, @pRtnCode OUTPUT, @pErrMessage OUTPUT
                        IF @pRtnCode <> 0 
                            RAISERROR (@pErrMessage, 11, 1)

                    END
            
        -- UPDATE
                IF @wRecordState = 1
                    AND @vAllowUpdate = 1 
                    BEGIN


			-- update coa balance
                        SELECT  @wOldVouIdDtl = wVouId ,
								@wOldVouDtlId = wVouDtlId,
                                @wOldCompNo = wCompNo ,
                                @wOldDeptCode = wDeptCode ,
                                @wOldAcctCode = wAcctCode ,
                                @wOldShare = wShare ,
                                @wOldRefNo = wRefNo ,
                                @wOldVouDesc = wVouDesc ,
								@wOldEventCode = wEventCode,
                                @wOldBalType = wBalType ,
                                @wOldVouAmt = wVouAmt ,
                                @wOldCurrCode = wCurrCode ,
                                @wOldCurrRate = wCurrRate ,
                                @wOldVouAmtMain = wVouAmtMain
                        FROM    dbo.GlVouDtl
                        WHERE   RowID = @RowID 
			-- 
                        EXEC spa.BalUpdate 'delete', @wOldVouYearMth,
                            @wOldCompNo, @wOldDeptCode, @wOldAcctCode,
                            @wVouIdHdr, @wOldBalType, @wOldVouAmt,
                            @wOldCurrCode, @wOldCurrRate, @wOldVouAmtMain,
                            @wUpdBy, @wLocationGrp, @pRtnCode OUTPUT, @pErrMessage OUTPUT
                        IF @pRtnCode <> 0 
                            RAISERROR (@pErrMessage, 11, 1)

                        EXEC spa.BalUpdate 'add', @wVouYearMth, @wCompNo,
                            @wDeptCode, @wAcctCode, @wVouIdHdr, @wBalType,
                            @wVouAmt, @wCurrCode, @wCurrRate, @wVouAmtMain,
                            @wUpdBy, @wLocationGrp, @pRtnCode OUTPUT, @pErrMessage OUTPUT
                        IF @pRtnCode <> 0 
                            RAISERROR (@pErrMessage, 11, 1)

			-- for testing 
			--select 'delete dtl', @wOldVouYearMth, @wOldCompNo, @wOldDeptCode, @wOldAcctCode,
   --                         @wVouIdHdr, @wOldBalType, @wOldVouAmt, @wOldCurrCode, @wOldCurrRate, @wOldVouAmtMain
			--select 'add dtl',  @wVouYearMth, @wCompNo, @wDeptCode, @wAcctCode, @wVouIdHdr, @wBalType,
   --                         @wVouAmt, @wCurrCode, @wCurrRate, @wVouAmtMain

			-- update Voucher Detail
                        UPDATE  [dbo].[GlVouDtl]
                        SET     wCompNo = @wCompNo ,
								--wVouDtlId = @wVouDtlId,
                                wDeptCode = @wDeptCode ,
                                wAcctCode = @wAcctCode ,
                                wShare = @wShare ,
                                wRefNo = @wRefNo ,
                                wVouDesc = @wVouDesc ,
								wEventCode = @wEventCode ,
                                wBalType = @wBalType ,
                                wVouAmt = @wVouAmt ,
                                wCurrCode = @wCurrCode ,
                                wCurrRate = @wCurrRate ,
                                wVouAmtMain = @wVouAmtMain ,
                                wUpdBy = @wUpdBy ,
                                wUpdDt = @vNow , --wVouImage = @wVouImage,
                                wIsAutoGen = @wIsAutoGen
                        WHERE   RowID = @RowID 			

                    END
            
        --  DELETE
                IF @wRecordState = 2
                    AND @vAllowDelete = 1 
                    BEGIN            
			-- update coa balance
                        SELECT  @wOldVouIdDtl = wVouId ,
								@wOldVouDtlId = wVouDtlId,
                                @wOldCompNo = wCompNo ,
                                @wOldDeptCode = wDeptCode ,
                                @wOldAcctCode = wAcctCode ,
                                @wOldShare = wShare ,
                                @wOldRefNo = wRefNo ,
                                @wOldVouDesc = wVouDesc ,
								@wOldEventCode = wEventCode ,
                                @wOldBalType = wBalType ,
                                @wOldVouAmt = wVouAmt ,
                                @wOldCurrCode = wCurrCode ,
                                @wOldCurrRate = wCurrRate ,
                                @wOldVouAmtMain = wVouAmtMain
                        FROM    dbo.GlVouDtl
                        WHERE   RowID = @RowID 
			-- 
                        EXEC spa.BalUpdate 'delete', @wVouYearMth, @wOldCompNo,
                            @wOldDeptCode, @wOldAcctCode, @wVouIdHdr,
                            @wOldBalType, @wOldVouAmt, @wOldCurrCode,
                            @wOldCurrRate, @wOldVouAmtMain, @wUpdBy, @wLocationGrp,
                            @pRtnCode OUTPUT, @pErrMessage OUTPUT
                        IF @pRtnCode <> 0 
                            RAISERROR (@pErrMessage, 11, 1)

			-- delete Voucher Detail
                        DELETE  FROM [dbo].[GlVouDtl]
                        WHERE   RowId = @RowId -- RowID = @RowID

                    END

                FETCH NEXT FROM vRecCursorDtl INTO @RowID, @wVouIdDtl, @wVouDtlId,
                    @wCompNo, @wDeptCode, @wAcctCode, @wShare, @wRefNo,
                    @wVouDesc, @wEventCode, @wBalType, @wVouAmt, @wCurrCode, @wCurrRate,
                    @wVouAmtMain, @wUpdBy, @wUpdDt, @wRecordState, @wIsAutoGen
            END     


        CLOSE vRecCursorDtl
        DEALLOCATE vRecCursorDtl

		-- process Voucher Image 
        OPEN vRecCursorImage
        FETCH NEXT FROM vRecCursorImage INTO @RowID, @wVouIdImg, @wVouDtlIdImg,
            @wImageId, @wData, @wUpdBy, @wUpdDt, @wRecordState
        WHILE @@fetch_status = 0 
            BEGIN  				
        -- INSERT
		        print('begin GlVouImage')
				print('recordstate:')
				print(@wRecordState)
				print('allowCreate:')
				print(@vAllowCreate)

                IF @wRecordState = 0
                    AND @vAllowCreate = 1 
                    BEGIN
					    print('begin insert GlVouImage')
                        INSERT  INTO dbo.GlVouImage
                                ( wVouId ,
                                  wVouDtlId ,
                                  wImageId ,
                                  wData ,
                                  wUpdBy ,
                                  wUpdDt
                                )
                        VALUES  ( @wVouIdHdr , -- wVouId - int
                                  @wVouDtlIdImg , -- wVouDtlId - int
                                  @wImageId , -- wImageId - int
                                  @wData , -- wData - nvarchar(max)
                                  @wUpdBy , -- wUpdBy - bigint
                                  @wUpdDt  -- wUpdDt - datetime
                                )  
								
					--SET @pErrMessage = cast(isnull(@wVouIdHdr, -1) as varchar(20)) + cast(isnull(@wVouDtlIdImg, -2) as varchar(20))  
					--					+ cast(isnull(@wImageId, -3) as varchar(20)) + cast(isnull(@wData, -4) as varchar(20))                              	
                    END
        -- UPDATE
                IF @wRecordState = 1
                    AND @vAllowUpdate = 1 
                    BEGIN
			-- update Voucher Detail
                        UPDATE  [dbo].[GlVouImage]
                        SET     wData = @wData ,
                                wImageId = @wImageId ,
                                wVouId = @wVouIdImg ,
                                wVouDtlId = @wVouDtlIdImg ,
                                wUpdBy = @wUpdBy ,
                                wUpdDt = @vNow
                        WHERE   RowID = @RowID 			

                    END
            
        --  DELETE
                IF @wRecordState = 2
                    AND @vAllowDelete = 1 
                    BEGIN            			

			-- delete Voucher Detail
                        DELETE  FROM [dbo].[GlVouImage]
                        WHERE   RowID = @RowId
                    END

                FETCH NEXT FROM vRecCursorImage INTO @RowID, @wVouIdImg,
                    @wVouDtlIdImg, @wImageId, @wData, @wUpdBy, @wUpdDt,
                    @wRecordState
            END     

        CLOSE vRecCursorImage
        DEALLOCATE vRecCursorImage

        COMMIT
    
    /* RESULT */
        SELECT  @wVouIdHdr AS wVouId
    
        EXEC sp_xml_removedocument @vDocHandleVou
        EXEC sp_xml_removedocument @vDocHandleVouDtl
        EXEC sp_xml_removedocument @vDocHandleVouImage
	
        SET @pRtnCode = 0
        SET @pErrMessage = 'OK'		
    
        RETURN 0
        
    END TRY
    BEGIN CATCH

        IF @@trancount <> 0 
            ROLLBACK TRAN
        --DECLARE @vLogInfo NVARCHAR(MAX)
        SET @vLogInfo = '<SessionInfo: ' + fns.ToString(@pSessionInfo) + '>'
            + '<RowID:' + fns.ToString(@RowID) + '>' + '<wVouId:'
            + fns.ToString(@wVouIdHdr) + '>' + '<wVouPrefix:'
            + fns.ToString(@wVouPrefix) + '>' + '<wVouYearMth:'
            + fns.ToString(@wVouYearMth) + '>' + '<wVouNo:'
            + fns.ToString(@wVouNo) + '>' + '<wVouDate:'
            + fns.ToString(@wVouDate) + '>' + '<wRemark:' + ISNULL(@wRemark,
                                                              'null') + '>'
            + '<wUpdBy:' + fns.ToString(@wUpdBy) + '>' + '<wUpdDt:'
            + fns.ToString(@wUpdDt) + '>'
 
        SET @pRtnCode = -1
        EXEC spa.WriteErrorLog @vProc, @vLogInfo, @pRtnCode OUTPUT,
            @pErrMessage OUTPUT

        RETURN -1

    END CATCH
--ENDREGION