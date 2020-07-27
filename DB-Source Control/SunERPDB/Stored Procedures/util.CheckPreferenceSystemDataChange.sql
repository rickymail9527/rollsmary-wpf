SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [util].[CheckPreferenceSystemDataChange] 
AS
BEGIN

		DECLARE @sStartDt DATETIME2(7)=DATEADD(MINUTE,-60,dbo.fnUTC8Now()),
			@sEndDt DATETIME2(7)= dbo.fnUTC8Now(),
			@sErrCode INT ,
			@sErrMsg NVARCHAR(200),
			@sLoopStart BIGINT=0

				  			 

			DECLARE @sTmpResult TABLE (
				RowNum		INT  IDENTITY PRIMARY KEY,
				AgentCodeIn varchar(14),
				ProcessCode VARCHAR(50)
			)

			;WITH CheckTableChange AS (
				SELECT DISTINCT wAgentCodeIn AgentCodeIn,'ePurchase' ProcessCode FROM crm.dbo.ePurchase
				WHERE wUpdDt>@sStartDt AND wUpdDt<@sEndDt AND wAgentCodeIn!=''
				UNION ALL                
				SELECT DISTINCT eb.wReqAgentCodeIn AS AgentCodeIn,'eBookingRestaurant' ProcessCode FROM crm.dbo.eBookingRestaurant ebr
				INNER JOIN crm.dbo.eBooking eb ON eb.RowID =ebr.wBookingRid
				WHERe ebr.wUpdDt>@sStartDt AND ebr.wUpdDt<@sEndDt AND wReqAgentCodeIn!=''
			    UNION ALL  
				SELECT DISTINCT eb.wReqAgentCodeIn AS AgentCodeIn,'eBookingRoom' ProcessCode FROM CRM.dbo.eBookingRoom ebr 
				INNER JOIN crm.dbo.eBooking eb ON eb.RowID =ebr.wBookingRid
				WHERe ebr.wUpdDt>@sStartDt AND ebr.wUpdDt<@sEndDt AND wReqAgentCodeIn!=''
				UNION ALL  
				SELECT DISTINCT  eb.wReqAgentCodeIn AS AgentCodeIn,'eBookingHeli' ProcessCode
				FROM crm.dbo.eBookingHeli ebh
				INNER JOIN crm.dbo.eBooking eb ON eb.RowID =ebh.wBookingRid
				WHERe ebh.wUpdDt>@sStartDt AND ebh.wUpdDt<@sEndDt AND wReqAgentCodeIn!=''
				UNION ALL  
				SELECT DISTINCT  eb.wReqAgentCodeIn AS AgentCodeIn,'eBookingFerry' ProcessCode
				FROM crm.dbo.eBookingFerry ebf
				INNER JOIN crm.dbo.eBooking eb ON eb.RowID =ebf.wBookingRid
				WHERe ebf.wUpdDt>@sStartDt AND ebf.wUpdDt<@sEndDt AND wReqAgentCodeIn!=''
				UNION ALL  
				SELECT DISTINCT  eb.wReqAgentCodeIn AS AgentCodeIn,'eBookingPrivatePlane' ProcessCode
				FROM crm.dbo.eBookingPrivatePlane ebpp
				INNER JOIN crm.dbo.eBooking eb ON eb.RowID =ebpp.wBookingRid
				WHERe ebpp.wUpdDt>@sStartDt AND ebpp.wUpdDt<@sEndDt AND wReqAgentCodeIn!=''
				UNION ALL  
				SELECT DISTINCT  eb.wReqAgentCodeIn AS AgentCodeIn,'eBookingAirTicket' ProcessCode
				FROM crm.dbo.eBookingAirTicket ebat
				INNER JOIN crm.dbo.eBooking eb ON eb.RowID =ebat.wBookingRid
				WHERe ebat.wUpdDt>@sStartDt AND ebat.wUpdDt<@sEndDt AND wReqAgentCodeIn!=''
				UNION ALL  
				SELECT DISTINCT  lo.wAgentCodeIn AS AgentCodeIn,'eLimoOrder' ProcessCode
				FROM RollsMary.dbo.eLimoOrder lo 
				WHERe lo.wUpdDt>@sStartDt AND lo.wUpdDt<@sEndDt
				UNION ALL  
				SELECT DISTINCT  eb.wReqAgentCodeIn AS AgentCodeIn,'eBookingAirTicket' ProcessCode
				FROM crm.dbo.eBookingShow ebs
				INNER JOIN crm.dbo.eBooking eb ON eb.RowID =ebs.wBookingRid
				WHERe ebs.wUpdDt>@sStartDt AND ebs.wUpdDt<@sEndDt AND wReqAgentCodeIn!=''
				UNION ALL  
				SELECT DISTINCT  et.wAgentCodeIn AS AgentCodeIn,'eExpTran' ProcessCode
				FROM RollsMary.dbo.eExpTran et				
				WHERe et.wUpdDt>@sStartDt AND et.wUpdDt<@sEndDt 
				UNION ALL  
				SELECT DISTINCT  miop.wAgentCodeIn AS AgentCodeIn,'mAgentInOutPeriod' ProcessCode
				FROM  RollsMary.dbo.mAgentInOutPeriod miop
				WHERe miop.wUpdDt>@sStartDt AND miop.wUpdDt<@sEndDt 
				UNION ALL  
				SELECT DISTINCT  eg.wReqAgentCodeIn AS AgentCodeIn,'eGift' ProcessCode
				FROM CRM.dbo.eGift eg
				WHERe eg.wUpdDt>@sStartDt AND eg.wUpdDt<@sEndDt 
				UNION ALL  
				SELECT DISTINCT  cce.AgentCodeIn AS AgentCodeIn,'CreditControlExt' ProcessCode
				FROM SUNERP.dbo.CreditControlExt  cce
				WHERe cce.UpdDT>@sStartDt AND cce.UpdDT<@sEndDt 
				UNION ALL  
				SELECT DISTINCT  eiou.wAgentCodeIn AS AgentCodeIn,'eIOUTran' ProcessCode
				FROM RollsMary.dbo.eIOUTran  eiou
				WHERe eiou.wUpdDT>@sStartDt AND eiou.wUpdDT<@sEndDt 
				UNION ALL 
				SELECT DISTINCT  ect.wAgentCodeIn AS AgentCodeIn,'eCreditTran' ProcessCode
				FROM RollsMary.dbo.eCreditTran  ect
				WHERe ect.wUpdDT>@sStartDt AND ect.wUpdDT<@sEndDt
				UNION ALL 
				SELECT DISTINCT  ect.wAgentCodeIn AS AgentCodeIn,'eChipTran' ProcessCode
				FROM RollsMary.dbo.eChipTran  ect
				WHERe ect.wUpdDT>@sStartDt AND ect.wUpdDT<@sEndDt
				UNION ALL 
				SELECT DISTINCT  ert.wAgentCodeIn AS AgentCodeIn,'eRollTran' ProcessCode
				FROM RollsMary.dbo.eRollTran  ert
				WHERe ert.wUpdDT>@sStartDt AND ert.wUpdDT<@sEndDt
				UNION ALL /*
				SELECT DISTINCT  eotds.wAgentCodeIn AS AgentCodeIn,'eOPTranDtlSection' ProcessCode
				FROM RollsMary.opt.eOPTranDtlSection  eotds
				WHERe eotds.d>@sStartDt AND eotds.wUpdDT<@sEndDt
				UNION ALL */
				SELECT DISTINCT  mabrd.wAgentCodeIn AS AgentCodeIn,'mAgentBalRollingDay' ProcessCode
				FROM  RollsMary.dbo.mAgentBalRollingDay  mabrd
				WHERe mabrd.wUpdDt>@sStartDt AND mabrd.wUpdDt<@sEndDt
				UNION ALL
				SELECT DISTINCT  mabrm.wAgentCodeIn AS AgentCodeIn,'mAgentBalRollingMonth' ProcessCode
				FROM  RollsMary.dbo.mAgentBalRollingMonth  mabrm
				WHERe mabrm.wUpdDt>@sStartDt AND mabrm.wUpdDt<@sEndDt				
				UNION ALL
				SELECT DISTINCT  mc.wAgentCodeIn AS AgentCodeIn,'mCustomer' ProcessCode
				FROM  RollsMary.dbo.mCustomer  mc
				WHERe mc.wUpdDt>@sStartDt AND mc.wUpdDt<@sEndDt
				UNION ALL
				SELECT DISTINCT  bpt.wAgentCodeIn AS AgentCodeIn,'eBPlayTran' ProcessCode
				FROM  RollsMary.dbo.eBPlayTran   bpt
				WHERe bpt.wUpdDt>@sStartDt AND bpt.wUpdDt<@sEndDt
				UNION ALL
				SELECT DISTINCT  ertd.wAgentCodeIn AS AgentCodeIn,'eRollTranDtl' ProcessCode
				FROM  RollsMary.dbo.eRollTranDtl   ertd
				WHERe ertd.wUpdDt>@sStartDt AND ertd.wUpdDt<@sEndDt
				UNION ALL
				SELECT DISTINCT  ec.wAgentCodeIn AS AgentCodeIn,'eComplaint' ProcessCode
				FROM  crm.dbo.eComplaint   ec
				WHERe ec.wUpdDt>@sStartDt AND ec.wUpdDt<@sEndDt
				UNION ALL
				SELECT DISTINCT  pt.AgentCodeIn AS AgentCodeIn,'PitTranSeat' ProcessCode
				FROM  SUNERP.dbo.PitTranSeat   pts
				INNER JOIN sunerp.dbo.PitTran pt ON pt.RowID=pts.PitTranRID 
				WHERe pts.UpdDt>@sStartDt AND pts.UpdDt<@sEndDt
				UNION ALL
				SELECT DISTINCT  eftd.wAgentCodeIn AS AgentCodeIn,'eForeignTranDtl' ProcessCode
				FROM  RollsMary.dbo.eForeignTranDtl eftd
				WHERe eftd.wUpdDt>@sStartDt AND eftd.wUpdDt<@sEndDt
				UNION ALL
				SELECT DISTINCT  pt.AgentCodeIn AS AgentCodeIn,'PitTran' ProcessCode
				FROM  dbo.PitTran pt
				WHERe pt.UpdDt>@sStartDt AND pt.UpdDt<@sEndDt							

			)			
		INSERT INTO @sTmpResult
		(
		    AgentCodeIn,
		    ProcessCode
		)	
		SELECT ctc.AgentCodeIn,
               ctc.ProcessCode FROM CheckTableChange ctc
	

	
		--	SELECT * FROM 
		SET @sLoopStart=0

		WHILE @sLoopStart<(SELECT MAX(RowNum) FROM @sTmpResult) BEGIN

				DECLARE @sXMLAgentPreferenceDtl XML;				

				SELECT @sXMLAgentPreferenceDtl = (
							SELECT AgentCodeIn,
								   ProcessCode
							FROM @sTmpResult WHERE RowNum=@sLoopStart
							FOR XML RAW ('Record'), ROOT ('DataSet'));
								
				EXEC RollsMary.spa.SetQueProcs @pProcsType = 'PREFERENCE_AGENTPREFERENCEDTL_PROCESS',     -- varchar(50)
											   @pSpParamXML = @sXMLAgentPreferenceDtl,          -- xml
											   @pErrCode = @sErrCode OUTPUT, -- int
											   @pErrMsg = @sErrMsg OUTPUT    -- nvarchar(200)


				IF @sErrCode > 0 BEGIN
					RAISERROR (@sErrMsg, 16, 1);
				END

			SET @sLoopStart=@sLoopStart+1;
		END
						
END

GO
