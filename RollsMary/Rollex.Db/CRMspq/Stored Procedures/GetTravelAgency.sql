
CREATE PROCEDURE [CRMspq].[GetTravelAgency]	
	/*
		-- CRM > 票務管理 > 旅行社管理
		exec CRMspq.GetTravelAgency		 '', 0
	*/	 

	@pCode	varchar(36)='',
	@pRowID bigint=0,
	@pTitle nvarchar(50)='',
	@pActive varchar(1)='',
	@pLineGrp nvarchar(10)=''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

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

	;with cteLst as (
		select	
			max((case when wType='AGENCY' then lp.RowID else 0 end)) as RowID,
			lp.wCode,
			max((case when wType='AGENCY' then lp.wTitle else '' end)) as wCName,
			max((case when wType='AGENCY' then lp.wDescr else '' end)) as wEName,
			cast(max((case when wType='AGENCYDTL_HOTEL' then lp.wActive else 'N' end)) as char(1))  as wIsHotel,
			cast(max((case when wType='AGENCYDTL_CAR' then lp.wActive else 'N' end)) as char(1))  as wIsCar,
			cast(max((case when wType='AGENCYDTL_AIR' then lp.wActive else 'N' end)) as char(1))  as wIsAirTicket,
			cast(max((case when wType='AGENCYDTL_TICK' then lp.wActive else 'N' end)) as char(1))  as wIsTicket,
			max((case when wType='AGENCY' then lp.wActive else 'N' end)) as wActive,
			max((case when wType='AGENCY' then lp.wUserLineGrp else '' end)) as wUserLineGrp,
			max((case when wType='AGENCY' then lp.wUpdBy else -1 end)) as wUpdBy,
			max(ISNULL(mu.wName,'')) as wUpdName,  
			max(ISNULL(mu.wCName,'')) as wUpdCName,  
			max((case when lp.wType='AGENCY' then lp.wUpdDt else '1900-01-01' end)) as wUpdDt
		from 
			dbo.mCRMLookUp lp with (nolock)
		LEFT JOIN 
			dbo.mUsr AS mu with (nolock) ON lp.wUpdBy = mu.RowID
		where 
			lp.wType in ('AGENCY', 'AGENCYDTL_HOTEL', 'AGENCYDTL_CAR', 'AGENCYDTL_AIR','AGENCYDTL_TICK')	
			and (isnull(@pCode,'')='' or lp.wCode like '%'+@pCode +'%' )
			and (isnull(@pRowID,0)=0 or lp.RowID =@pRowID)		
			and (isnull(@pActive,'')='' or lp.wActive =@pActive)
			and (isnull(@pLineGrp,'')='' or lp.wUserLineGrp =@pLineGrp)
		group by 
			lp.wCode
	)
	Select * 
	from 
		cteLst l
	where 
		 (isnull(@pTitle,'')=''  or l.wCName like '%'+@pTitle +'%' 
								 or l.wEName like '%'+@pTitle +'%' 
		  )

		
END