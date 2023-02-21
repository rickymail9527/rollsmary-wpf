SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSMSOperateShareTelLst]
(
	/*
		版面:	營運管理Dtl
		Remark:				 @SetTransferSMS_Operate function
		select * from eOperateTranDtl where wOperateTranRID In (select RowId from eOperateTran where wRefNo='YTA000077')
		exec [spq].[GetSMSOperateShareTelLst] 92,null,null
		exec [spq].[GetSMSOperateShareTelLst] 68,null,null
		exec [spq].[GetSMSOperateShareTelLst] 173,null,null
		exec [spq].[GetSMSOperateShareTelLst] 174,null,null
		exec [spq].[GetSMSOperateShareTelLst] 34281,convert(xml,N'<DataSet><Record wDelOperateCompRID="110019"/></DataSet>')
		exec [spq].[GetSMSOperateShareTelLst] 45749,convert(xml,N'<DataSet><Record wDelOperateCompRID="110019"/></DataSet>')
		
		--2020-02-05 R#67922,OP#36187,營運代理佣金率及SMS修改		
	*/
	@pRowID AS			BIGINT, --OperateTranDtlRID - RowID
	@pSectionNo AS      INT = 0,
	@pXMLDelCompRIDLst AS XML  --R#25037 去掉佔成的營運公司列表
)
AS
BEGIN
	SET NOCOUNT ON;

	declare @sOperateShareTelList Table (
	   rowID bigint,
	   wOperateCompRID bigint,
	   wCompCName nvarchar(50),
	   wType varchar(1),-- S is 股東 ,I is 交貨人
	   wAgentCodeIn varchar(14),
	   wShareCName nvarchar(50),
	   wTelSMS nvarchar(200),
	   wSMSLanguage varchar(50),
	   wIsSMSShowAllRatio varchar(1),
	   wIsSMSShowAgent varchar(1),
	   wIsManagement varchar(1),
	   wCompPortionStr nvarchar(1000),
	   wRemark		NVARCHAR(1000),
	   wOperateAgent nvarchar(100),
	   wCustomerCName nvarchar(30),
	   wIsNewOpen VARCHAR(1), --用於判斷營運公司是否是新加入，因為新加入的營運公司第一次SMS要顯示開場
	   wNewSeqNo INT --OP#11281,營運新食貨公司獨立處理場次 例如 第三場收成，新食貨公司會看到營運開場（第3場），但實際對於他來說只是第一場
	)

	Declare @sOperateCompPortion Table (
	   wCompGrp varchar(15),
	   wOperateCompRID bigint,
	   wCompPortionStr nvarchar(300)
	)

	--Declare @sOperateCompRemarkStr Table (
	--   wOperateCompRID bigint,
	--   wOperateTranDtlRID BIGINT,
	--   wRemark nvarchar(1000)
	--)

	declare 
    	@pOperateTranDtlCurDateTime datetime,
		@pOperateTranRID bigint,
		@pOperateStatus varchar(5),
		@pSeqNo int,
        @sSendAgentSMS varchar(1),
		@sOperateAgentCodeIn varchar(14),
		@sOperateAgentCode_Display nvarchar(30),
		@sOperateAgentCName nvarchar(30),
		@sIntroAgentCodeIn varchar(14),
		@sIntroAgentCode_Display nvarchar(30),
		@sIntroAgentCName nvarchar(30),
		@sCustomerCName nvarchar(30),
		@sExternalAgentCodeName nvarchar(30),
		@sIsMainIntroduce varchar(1),
		@sCommType VARCHAR(5),
		@sComm NUMERIC(18,4)

	DECLARE @sDelCompRIDLst Table (
	   wDelOperateCompRID  bigint
	)

	DECLARE @sDocHandle	INT

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXMLDelCompRIDLst

	INSERT INTO @sDelCompRIDLst(wDelOperateCompRID)
	SELECT
	    wDelOperateCompRID
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
	    wDelOperateCompRID bigint
	)

	select @pOperateStatus = d.wStatusOperate, @pSeqNo = d.wSeqNo, @pOperateTranDtlCurDateTime = d.wCurDateTime, 
			@sOperateAgentCodeIn = isnull(d.wAgentCodeIn, ''),
			--@sOperateAgentCode_Display = isnull(m.wAgentCode_Display,''),
			@sOperateAgentCode_Display ='<wsOperateAgentCode_Display>', 
			--@sOperateAgentCName = isnull(m.wCName, ''),
			@sOperateAgentCName ='<wsOperateAgentCName>',
			@sIntroAgentCodeIn = isnull(d.wIntroducer, ''),
			--@sIntroAgentCode_Display = isnull(m2.wAgentCode_Display,''), 
			@sIntroAgentCode_Display ='<wsIntroAgentCode_Display>',
			--@sIntroAgentCName = isnull(m2.wCName, ''),
			@sIntroAgentCName ='<wsIntroAgentCName>',
			--@sCustomerCName = isnull(c.wCustCName, ''),	
			@sCustomerCName = '<wsCustomerCName>',		
			@sExternalAgentCodeName = isnull(d.wExternalAgentCodeName,''),
			@sIsMainIntroduce = isnull(t.wIsMainIntroduce, 'N'),
			@sCommType = d.wCommType,
			@sComm = CONVERT(NUMERIC(18,4), ISNULL(lu.wTitle,0))
		From eOperateTranDtl d
		Left Join eOperateTran t on t.RowID = d.wOperateTranRID
		LEFT JOIN dbo.mLookUp lu ON lu.wCode = d.wCommType AND lu.wType = 'COMM'
		--Left Join mCustomer c on c.RowID = t.wCustomerRID
		--Left Join mAgent m on m.wAgentCodeIn = d.wAgentCodeIn
		--Left Join mAgent m2 on m2.wAgentCodeIn = d.wIntroducer
		where d.RowId = @pRowID
	select @pOperateTranRID = wOperateTranRID, @sSendAgentSMS = wSendAgentSMS from eOperateTranDtl where RowId = @pRowID

	--print @pOperateTranRID 
	--print @pSeqNo
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	declare @cuCompRid bigint, @cuCompGrp varchar(15), @cuCompKey nvarchar(30)
	declare @cuCompName nvarchar(100)
	declare @cuRatio numeric(18,4)
	declare @cuCompCommRate numeric(18,4)
	declare @sCompPortionStr nvarchar(300), @sPrevRatio numeric(18,4), @sPrevCompCommRate numeric(18,4), @sPrevCompRid bigint, @sPrevCompGrp varchar(15)
	declare @sCompCount int, @sRecCount int
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Create Company Rate Portion (include all company)
	SET @sCompCount = 0
	SET @sRecCount = 0
	DECLARE cuCompPortion CURSOR local static read_only		
	FOR 
		--OP#4531 改為每場有可以轉變佔成比例 Updated On 2016-10-21
		Select tc.wOperateCompRID, c.wCName, wRatio, IIF(@sCommType = '7',@sComm/10,tc.wCommRate) from eOperateTranComp tc --2020-02-05 R#67922,OP#36187,營運代理佣金率及SMS修改,B數顯示代理佣金
			Inner Join mOperateComp c on c.RowID = tc.wOperateCompRID
		Where tc.wOperateTranRID = @pOperateTranRID And (tc.wOperateTranDtlRID = @pRowID or tc.wOperateTranDtlRID = -1) And (tc.wSectionNo = @pSectionNo) And c.wStatus='O'
		group by tc.wOperateCompRID, c.wCName, wRatio, tc.wCommRate
		UNION ALL Select 999999, '', 999999, 999999
		Order by IIF(@sCommType = '7',@sComm/10,tc.wCommRate), wRatio, wCName
	OPEN cuCompPortion
	FETCH NEXT FROM cuCompPortion INTO @cuCompRid, @cuCompName, @cuRatio, @cuCompCommRate
	WHILE (@@FETCH_STATUS = 0)
	BEGIN			
		IF (@sRecCount = 0) BEGIN	-- Start Record
			SET @sCompPortionStr = @cuCompName
			SET @sPrevRatio = @cuRatio
			SET @sPrevCompCommRate = @cuCompCommRate
			SET @sCompCount =1;
		END
		ELSE BEGIN	-- Process
			IF (@sPrevRatio !=@cuRatio OR @sPrevCompCommRate != @cuCompCommRate) BEGIN
				SET @sCompPortionStr = @sCompPortionStr + (CASE WHEN @sCompCount > 1 THEN N'各' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%' + (CASE WHEN @sPrevCompCommRate = @cuCompCommRate THEN '/' ELSE '/'+ CAST(convert(FLOAT, @sPrevCompCommRate*10) as varchar(10)) End)
																WHEN @sCompCount = 1 THEN ' ' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%' + (CASE WHEN @sPrevCompCommRate = @cuCompCommRate THEN '' ELSE '/'+ CAST(convert(FLOAT, @sPrevCompCommRate*10) as varchar(10)) End) END) +
										(CASE WHEN @cuCompRid = 999999 THEN '' ELSE (CASE WHEN @sPrevCompCommRate = @cuCompCommRate THEN '/' ELSE  CHAR(13) + CHAR(10) END) + @cuCompName END) 				
				SET @sPrevRatio = @cuRatio;
				SET @sPrevCompCommRate = @cuCompCommRate;
				SET @sCompCount = 1;
			END
			ELSE BEGIN
				SET @sCompPortionStr = @sCompPortionStr + ', ' + @cuCompName
				SET @sCompCount +=1;
			END
		END
		SET @sRecCount += 1;
		FETCH NEXT FROM cuCompPortion INTO @cuCompRid, @cuCompName, @cuRatio, @cuCompCommRate
	END
	CLOSE cuCompPortion
	DEALLOCATE cuCompPortion
	---
	Insert into @sOperateCompPortion (wCompGrp, wOperateCompRID, wCompPortionStr) 
		Select '', -1, @sCompPortionStr
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Create Company Rate Portion By Comp Group (base on CompGroup)
	SET @sCompCount = 0
	SET @sRecCount = 0
	DECLARE cuCompPortion CURSOR local static read_only		
	FOR 
		With cteCompMainGrp as (
			Select c.wCompGrp, cg.RowID as wOperateCompRID
				From eOperateTranComp tc
				Inner Join mOperateComp c on c.RowID = tc.wOperateCompRID
				Inner Join mOperateComp cg on cg.wCompGrp = c.wCompGrp And cg.wCompGrpMain = 1
			Where tc.wOperateTranRID = @pOperateTranRID And c.wStatus='O' And tc.wOperateCompRID = cg.RowID
		)
		,ctewCompGrp_WO_Main as (
			Select c.wCompGrp, Min((CASE WHEN cmg.wOperateCompRID is null THEN tc.wOperateCompRID ELSE cmg.wOperateCompRID END)) as wOperateCompRID
				From eOperateTranComp tc
				Inner Join mOperateComp c on c.RowID = tc.wOperateCompRID
				Left Join cteCompMainGrp cmg on cmg.wCompGrp = c.wCompGrp
			Where tc.wOperateTranRID = @pOperateTranRID And c.wStatus='O' And c.wCompGrp != ''
			Group by c.wCompGrp
		)
		--OP#4531 改為每場有可以轉變佔成比例 Updated On 2016-10-21
		Select c.wCompGrp, (CASE WHEN cg.wCompGrp is not null THEN cg.wOperateCompRID ELSE c.RowID END) as wOperateCompRID, c.wCName, wRatio, IIF(@sCommType = '7',@sComm/10,tc.wCommRate) --2020-02-05 R#67922,OP#36187,營運代理佣金率及SMS修改,B數顯示代理佣金
			From eOperateTranComp tc 
				Inner Join mOperateComp c on c.RowID = tc.wOperateCompRID
				Left Join ctewCompGrp_WO_Main cg on cg.wCompGrp = c.wCompGrp
			Where tc.wOperateTranRID = @pOperateTranRID And ( tc.wOperateTranDtlRID = @pRowID or tc.wOperateTranDtlRID = '-1' ) And (tc.wSectionNo = @pSectionNo) And c.wStatus='O'
			group by c.wCompGrp, (CASE WHEN cg.wCompGrp is not null THEN cg.wOperateCompRID ELSE c.RowID END), c.wCName, wRatio, tc.wCommRate
		--R#25037 去掉佔成的營運公司
		UNION ALL 
		SELECT c.wCompGrp,(CASE WHEN cg.wCompGrp is not null THEN cg.wOperateCompRID ELSE c.RowID END) as wOperateCompRID,c.wCName,0,0
			FROM mOperateComp AS c 
			Left Join ctewCompGrp_WO_Main cg on cg.wCompGrp = c.wCompGrp
			WHERE RowID IN(SELECT wDelOperateCompRID  FROM @sDelCompRIDLst) And c.wStatus='O'
			group by c.wCompGrp, (CASE WHEN cg.wCompGrp is not null THEN cg.wOperateCompRID ELSE c.RowID END), c.wCName
        ---
		UNION ALL 
		Select 'ZZZZZZ', 999999, '', 999999, 999999
			Order by wCompGrp,IIF(@sCommType = '7',@sComm/10,tc.wCommRate), wRatio,  wCName
	OPEN cuCompPortion
	FETCH NEXT FROM cuCompPortion INTO @cuCompGrp, @cuCompRid, @cuCompName, @cuRatio, @cuCompCommRate
	WHILE (@@FETCH_STATUS = 0)
	BEGIN			
		IF (@sRecCount = 0) BEGIN	-- Start Record
			SET @sCompPortionStr = @cuCompName;
			SET @sPrevCompGrp = @cuCompGrp;
			SET @sPrevCompRid = @cuCompRid;
			SET @sPrevRatio = @cuRatio;
			SET @sPrevCompCommRate = @cuCompCommRate		
			SET @cuCompKey = ISNULL(@cuCompGrp,'') + Convert(varchar(10), @cuCompRid);
			SET @sCompCount = 1;
		END
		ELSE BEGIN	-- Process
			IF (@cuCompKey != ISNULL(@cuCompGrp,'') + CONVERT(VARCHAR(10), @cuCompRid)) BEGIN
				-- Insert into company group table 
				SET @sCompPortionStr = @sCompPortionStr + (CASE WHEN @sCompCount > 1 THEN N'各' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%'+ '/'+ CAST(convert(FLOAT, @sPrevCompCommRate*10) as varchar(10))
																WHEN @sCompCount = 1 THEN ' ' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%'+ '/'+ CAST(convert(FLOAT, @sPrevCompCommRate*10) as varchar(10)) END) 
				Insert into @sOperateCompPortion (wCompGrp, wOperateCompRID, wCompPortionStr) 
					Select @sPrevCompGrp, @sPrevCompRid, @sCompPortionStr
				-- reset all key
				SET @sCompPortionStr = @cuCompName;
				SET @sPrevCompGrp = @cuCompGrp;
				SET @sPrevCompRid = @cuCompRid;
				SET @sPrevRatio = @cuRatio;
				SET @sPrevCompCommRate = @cuCompCommRate	
				SET @cuCompKey = ISNULL(@cuCompGrp,'') + Convert(varchar(10), @cuCompRid);
				SET @sCompCount = 1;
			END
			ELSE BEGIN
				IF (@sPrevRatio !=@cuRatio) BEGIN
					SET @sCompPortionStr = @sCompPortionStr + (CASE WHEN @sCompCount > 1 THEN N'各' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%'+ '/'+ CAST(convert(FLOAT, @sPrevCompCommRate*10) as varchar(10))
																	WHEN @sCompCount = 1 THEN ' ' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%'+ '/'+ CAST(convert(FLOAT, @sPrevCompCommRate*10) as varchar(10)) END) +
											(CASE WHEN @cuCompRid = 999999 THEN '' ELSE ', ' + @cuCompName END)					
					SET @sPrevCompGrp = @cuCompGrp;
					SET @sPrevCompRid = @cuCompRid;
					SET @sPrevRatio = @cuRatio;
					SET @sPrevCompCommRate = @cuCompCommRate	
					SET @sCompCount = 1;
				END
				ELSE BEGIN
					SET @sCompPortionStr = @sCompPortionStr + ', ' + @cuCompName
					SET @sCompCount +=1;
				END
			END
		END
		SET @sRecCount += 1;
		FETCH NEXT FROM cuCompPortion INTO @cuCompGrp, @cuCompRid, @cuCompName, @cuRatio, @cuCompCommRate
	END
	CLOSE cuCompPortion
	DEALLOCATE cuCompPortion
--Select * from @sOperateCompPortion;return;
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	--SMS中的備註不用自動生成的系統備註 2017-04-05
	-----------------get Remark begin
	--;WITH cteRemarks AS (
	--	SELECT  c.wOperateCompRID,c.wOperateTranDtlRID--,wRemark= N'加彩'+[dbo].[FormatNumber] ( cap.wOpAmount /10000,4,0)+N'萬,' 
	--FROM dbo.eOperateTranComp  AS c 
	--LEFT JOIN dbo.eOperateTranDtlCapital AS cap ON cap.wOperateTranRID = c.wOperateTranRID AND cap.wOperateTranDtlRID = c.wOperateTranDtlRID AND cap.wSectionNo = c.wSectionNo
	--WHERE c.wOperateTranRID = @pOperateTranRID AND c. wOperateTranDtlRID = @pRowID AND c.wSectionNo <= @pSectionNo
	--AND cap.wType LIKE '%ADDCAPITAL' 
	----ORDER BY c.wOperateCompRID,c.wSectionNo
		
	--)
	--INSERT INTO @sOperateCompRemarkStr
	--			( wOperateCompRID,wOperateTranDtlRID, wRemark )
	--SELECT DISTINCT wOperateCompRID,cte.wOperateTranDtlRID,CONCAT((SELECT t.wRemark + '' FROM (SELECT wRemark FROM cteRemarks AS r WHERE r.wOperateCompRID = cte.wOperateCompRID) AS t FOR XML PATH('')),otd.wExtRemark)
	--	FROM cteRemarks AS cte 	
	--	LEFT JOIN dbo.eOperateTranDtl AS otd ON cte.wOperateTranDtlRID = otd.RowID		
	--	ORDER BY cte.wOperateCompRID;

	------------------get Remark end

	-- Telephone List
	--OP#4531 改為每場有可以轉變佔成比例 Updated On 2016-10-21
	;with OperateCompIncluded as (
		select c.wOperateCompRID, sum(wRatio) as wRatio 
			From eOperateTranComp c
			inner join @sOperateCompPortion cp on cp.wOperateCompRID = c.wOperateCompRID
		where wOperateTranRID = @pOperateTranRID And wOperateTranDtlRID = @pRowID And c.wSectionNo = @pSectionNo group by c.wOperateCompRID
		union all 
		select  wDelOperateCompRID,0  From @sDelCompRIDLst
	)	
	-- select * from OperateCompIncluded (公司, 股東)
	--- Add Share Record -----------
	insert into @sOperateShareTelList
		select mcDtl.RowID, mc.RowID, mc.wCName, 'S', mcDtl.wAgentCodeIn, mcDtl.wCName,
				(CASE WHEN (substring(mcDtl.wTelSMS,1,1) != '+') THEN  '+' + mcDtl.wTelSMS ELSE mcDtl.wTelSMS END ) as wTelSMS,
					--(CASE WHEN mcDtl.wAgentCodeIn = '' or mcDtl.wAgentCodeIn is null THEN 'HKG' 
					--		WHEN mg.wWrittenLang = '' or mg.wWrittenLang is null THEN 'HKG' ELSE mg.wWrittenLang END) as wSMSLanguage,
					'' AS wSMSLanguage,
				wIsSMSShowAllRatio, wIsSMSShowAgent, wIsManagement,
				(CASE WHEN isnull(wIsSMSShowAllRatio,'') = 'Y' THEN cpAll.wCompPortionStr ELSE cp.wCompPortionStr END) as wCompPortionStr,
				'' AS wRemark,
				(CASE WHEN isnull(wIsSMSShowAgent, '') = 'Y' THEN 
					(CASE WHEN @sOperateAgentCodeIn = '' THEN @sExternalAgentCodeName ELSE  @sOperateAgentCode_Display + ' ' + @sOperateAgentCName END) +
					(CASE WHEN @sOperateAgentCodeIn !='' Or @sExternalAgentCodeName != '' THEN  CHAR(10) ELSE '' END) +
					'(' + @sIntroAgentCode_Display + ' ' + @sIntroAgentCName + ')'ELSE '' END) as wOperateAgent,@sCustomerCName,'N',0
			From OperateCompIncluded o 
				LEFT JOIN mOperateComp mc on mc.RowID = o.wOperateCompRID
				LEFT JOIN mOperateCompDtl mcDtl on mcDtl.wOperateCompRID = o.wOperateCompRID
				LEFT JOIN @sOperateCompPortion cp on cp.wOperateCompRID = o.wOperateCompRID
				LEFT JOIN @sOperateCompPortion cpAll on cpAll.wOperateCompRID = -1
				--LEFT JOIN mAgent mg on mcDtl.wAgentCodeIn = mg.wAgentCodeIn
			WHERE isnull(mcDtl.wTelSMS,'') != '' 
				And convert(date, mcDtl.wCreateDateTime) <=  convert(date, @pOperateTranDtlCurDateTime)
				And (mcDtl.wTerminatedDatetime is null or convert(date,mcDtl.wTerminatedDatetime) >= convert(date, @pOperateTranDtlCurDateTime))

	--- Add Management Record -----------  (all Tran need to send to Management Tel)
	if (@sIsMainIntroduce = 'Y') BEGIN
		insert into @sOperateShareTelList
			select mcDtl.RowID, mc.RowID, mc.wCName, 'S', mcDtl.wAgentCodeIn, mcDtl.wCName,
					(CASE WHEN (substring(mcDtl.wTelSMS,1,1) != '+') THEN  '+' + mcDtl.wTelSMS ELSE mcDtl.wTelSMS END ) as wTelSMS,
					--(CASE WHEN mcDtl.wAgentCodeIn = '' or mcDtl.wAgentCodeIn is null THEN 'HKG' 
					--		WHEN mg.wWrittenLang = '' or mg.wWrittenLang is null THEN 'HKG' ELSE mg.wWrittenLang END) as wSMSLanguage,
					'' AS wSMSLanguage,
					mcDtl.wIsSMSShowAllRatio, mcDtl.wIsSMSShowAgent, mcDtl.wIsManagement,
					cpAll.wCompPortionStr as wCompPortionStr,'' AS wRemark,
					(CASE WHEN isnull(mcDtl.wIsSMSShowAgent, '') = 'Y' THEN 
						(CASE WHEN @sOperateAgentCodeIn = '' THEN @sExternalAgentCodeName ELSE  @sOperateAgentCode_Display + ' ' + @sOperateAgentCName END) +
						(CASE WHEN @sOperateAgentCodeIn !='' Or @sExternalAgentCodeName != '' THEN  CHAR(10) ELSE '' END) +
						'(' + @sIntroAgentCode_Display + ' ' + @sIntroAgentCName + ')'				
					ELSE '' END) as wOperateAgent, @sCustomerCName, 'N', 0
				From mOperateCompDtl mcDtl
					LEFT JOIN mOperateComp mc on mc.RowID = mcDtl.wOperateCompRID
					LEFT JOIN @sOperateCompPortion cpAll on cpAll.wOperateCompRID = -1
					LEFT JOIN @sOperateShareTelList st ON st.RowID =mcDtl.RowID --重複數據就不需要插入了
					--LEFT JOIN mAgent mg on mcDtl.wAgentCodeIn = mg.wAgentCodeIn
				WHERE mcDtl.wIsManagement = 'Y' And  isnull(mcDtl.wTelSMS,'') != '' AND mcDtl.wStatus = 'A'
					And convert(date, mcDtl.wCreateDateTime) <=  convert(date, @pOperateTranDtlCurDateTime)
					And (mcDtl.wTerminatedDatetime is null or convert(date,mcDtl.wTerminatedDatetime) >= convert(date, @pOperateTranDtlCurDateTime))
					And st.RowID IS NULL
	END

	-- if Share Record exist, add last record to End the loop (For PopupSMSPreview.xaml - AddOperateSMS())
	IF (Select Count(*) From @sOperateShareTelList Where wType = 'S') > 0 BEGIN
		insert into @sOperateShareTelList
			select 999999 as rowID, 999999 as wOperateCompRID, '' as wCompCName, 'S' as wType, '' as wAgentCodeIn, '' as wShareCName, '' as wTelSMS,
			    '' as wSMSLanguage,
				'N' as wIsSMSShowAllRatio, 'N' as wIsSMSShowAgent, 'N' as wIsManagement, '' as wCompPortionStr,'' AS wRemark,
				'' as wOperateAgent, '' as wCustomerCName, 'N' AS wIsNewOpen, 0 AS wNewSeqNo			
	END 
--Select * from @sOperateShareTelList
	
	--- Add Introducer Record -----------
	/*  because introducer take the wTelSMS from mAgent Table (交貨人)
		Set OperateCompRID to 太股 if it is 太股Transaction and also is Share of 太股 otherwise zero, 
		if OperateCompRID not zero, sms will search mOperateCompDtl and get wTelSMS or Send to App, Otherwise use mAgent wTelSMS
	*/
	Declare @sMainOperateComp bigint
	Declare @sIntrodOperateCompRID bigint
	Declare @sIntroducer nvarchar(20)
	SET @sMainOperateComp = (SELECT TOP 1 RowID From mOperateComp Where wMain=1 And wIsSystem <> 'Y');
	SET @sIntrodOperateCompRID = 0;
	SET @sIntroducer = (Select wIntroducer From eOperateTranDtl Where RowID = @pRowID)
	--OP#4531 改為每場有可以轉變佔成比例 Updated On 2016-10-21
	IF (SELECT COUNT(*) FROM eOperateTranComp WHERE wOperateCompRID = @sMainOperateComp AND wOperateTranRID = @pOperateTranRID AND ( wOperateTranDtlRID = @pRowID OR wOperateTranDtlRID = '-1' ) AND wSectionNo = @pSectionNo) > 0 AND 
	   (SELECT COUNT(*) FROM mOperateCompDtl WHERE wOperateCompRID = @sMainOperateComp AND wAgentCodeIn = @sIntroducer) >0	 BEGIN
		SET @sIntrodOperateCompRID = @sMainOperateComp;	
	END
	---
	INSERT INTO @sOperateShareTelList
		SELECT 0, @sIntrodOperateCompRID,'INTRODUCER','I', mcDtl.wIntroducer, 
		       --mg.wCName,	
			   '' AS wShareCName,			
		       --(CASE WHEN (substring(mg.wTelSMS,1,1) != '+') THEN  '+' + mg.wTelSMS ELSE mg.wTelSMS END),
			   '' AS wTelSMS,
				--(CASE WHEN mg.wWrittenLang = '' or mg.wWrittenLang is null THEN 'HKG' ELSE mg.wWrittenLang END) as wSMSLanguage,
				'' AS wSMSLanguage,
				'N' AS wIsSMSShowAllRatio, 'Y' AS wIsSMSShowAgent, 'N' AS wIsManagement,
				'' AS wCompPortionStr,'' AS wRemark,
					(CASE WHEN @sOperateAgentCodeIn = '' THEN @sExternalAgentCodeName ELSE  @sOperateAgentCode_Display + ' ' + @sOperateAgentCName END) +
					(CASE WHEN @sOperateAgentCodeIn !='' OR @sExternalAgentCodeName != '' THEN  CHAR(10) ELSE '' END) +
					'(' + @sIntroAgentCode_Display + ' ' + @sIntroAgentCName + ')' AS wOperateAgent, @sCustomerCName, 'N', 0
			FROM eOperateTranDtl mcDtl 
				--LEFT JOIN mAgent mg on mcDtl.wIntroducer = mg.wAgentCodeIn 
			WHERE mcDtl.RowID = @pRowID

	--insert into @sOperateShareTelList
		--select -2,-2,'AGENT','A',mcDtl.wAgentCodeIn,mg.wCName,(CASE WHEN (substring(mg.wTelSMS,1,1) != '+') THEN  '+' + mg.wTelSMS ELSE mg.wTelSMS END ) 
		--From eOperateTranDtl mcDtl 
		--LEFT JOIN mAgent mg on mcDtl.wAgentCodeIn = mg.wAgentCodeIn
		--WHERE mcDtl.RowID = @pRowID

	--- Add 戶口 Record -----------
	-- 戶口
	--insert into @sOperateShareTelList
	--	select -1,-1,'CUSTOMER','C',mc.wAgentCodeIn, mg.wCName,(CASE WHEN (substring(mg.wTelSMS,1,1) != '+') THEN  '+' + mg.wTelSMS ELSE mg.wTelSMS END),
	--			'' as wCompPortionStr, '' as wOperateAgent
	--		From eOperateTran mc
	--		LEFT JOIN mAgent mg on mg.wAgentCodeIn = mc.wAgentCodeIn
	--		WHERE 
 --           	mc.RowID = @pOperateTranRID
 --           AND
 --           	@sSendAgentSMS = 'Y'

 --	UPDATE s SET s.wRemark = m.wRemark 
	--FROM @sOperateShareTelList  AS s
	--INNER JOIN @sOperateCompRemarkStr AS m ON s.wOperateCompRID = m.wOperateCompRID
	--WHERE wIsManagement = 'N';
	print('@pOperateTranRID=')
	print(@pOperateTranRID);
	--用於判斷營運公司是否要為新加入
	--R#41059,OP#11281營運新食貨公司獨立處理場次, 從修改佔成開始算場次 2017-12-28
	--如果食貨公司第一場佔成，第二場沒有，第三場係不會比佢食，意思是唔比佢玩
	;WITH cteOperateCompNew AS (
		SELECT otc.wOperateCompRID,otd.wSeqNo
		FROM dbo.eOperateTranComp otc
		LEFT JOIN dbo.eOperateTranDtl otd ON otd.RowID = otc.wOperateTranDtlRID
		WHERE wOperateTranDtlRID = @pRowID AND wSectionNo = @pSectionNo
	),cteOperateCompOrg AS(
		SELECT otc.wOperateCompRID
		FROM dbo.eOperateTranComp otc
		LEFT JOIN dbo.eOperateTranDtl otd ON otd.RowID = otc.wOperateTranDtlRID
		WHERE  otc.wOperateTranRID  = @pOperateTranRID AND (otd.wSeqNo < @pSeqNo OR (otd.wSeqNo = @pSeqNo AND otc.wSectionNo <@pSectionNo)) 
		GROUP BY otc.wOperateCompRID
	),cteIsNewOpen AS(
		SELECT cn.wOperateCompRID,(CASE WHEN co.wOperateCompRID IS NULL THEN 'Y' ELSE 'N' END) AS wIsNewOpen
		FROM cteOperateCompNew cn
		LEFT JOIN cteOperateCompOrg co ON co.wOperateCompRID = cn.wOperateCompRID
	),cteOperateCompOrgSeqNo AS(
		SELECT otc.wOperateCompRID,COUNT(DISTINCT otd.wSeqNo) AS wSeqNoCnt
		FROM dbo.eOperateTranComp otc
		LEFT JOIN dbo.eOperateTranDtl otd ON otd.RowID = otc.wOperateTranDtlRID
		WHERE  otc.wOperateTranRID  = @pOperateTranRID AND (otd.wSeqNo < @pSeqNo OR (otd.wSeqNo = @pSeqNo AND otc.wSectionNo <= @pSectionNo)) 
		GROUP BY otc.wOperateCompRID
	)

	UPDATE s SET s.wIsNewOpen = cno.wIsNewOpen, s.wNewSeqNo = ocos.wSeqNoCnt 
	FROM @sOperateShareTelList  AS s
	INNER JOIN cteIsNewOpen AS cno ON s.wOperateCompRID = cno.wOperateCompRID
	INNER JOIN cteOperateCompOrgSeqNo ocos ON ocos.wOperateCompRID = s.wOperateCompRID

	SELECT * FROM @sOperateShareTelList ORDER BY wType, wOperateCompRID, wIsSMSShowAgent, wIsSMSShowAllRatio, wIsManagement
	---------------------------------------------------------------------------------------------------------------------------------------------------------

END




GO
