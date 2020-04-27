
CREATE PROCEDURE [CRMspq].[GetPier]	
	/*
		exec CRMspq.GetPier	 '', 0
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
			wJapanName		nvarchar(50) NOT NULL,
			wKoreaName		nvarchar(50) NOT NULL,
			wThaiName		nvarchar(50) NOT NULL,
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
			max((case when wType='PIER' then lp.RowID else 0 end)) as RowID,
			lp.wCode,
			max((case when wType='PIER' then lp.wTitle else '' end)) as wCName,
			max((case when wType='PIER_DTL_ENG' then lp.wTitle else '' end))  as wEName,
			max((case when wType='PIER_DTL_JPN' then lp.wTitle else '' end))  as wJapanName,
			max((case when wType='PIER_DTL_KOR' then lp.wTitle else '' end))  as wKoreaName,
			max((case when wType='PIER_DTL_THA' then lp.wTitle else '' end))  as wThaiName,
			max((case when wType='PIER' then lp.wActive else 'N' end)) as wActive,
			max((case when wType='PIER' then lp.wUserLineGrp else '' end)) as wUserLineGrp,
			max((case when wType='PIER' then lp.wUpdBy else -1 end)) as wUpdBy,
			max(ISNULL(mu.wName,'')) as wUpdName,  
			max(ISNULL(mu.wCName,'')) as wUpdCName,  
			max((case when lp.wType='PIER' then lp.wUpdDt else '1900-01-01' end)) as wUpdDt
		from 
			dbo.mCRMLookUp lp with (nolock)
		LEFT JOIN 
			dbo.mUsr AS mu with (nolock) ON lp.wUpdBy = mu.RowID
		where 
			lp.wType in ('PIER', 'PIER_DTL_ENG', 'PIER_DTL_JPN', 'PIER_DTL_KOR','PIER_DTL_THA')	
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
								 or l.wJapanName like '%'+@pTitle +'%' 
								 or l.wKoreaName like '%'+@pTitle +'%' 
								 or l.wThaiName like '%'+@pTitle +'%' )

		
END