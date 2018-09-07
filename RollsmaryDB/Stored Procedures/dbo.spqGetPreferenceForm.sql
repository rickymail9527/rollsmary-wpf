SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetPreferenceForm]
(
     @pAcctType      nvarchar(10),
     @pRecordRid	 VARCHAR(14),
	 @pCompNo	     int,
	 @pType			 varchar(10),
	 @pAuthIdentity  varchar(10)

)
AS
BEGIN
	SET NOCOUNT ON

	create Table #tempAgent
	(
		wCompNo			  int null,
		wRecordRid		  VARCHAR(14) null,
		wAgentCode        nvarchar(20) null,
		wAgentCode_Src    nvarchar(20) null,
		wAgentCode_Old    nvarchar(20) null,
		wType			  varchar(10) null,
		wCName			  nvarchar(30) null,
		wTel			  nvarchar(150) null,
		wAddress		  nvarchar(200) null,
		wNickName		  nvarchar(40) null,
		wNationality      varchar(3) null,
		wAuthIdentity     varchar(10) null,
		wFeatureRemark	  nvarchar(200) null
	)


	declare @rowCount int
	declare @nextReferRid bigint
	declare @currentReferRid bigint
	declare @compNoRowCount int
	declare @authIdentity varchar(10)
	declare @custAgentCodeIn varchar(14)

	set @pAuthIdentity = isnull(@pAuthIdentity,'')
	
	set @compNoRowCount = (select count(wCompNo) from mSeqNo where wTableCode = 'mPreferenceForm' and wCompNo = 10);
	if @compNoRowCount = 0
	BEGIN
	   
	   INSERT INTO mSeqNo([wCompNo],[wTableCode],[wSeqNo],[wPrefix])
			  VALUES (10,'mPreferenceForm',1000000000,'')
	END

	-----------------------------------------------------------------------------------------------------------------------------------
	
	set @rowCount = (select count(wRecordRid) from mPreferenceForm where wRecordRid = @pRecordRid and wType = @pType and wAuthIdentity = isnull(@pAuthIdentity,''))

	if (@pAcctType = 'AGENT' or @pAcctType = 'AUTH' or @pAcctType = 'BOSS' or @pAcctType = 'FAMILY' or @pAcctType = 'PARTNER' or @pAcctType = 'CLIENT')
	BEGIN
		if @rowCount = 0
		BEGIN
			--set @pType = case when @pType = '' then 'AGENT' else 'AUTH' end 
			exec spaNextSeq @pCompNo,'mPreferenceForm',@nextReferRid output;
			insert into #tempAgent (wRecordRid,wAgentCode,wAgentCode_Src,wAgentCode_Old,wType,wCName,wAuthIdentity,wTel,wAddress,wNickName,wNationality)
					  select wAgentCodeIn,wAgentCode,wAgentCode_Src,wAgentCode_Old,@pType,wCName,isnull(@pAuthIdentity,''),
							 wTel,wAddress,wNickName,wNationality from mAgent where wAgentCodeIn = @pRecordRid  and wType = @pType 
							 and ( wAuthIdentity =  @pAuthIdentity or isnull(wAuthIdentity,'') = @pAuthIdentity)

							        
			--select * from #tempAgent
			insert into mPreferenceForm(wType,wReferRid,wRecordRid,wAgentCode,wCName,wAuthIdentity,wTel,wAddress,wNickName,wHomeTown)
					 select wType,@nextReferRid,wRecordRid,wAgentCode,wCName,wAuthIdentity,wTel,wAddress,wNickName,wNationality from #tempAgent 

		END
	END


	--if @pAcctType = 'AUTH'
	--BEGIN
	--	if @rowCount = 0
	--	BEGIN

	--		exec spaNextSeq @pCompNo,'mPreferenceForm',@nextReferRid output;
	--	    --set @currentReferRid = (select wReferRid from mPreferenceForm where  wAgentCodeIn = @pAgentCodeIn and wType = 'AGENT' and isnull(wAuthIdentity,'') = '');

	--			insert into #tempAgent (wRecordRid,wAgentCode,wAgentCode_Src,wAgentCode_Old,wType,wCName,wAuthIdentity,wTel,wAddress,wNickName,wNationality)
	--				  select wAgentCodeIn,wAgentCode,wAgentCode_Src,wAgentCode_Old,@pType,wCName,isnull(@pAuthIdentity,''),
	--						 wTel,wAddress,wNickName,wNationality from mAgent  where wAgentCodeIn = @pRecordRid and wType = 'AUTH' and wAuthIdentity = 'AUTH'

        
	--		--select * from #tempAgent

	--	insert into mPreferenceForm(wType,wReferRid,wRecordRid,wAgentCode,wCName,wAuthIdentity,wTel,wAddress,wNickName,wHomeTown)
	--				 select wType,@nextReferRid,wRecordRid,wAgentCode,wCName,wAuthIdentity,wTel,wAddress,wNickName,wNationality from #tempAgent 

	--	END
	--END


	if @pAcctType = 'CUST'
	BEGIN
		if @rowCount = 0
		BEGIN

			exec spaNextSeq @pCompNo,'mPreferenceForm',@nextReferRid output;
				 
			insert into #tempAgent (wRecordRid,wAgentCode,wAgentCode_Src,wAgentCode_Old,wType,wCName,wAuthIdentity,wTel,wAddress,wNickName,wNationality,wFeatureRemark)
					  select c.RowId,a.wAgentCode,a.wAgentCode_Src,a.wAgentCode_Old,@pType,c.wCustCName,isnull(@pAuthIdentity,''),
							 null,null,c.wNickName,null,c.wFeatureRemark 
					    from 
							  mCustomer c 
				   inner join 
							  mAgent a 
						  on 
						      c.wAgentCodeIn = a.wAgentCodeIn    
					   
					    where  c.RowId = @pRecordRid and a.wType = 'AGENT' and (a.wAuthIdentity = null or a.wAuthIdentity = '')

        
			--select * from #tempAgent

		insert into mPreferenceForm(wType,wReferRid,wRecordRid,wAgentCode,wCName,wAuthIdentity,wTel,wAddress,wNickName,wHomeTown,wGuestFeature)
					 select wType,@nextReferRid,wRecordRid,wAgentCode,wCName,wAuthIdentity,wTel,wAddress,wNickName,wNationality,wFeatureRemark from #tempAgent 

		END
	END
	

	select * from mPreferenceForm where wRecordRid = @pRecordRid and wType = @pType and (wAuthIdentity = isnull(@pAuthIdentity,'') or wAuthIdentity = @pAuthIdentity )

	IF OBJECT_ID('tempdb..#tempAgent') IS NOT NULL
		DROP TABLE #tempAgent

END




GO
