SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleInstantSet]
(
	/*

	版面:	即出佣金設定
	Remark: 保存數據	@SaveData function 

	select * from dbo.mSettleInstantSet
	exec [spq].[GetSettleInstantSet] 'I','SYS',''
	exec [spq].[GetSettleInstantSet] 'I','D',''
	exec [spq].[GetSettleInstantSet] 'C','D',''
	exec [spq].[GetSettleInstantSet] 'C','SYS',''
	exec [spq].[GetSettleInstantSet] 'MA','SYS',''
	exec [spq].[GetSettleInstantSet] 'MA','SYS',''
	exec [spq].[GetSettleInstantSet] 'MA','SYS',''
	exec [spq].[GetSettleInstantSet] 'MA','I',''
	exec [spq].[GetSettleInstantSet] 'VN','SYS',''
	exec [spq].[GetSettleInstantSet] 'VN','I',''
	exec [spq].[GetSettleInstantSet] 'CB','SYS',''
	exec [spq].[GetSettleInstantSet] 'CB','I',''
	*/
	@pSettleType  AS VARCHAR(2) = '',	-- (I/MI/C)
	@pItemCode	  AS VARCHAR(40)='',	-- (SYS/D/I)  
	@pUpdateXML	  AS XML=''
)
AS
BEGIN

	SET NOCOUNT ON
	DECLARE @sBeginTranCount BIGINT
	SET @sBeginTranCount=@@trancount
	CREATE TABLE #sRateList_Card
	(	
		RowID int IDENTITY(1,1) NOT NULL,
		wLocationGrp varchar(15),
		wLocationGrpDesc nvarchar(20),
		wSettleType varchar(10),
		wReferRowID bigint,
		wCompNo int,
		wCompCName nvarchar(30),
		wItemCode varchar(15),
		wLineGrpLst varchar(50) default(''),
		wSpecialLine varchar(18) default('') ,
		wSpecialLineName nvarchar(30) default(''),
		wLvlAgentCodeIn varchar(14),
		wRolling   NUMERIC(22,4) default(0),
		wCommRate  NUMERIC(22,4) default(0),
		wDrinkRate NUMERIC(22,4) default(0),
		wShowSeqNo varchar(10),
		wCompSortSeq int,
		wRtnStatus varchar(20),
		wCommRate_MI  NUMERIC(22,4) default(0),
		wDrinkRate_MI NUMERIC(22,4) default(0)		
	)
	CREATE TABLE #sRateCard
	(	
		RowID int IDENTITY(1,1) NOT NULL,
		wReferRowID bigint,
		wValue    VARCHAR(900),
		wOption   VARCHAR(900),
		wOptValue VARCHAR(900),
		wUpdBy	  bigint,
		wOtherValue VARCHAR(900)
	)

	CREATE TABLE #sLocationGrpLst
	(	
		wDesc		 NVARCHAR(30),
		wSettleType  VARCHAR(2)	,
		wType		 VARCHAR(15),
		wLocationGrp varchar(15),
		wComboNo	 VARCHAR(5)
	)

	declare @sSettleType varchar(10)
	declare @sCompNo int, @sCompCName nvarchar(30)
	declare @sReferRowID bigint
	declare @sValue varchar(900)
	declare @sOption varchar(900)
	declare @sOptValue varchar(900)
	declare @sOptType varchar(50)
	declare @sLvlAgentCodeIn varchar(14)
	declare @sRtnStatus varchar(20)
	declare @sOtherValue varchar(500)

	set @sRtnStatus =''

	
	---- edmx
	--	Select 
	--		cast(0 as int ) as RowID,
	--		cast('' as varchar(15)) as wLocationGrp,
	--		cast('' as nvarchar(20)) as wLocationGrpDesc,
	--		cast('' as varchar(10)) AS wSettleType,
	--		cast(0  as bigint) as wReferRowID,
	--		cast(0  as int ) as wCompNo,
	--		cast('' as nvarchar(30)) as wCompCName,
	--		cast('' as varchar(15)) as wItemCode,
	--		cast('' as varchar(30)) as wLineGrpLst,
	--		cast('' as varchar(18)) as wSpecialLine,
	--		cast('' as nvarchar(30)) as wSpecialLineName,
	--		cast('' as varchar(14)) as wLvlAgentCodeIn,
	--		cast(0 as numeric(22,4)) as wRolling,
	--		cast(0 as numeric(22,4)) as wCommRate,
	--		cast(0 as numeric(22,4)) as wDrinkRate,
	--		cast(0 as varchar(10)) as wShowSeqNo,
	--		cast(0 as int) as wCompSortSeq,
	--		cast(0 as varchar(20)) as wRtnStatus,
	--		cast(0 as numeric(22,4)) as wCommRate_MI,
	--		cast(0 as numeric(22,4)) as wDrinkRate_MI
	--	IF OBJECT_ID('tempdb..#sRateList_Card') IS NOT NULL
	--		DROP TABLE #sRateList_Card
	--	return 


	declare @sSettleTypeLst varchar(200)
	declare @sLocationGrp varchar(200)
	declare @sLocationGrpDesc nvarchar(20)
	declare @sDesc nvarchar(200)
	declare @sType varchar(200)
	declare @sComboNo varchar(200)

	select @sDesc=wDesc, 
		   @sSettleTypeLst=wValue, 
		   @sType=wOption, 
		   --@sLocationGrp=wLvlAgentCodeIn, 
		   @sLocationGrp=wOptType, 
		   @sComboNo=wOptValue
	from 
		dbo.mSettleInstantSet where wType ='LocationGrpSet' 

	insert into  #sLocationGrpLst (wDesc, wSettleType, wType, wLocationGrp, wComboNo )
	 select a.item , b.item, c.item, d.item, e.item from dbo.fnSplitN(@sDesc,',') as a 
		   inner join dbo.fnSplit(@sSettleTypeLst, ',') as b on a.RowID=b.RowID
		   inner join dbo.fnSplit(@sType,  ',')  as c on a.RowID=c.RowID
		   inner join dbo.fnSplit(@sLocationGrp,  ',') as d on a.RowID=d.RowID
		   inner join dbo.fnSplit(@sComboNo, ',') as e on a.RowID=e.RowID

	-- Update Records 
	IF (@pUpdateXML is not null and @pSettleType='')
	BEGIN
		BEGIN TRY

		DECLARE @sDocHandleSetting INT        
		EXEC sp_xml_preparedocument @sDocHandleSetting OUTPUT, @pUpdateXML


		SELECT
    		*
		INTO
    		#sUpdateList
		FROM OPENXML (@sDocHandleSetting , 'DataSet/Record', 1)
		WITH (
				RowID int,
				wSettleType	varchar(10),
				wReferRowID bigint,
				wCompNo int,
				wItemCode varchar(15),
				--wLineGrpLst varchar(30),
				--wSpecialLine varchar(18),
				wLineGrpLst varchar(max),
				wSpecialLine varchar(max),
				wRolling numeric(22,4),
				wCommRate numeric(22,4),
				wDrinkRate numeric(22,4),
				wUpdBy  bigint,
				wCommRate_MI numeric(22,4)
				)
		EXEC sp_xml_removedocument @sDocHandleSetting
		if @@trancount = 0
			begin transaction

			-- Settle Type =I/MI
			update m set m.wValue =u.wCommRate*10,
						 m.wOption =(case when u.wItemCode='D' then u.wLineGrpLst else '' end),
						 m.wUpdBy=u.wUpdby,
						 m.wUpdDt =SYSDATETIME(),
						 m.wOtherValue =u.wCommRate_MI*10
			from 
				dbo.mSettleInstantSet m 
			inner join #sUpdateList u on m.RowID =u.wReferRowID
			where m.wSettleType in ('I', 'MI')
				  and ((m.wValue != u.wCommRate*10) or 
						(m.wOtherValue != u.wCommRate_MI*10) or
						(m.wOption !=(case when u.wItemCode='D' then u.wLineGrpLst else '' end)))

			-- Settle Type=C Member Card Rate
			insert into  #sRateCard (wReferRowID, wValue, wOption, wOptValue, wUpdBy, wOtherValue)
				Select wReferRowID, left(wValue, len(wValue)-1), 
									left(wOption, len(wOption)-1),
									left(wOptValue,len(wOptValue)-1),									
									wUpdBy, 
									left(wOtherValue, len(wOtherValue)-1)
									from (				
										SELECT wReferRowID,
										rtrim((SELECT cast(cast(wRolling as numeric(22,0)) as varchar) + ', '
											   FROM #sUpdateList t2
											  WHERE t2.wReferRowID = t1.wReferRowID
											  ORDER BY RowID
												FOR XML PATH(''))) AS wValue,
										rtrim((SELECT cast(cast(wCommRate*10 as numeric(22,0)) as varchar) + ', '
											   FROM #sUpdateList t3
											  WHERE t3.wReferRowID = t1.wReferRowID
											  ORDER BY RowID 
												FOR XML PATH(''))) AS wOption,
										rtrim((SELECT cast(cast(wDrinkRate*10 as numeric(22,0)) as varchar) + ', '
											   FROM #sUpdateList t4
											  WHERE t4.wReferRowID = t1.wReferRowID
											  ORDER BY RowID 
												FOR XML PATH(''))) AS wOptValue, 
										wUpdBy,
										rtrim((SELECT cast(cast(wCommRate_MI*10 as numeric(22,0)) as varchar) + ', '
											   FROM #sUpdateList t5
											  WHERE t5.wReferRowID = t1.wReferRowID
											  ORDER BY RowID 
												FOR XML PATH(''))) AS wOtherValue
										  FROM #sUpdateList t1
										  WHERE t1.wSettleType='C' 
										  GROUP BY wReferRowID, wUpdBy 
									) as c
			
			-- Settle Type = 'MA'   -- Manila Setting
			update m set m.wOptValue =rtrim(cast(cast(u.wCommRate*10 as numeric(18,0)) as varchar)),
						 m.wUpdBy=u.wUpdby,
						 m.wUpdDt =SYSDATETIME(),
						 m.wOtherValue =rtrim(cast(cast(u.wCommRate_MI*10 as numeric(18,0)) as varchar)) 
			from 
				dbo.mSettleInstantSet m 
			inner join 
				#sUpdateList u on m.RowID =u.wReferRowID
			where m.wSettleType in (Select wSettleType from #sLocationGrpLst)
				  and isnull(m.wOptValue,'')<>''
				  and (cast(rtrim(isnull(m.wOptValue,0)) as numeric(18,4)) != (u.wCommRate*10) 
						or cast(rtrim(isnull(m.wOtherValue,0)) as numeric(18,4)) != (u.wCommRate_MI*10) 							 
					  )

			-- Settle Type = 'VN'   -- Vietnam Setting
			update m set m.wOptValue =rtrim(cast(cast(u.wCommRate*10 as numeric(18,0)) as varchar)),
						 m.wUpdBy=u.wUpdby,
						 m.wUpdDt =SYSDATETIME(),
						 m.wOtherValue =rtrim(cast(cast(u.wCommRate_MI*10 as numeric(18,0)) as varchar)) 
			from 
				dbo.mSettleInstantSet m 
			inner join 
				#sUpdateList u on m.RowID =u.wReferRowID
			where m.wSettleType in ('VN')
				  and isnull(m.wOptValue,'')<>''
				  and (cast(rtrim(isnull(m.wOptValue,0)) as numeric(18,4)) != (u.wCommRate*10) 
						or cast(rtrim(isnull(m.wOtherValue,0)) as numeric(18,4)) != (u.wCommRate_MI*10)
					  )

			-- Settle Type = 'CB'   -- Cambodia Setting
			update m set m.wOptValue =rtrim(cast(cast(u.wCommRate*10 as numeric(18,0)) as varchar)),
						 m.wUpdBy=u.wUpdby,
						 m.wUpdDt =SYSDATETIME(),
						 m.wOtherValue =rtrim(cast(cast(u.wCommRate_MI*10 as numeric(18,0)) as varchar)) 
			from 
				dbo.mSettleInstantSet m 
			inner join 
				#sUpdateList u on m.RowID =u.wReferRowID
			where m.wSettleType in ('CB')
				  and isnull(m.wOptValue,'')<>''
				  and (cast(rtrim(isnull(m.wOptValue,0)) as numeric(18,4)) != (u.wCommRate*10) 
						or cast(rtrim(isnull(m.wOtherValue,0)) as numeric(18,4)) != (u.wCommRate_MI*10)
					  )

			update m set m.wValue=u.wValue,
						 m.wOption =u.wOption,
						 m.wOptValue =u.wOptValue,
						 m.wUpdBy =u.wUpdBy,
						 m.wUpdDt =SYSDATETIME(),
						 m.wOtherValue=u.wOtherValue
			from 
				dbo.mSettleInstantSet m
			inner join 
				#sRateCard u on m.RowID =u.wReferRowID
			where 
				m.wValue<>u.wValue 
					or m.wOption<>u.wOption
					or m.wOptValue <>u.wOptValue
					or m.wOtherValue <>u.wOtherValue
					
		commit
		set @sRtnStatus ='OK'
		Insert into #sRateList_Card (wRtnStatus)
					Select	@sRtnStatus 
			goto ResultHandle
		END TRY
		BEGIN CATCH 
			PRINT @@ERROR 
			IF @@trancount>0
        		ROLLBACK;
			set @sRtnStatus ='FAIL' 
			Insert into #sRateList_Card (wRtnStatus)
					Select	@sRtnStatus
			GOTO ResultHandle
		END CATCH
	END


	-- C==> System Default
	DECLARE cuTran CURSOR local static read_only				
		FOR 
			SELECT 
				RowID, wValue, wOption, wOptValue, wOtherValue 
			FROM 
				dbo.mSettleInstantSet 
			where 
				wSettleType ='C' and wCompNo=0 and wItemCode ='SYS' and wType='CardRate'
					and wSettleType =@pSettleType and wItemCode=@pItemCode
		OPEN cuTran
		FETCH NEXT FROM cuTran INTO @sReferRowID, @sValue, @sOption, @sOptValue, @sOtherValue
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
				Insert into #sRateList_Card (wSettleType, wReferRowID, wCompNo, wCompCName, wItemCode , wRolling, wCommRate, wDrinkRate, wShowSeqNo, wCommRate_MI)
					Select	'C'		as wSettleType,
							@sReferRowID as wReferRowID,
							0		as wCompNo,
							N'公司'	as wCompCName,
							'SYS'	as wItemCode,
							r.item	as rRoll, 
							c.item	as rCommRate, 
							d.item	as rDrinkRate,
							'Z001',
							o.item  as rCommRate_MI
					from dbo.fnSplit(@sValue,',') r
					inner join  dbo.fnSplit(@sOption,',') c on r.RowID=c.RowID
					inner join  dbo.fnSplit(@sOptValue,',') d on r.RowID=d.RowID
					inner join  dbo.fnSplit(@sOtherValue,',') o on r.RowID=o.RowID
			FETCH NEXT FROM cuTran INTO @sReferRowID, @sValue, @sOption, @sOptValue, @sOtherValue
		END
	CLOSE cuTran
	DEALLOCATE cuTran

	-- C==> Default Setting
	DECLARE cuTran CURSOR local static read_only			
		FOR 
			SELECT 
				s.wCompNo, m.wCName, s.RowID,  wValue, wOption, wOptValue, wOtherValue
			FROM 
				dbo.mSettleInstantSet s
			left join 
				mCompany m on m.wCompNo =s.wCompNo 
			where wSettleType ='C' and wItemCode ='D' and wType='CardRate'
					and wSettleType =@pSettleType and wItemCode=@pItemCode
					and isnull(wValue,'')<>''
			order by m.wSortSeq 
		OPEN cuTran
		FETCH NEXT FROM cuTran INTO @sCompNo, @sCompCName, @sReferRowID, @sValue, @sOption, @sOptValue, @sOtherValue
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
				Insert into #sRateList_Card (wSettleType, wReferRowID, wCompNo, wCompCName, wItemCode , wRolling, wCommRate, wDrinkRate, wShowSeqNo, wCommRate_MI)
					Select	'C'		as wSettleType,
							@sReferRowID as wReferRowID,
							@sCompNo	as wCompNo,
							@sCompCName as wCompCName,
							'D'			as wItemCode,
							r.item		as rRoll, 
							c.item		as rCommRate, 
							d.item		as rDrinkRate,
							'Z002',
							o.item		as rCommRate_MI
					from dbo.fnSplit(@sValue,',') r
					inner join  dbo.fnSplit(@sOption,',') c on r.RowID=c.RowID
					inner join  dbo.fnSplit(@sOptValue,',') d on r.RowID=d.RowID
					inner join  dbo.fnSplit(@sOtherValue,',') o on r.RowID=o.RowID
			FETCH NEXT FROM cuTran INTO @sCompNo, @sCompCName, @sReferRowID, @sValue, @sOption, @sOptValue, @sOtherValue
		END
	CLOSE cuTran
	DEALLOCATE cuTran

	-- I/MI ===> System Setting
	DECLARE cuTran CURSOR local static read_only			
		FOR 
			SELECT 
				wSettleType, wCompNo, N'公司' as wCompCName, s.RowID, wValue , s.wOtherValue
			FROM 
				dbo.mSettleInstantSet s 
			where wSettleType in ('I','MI') 
				and wSettleType =@pSettleType and wItemCode=@pItemCode 
				and wType='CommRate' and wItemCode ='SYS' 
			order by 
				wSettleType 
		OPEN cuTran
		FETCH NEXT FROM cuTran INTO @sSettleType, @sCompNo, @sCompCName, @sReferRowID, @sValue, @sOtherValue
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
				Insert into #sRateList_Card (wSettleType, wReferRowID, wCompNo, wCompCName, wItemCode , wRolling, wCommRate, wLineGrpLst, wShowSeqNo, wCommRate_MI)
					Select	@sSettleType as wSettleType,
							@sReferRowID as wReferRowID,
							0			as wCompNo,
							@sCompCName	as wCompCName,
							'SYS'		as wItemCode,
							0			as wRolling,
							@sValue		as wCommRate,
							''			as wLineGrpLst,
							@sSettleType+'001',
							@sOtherValue as wCommRate_MI					
			FETCH NEXT FROM cuTran INTO @sSettleType, @sCompNo, @sCompCName, @sReferRowID, @sValue, @sOtherValue
		END
	CLOSE cuTran
	DEALLOCATE cuTran

	-- I/MI ===> Default Setting
	DECLARE cuTran CURSOR local static read_only			
		FOR 
			SELECT 
				wSettleType, s.wCompNo, m.wCName, s.RowID,  wValue, wOption, s.wOtherValue
			FROM 
				dbo.mSettleInstantSet s
			left join 
				mCompany m on m.wCompNo =s.wCompNo 
			where 
				wSettleType in ('I','MI') and wType='CommRate' 
				and wItemCode ='D' and wSettleType =@pSettleType 
				and wItemCode=@pItemCode
			order by 
				m.wSortSeq 
		OPEN cuTran
		FETCH NEXT FROM cuTran INTO @sSettleType, @sCompNo, @sCompCName, @sReferRowID, @sValue, @sOption, @sOtherValue
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
				Insert into #sRateList_Card (wSettleType, wReferRowID, wCompNo, wCompCName, wItemCode , wRolling, wCommRate, wLineGrpLst, wShowSeqNo, wCommRate_MI)
					Select	@sSettleType as wSettleType,
							@sReferRowID as wReferRowID,
							@sCompNo	as wCompNo,
							@sCompCName	as wCompCName,
							'D'			as wItemCode,
							0			as wRolling,
							@sValue		as wCommRate,
							@sOption	as wLineGrpLst,
							@sSettleType+'002',
							@sOtherValue as wCommRate_MI					
			FETCH NEXT FROM cuTran INTO @sSettleType, @sCompNo, @sCompCName, @sReferRowID, @sValue, @sOption, @sOtherValue
		END
	CLOSE cuTran
	DEALLOCATE cuTran

	-- I/MI ===> Indivdual Setting
	DECLARE cuTran CURSOR local static read_only			
		FOR 
			SELECT 
				wSettleType, s.wCompNo, m.wCName, s.RowID,  wValue, wOption, wLvlAgentCodeIn, wOtherValue
			FROM 
				dbo.mSettleInstantSet s
			left join 
				mCompany m on m.wCompNo =s.wCompNo 
			where 
				wSettleType in ('I','MI') and wType='CommRate' and wItemCode ='I' 
				and wSettleType =@pSettleType 
				and wItemCode=@pItemCode
			order by 
				m.wSortSeq 
		OPEN cuTran
		FETCH NEXT FROM cuTran INTO @sSettleType, @sCompNo, @sCompCName, @sReferRowID, @sValue, @sOption, @sLvlAgentCodeIn, @sOtherValue
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
				Insert into #sRateList_Card (wSettleType, wReferRowID, wCompNo, wCompCName, wItemCode , wRolling, wCommRate, wLineGrpLst, wSpecialLine, wShowSeqNo, wCommRate_MI)
					Select	@sSettleType as wSettleType,
							@sReferRowID as wReferRowID,
							@sCompNo	as wCompNo,
							@sCompCName	as wCompCName,
							'I'			as wItemCode,
							0			as wRolling,
							@sValue		as wCommRate,
							@sOption	as wLineGrpLst,
							@sLvlAgentCodeIn  as wSpecialLine,
							@sSettleType+'003',
							@sOtherValue as wCommRate_MI					
			FETCH NEXT FROM cuTran INTO @sSettleType, @sCompNo, @sCompCName, @sReferRowID, @sValue, @sOption, @sLvlAgentCodeIn, @sOtherValue 
		END
	CLOSE cuTran
	DEALLOCATE cuTran

	-- MA ==> Manila System Default



	if isnull((select count(*) from #sLocationGrpLst where wSettleType=@pSettleType),0)>0
	begin
		set @sType =''
		set @sLocationGrp =''
		set @sLocationGrpDesc =''
		set @sSettleTypeLst=''
		DECLARE grp_cursor CURSOR FOR
			SELECT wType, wLocationGrp, wDesc, wSettleType From  #sLocationGrpLst
		OPEN grp_cursor;
		FETCH NEXT FROM grp_cursor INTO @sType, @sLocationGrp, @sLocationGrpDesc, @sSettleTypeLst
		WHILE @@FETCH_STATUS = 0
		BEGIN	
			DECLARE cuTran CURSOR local static read_only				
				FOR 
					SELECT 
						RowID, wValue, wOption, wOptType, wOptValue , wOtherValue
					FROM 
						dbo.mSettleInstantSet 
					where 
						wCompNo=0 and wItemCode ='SYS' and wType=@sType
						and wSettleType =@sSettleTypeLst 
						and wItemCode=@pItemCode
				OPEN cuTran
				FETCH NEXT FROM cuTran INTO @sReferRowID, @sValue, @sOption, @sOptType, @sOptValue, @sOtherValue
				WHILE (@@FETCH_STATUS = 0)
				BEGIN
						Insert into #sRateList_Card (wLocationGrp, wLocationGrpDesc, wSettleType, wReferRowID, wCompNo, wCompCName, wItemCode , wLineGrpLst, wSpecialLineName, wSpecialLine, wShowSeqNo, wCommRate, wCommRate_MI)
							Select	@sLocationGrp as wLocationGrp,
									@sLocationGrpDesc as wLocationGrpDesc,
									@sSettleTypeLst	as wSettleType,
									@sReferRowID as wReferRowID,
									0		as wCompNo,
									N'公司'	as wCompCName,
									'SYS'	as wItemCode,				 
									@sValue as wLineGrpLst,
									(case when @sValue='LIVE' then N'現場' else N'電話' end) as wSpecialLineName,
									@sOption as wSpecialLine,
									@sOptType as wShowSeqNo,
									@sOptValue as wCommRate,
									@sOtherValue as wCommRate_MI
					FETCH NEXT FROM cuTran INTO @sReferRowID, @sValue, @sOption, @sOptType, @sOptValue, @sOtherValue
				END
			CLOSE cuTran
			DEALLOCATE cuTran
			FETCH NEXT FROM grp_cursor INTO @sType, @sLocationGrp, @sLocationGrpDesc, @sSettleTypeLst
		END;
		CLOSE grp_cursor;
		DEALLOCATE grp_cursor;


	-- MA ==> Manila Special setting for Agent

		set @sType =''
		set @sLocationGrp =''
		set @sLocationGrpDesc =''
		set @sSettleTypeLst=''
		DECLARE grp_cursor CURSOR FOR
			SELECT wType, wLocationGrp, wDesc, wSettleType From  #sLocationGrpLst
		OPEN grp_cursor;
		FETCH NEXT FROM grp_cursor INTO @sType, @sLocationGrp, @sLocationGrpDesc, @sSettleTypeLst
		WHILE @@FETCH_STATUS = 0
		BEGIN	

			DECLARE cuTran CURSOR local static read_only				
				FOR 
					SELECT 
						RowID, wValue, wOption, wLvlAgentCodeIn, wOptValue, wOtherValue
					FROM 
						dbo.mSettleInstantSet 
					where 
						wCompNo=0 and wItemCode ='I' and wType=@sType
						and wSettleType =@sSettleTypeLst and wItemCode=@pItemCode
				OPEN cuTran
				FETCH NEXT FROM cuTran INTO @sReferRowID, @sValue, @sOption, @sLvlAgentCodeIn, @sOptValue, @sOtherValue
				WHILE (@@FETCH_STATUS = 0)
				BEGIN
						Insert into #sRateList_Card (wLocationGrp, wLocationGrpDesc, wSettleType, wReferRowID, wCompNo, wCompCName,wLvlAgentCodeIn, wItemCode , wLineGrpLst, wSpecialLineName, wSpecialLine, wShowSeqNo, wCommRate, wCommRate_MI)
							Select	@sLocationGrp as wLocationGrp,
									@sLocationGrpDesc as wLocationGrpDesc,
									@sSettleTypeLst	as wSettleType,
									@sReferRowID as wReferRowID,
									0		as wCompNo,
									m.wAgentCode_Display as wCompCName,
									m.wAgentCodeIn as wLvAgentCodeIn,
									'I'	as wItemCode,				 
									@sValue as wLineGrpLst,                                     
									(case when @sValue='LIVE' then N'現場' else N'電話' end) as wSpecialLineName,
									ltrim(rtrim(left(@sOption,CHARINDEX(',', @sOption ,1)-1))) as wSpecialLine,
									ltrim(rtrim(right(@sOption,len(@sOption)- CHARINDEX(',', @sOption ,1)))) as wShowSeqNo,
									@sOptValue as wCommRate,
									@sOtherValue as wCommRate_MI
							from mAgent m where wAgentCodeIn =@sLvlAgentCodeIn and wType ='AGENT'
					FETCH NEXT FROM cuTran INTO @sReferRowID, @sValue, @sOption, @sLvlAgentCodeIn, @sOptValue, @sOtherValue
				END
			CLOSE cuTran
			DEALLOCATE cuTran
			FETCH NEXT FROM grp_cursor INTO @sType, @sLocationGrp, @sLocationGrpDesc, @sSettleTypeLst
		END;
		CLOSE grp_cursor;
		DEALLOCATE grp_cursor;

	END

	-- VN ==> Vietnam System Default
	set @sType =''
	set @sLocationGrp =''
	set @sLocationGrpDesc =''
	set @sSettleTypeLst=''

	if @pSettleType='VN' and @pItemCode='SYS'
	begin
		DECLARE cuTran CURSOR local static read_only				
			FOR 
				SELECT 
					RowID, wValue, wOption, wOptType, wOptValue , wOtherValue
				FROM 
					dbo.mSettleInstantSet 
				where 
					wCompNo=0 and wItemCode ='SYS' and wType='CommRateVietnam'
					and wSettleType =@pSettleType
					and wItemCode=@pItemCode
			OPEN cuTran
			FETCH NEXT FROM cuTran INTO @sReferRowID, @sValue, @sOption, @sOptType, @sOptValue, @sOtherValue
			WHILE (@@FETCH_STATUS = 0)
			BEGIN
					Insert into #sRateList_Card (wLocationGrp, wLocationGrpDesc, wSettleType, wReferRowID, wCompNo, wCompCName, wItemCode , wLineGrpLst, wSpecialLineName, wSpecialLine, wShowSeqNo, wCommRate, wCommRate_MI)
						Select	'viet01' as wLocationGrp,
								N'越南' as wLocationGrpDesc,
								'VN'	as wSettleType,
								@sReferRowID as wReferRowID,
								0		as wCompNo,
								N'公司'	as wCompCName,
								'SYS'	as wItemCode,				 
								@sValue as wLineGrpLst,
								(case when @sValue='LIVE' then N'現場' else N'電話' end) as wSpecialLineName,
								@sOption as wSpecialLine,
								@sOptType as wShowSeqNo,
								@sOptValue as wCommRate,
								@sOtherValue as wCommRate_MI
				FETCH NEXT FROM cuTran INTO @sReferRowID, @sValue, @sOption, @sOptType, @sOptValue, @sOtherValue
			END
		CLOSE cuTran
		DEALLOCATE cuTran
	end


	-- VN ==> Vietnam Special setting for Agent

	set @sType =''
	set @sLocationGrp =''
	set @sLocationGrpDesc =''
	set @sSettleTypeLst=''
	if @pSettleType='VN' and @pItemCode='I'
	begin
		DECLARE cuTran CURSOR local static read_only				
			FOR 
				SELECT 
					RowID, wValue, wOption, wLvlAgentCodeIn, wOptValue, wOtherValue
				FROM 
					dbo.mSettleInstantSet 
				where 
					wCompNo=0 and wItemCode ='I' and wType='CommRateVietnam'
					and wSettleType =@pSettleType
					and wItemCode=@pItemCode
			OPEN cuTran
			FETCH NEXT FROM cuTran INTO @sReferRowID, @sValue, @sOption, @sLvlAgentCodeIn, @sOptValue, @sOtherValue
			WHILE (@@FETCH_STATUS = 0)
			BEGIN
					Insert into #sRateList_Card (wLocationGrp, wLocationGrpDesc, wSettleType, wReferRowID, wCompNo, wCompCName,wLvlAgentCodeIn, wItemCode , wLineGrpLst, wSpecialLineName, wSpecialLine, wShowSeqNo, wCommRate, wCommRate_MI)
						Select	'viet01' as wLocationGrp,
								N'越南' as wLocationGrpDesc,
								@sSettleTypeLst	as wSettleType,
								@sReferRowID as wReferRowID,
								0		as wCompNo,
								m.wAgentCode_Display as wCompCName,
								m.wAgentCodeIn as wLvAgentCodeIn,
								'I'	as wItemCode,				 
								@sValue as wLineGrpLst,                                     
								(case when @sValue='LIVE' then N'現場' else N'電話' end) as wSpecialLineName,
								ltrim(rtrim(left(@sOption,CHARINDEX(',', @sOption ,1)-1))) as wSpecialLine,
								ltrim(rtrim(right(@sOption,len(@sOption)- CHARINDEX(',', @sOption ,1)))) as wShowSeqNo,
								@sOptValue as wCommRate,
								@sOtherValue as wCommRate_MI
						from 
							dbo.mAgent m with (nolock) 
						where 
							wAgentCodeIn =@sLvlAgentCodeIn and wType ='AGENT'
				FETCH NEXT FROM cuTran INTO @sReferRowID, @sValue, @sOption, @sLvlAgentCodeIn, @sOptValue, @sOtherValue
			END
		CLOSE cuTran
		DEALLOCATE cuTran		
	END


	-----
	-- CB ==> Cambodia System Default
	set @sType =''
	set @sLocationGrp =''
	set @sLocationGrpDesc =''
	set @sSettleTypeLst=''

	if @pSettleType='CB' and @pItemCode='SYS'
	begin
		DECLARE cuTran CURSOR local static read_only				
			FOR 
				SELECT 
					RowID, wValue, wOption, wOptType, wOptValue , wOtherValue
				FROM 
					dbo.mSettleInstantSet 
				where 
					wCompNo=0 and wItemCode ='SYS' and wType='CommRateCamb'
					and wSettleType =@pSettleType
					and wItemCode=@pItemCode
			OPEN cuTran
			FETCH NEXT FROM cuTran INTO @sReferRowID, @sValue, @sOption, @sOptType, @sOptValue, @sOtherValue
			WHILE (@@FETCH_STATUS = 0)
			BEGIN
					Insert into #sRateList_Card (wLocationGrp, wLocationGrpDesc, wSettleType, wReferRowID, wCompNo, wCompCName, wItemCode , wLineGrpLst, wSpecialLineName, wSpecialLine, wShowSeqNo, wCommRate, wCommRate_MI)
						Select	'camb01' as wLocationGrp,
								N'柬埔寨' as wLocationGrpDesc,
								'CB'	as wSettleType,
								@sReferRowID as wReferRowID,
								0		as wCompNo,
								N'公司'	as wCompCName,
								'SYS'	as wItemCode,				 
								@sValue as wLineGrpLst,
								(case when @sValue='LIVE' then N'現場' else N'電話' end) as wSpecialLineName,
								@sOption as wSpecialLine,
								@sOptType as wShowSeqNo,
								@sOptValue as wCommRate,
								@sOtherValue as wCommRate_MI
				FETCH NEXT FROM cuTran INTO @sReferRowID, @sValue, @sOption, @sOptType, @sOptValue, @sOtherValue
			END
		CLOSE cuTran
		DEALLOCATE cuTran
	end


	-- CB ==> Cambodia Special setting for Agent

	set @sType =''
	set @sLocationGrp =''
	set @sLocationGrpDesc =''
	set @sSettleTypeLst=''
	if @pSettleType='CB' and @pItemCode='I'
	begin
		DECLARE cuTran CURSOR local static read_only				
			FOR 
				SELECT 
					RowID, wValue, wOption, wLvlAgentCodeIn, wOptValue, wOtherValue
				FROM 
					dbo.mSettleInstantSet 
				where 
					wCompNo=0 and wItemCode ='I' and wType='CommRateCamb'
					and wSettleType =@pSettleType
					and wItemCode=@pItemCode
			OPEN cuTran
			FETCH NEXT FROM cuTran INTO @sReferRowID, @sValue, @sOption, @sLvlAgentCodeIn, @sOptValue, @sOtherValue
			WHILE (@@FETCH_STATUS = 0)
			BEGIN
					Insert into #sRateList_Card (wLocationGrp, wLocationGrpDesc, wSettleType, wReferRowID, wCompNo, wCompCName,wLvlAgentCodeIn, wItemCode , wLineGrpLst, wSpecialLineName, wSpecialLine, wShowSeqNo, wCommRate, wCommRate_MI)
						Select	'camb01' as wLocationGrp,
								N'柬埔寨' as wLocationGrpDesc,
								@sSettleTypeLst	as wSettleType,
								@sReferRowID as wReferRowID,
								0		as wCompNo,
								m.wAgentCode_Display as wCompCName,
								m.wAgentCodeIn as wLvAgentCodeIn,
								'I'	as wItemCode,				 
								@sValue as wLineGrpLst,                                     
								(case when @sValue='LIVE' then N'現場' else N'電話' end) as wSpecialLineName,
								ltrim(rtrim(left(@sOption,CHARINDEX(',', @sOption ,1)-1))) as wSpecialLine,
								ltrim(rtrim(right(@sOption,len(@sOption)- CHARINDEX(',', @sOption ,1)))) as wShowSeqNo,
								@sOptValue as wCommRate,
								@sOtherValue as wCommRate_MI
						from 
							dbo.mAgent m with (nolock) 
						where 
							wAgentCodeIn =@sLvlAgentCodeIn and wType ='AGENT'
				FETCH NEXT FROM cuTran INTO @sReferRowID, @sValue, @sOption, @sLvlAgentCodeIn, @sOptValue, @sOtherValue
			END
		CLOSE cuTran
		DEALLOCATE cuTran		
	END


	-- 
	update s set s.wSpecialLineName =m.wAgentCode_Display,s.wLvlAgentCodeIn = m.wAgentCodeIn 
	from #sRateList_Card s
	inner join mAgent m on m.wAgentCodeIn =s.wSpecialLine
	where wItemCode ='I' and wSettletype in ('I', 'MI')

	UPDATE s SET s.wCompSortSeq=wSortSeq 
	FROM #sRateList_Card s
	INNER JOIN mCompany m ON m.wCompNo =s.wCompNo
	WHERE s.wCompNo<>0

	IF @@ERROR = 0
		SET @sRtnStatus ='OK'

	UPDATE #sRateList_Card SET wRtnStatus=@sRtnStatus 


	UPDATE #sRateList_Card SET wCommRate=wCommRate /10, wDrinkRate=wDrinkRate/10, wCommRate_MI=wCommRate_MI /10, wDrinkRate_MI=wDrinkRate_MI/10

ResultHandle:
	SELECT RowID,
		wLocationGrp, 
		wLocationGrpDesc,
		wSettleType,
		wReferRowID,
		wCompNo,
		wCompCName,
		wItemCode,
		wLineGrpLst,
		wSpecialLine,
		wLvlAgentCodeIn,
		wSpecialLineName,
		wRolling,
		wCommRate,
		wDrinkRate,
		wShowSeqNo,
		wCompSortSeq,
		wRtnStatus,
		wCommRate_MI,
		wDrinkRate_MI
	FROM #sRateList_Card ORDER BY 
	(CASE WHEN @pSettleType='MA' THEN wLocationGrp ELSE '' END), 	
	(CASE WHEN @pSettleType='MA' AND @pItemCode='I' THEN wCompCName ELSE '' END), 
	(CASE WHEN @pSettleType='MA' THEN wLineGrpLst ELSE wShowSeqNo END), 
	(CASE WHEN @pSettleType='MA' THEN  wSpecialLine ELSE dbo.fnFillZero(wCompSortSeq,5) END)

	IF OBJECT_ID('tempdb..#sRateList_Card') IS NOT NULL
			DROP TABLE #sRateList_Card
	IF OBJECT_ID('tempdb..#sRateCard') IS NOT NULL
			DROP TABLE #sRateCard
	IF OBJECT_ID('tempdb..#sLocationGrpLst')  IS NOT NULL
			DROP TABLE #sLocationGrpLst
	IF OBJECT_ID('tempdb.. #sUpdateList')  IS NOT NULL
			DROP TABLE #sUpdateList
END


GO
