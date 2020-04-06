SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[UO_SetSMSNotifySetting]
	(
	    @pAgentCodeIn	VARCHAR(14),
		@pXML		    XML,
	    @pMachineName	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eUsrSMSGroupSet', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,

			@dXmlRowId BIGINT,
			@dAgentLineGrp AS nvarchar(10),
			@dAgentCodeIn AS varchar(14),
			@vXML					XML,
			@sMainCompNo		    INT,
			@sRtnStatus				varchar(50)
	        
	    DECLARE @sReturnRowID TABLE (
	    	wStatus	varchar(5)
	    )
	    
		set @sMainCompNo =dbo.fnGetMainCompNo(null, '')

		-- dbml
		/*
		SELECT cast('' as varchar(50)) as wStatus
			 FROM @sReturnRowID;
		  
		RETURN
		*/
		
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  
	    SELECT
			wAgentCodeIn=@pAgentCodeIn,				
	        *
	    INTO
	    	#sDataSetTran
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wGroupID varchar(50), wType varchar(10), wStatus varchar(5)
	    )
		if exists (Select wGroupID from #sDataSetTran where wGroupID not in ('ACCOUNT', 'IOU', 'ROLLING','COMMISSION','STORE', 'EXPENSE', 'TELEBET','PROMO','OTHER'))
		begin
			Select wGroupID from #sDataSetTran where wGroupID not in ('ACCOUNT', 'IOU', 'ROLLING','COMMISSION','STORE', 'EXPENSE', 'TELEBET','PROMO','OTHER')
			SET @pErrCode=1
	        SET @pErrMsg = 'Not accept Non-group ID';
			set @sRtnStatus ='Fail'
			goto ErrorHandle
		end
		if exists (Select wType from #sDataSetTran where wType not in ('APP', 'SMS') )
		begin
			SET @pErrCode=1
	        SET @pErrMsg = 'Not accept Non-Type'
			set @sRtnStatus ='Fail'
			goto ErrorHandle
		end

		-- Convert back to DB A=Active, T=Terminate
		--					 wGroupID= SMS_GRP_ + ....... , wType= ....+ _UO	
		update #sDataSetTran set wGroupID='SMS_GRP_'+wGroupID,
								 wType=wType+'_UO', 
								 wStatus=(case when wStatus='ON' then 'A' else 'T' end)
	   
	    BEGIN TRY
			IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
			-- Update Status
			UPDATE 
				gs
	        SET
	            gs.wStatus=tmp.wStatus
	        FROM
	            dbo.eUsrSMSGroupSet gs 
	        INNER JOIN #sDataSetTran tmp ON 
					gs.wSMSGrp=tmp.wGroupID 
					and gs.wOutputType =tmp.wType 
					and gs.wAgentCodeIn =tmp.wAgentCodeIn  
			where tmp.wAgentCodeIn=@pAgentCodeIn 

			declare @sGroupID varchar(50), @sType varchar(10), @sStatus varchar(5)
			DECLARE cur1 CURSOR LOCAL FOR
			SELECT tmp.wGroupID, tmp.wType, tmp.wStatus
					FROM #sDataSetTran tmp
						left join dbo.eUsrSMSGroupSet gs on 
						gs.wSMSGrp=tmp.wGroupID 
						and gs.wOutputType =tmp.wType 
						and gs.wAgentCodeIn =tmp.wAgentCodeIn  
					where tmp.wAgentCodeIn=@pAgentCodeIn and gs.RowID is null

			OPEN cur1
			FETCH NEXT FROM cur1 INTO @sGroupID, @sType, @sStatus
			WHILE @@FETCH_STATUS = 0
			BEGIN	
				EXEC spa.GetRowId @sMainCompNo, @sThisTableName, @sRowID OUTPUT					
					
				insert into dbo.eUsrSMSGroupSet (RowID, wSMSGrp, wAgentCodeIn, wCustomerRid, wOutputType, wStatus)
					Select @sRowID , @sGroupID , @pAgentCodeIn , null, @sType , @sStatus 
					
				FETCH NEXT FROM cur1 INTO @sGroupID, @sType, @sStatus
			END
			CLOSE cur1
			DEALLOCATE cur1			
			IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);	
	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END
			-- Return Success
			set @sRtnStatus ='Success'
			
			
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
	        set @sProcedureName= @sProcedureName+', Machine Name:'+@pMachineName
	        -- Write Log
	  		EXEC spa.WriteErrorLog  10, 10,@sProcedureName , @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	   END CATCH
ErrorHandle:
		Select @sRtnStatus as wStatus			
	    EXEC sp_xml_removedocument @sDocHandle
	END

GO
