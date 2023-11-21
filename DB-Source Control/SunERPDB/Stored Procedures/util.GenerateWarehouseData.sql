SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[GenerateWarehouseData]
	@pProcessCode	VARCHAR(50),	
	@pStartDate DATE= '2019-03-27',
	@pEndDate DATE ='2019-07-23' ,
	@pSkipExist CHAR(1)='N'
AS 
/*
	EXEC [util].[GenerateGetListSP] @pTableName='mWarehouse', @pCreate='N'
*/
    BEGIN
        SET NOCOUNT ON;


		DECLARE @pErrCode INT,
			    @pErrMsg NVARCHAR(200),
				@sLoopCount BIGINT=1,
				@sRefRowID BIGINT;
			      
			                                 

		CREATE TABLE #tempRowID(
		    RowNum         BIGINT IDENTITY(1, 1) PRIMARY KEY,
			RowID BIGINT
		)
		
		CREATE TABLE #failedRowTable(
			RowNum         BIGINT IDENTITY(1, 1) PRIMARY KEY,
			RowID BIGINT,
			ErrorMsg NVARCHAR(200)
		)




		IF @pProcessCode = 'BOOKING_LIMO' BEGIN

			INSERT INTO #tempRowID
			SELECT elo.RowID 			
			FROM RollsMary.dbo.eLimoOrder elo
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=elo.RowID AND aa.RefTable='eLimoOrder'
			WHERE ISNULL(elo.wUpdDt,'2016-01-01')>=@pStartDate AND ISNULL(elo.wUpdDt,'2016-01-01')<@pEndDate 
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )
		
			
		END	ELSE IF  @pProcessCode = 'BOOKING_HOTEL'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT ebr.RowID 			
			FROM crm.dbo.eBookingRoom ebr
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=ebr.RowID AND aa.RefTable='eBookingRoom'
			WHERE ISNULL(ebr.wUpdDt,'2016-01-01')>=@pStartDate AND ISNULL(ebr.wUpdDt,'2016-01-01')<@pEndDate
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

		END	ELSE IF  @pProcessCode = 'BOOKING_TICKET'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT ebs.RowID 			
			FROM crm.dbo.eBookingShow ebs
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=ebs.RowID AND aa.RefTable='eBookingShow'
			WHERE ISNULL(ebs.wUpdDt,'2016-01-01')>=@pStartDate AND ISNULL(ebs.wUpdDt,'2016-01-01')<@pEndDate  
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

		END ELSE IF  @pProcessCode = 'BOOKING_RESTAURANT'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT ebr.RowID 			
			FROM crm.dbo.eBookingRestaurant ebr
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=ebr.RowID AND aa.RefTable='eBookingRestaurant'
			WHERE ISNULL(ebr.wUpdDt,'2016-01-01')>=@pStartDate AND ISNULL(ebr.wUpdDt,'2016-01-01')<@pEndDate		
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

		END ELSE IF  @pProcessCode = 'BOOKING_HELICOPTER'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT ebh.RowID 			
			FROM crm.dbo.eBookingHeli ebh
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=ebh.RowID AND aa.RefTable='eBookingHeli'
			WHERE ISNULL(ebh.wUpdDt,'2016-01-01') >=@pStartDate AND ISNULL(ebh.wUpdDt,'2016-01-01')<@pEndDate			
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

		END ELSE IF  @pProcessCode = 'BOOKING_PLANE'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT ebat.RowID 			
			FROM crm.dbo.eBookingAirTicket ebat
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=ebat.RowID AND aa.RefTable='eBookingAirTicket'
			WHERE ISNULL(ebat.wUpdDt,'2016-01-01') >=@pStartDate AND ISNULL(ebat.wUpdDt,'2016-01-01')<@pEndDate			
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

		END  ELSE IF  @pProcessCode = 'BOOKING_FERRY'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT ebf.RowID 			
			FROM crm.dbo.eBookingFerry ebf
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=ebf.RowID AND aa.RefTable='eBookingFerry'
			WHERE ISNULL(ebf.wUpdDt,'2016-01-01') >=@pStartDate AND ISNULL(ebf.wUpdDt,'2016-01-01')<@pEndDate			
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

		END ELSE IF  @pProcessCode = 'BOOKING_PRIVATEPLANE'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT ebpp.RowID 			
			FROM crm.dbo.eBookingPrivatePlane ebpp
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=ebpp.RowID AND aa.RefTable='eBookingPrivatePlane'
			WHERE ISNULL(ebpp.wUpdDt,'2016-01-01') >=@pStartDate AND ISNULL(ebpp.wUpdDt,'2016-01-01')<@pEndDate			
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

		END ELSE IF  @pProcessCode = 'BOOKING_LEADINGSERVICE'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT ebl.RowID 			
			FROM crm.dbo.eBookingLeading ebl
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=ebl.RowID AND aa.RefTable='eBookingLeading'
			WHERE ISNULL(ebl.wUpdDt,'2016-01-01') >=@pStartDate AND ISNULL(ebl.wUpdDt,'2016-01-01')<@pEndDate			
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

		END  ELSE IF  @pProcessCode = 'BOOKING_CHECKINSERVICE'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT ebcis.RowID 			
			FROM crm.dbo.eBookingCheckInService ebcis
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=ebcis.RowID AND aa.RefTable='eBookingCheckInService'
			WHERE ISNULL(ebcis.wUpdDt,'2016-01-01') >=@pStartDate AND ISNULL(ebcis.wUpdDt,'2016-01-01')<@pEndDate		
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

		END ELSE IF  @pProcessCode = 'BOOKING_PICKUPSERVICE'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT ebpus.RowID 			
			FROM crm.dbo.eBookingPickUpService ebpus
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=ebpus.RowID AND aa.RefTable='eBookingPickUpService'
			WHERE ISNULL(ebpus.wUpdDt,'2016-01-01') >=@pStartDate AND ISNULL(ebpus.wUpdDt,'2016-01-01')<@pEndDate			
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

		END ELSE IF  @pProcessCode = 'BOOKING_TOURGUIDE'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT ebtg.RowID 			
			FROM crm.dbo.eBookingTourGuide ebtg
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=ebtg.RowID AND aa.RefTable='eBookingTourGuide'
			WHERE ISNULL(ebtg.wUpdDt,'2016-01-01') >=@pStartDate AND ISNULL(ebtg.wUpdDt,'2016-01-01')<@pEndDate			
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

	/*	END ELSE IF @pProcessCode = 'COMPLAINT_REQUEST'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT ea.RowID 			
			FROM crm.dbo.eAdvice ea
			WHERE ISNULL(ea.wUpdDt,'2016-01-01')  >=@pStartDate AND ISNULL(ea.wUpdDt,'2016-01-01') <@pEndDate A
*/		END ELSE IF @pProcessCode = 'COMPLAINT_ADVICE'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT ea.RowID 			
			FROM crm.dbo.eAdvice ea
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=ea.RowID AND aa.RefTable='eAdvice'
			WHERE ISNULL(ea.wUpdDt,'2016-01-01')  >=@pStartDate AND ISNULL(ea.wUpdDt,'2016-01-01') <@pEndDate--  wType= 01 意見 wType=02 需求
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

		END ELSE IF @pProcessCode = 'COMPLAINT_COMPLAINT'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT ec.RowID 			
			FROM crm.dbo.eComplaint ec
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=ec.RowID AND aa.RefTable='eComplaint'
			WHERE ISNULL(ec.wUpdDt,'2016-01-01')  >=@pStartDate AND ISNULL(ec.wUpdDt,'2016-01-01')<@pEndDate 
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

		END ELSE IF @pProcessCode = 'GAMING_POKER'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT ec.RowID 			
			FROM sunerp.dbo.PokerTranAgentRoll ec
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=ec.PokerAgentRollRID AND aa.RefTable='PokerAgentRoll'
			WHERE ISNULL(ec.UpdDT,'2016-01-01')  >=@pStartDate AND ISNULL(ec.UpdDT,'2016-01-01')<@pEndDate 
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

		END  ELSE IF @pProcessCode = 'GAMING_PIT'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT MAX(pts.RowID) FROM dbo.PitTranSMS AS pts
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=pts.PitTranRID AND aa.RefTable='PitTran'
			WHERE ISNULL(pts.UpdDT,'2016-01-01')  >=@pStartDate AND ISNULL(pts.UpdDT,'2016-01-01')<@pEndDate
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )
			GROUP BY pts.PitTranRID

		END  ELSE IF @pProcessCode = 'CONTACT_CREDIT'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT ccc.RowID 			
			FROM sunerp.dbo.CreditControlContact ccc
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=ccc.RowID AND aa.RefTable='CreditControlContact'
			WHERE ISNULL(ccc.UpdDT,'2016-01-01')  >=@pStartDate AND ISNULL(ccc.UpdDT,'2016-01-01')<@pEndDate 
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

		END ELSE IF @pProcessCode = 'CONTACT_PIT'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT pc.RowID 			
			FROM sunerp.dbo.PitContact pc
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=pc.RowID AND aa.RefTable='PitContact'
			WHERE ISNULL(pc.UpdDT,'2016-01-01')  >=@pStartDate AND ISNULL(pc.UpdDT,'2016-01-01')<@pEndDate 
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

		END ELSE IF @pProcessCode = 'CONTACT_VIP'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT evips.RowID 			
			FROM RollsMary.dbo.eVIPService evips
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=evips.RowID AND aa.RefTable='eVIPService'
			WHERE ISNULL(evips.wUpdDt,'2016-01-01')  >=@pStartDate AND ISNULL(evips.wUpdDt,'2016-01-01')<@pEndDate 
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

		END ELSE IF @pProcessCode = 'CONTACT_MD'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT emdcn.RowID 			
			FROM RollsMary.dbo.eMDContactNotes emdcn
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=emdcn.RowID AND aa.RefTable='eMDContactNotes'
			WHERE ISNULL(emdcn.wUpdDt,'2016-01-01')  >=@pStartDate AND ISNULL(emdcn.wUpdDt,'2016-01-01')<@pEndDate 
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

		END  ELSE IF @pProcessCode = 'CONTACT_OTHER'
		BEGIN 

			INSERT INTO #tempRowID
			SELECT oc.RowID 			
			FROM sunerp.dbo.OtherContact oc		
			left JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RefRID=oc.RowID AND aa.RefTable='OtherContact'
			WHERE ISNULL(oc.UpdDt,'2016-01-01')  >=@pStartDate AND ISNULL(oc.UpdDt,'2016-01-01')<@pEndDate 
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )

		END  ELSE IF @pProcessCode = 'CONTACT_MEETUP'
		BEGIN 


			INSERT INTO #tempRowID
			SELECT DISTINCT ect.RowID 			
			FROM crm.dbo.eContactTran ect			
			LEFT JOIN crm.dbo.eContactTranParticipant ectp ON ectp.wContactTranRid= ect.RowID
			LEFT JOIN SUNERP_Warehouse.dbo.AgentActivity aa ON aa.RowID=ectp.RowID AND aa.RefTable='eContactTranParticipant'	
			WHERE ISNULL(ect.wUpdDt,'2016-01-01')  >=@pStartDate AND ISNULL(ect.wUpdDt,'2016-01-01')<@pEndDate 
			AND (@pSkipExist = 'N' OR aa.RowID IS NULL )
			
		END 

		DECLARE
    	@sBeginTranCount		INT = 0

		--BEGIN TRY
			--IF @sBeginTranCount = 0 BEGIN
		 --       BEGIN TRAN
		 --   END	

			WHILE (@sLoopCount<= ( SELECT MAX(RowNum) FROM #tempRowID)) 		
			BEGIN
				SET @sRefRowID=(SELECT  tr.RowID FROM #tempRowID tr WHERE tr.RowNum=@sLoopCount)
			
				EXEC spa.SetProcessAgentActivityDtl @pRefRowID = @sRefRowID,               -- bigint
				                                    @pProcessCode = @pProcessCode,           -- varchar(50)
				                                    @pErrCode = @pErrCode OUTPUT, -- int
				                                    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
				
				IF @pErrCode!=0 BEGIN
					PRINT 'error code : ' +CAST( @pErrCode AS VARCHAR(10)) + ' , message: ' + @pErrMsg+' , rowid: '+ CAST(@sRefRowID AS NVARCHAR(30))

					INSERT INTO #failedRowTable
					(
					    RowID,
						ErrorMsg
					)
					SELECT @sRefRowID, @pErrMsg		
				END
		        
				SET @sLoopCount=@sLoopCount+1
			END
		    
			--IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			--	COMMIT
			--END	

		   	SELECT RowNum,RowID,@pProcessCode AS ProcessCode
			FROM #tempRowID
			

			SELECT RowNum,
                   RowID,
				   @pProcessCode AS ProcessCode,
				   REPLACE(ErrorMsg,CHAR(10),'') AS ErrorMsg
			FROM #failedRowTable
		--END TRY
		--BEGIN CATCH
		--	DECLARE 
		--    	@sErrorNum INT, 
		--        @sCatchErrorMessage NVARCHAR(4000), 
		--        @xstate INT,
		--        @sProcedureName VARCHAR(100),
		--        @sRtnCodeLog INT,
		--        @sErrMessageLog NVARCHAR(4000)
		    
		--	SELECT 
		--    	@sErrorNum = ERROR_NUMBER(), 
		--        @sCatchErrorMessage = ERROR_MESSAGE(), 
		--        @xstate = XACT_STATE(), 
		--        @sProcedureName = OBJECT_NAME(@@PROCID)
			
		--    IF ISNULL(@pErrCode, 0) = 0 BEGIN
		--    	SET @pErrCode = 999;
		--    END
		--    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
		-- --   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	--	-- transaction created within this sp
		-- --       ROLLBACK;
		--	--END
		    
		  
		--END CATCH
       
	  IF OBJECT_ID('tempdb..#tempRowID') IS NOT NULL
			DROP TABLE #tempRowID;

	  IF OBJECT_ID('tempdb..#failedRowTable') IS NOT NULL
			DROP TABLE #failedRowTable;




			
    END

GO
