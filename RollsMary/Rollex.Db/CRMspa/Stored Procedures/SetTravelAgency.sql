


CREATE PROCEDURE [CRMspa].[SetTravelAgency]
	/*
		-- CRM > 票務管理 > 旅行社管理
		declare @pXML XML
		declare @pErrCode int
		declare @pErrMsg nvarchar(200)
		set @pXML='<DataSet>		
				<Record RowID="0" wCode="HHH" wCName="test chi" wEName="test eng" wIsHotel="N" wIsCar="N" wIsAirTicket="N" wIsTicket="N" wActive="Y" wUserLineGrp="" wUpdBy="100000010010" wUpdDt="0001-01-01 00:00:00.000000" />
			</DataSet>'
		set @pErrCode=0
		set @pErrMsg =''
		exec CRMspa.SetTravelAgency @pXML, 'I', 10, '100000000', @pErrCode output , @pErrMsg output
		select @pErrCode , @pErrMsg

	*/
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'mCRMLookup', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	   
	    -- dbml	
		/*					
		   DECLARE @sReturnRowID TABLE (
				RowID			bigint NOT NULL,
				wCode			varchar(36) NOT NULL,
				wCName			nvarchar(50) NOT NULL,
				wEName			varchar	(50) NOT NULL,
				wIsHotel		char(1) NOT NULL,
				wIsCar			char(1) NOT NULL,
				wIsAirTicket	char(1) NOT NULL,
				wIsTicket		char(1) NOT NULL,
				wActive			char(1) NOT NULL,
				wUserLineGrp	nvarchar(10) NOT NULL,			
				wUpdBy			bigint NOT NULL,
				wUpdName		nvarchar(40) NOT NULL,
				wUpdCName		nvarchar(30) NOT NULL,
				wUpdDt			datetime2(7) NOT NULL
			)
			SELECT * FROM @sReturnRowID; RETURN
		*/
		    
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (		
				RowID			bigint,
				wCode			varchar(36),
				wCName			nvarchar(50),
				wEName			varchar	(50),
				wIsHotel		char(1),
				wIsCar			char(1),
				wIsAirTicket	char(1),
				wIsTicket		char(1),
				wActive			char(1),
				wUserLineGrp	nvarchar(10),			
				wUpdBy			bigint,
				wUpdName		nvarchar(40),
				wUpdCName		nvarchar(30),
				wUpdDt			datetime2(7)
			)	    

		-- Convert to mCRMLookup
		CREATE TABLE #sCRMLookUp (			
			RowID BIGINT,
			wType VARCHAR(15),
			wCode VARCHAR(36),
			wSeqNo SMALLINT,
			wTitle NVARCHAR(50),
	        wDescr NVARCHAR(500), 
			wActive CHAR(1),
			wUpdBy BIGINT,
			wUpdDt DATETIME2(7),
			wUserLineGrp NVARCHAR(10),
	        wParentCode VARCHAR(15), 
			wCanEdit CHAR(1), 
			wCanSelect CHAR(1)
		)
				
		declare @sCode VARCHAR(36)
		Select Top 1 @sCode = wCode from #sDataSet
		
		if isnull(@sCode,'')=''
		begin
			SET @pErrCode = 5;
			RAISERROR ('Missing wCode Key', 16, 1);
		end		
		;with cteData as (		
			Select  0 as RowID, 'AGENCY' as wType,			
					@sCode as wCode, 0 as wSeqNo, wCName as wTitle, 
					wEName as wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp from #sDataSet 
			union all
			Select  0 as RowID, 'AGENCYDTL_HOTEL' as wType, 
					@sCode as wCode, 0 as wSeqNo, '' as wTitle, 
					'' as wDescr, wIsHotel as wActive, wUpdBy, wUpdDt, wUserLineGrp from #sDataSet 
			union all
			Select  0 as RowID, 'AGENCYDTL_CAR' as wType, 
					@sCode as wCode, 0 as wSeqNo, '' as wTitle, 
					'' as wDescr, wIsCar as wActive, wUpdBy, wUpdDt, wUserLineGrp from #sDataSet 
			union all
			Select  0 as RowID, 'AGENCYDTL_AIR' as wType, 
					@sCode as wCode, 0 as wSeqNo, '' as wTitle, 
					'' as wDescr, wIsAirTicket as wActive, wUpdBy, wUpdDt, wUserLineGrp from #sDataSet 
			union all
			Select  0 as RowID, 'AGENCYDTL_TICK' as wType, 
					@sCode as wCode, 0 as wSeqNo, '' as wTitle, 
					'' as wDescr, wIsTicket as wActive, wUpdBy, wUpdDt, wUserLineGrp from #sDataSet
		)
		INSERT  INTO #sCRMLookUp (RowID, wType, wCode, wSeqNo, wTitle, wDescr,wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
			Select 
				RowID, wType, wCode,  wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, '' as wParentCode, 'Y' as wCanEdit, 'Y' as wCanSelect 
			from 
				cteData	

	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        

	        IF @pActionType = 'I' BEGIN

				if exists (Select * 
							from 
								dbo.mCRMLookUp m
							inner join 
								#sCRMLookUp c on c.wType =m.wType and c.wCode=m.wCode and c.wUserLineGrp=m.wUserLineGrp)
				begin
					SET @pErrCode = 2;
					RAISERROR ('Duplicated Code is not allowed', 16, 1)
				end

				-- Set RowID by Sequence
				UPDATE #sCRMLookUp SET RowID = 0;		

				-- Insert Header
				INSERT INTO 
						dbo.mCRMLookup (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)				
					SELECT
	         			wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, SYSDATETIME() as wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect
					FROM
						#sCRMLookUp


	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					h
	            SET	            	
					wSeqNo=tmp.wSeqNo, 
					wTitle=tmp.wTitle, 
					wDescr=tmp.wDescr, 
					wActive=tmp.wActive, 
					wUpdBy=tmp.wUpdBy, 
					wUpdDt=SYSDATETIME(), 
					wUserLineGrp=tmp.wUserLineGrp, 
					wParentCode=tmp.wParentCode, 
					wCanEdit=tmp.wCanEdit, 
					wCanSelect=tmp.wCanSelect					
	            FROM
	            	dbo.mCRMLookUp h 
	            INNER JOIN
	            	#sCRMLookUp tmp ON h.wType = tmp.wType and h.wCode=tmp.wCode

	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
				declare @sIsTranExist char(1)				
				set @sIsTranExist ='N'	
				/*			
				if (
					Exists(Select RowID from dbo.mCRMCounter with (nolock) where wHotelRID IN (SELECT RowID FROM #sDataSet))					
				    )
				begin
					set @sIsTranExist ='Y'
				end			
				*/
				if @sIsTranExist ='Y'
				begin
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END
				ELSE
				BEGIN
					DELETE 
						dbo.mCRMLookUp 
					WHERE 
						wCode IN (SELECT wCode FROM #sCRMLookUp) 
						and wType IN ('AGENCY', 'AGENCYDTL_HOTEL', 'AGENCYDTL_CAR', 'AGENCYDTL_AIR','AGENCYDTL_TICK');
				END
	        END
	
			-- Return RowID affected
			select	
				max((case when wType='AGENCY' then lp.RowID else 0 end)) as RowID,
				lp.wCode,
				max((case when wType='AGENCY' then lp.wTitle else '' end)) as wCName,
				max((case when wType='AGENCY' then lp.wDescr else '' end)) as wEName,
				cast(max((case when wType='AGENCYDTL_HOTEL' then lp.wActive else 'N' end)) as char(1))  as wIsHotel,
				cast(max((case when wType='AGENCYDTL_CAR'	then lp.wActive else 'N' end)) as char(1))  as wIsCar,
				cast(max((case when wType='AGENCYDTL_AIR'	then lp.wActive else 'N' end)) as char(1))  as wIsAirTicket,
				cast(max((case when wType='AGENCYDTL_TICK'	then lp.wActive else 'N' end)) as char(1))  as wIsTicket,
				max((case when wType='AGENCY' then lp.wActive else 'N' end)) as wActive,
				max((case when wType='AGENCY' then lp.wUserLineGrp else '' end)) as wUserLineGrp,
				max((case when wType='AGENCY' then lp.wUpdBy else -1 end)) as wUpdBy,		 
				max((case when lp.wType='AGENCY' then lp.wUpdDt else '1900-01-01' end)) as wUpdDt
			from 
				#sCRMLookUp lp
			where 
				wType in ('AGENCY', 'AGENCYDTL_HOTEL', 'AGENCYDTL_CAR', 'AGENCYDTL_AIR','AGENCYDTL_TICK')	
			group by 
				wCode
	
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
			
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) and @@TRANCOUNT >0 BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle

		IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL 
			DROP TABLE #sDataSet		
		IF OBJECT_ID('tempdb..#sCRMLookUp') IS NOT NULL 
			DROP TABLE #sCRMLookUp		
	END