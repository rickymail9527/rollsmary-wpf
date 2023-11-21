	

CREATE PROCEDURE [CRMspa].[SetCounterShift]
    (
		/*
			declare @pXML XML
			set @pXML='<DataSet>
  <Record RowID="10000000010003" wCounterRID="99000000010008" wDate="2015-10-02 00:00:00.000000" wDeptShiftRID="10000000010006" wRemark="testastdddddd" wLineGrp="" wCreateBy="100000010010" wCreateDt="2016-06-30 17:13:59.503266" wUpdBy="100000010010" wUpdDt="2016-07-21 19:34:01.559933" />
</DataSet>'
			exec CRMspa.SetCounterShift  @pXML, 'I', 10, '2321321321', 0 , ''			
		*/
      @pXML XML ,
      @pActionType CHAR(1) , -- I/U/D
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64) ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
    BEGIN
        SET NOCOUNT ON;
        DECLARE @sThisTableName VARCHAR(50) = 'eCRMCounterShift' , -- For RowID
            @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT;
	   
	    -- dbml
		--DECLARE @sReturnRowID TABLE 
		--(
		--	RowID			bigint NOT NULL,
		--	wCounterRID		bigint NOT NULL,
		--	wDate			date   NOT NULL,
		--	wDeptShiftRID	bigint NOT NULL,
		--	wRemark			nvarchar(500) NOT NULL,
		--	wLineGrp		nvarchar(10) NOT NULL,
		--	wCreateBy		bigint		 NOT NULL,
		--	wCreateDt		datetime2(7) NOT NULL,
		--	wUpdBy			bigint		 NOT NULL,
		--	wUpdDt			datetime2(7) NOT NULL
		--)   
		--SELECT * FROM @sReturnRowID; RETURN
		

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
	    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  eCRMCounterShift
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID			bigint,
			wCounterRID		bigint,
			wDate			date,
			wDeptShiftRID	bigint,
			wRemark			nvarchar(500),
			wLineGrp		nvarchar(10),
			wCreateBy		bigint,
			wCreateDt		datetime2(7),
			wUpdBy			bigint,
			wUpdDt			datetime2(7)
	    );
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
        BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
	        
            IF @pActionType = 'I'
                BEGIN
				/*
				if exists(	Select * 
							from 
								dbo.eCRMCounterShift e
							inner join 	
								#sDataSet tmp on m.wCName=tmp.wCName and m.wType=tmp.wType
						  )
					begin 						
						SET @pErrCode = 2;
						RAISERROR ('Duplicated Transaction is not allowed', 16, 1)
					end
				*/
				-- Set RowID by Sequence
				
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END
				-- Insert				    		        
                INSERT INTO dbo.eCRMCounterShift
                        (RowID, wCounterRID, wDate, wDeptShiftRID, wRemark, wLineGrp, wCreateBy, wCreateDt, wUpdBy, wUpdDt)
                    SELECT 
						RowID, wCounterRID, wDate, wDeptShiftRID, wRemark, wLineGrp, wUpdBy, SYSDATETIME(), wUpdBy, SYSDATETIME()
                    FROM    
						#sDataSet;
                END;
            ELSE IF @pActionType = 'U'
                BEGIN
                    UPDATE  cs
                    SET     
                        RowID			= tmp.RowID, 
						wCounterRID		= tmp.wCounterRID, 
						wDate			= tmp.wDate, 
						wDeptShiftRID	= tmp.wDeptShiftRID, 
						wRemark			= tmp.wRemark, 
						wLineGrp		= tmp.wLineGrp, 
						wCreateBy		= tmp.wCreateBy, 
						wCreateDt		= tmp.wCreateDt, 
						wUpdBy			= tmp.wUpdBy, 
						wUpdDt			= SYSDATETIME()
                    FROM    
						dbo.eCRMCounterShift cs
                    INNER JOIN 
						#sDataSet tmp ON cs.RowID = tmp.RowID;
                END;
             ELSE IF @pActionType = 'D'
                BEGIN
					DECLARE @sType VARCHAR(15);					
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END
	
			-- Return RowID affected
            SELECT  *
            FROM    #sDataSet; 
	
			---------------------------
			-- write Activity Log
			---------------------------
			DECLARE @sActivityLogXML XML
			Create table #sActivityLog  
			(
	    		RowID bigint,
				wActionType char(1),
				wType varchar(20) ,
				wAgentCodeIn varchar(14) ,
				wDate datetime2(7) ,
				wDataCode varchar(50) ,
				wTranType varchar(50) ,
				wRecRID bigint ,
				wLogDesc nvarchar(4000) ,
				wRemark nvarchar(300) ,
				wUpdBy bigint,
				wUpdDt datetime2(7) 
			)
		 
			insert into #sActivityLog (RowID, wActionType, wType, wAgentCodeIn, wDate, wDataCode, wTranType, wRecRID, wLogDesc, wRemark, wUpdBy, wUpdDt)			
			
			Select 
				0 as RowID, @pActionType, 'SERVICEJOB', '-1', s.wDate, @sThisTableName, '' as wTranType, s.RowID, '', s.wRemark, s.wUpdBy, s.wUpdDt
			from 
				#sDataSet s
				

			update a set				
				wLogDesc= N'日期:'+ format(e.wDate, 'yyyy-mm-dd') +CHAR(13)
							+ N'更期:'+format(ds.wStartDateTime, 'HH:mm') +' - ' +format(ds.wEndDateTime, 'HH:mm')+CHAR(13)
							+ N'場管名稱:'+cnt.wName +CHAR(13)
							+ N'部門名稱:'+dept.wCName+CHAR(13)
							+ N'建立日期:'+FORMAT(e.wCreateDt,'yyyy-mm-dd hh:mm:ss')+CHAR(13)
							+ N'備註:'+e.wRemark  +CHAR(13)
							+ N'經手人:'+ u.wCName +CHAR(13)
							+ N'經手日期:'+ +dbo.fnFormatDateTime(e.wUpdDt)
			from 
				#sActivityLog a
			INNER JOIN
				#sDataSet e on e.RowID = a.wRecRID
			INNER JOIN 
				dbo.mCRMCounter cnt with (nolock) on cnt.RowID=e.wCounterRID
			INNER JOIN
				dbo.mCRMDeptShift ds with (nolock) on ds.RowID=e.wDeptShiftRID
			INNER JOIN
				dbo.mDepartment dept with (nolock) on dept.RowID=ds.wDeptRID
			LEFT JOIN 
				mUsr u with (nolock) ON u.RowID=e.wUpdBy 
			LEFT JOIN 	
				mUsr c with (nolock) ON c.RowID=e.wCreateBy 

			set @sActivityLogXML= '<DataSet>'+(SELECT * FROM #sActivityLog FOR XML RAW('Record'))+'</DataSet>'
			exec CRMspa.SetActivityLog @sActivityLogXML, 'I', @pMainCompNo , @pNonceToken, @pErrCode, @pErrMsg

			-------------------------------------------------------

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
			select @pErrMsg
			-- Return RowID affected
	        SELECT  *
            FROM    #sDataSet; 

	        -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;
	
        EXEC sp_xml_removedocument @sDocHandle;
		IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL 
			DROP TABLE #sDataSet	
		IF OBJECT_ID('tempdb..#sActivityLog') IS NOT NULL 
			DROP TABLE #sActivityLog	
    END;