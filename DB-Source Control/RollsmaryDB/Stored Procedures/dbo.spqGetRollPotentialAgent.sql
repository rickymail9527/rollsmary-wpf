SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetRollPotentialAgent]
(
	/*		
		exec spqGetRollPotentialAgent '', '','', '','N'
		exec spqGetRollPotentialAgent '', '','1000010244', 1000000000,'N'
		exec spqGetRollPotentialAgent '10', '','', null,'Y'
		exec spqGetRollPotentialAgent '10', '','', null,'N'
		此Function 有三個功能
		1.If @pTranNo<> '' and @pPotentialFollowUpBy <> ''
			會Update該潛質戶是否已有人跟進
		3.If @pCountOnly = 'Y'
			For 場面定期Run 此SP 檢查有沒有潛質客戶
		4.If @pCountOnly = 'N'
			For 場面顯示潛質客戶
	*/
	@pCompNo int=0, 
	@pAgentCodeIn varchar(14)='',
	@pTranNo varchar(14)='',
	@pPotentialFollowUpBy BIGINT=null,
	@pCountOnly		VARCHAR(1)= 'N'
	--@pIsPotentialAgent VARCHAR(1)=''   -- Show Y/N
)
AS
BEGIN
	CREATE TABLE #sRtnLst (
		RowID BIGINT IDENTITY(1,1) NOT NULL primary key,
		wCompNo							INT, 
		wCompCName						NVARCHAR(30),
		wTranNo 						varchar(14),		
		wAgentCodeIn 					varchar(14), 
		wAgentCode						NVARCHAR(20), 
		wAgentCName						NVARCHAR(30), 
		wAgentCode_Display				NVARCHAR(40),
		wInDateTime						DATETIME NULL,
		wAddInAmt						NUMERIC(18,4)  DEFAULT 0, 
		wRollingAmt						NUMERIC(18,4)  DEFAULT 0,
		wIsPotentialAgent				VARCHAR(1),
		wStatusDesc						NVARCHAR(30),
		wPotentialFollowUpBy			BIGINT NULL,		
		wPotentialFollowUpDt			DATETIME NULL,
		wPotentialFollowUpCName			NVARCHAR(30),
		wActionStatus					NVARCHAR(30),
		wHasFollowUp					VARCHAR(1),
		wNotConfirmCnt					INT
	);
		
	
		/*
		-- For EDMX
		Select 
			RowID,
			wCompNo, 			
			wCompCName,			
			wTranNo,			
			wAgentCodeIn,		
			wAgentCode,			
			wAgentCName,		
			wAgentCode_Display,	
			wInDateTime,
			wAddInAmt,			
			wRollingAmt,		
			wIsPotentialAgent,
			wStatusDesc,  
			wPotentialFollowUpBy,
			wPotentialFollowUpDt,
			wPotentialFollowUpCName,
			wActionStatus,
			wHasFollowUp,
			wNotConfirmCnt
		from #sRtnLst
		return 
		*/

	SET NOCOUNT ON 
	SET XACT_ABORT ON  
	
	BEGIN TRY
		--declare @sAddInMinRoll NUMERIC(18,4) 
		declare @sStatus varchar(30)
		declare @sTotalCnt INT
		declare @sConfirmCnt INT

		--Select @sAddInMinRoll =cast(wValue as NUMERIC(18,4))  from mSysTable where wItemCode ='POTENTIAL_ADDIN_ROLL'
		
		-- default value
		--set @sAddInMinRoll=ISNULL (@sAddInMinRoll, 3000000)

		if (isnull(@pTranNo,'')<>'' and isnull(@pPotentialFollowUpBy,0)<>0) begin
			set @sStatus ='FAIL'
			if (Select count(*) from eRollTran where wTranNo =@pTranNo and isnull(wPotentialFollowUpBy,0)=0)>0 begin
				begin transaction
					update eRollTran set 
										 --wIsPotentialAgent='Y', 
										 wPotentialFollowUpBy=@pPotentialFollowUpBy, 
										 wPotentialFollowUpDt =getdate()
					where wTranNo =@pTranNo 
				commit transaction
				set @sStatus ='OK'				
			end
			else 
				set @sStatus ='Record Not Found'				
			insert into #sRtnLst (	wCompNo,  
									wCompCName, 
									wTranNo, 
									wAgentCodeIn, 
									wAgentCode, 
									wAgentCName, 
									wAgentCode_Display, 
									wInDateTime,											
									wAddInAmt, 
									wRollingAmt,
									wIsPotentialAgent,
									wStatusDesc, 
									wPotentialFollowUpBy, 
									wPotentialFollowUpCName,
									wPotentialFollowUpDt,
									wActionStatus,
									wNotConfirmCnt,
									wHasFollowUp
								)
					Select   
									wCompNo				= 0 , 
									wCompCName			= '' , 
									wTranNo				= '', 
									wAgentCodeIn		= '', 
									wAgentCode			= '',
									wAgentCName			= '', 
									wAgentCode_Display  = '',
									wInDateTime			= NULL,
									wAddInAmt			= 0, 
									wRollingAmt			= 0, 
									wIsPotentialAgent	= '', 
									wStatusDesc			= '',
									wPotentialFollowUpBy = 0,
									wPotentialFollowUpCName = '',
									wPotentialFollowUpDt	= null, 
									wActionStatus		= @sStatus,
									wNotConfirmCnt		= 0,
									wHasFollowUp =''
				
			Select 
				* 
			from #sRtnLst			
			return 0 
		end

		IF @pCountOnly  = 'N' BEGIN
				insert into #sRtnLst(
									wCompNo,  
									wCompCName, 
									wTranNo, 
									wAgentCodeIn , 
									wAgentCode, 
									wAgentCName , 
									wAgentCode_Display, 
									wInDateTime,											
									wAddInAmt, 
									wRollingAmt,
									wIsPotentialAgent,
									wStatusDesc,
									wPotentialFollowUpBy, 
									wPotentialFollowUpCName,
									wPotentialFollowUpDt
								)
					select  
									h.wCompNo, 
									c.wCName, 
									h.wTranNo, 
									h.wAgentCodeIn, 
									m.wAgentCode,
									m.wCName, 
									m.wAgentCode_Display, 
									h.wInDateTime,											 
									wAddInAmt = sum((case when d.wSetType ='KEY' then d.wRolling else 0 end)) ,
									wRolling = sum(d.wRolling) ,
									wIsPotentialAgent = max(isnull(h.wIsPotentialAgent,'N')), 
									wStatusDesc = '' ,
									wPotentialFollowUpBy = max(h.wPotentialFollowUpBy),
									wPotentialFollowUpCName = max(usr.wCName),
									wPotentialFollowUpDt = max(h.wPotentialFollowUpDt)						
					from eRollTran h
					left join eRollTranDtl d on h.wTranNo=d.wTranNo 
					left join mAgent m on m.wAgentCodeIn =h.wAgentCodeIn
					left join mCompany c on c.wCompNo =d.wCompNo
					left join mUsr usr on usr.RowID =h.wPotentialFollowUpBy			  
					where	h.wStatus ='O' 
							and h.wIsPotentialAgent='Y'
							and (@pCompNo ='' or @pCompNo =h.wCompNo ) 
							and (@pAgentCodeIn ='' or @pAgentCodeIn =h.wAgentCodeIn)
							--and (@pIsPotentialAgent='' or @pIsPotentialAgent=isnull(h.wIsPotentialAgent,'N'))
							--and (m.wLineGrp in ('X', 'Z', 'E'))			
							AND ISNULL(h.wShowType,'') in ('','BX','E')		 	
					group by h.wTranNo, h.wCompNo , h.wInDateTime, h.wAgentCodeIn, m.wAgentCode, m.wCName, m.wAgentCode_Display, c.wCName 
	
					Update #sRtnLst set wStatusDesc  = (case when isnull(wPotentialFollowUpBy,0)<>0 then N'已確認' else N'未確認' end ),
										wHasFollowUp = (case when isnull(wPotentialFollowUpBy,0)<>0 then 'Y' else 'N' end )
					--delete from #sRtnLst 
					--	where wAgentCodeIn Not in (
					--						select wAgentCodeIn from mAgent m where wLineGrp in ('X', 'Z', 'E') and wstatus='A' and wType='AGENT'
					--						and exists (Select * from eCreditTran where wAgentCodeIn =m.wAgentCodeIn and wStatus='O' 
					--									and wMthInterestAmt >0 
					--									and wCreditAmt=0 
					--									and wCapitalAmt=0
					--									and wCreditCapitalAmt=0
					--									and wMasterCasinoCreditAmt=0
					--									)
					--						)
					--delete from #sRtnLst where wAddInAmt < @sAddInMinRoll

					Select @sTotalCnt =count(*) from #sRtnLst	
					Select @sConfirmCnt =count(*) from #sRtnLst where isnull(wPotentialFollowUpBy,0)<>0
					Update #sRtnLst set wNotConfirmCnt =@sTotalCnt - @sConfirmCnt 
			END
		ELSE BEGIN 
			insert into #sRtnLst(
									wCompNo,  
									wCompCName, 
									wTranNo, 
									wAgentCodeIn , 
									wAgentCode, 
									wAgentCName , 
									wAgentCode_Display, 
									wInDateTime,											
									wAddInAmt, 
									wRollingAmt,
									wIsPotentialAgent,
									wStatusDesc,
									wPotentialFollowUpBy, 
									wPotentialFollowUpCName,
									wPotentialFollowUpDt
								)
					select  
									h.wCompNo, 
									c.wCName, 
									h.wTranNo, 
									h.wAgentCodeIn, 
									wAgentCode = '',
									wAgentCName = '', 
									wAgentCode_Display = '', 
									h.wInDateTime,											 
									wAddInAmt = 0 ,
									wRolling = 0 ,
									wIsPotentialAgent = max(isnull(h.wIsPotentialAgent,'N')), 
									wStatusDesc = '' ,
									wPotentialFollowUpBy = max(h.wPotentialFollowUpBy),
									wPotentialFollowUpCName = '',
									wPotentialFollowUpDt = max(h.wPotentialFollowUpDt)						
					from eRollTran h
					left join mCompany c on c.wCompNo =h.wCompNo
					where	h.wStatus ='O' 
							and h.wIsPotentialAgent='Y'
							and (@pCompNo ='' or @pCompNo =h.wCompNo ) 
							and (@pAgentCodeIn ='' or @pAgentCodeIn =h.wAgentCodeIn)
							--and (@pIsPotentialAgent='' or @pIsPotentialAgent=isnull(h.wIsPotentialAgent,'N'))
							--and (m.wLineGrp in ('X', 'Z', 'E'))		
							AND ISNULL(h.wShowType,'') in ('','BX','E')			 	
					group by h.wTranNo, h.wCompNo , h.wInDateTime, h.wAgentCodeIn, c.wCName 
					Select @sTotalCnt =count(*) from #sRtnLst	
					Select @sConfirmCnt =count(*) from #sRtnLst where isnull(wPotentialFollowUpBy,0)<>0
					Update #sRtnLst set wNotConfirmCnt =@sTotalCnt - @sConfirmCnt 
		END 
			-- Return Result
			Select * from #sRtnLst order by wCompNo , wTranNo 
		Return 0	 
	 END TRY 
	 BEGIN CATCH
ErrorHandle:
		IF XACT_STATE() != 0 AND @@trancount > 0 BEGIN
        	ROLLBACK TRANSACTION;
        END
		DECLARE @vLogInfo NVARCHAR(MAX), @sProc NVARCHAR(100)
        DECLARE @sRtnCodeLog INT;
        DECLARE @sErrMessageLog NVARCHAR(MAX)
		SET @vLogInfo = 'Update eRollTran===> TranNo:' +@pTranNo;
    	SELECT @sProc = OBJECT_NAME(@@PROCID)		
		SET @sErrMessageLog = ERROR_MESSAGE();
        EXEC spa.WriteErrorLog @pCompNo, @pCompNo, @sProc, @vLogInfo, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT		
		RETURN -1
	 END CATCH
END



GO
