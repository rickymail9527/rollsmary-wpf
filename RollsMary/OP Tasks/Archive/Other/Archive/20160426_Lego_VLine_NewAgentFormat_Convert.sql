	/*
		
		select wAgentCode from zImportVLineAcct group by wAgentcode having count(*)>1
		select wAgentCode_new from zImportVLineAcct group by wAgentcode_new having count(*)>1
		


			
		select * from zImportVLineAcct where wAgentCode_New like '%5D268%'
		-- adj source data
		update n 
			set wAgentCode='V'+wAgentCode

		from 
			zImportVLineAcct n 
		
		update n 
			set wAgentCode_New='V'+wAgentCode_New
		from 
			zImportVLineAcct n

		update n 
			set wAgentCode_New= right(wAgentCode_New, len(wAgentCode_New)-1)
		from 
			zImportVLineAcct n where left(wAgentCode_New,1)='V'

		select * from 881V16
		-- Select * from zImportVLineAcct order by wAgentCode
		-- Select * from zImportVLineAcct where left(wAgentCode_New,1)<>'V'


		 select 'V'+F1, F2, F3
		  from 
		  zImportVLine z
		  left join mAgent m on m.wAgentCode='V'+z.F1 and m.wLineGrp ='V'
		  where m.RowID is null

		 CREATE TABLE dbo.zImportVLineAcctResult
		(
			wAgentCodeIn varchar(14) null,
			wAgentCode varchar(20) null,
			wAgentCode_Old nvarchar(20) null,
			wAgentCode_Src nvarchar(20) null,
			wAgentName nvarchar(200) null,
			wAgentLevel	int,
			wAgentCode_New nvarchar(50) null,
			wShareGrp_Old nvarchar(10) null,
			wShareGrp_New nvarchar(10) null,
			wPartA varchar(20) null,
			wPartB varchar(20) null,
			wPartC varchar(20) null,
			wAgentCode_New_Final nvarchar(20) null,		
			wGroupNo_New	nvarchar(15) null,
			wAgentNo_New	nvarchar(20) null,
			wAgentCode_Display_New nvarchar(30) null,
			wAgentCode_Src_New nvarchar(20) null,
			wSort1_New nvarchar(20) null,
			wSort2_New nvarchar(20) null,
			wSort3_New nvarchar(20) null,
			wErrMsg varchar(1000)
		)

		
	*/
	/*
	-- Step 1 
		truncate table zImportVLine
		truncate table zImportVLineAcct		
		
		insert into  zImportVLineAcct (wAgentCode, wAgentName, wAgentCode_New)
		Select F1, F2, F3 from zImportVLine

		-- adj source data
		update n 
			set wAgentCode='V'+wAgentCode
		from 
			zImportVLineAcct n 
		
		--Chc
		Select * from zImportVLineAcct


	*/

	declare @sErrMsg nvarchar(1000)
	declare @sPreview int
	declare @sSkipErrMsg int
	set @sErrMsg=''
	set @sPreview=0
	set @sSkipErrMsg =1

	IF object_id('tempdb..#sResult') IS NOT NULL
			DROP TABLE #sResult
	IF object_id('tempdb..#sErrorRtnList') IS NOT NULL
			DROP TABLE #sErrorRtnList 

	CREATE TABLE #sResult
	(
		wAgentCodeIn varchar(14) null,
		wAgentCode varchar(20) null,
		wAgentCode_Old nvarchar(20) null,
		wAgentCode_Old_New nvarchar(20) null,
		wAgentCode_Src nvarchar(20) null,
		wAgentName nvarchar(200) null,
		wAgentLevel	int,
		wAgentCode_New nvarchar(50) null,
		wShareGrp_Old nvarchar(10) null,
		wShareGrp_New nvarchar(10) null,
		wAgentCode_Display nvarchar(30) null,
		wPartA varchar(20) null,
		wPartB varchar(20) null,
		wPartC varchar(20) null,
		wAgentCode_New_Final nvarchar(20) null,		
		wGroupNo_New	nvarchar(15) null,
		wAgentNo_New	nvarchar(20) null,
		wAgentCode_Display_New nvarchar(30) null,
		wAgentCode_Src_New nvarchar(20) null,
		wSort1_New nvarchar(20) null,
		wSort2_New nvarchar(20) null,
		wSort3_New nvarchar(20) null,
		wErrMsg varchar(1000) 
	)
	CREATE TABLE #sErrorRtnList
	(
		wAgentCode varchar(20) null,
		wAgentName nvarchar(200) null,		
		wAgentCode_New nvarchar(20) null,
		wErrMsg varchar(100)
	)
	/*
		wAgentCode_Old=wAgentCode
	wAgentCode= wAgentCode_New
	wAgentCode_Display =wAgentCode_New
	 wAgentNo =wAgentCode_New
	  wShareGrp =wAgentCode_New
	  
	  select * from 
		zImportVLineAcct n order by wAgentCode
	*/
	insert into #sResult (wAgentCode, wAgentName, wAgentCode_New)
	select 
		ltrim(rtrim(wAgentCode)), wAgentName, ltrim(rtrim(wAgentCode_New))
	from 
		zImportVLineAcct n 

	update z set 
		z.wAgentCodeIn=m.wAgentCodeIn,
		z.wAgentLevel=m.wAgentLevel,
		z.wAgentCode_Old = m.wAgentCode_Old,
		z.wAgentCode_Src =m.wAgentCode_Src,
		z.wAgentCode_Display= m.wAgentCode_Display,
		z.wShareGrp_Old=(case when m.wAgentLevel>=3 then m.wShareGrp else null end)
	from 
		#sResult z
	inner join 
		mAgent m on m.wAgentCode=z.wAgentCode
		--zImportAgent m on m.wAgentCode=z.wAgentCode
	where m.wLineGrp='V'
		and m.wType='AGENT'
		--and m.wStatus='A'


		
	-- update ShareGrp
	update agent set 
		agent.wShareGrp_New= share.wAgentCode_New	
	from 
		#sResult agent
	inner join 
		#sResult share on agent.wShareGrp_Old =share.wAgentCode
	where 
		agent.wAgentLevel >=3 and share.wAgentLevel =2

	update ag set
		ag.wShareGrp_New=wShareGrp_Old		
	from 
		#sResult ag
	where ag.wAgentLevel >=3 
		and ag.wShareGrp_New is null

	----------------------------------------------------------------------------		
	

	--select * from #sResult a where wAgentLevel=2

	-- 

	/*
	if isnull((select count(*) from #sResult z where wAgentLevel <=2 and patindex('%[0-9]%', z.wAgentCode_New)>0), 0)>0
	begin
		set @sErrMsg = @sErrMsg + 'Not allow numeric in New ShareGrp Code'
		insert into #sErrorRtnList (wAgentCode, wAgentName, wAgentCode_New, wErrMsg )
			select wAgentCode, wAgentName, wAgentCode_New,
					'Not allow numeric in New ShareGrp Code'
				from #sResult z where wAgentLevel <=2 and patindex('%[0-9]%', z.wAgentCode_New)>0
	end
	*/
	if isnull((Select count(*) from #sResult where wAgentCodeIn is null), 0)>0
	begin
		set @sErrMsg = @sErrMsg + ', AgentCode not found in Agent Master'
		/*
		insert into #sErrorRtnList (wAgentCode, wAgentName, wAgentCode_New, wErrMsg )
			select wAgentCode, wAgentName, wAgentCode_New,
				'AgentCode not found in Agent Master'
				from #sResult where wAgentCodeIn is null
		set @sErrMsg = @sErrMsg + 'AgentCode not found in Agent Master'
		*/
		update z set 
			wErrMsg='AgentCode not found in Agent Master'
		from #sResult z
		where 
			wAgentCodeIn is null
	end
	
	if isnull((Select Top 1 count(*) from #sResult group by wAgentCode having count(*)>1 ), 0) > 0
	begin
		set @sErrMsg = @sErrMsg + ', duplicate AgentCode for convertion '
		/*
		insert into #sErrorRtnList (wAgentCode, wAgentName, wAgentCode_New, wErrMsg )
		 select wAgentCode, null, null,
			'duplicate AgentCode for convertion '
			from #sResult group by wAgentCode having count(*)>1
		*/
		update z set 
			wErrMsg='duplicate AgentCode for convertion'
		from #sResult z
		where 
			wAgentCode in (select wAgentCode from #sResult group by wAgentCode having count(*)>1)

	end
	if isnull((Select Top 1 count(*) from #sResult where wAgentCode_New is not null group by wAgentCode_New having count(*)>1), 0) > 0
	begin
		set @sErrMsg = @sErrMsg + ', duplicate AgentCode_New'
		/*
		insert into #sErrorRtnList (wAgentCode, wAgentName, wAgentCode_New, wErrMsg )
		 select null, null, wAgentCode_New ,
			'duplicate duplicate AgentCode_New'
			from #sResult group by wAgentCode_New having count(*)>1
		*/
		update z set 
			wErrMsg='duplicate duplicate AgentCode_New'
		from #sResult z
		where 
			wAgentCode_New in (select wAgentCode_New from #sResult where wAgentCode_New is not null group by wAgentCode_New having count(*)>1)

	end
	/*
	if isnull((Select count(*) from #sResult where isnull(wAgentCode_New,'')=''), 0) > 0
	begin
		set @sErrMsg = @sErrMsg + ', AgentCode_New is missing'
		/*
		insert into #sErrorRtnList (wAgentCode, wAgentName, wAgentCode_New, wErrMsg )
		 select wAgentCode, wAgentName, wAgentCode_New ,
			'AgentCode_New is missing'
			from #sResult where isnull(wAgentCode_New,'')=''
		*/
		update z set 
			wErrMsg='AgentCode_New is missing'
		from #sResult z
		where isnull(wAgentCode_New,'')=''
	end
	*/
	-- Process ....
	
	-- Level =2
	update z set
		wPartB=(case when patindex('%[A-Z]%', right(z.wAgentCode_New, len(z.wAgentCode_New)-1) )>0 then 
				right(z.wAgentCode_New, len(z.wAgentCode_New) -(patindex('%[A-Z]%', right(z.wAgentCode_New, len(z.wAgentCode_New)-1))))
				else '' end) 
	from 
		#sResult z
	where 
		z.wAgentLevel=2
		and isnull(z.wErrMsg, '')=''

	update z set
		wPartA=	left(z.wAgentCode_New, len(z.wAgentCode_New) - len(z.wPartB))
	from 
		#sResult z
	where 
		z.wAgentLevel=2
		and isnull(z.wErrMsg, '')=''

	update z set
		wPartC=(case when patindex('%[0-9]%', z.wPartB)>0 then 
				right(z.wAgentCode_New, len(z.wPartB) -(patindex('%[0-9]%', z.wPartB)-1))
				else '' end) 
	from 
		#sResult z
	where z.wAgentLevel=2
			and isnull(z.wErrMsg, '')=''

	
	update z set
		wPartB=(case when len(z.wPartB)>len(z.wPartC) then
			 left(z.wPartB, len(z.wPartB) - len(z.wPartC))
			 else null end)
	from 
		#sResult z
	where z.wAgentLevel=2
			and isnull(z.wErrMsg, '')=''

	
	
	-- Level >=3
	update z set
		wPartB=(case when patindex('%[A-Z]%', right(z.wAgentCode_New, len(z.wAgentCode_New)-1) )>0 then 
				right(z.wAgentCode_New, len(z.wAgentCode_New) -(patindex('%[A-Z]%', right(z.wAgentCode_New, len(z.wAgentCode_New)-1))))
				else '' end) 
	from 
		#sResult z
	where 
		z.wAgentLevel>=3
		and isnull(z.wErrMsg, '')=''

	update z set
		wPartA=	left(z.wAgentCode_New, len(z.wAgentCode_New) - len(z.wPartB))
	from 
		#sResult z
	where 
		z.wAgentLevel>=3
		and isnull(z.wErrMsg, '')=''
	
	update z set
		wPartC=(case when patindex('%[0-9]%', z.wPartB)>0 then 
				right(z.wAgentCode_New, len(z.wPartB) -(patindex('%[0-9]%', z.wPartB)-1))
				else '' end) 
	from 
		#sResult z
	where z.wAgentLevel>=3
			and isnull(z.wErrMsg, '')=''

	update z set
		wPartB=(case when len(z.wPartB)>len(z.wPartC) then
			 left(z.wPartB, len(z.wPartB) - len(z.wPartC))
			 else null end)
	from 
		#sResult z
	where z.wAgentLevel>=3
			and isnull(z.wErrMsg, '')=''

	--select * from #sResult 
	--	where  isnull(z.wErrMsg, '')=''
	/*
	if isnull((Select count(*) from #sResult where  (ISNUMERIC(wPartA)<>1 or len(wPartA)>3)	 ), 0) > 0		
	begin
		set @sErrMsg = @sErrMsg + ', Not in numeric Format in Part A'
		insert into #sErrorRtnList (wAgentCode, wAgentName, wAgentCode_New, wErrMsg )
		 select wAgentCode, wAgentName, wAgentCode_New ,
				'Not in numeric Format in Part A'
			from #sResult where  (ISNUMERIC(wPartA)<>1 or len(wPartA)>3)

	end
	*/

	if isnull((Select count(*) from #sResult where wAgentLevel is not null and wAgentCode_New<>isnull(wPartA,'')+ isnull(wPartB,'')+isnull(wPartC,'') ), 0) > 0				
	begin
		set @sErrMsg = @sErrMsg + ', Invalid Format of AgentCode_New'	
		/*
		insert into #sErrorRtnList (wAgentCode, wAgentName, wAgentCode_New, wErrMsg )
		 select wAgentCode, wAgentName, wAgentCode_New ,
				'Invalid Format of AgentCode_New'
			from #sResult where wAgentCode_New<>isnull(wPartA,'')+ isnull(wPartB,'')+isnull(wPartC,'')
		*/
		update z set 
			wErrMsg='Invalid Format of AgentCode_New'
		from #sResult z
		where wAgentLevel>=3 
			and wAgentCode_New<>isnull(wPartA,'')+ isnull(wPartB,'')+isnull(wPartC,'')
			and isnull(wErrMsg,'')=''
	end
	
	if isnull((Select count(*) from #sResult where wAgentLevel>=3 and (isnull(wPartA,'')='' or isnull(wPartB,'')='' or isnull(wPartC,'')='')  ), 0) > 0				
	begin
		set @sErrMsg = @sErrMsg + ', Invalid Format of AgentCode_New for Level 3'		
		/*
		insert into #sErrorRtnList (wAgentCode, wAgentName, wAgentCode_New, wErrMsg )
		 select wAgentCode, wAgentName, wAgentCode_New ,
				'Invalid Format of AgentCode_New'
			from #sResult where wAgentCode_New<>isnull(wPartA,'')+ isnull(wPartB,'')+isnull(wPartC,'')
		*/
		update z set 
			wErrMsg='Invalid Format of AgentCode_New for Level 3'
		from #sResult z
		where wAgentLevel>=3 
			and (isnull(wPartA,'')='' or isnull(wPartB,'')='' or isnull(wPartC,'')='')
			and isnull(wErrMsg,'')=''
	end


	
	/*
	--Level =1
	update z set		
		--wAgentCode_Old=wAgentCode,	 
		wShareGrp_New= (case when (patindex('%[A-Z]%', right(wAgentCode_New,1))=0 and patindex('%[0-9]%', right(wAgentCode_New,1))>0) then
							 left(wAgentCode_New, (case when patindex('%[0-9]%', wAgentCode_New)>0 then patindex('%[0-9]%', wAgentCode_New)-1 else len(wAgentCode_New) end))
							 else
								null end),
		wAgentCode_Src_New=wAgentCode_New, 
		wAgentCode_Display_New=wAgentCode_New,
		wGroupNo_New=''				
	from #sResult z 
	where wAgentLevel=1 and wAgentCode<>'V'
	*/
	
	--Level =2 Share
	update z set		
		--wAgentCode_Old=wAgentCode,
		wAgentNo_New=wAgentCode_New,  				
		wShareGrp_New=wAgentCode_New, 
		wAgentCode_Src_New=wAgentCode_New, 
		wAgentCode_Display_New=wAgentCode_New,
		wAgentCode_New_Final =wPartA +wPartB +wPartC,
		wGroupNo_New='',
		wAgentCode_Old_New=wAgentCode
	from #sResult z 
	where wAgentLevel=2
			and isnull(z.wErrMsg, '')=''

	
	/*
	update z set
		wPartA =dbo.fnFillZero(cast(wPartA as int), 3)				
	from #sResult z 
	where wAgentLevel>=3
	*/	

	update z set
		z.wGroupNo_New =wPartA +wPartB,
		z.wAgentCode_New_Final =wPartA +wPartB +wPartC,
		z.wAgentCode_Display_New = '('+wShareGrp_New +') '+ wPartA +wPartB +wPartC,
		z.wAgentNo_New =wPartC,
		z.wAgentCode_Src_New =wPartA +wPartB +wPartC,
		z.wAgentCode_Old_New=wAgentCode
	from #sResult z 
	where wAgentLevel>=3
			and isnull(z.wErrMsg, '')=''


	/*
	-- Update All existing agent code to wAgentCode_Old
	update z set 
		wAgentCode_Old=wAgentCode
	from 
		#sResult z
		where  isnull(z.wErrMsg, '')=''
	*/

	-- update Sort1, 2, 3
	
	update z Set 
		wSort1_New=wPartB, 
		wSort2_New=dbo.fnFillZero(cast(wPartC as int), 10), 
		wSort3_New='' 
	from 
		#sResult z
	where 
		wAgentLevel =2 and isnull(wErrMsg,'')=''

	
	update z Set 
		wSort1_New=wShareGrp_New, 
		wSort2_New=dbo.fnFillZero(cast(wPartC as int), 10), 
		wSort3_New='' 
	from 
		#sResult z
	where 
		wAgentLevel >=3 and isnull(wErrMsg,'')=''

	--update z Set wSort1= from #sResult where wAgentLevel =2 
	--update z Set wSort1= from #sResult where wAgentLevel =3

	

	--select wAgentCode, wAgentNo, wShareGrp, wSort1, wSort2, wSort3, * from mAgent where wAgentLevel=2 and wLineGrp='V'
	--select wAgentCode, wAgentNo, wShareGrp, wAgentNo, wSort1, wSort2, wSort3, * from mAgent where wAgentLevel=3 and wLineGrp='V'

	--Select * from #sResult where wAgentCode ='903' 



	

	if @sErrMsg<>'' and @sSkipErrMsg !=1
		goto ErrorHandle
	else
	begin
		if @sPreview =1
		begin
			Select 
				z.wAgentLevel, z.wAgentCodeIn, m.wAgentCodeIn, m.wStatus, z.wAgentName, 
				m.wAgentCode, z.wAgentCode_New_Final,
				m.wAgentCode_Old, z.wAgentCode_Old_New,
				m.wAgentCode_Src, z.wAgentCode_Src_New,
				m.wGroupNo,   z.wGroupNo_New,
				m.wAgentNo, z.wAgentNo_New,
				m.wShareGrp, z.wShareGrp_New,
				m.wAgentCode_Display, z.wAgentCode_Display_New,
				z.wSort1_New, z.wSort2_New, z.wSort3_New
			from 
				mAgent m
			inner join 
				#sResult z on m.wAgentCode=z.wAgentCode
				--mAgent m on m.wAgentCodeIn=z.wAgentCodeIn
				--zImportAgent m on m.wAgentCodeIn=z.wAgentCodeIn
			where 
				m.wType='AGENT'
				and m.wLineGrp='V'
				--z.wAgentCode is not null
				and isnull(z.wErrMsg, '')=''
				--and z.wAgentLevel=2
			order by m.wAgentCode
			
			
			truncate table dbo.zImportVLineAcctResult
			-- select * from dbo.zImportVLineAcctResult
			insert into dbo.zImportVLineAcctResult 
					(wType, wAgentCodeIn ,	wAgentCode, 
					wAgentCode_Old ,wAgentCode_Old_New, wAgentCode_Src, wAgentName, 
					wAgentLevel, wAgentCode_New ,
					wShareGrp_Old, wShareGrp_New ,
					wAgentCode_Display,
					wPartA , wPartB , wPartC,	wAgentCode_New_Final,	
					wGroupNo_New, wAgentNo_New, wAgentCode_Display_New,	wAgentCode_Src_New ,
					wSort1_New,	wSort2_New,	wSort3_New,	wErrMsg)
			Select 'Import_AGENT', wAgentCodeIn ,	wAgentCode, 
					wAgentCode_Old , wAgentCode_Old_New, wAgentCode_Src, wAgentName, 
					wAgentLevel, wAgentCode_New ,
					wShareGrp_Old, wShareGrp_New ,
					wAgentCode_Display,
					wPartA , wPartB , wPartC,	wAgentCode_New_Final,	
					wGroupNo_New, wAgentNo_New, wAgentCode_Display_New,	wAgentCode_Src_New ,
					wSort1_New,	wSort2_New,	wSort3_New,	wErrMsg
				from #sResult 	

			insert into dbo.zImportVLineAcctResult 
				(wType, wAgentCodeIn,
				wAgentCode, wAgentCode_New_Final,
				wAgentCode_Old, wAgentCode_Old_New,
				wAgentCode_Src, wAgentCode_Src_New,
				wGroupNo_Old, wGroupNo_New,
				wAgentNo_Old, wAgentNo_New,
				wShareGrp_Old, wShareGrp_New,
				wAgentCode_Display, wAgentCode_Display_New,
				wSort1_New, wSort2_New, wSort3_New)
			Select 'AUTH', 
				m.wAgentCodeIn,
				m.wAgentCode, z.wAgentCode_New_Final,
				m.wAgentCode_Old, z.wAgentCode_Old_New,
				m.wAgentCode_Src, z.wAgentCode_Src_New,
				wGroupNo,   wGroupNo_New,
				wAgentNo, wAgentNo_New,
				m.wShareGrp, z.wShareGrp_New,
				m.wAgentCode_Display, z.wAgentCode_Display_New,
				z.wSort1_New, z.wSort2_New, z.wSort3_New
			from 				
				mAgent m
			inner join 
				#sResult z on m.wAgentCode=z.wAgentCode and z.wAgentLevel=m.wAgentLevel	
				--zImportAgent m on m.wAgentCode=z.wAgentCode
			where 
				m.wType='AUTH'
				and m.wLineGrp='V'
				and isnull(z.wErrMsg, '')=''

		/*
			insert into dbo.zImportVLineAcctResult 
				(wType, wAgentCodeIn,
				wAgentCode, wAgentCode_New_Final,
				wAgentCode_Old, wAgentCode_Old_New,
				wAgentCode_Src, wAgentCode_Src_New,
				wGroupNo_Old,   wGroupNo_New,
				wAgentNo_Old, wAgentNo_New,
				wShareGrp_Old, wShareGrp_New,
				wAgentCode_Display, wAgentCode_Display_New,
				wSort1_New, wSort2_New, wSort3_New)				
			Select 'Inactive_Agent', 
				m.wAgentCodeIn,
				m.wAgentCode, z.wAgentCode_New_Final,
				m.wAgentCode_Old, z.wAgentCode_Old,
				m.wAgentCode_Src, z.wAgentCode_Src_New,
				m.wGroupNo,   z.wGroupNo_New,
				m.wAgentNo, z.wAgentNo_New,
				m.wShareGrp, z.wShareGrp_New,
				m.wAgentCode_Display, z.wAgentCode_Display_New,
				z.wSort1_New, z.wSort2_New, z.wSort3_New
			from 
				#sResult z
			inner join 
				mAgent m on m.wAgentCode=z.wAgentCode and z.wAgentLevel=m.wAgentLevel			
			where 
				m.wType='AGENT'
				and m.wLineGrp='V'
				and m.wStatus in ('I', 'T')
				and isnull(z.wErrMsg, '')=''
		*/
			Select 'Result', *  from zImportVLineAcctResult 

		end
		else
		begin
			select 'update rec.....'
			
			BEGIN TRAN
			-- Agent
			update m set				
				m.wAgentCode= z.wAgentCode_New_Final,
				m.wAgentCode_Old= z.wAgentCode_Old_New,
				m.wAgentCode_Src= z.wAgentCode_Src_New,
				m.wGroupNo=   z.wGroupNo_New,
				m.wAgentNo= z.wAgentNo_New,
				m.wShareGrp= z.wShareGrp_New,
				m.wAgentCode_Display= z.wAgentCode_Display_New,
				m.wSort1=z.wSort1_New, 
				m.wSort2=z.wSort2_New, 
				m.wSort3=z.wSort3_New
			from 
				mAgent m
			inner join 
				#sResult z on m.wAgentCode=z.wAgentCode				
			where 
				m.wLineGrp='V'
				and m.wType='AGENT'				
				and isnull(z.wErrMsg, '')=''
				
			-- Auth			
			update m set
				m.wAgentCode= z.wAgentCode_New_Final,
				m.wAgentCode_Old= z.wAgentCode_Old_New,
				m.wAgentCode_Src= z.wAgentCode_Src_New,
				wGroupNo= wGroupNo_New,
				wAgentNo=wAgentNo_New,
				m.wShareGrp= z.wShareGrp_New,
				m.wAgentCode_Display= z.wAgentCode_Display_New,
				m.wSort1=z.wSort1_New, 
				m.wSort2=z.wSort2_New, 
				m.wSort3=z.wSort3_New
			from 				
				mAgent m
			inner join 
				#sResult z on m.wAgentCode=z.wAgentCode and z.wAgentLevel=m.wAgentLevel	
				--zImportAgent m on m.wAgentCode=z.wAgentCode
			where 
				m.wType='AUTH'
				and m.wLineGrp='V'
				and isnull(z.wErrMsg, '')=''
			
			
			Select wType, * from mAgent where wLineGrp='V' order by wAgentCode

			rollback
			--Commit

		end
	end


ErrorHandle:
	if @sErrMsg <>''
	begin
		Select @sErrMsg as wMessage
		--Select wErrMsg from #sErrorRtnList group by wErrMsg
		Select * from #sResult where isnull(wErrMsg,'')<>'' --and wErrMsg like '%invalid%'
	end
	else
		Select 'Sucess' as wMessage

	IF object_id('tempdb..#sResult') IS NOT NULL
			DROP TABLE #sResult

	IF object_id('tempdb..#sErrorRtnList') IS NOT NULL
			DROP TABLE #sErrorRtnList 