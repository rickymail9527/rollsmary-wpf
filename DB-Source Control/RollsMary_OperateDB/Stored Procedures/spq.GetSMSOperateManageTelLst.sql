SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSOperateManageTelLst]
(
	/*
		版面:	營運管理Dtl
		Remark:	@SetTransferSMS_Operate function, 穫取管理層的訊息，為了髮訊息給OPSMAN，參考sp: [spq].[GetSMSOperateShareTelLst] 
				另外，其實管理層暫時隻有一個，而且管理層的公司是單獨的，一般不會用來做佔成公司
		select * from eOperateTranDtl where wOperateTranRID In (select RowId from eOperateTran where wRefNo='YTA000077')
		exec [spq].[GetSMSOperateManageTelLst] 92,1
		
		--2020-02-05 R#67922,OP#36187,營運代理佣金率及SMS修改	
	*/
	@pRowID AS			BIGINT, --OperateTranDtlRID - RowID
	@pSectionNo AS      INT = 0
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
		@sCommType VARCHAR(5),
		@sComm NUMERIC(18,4)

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

	--- Add Management Record -----------  (all Tran need to send to Management Tel)
	INSERT INTO @sOperateShareTelList
			SELECT mcDtl.RowID, mc.RowID, mc.wCName, 'S', mcDtl.wAgentCodeIn, mcDtl.wCName,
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
					--LEFT JOIN @sOperateShareTelList st ON st.RowID =mcDtl.RowID --重複數據就不需要插入了,  這個暫時不需要了, 因為這個sp不需要Get股東
					--LEFT JOIN mAgent mg on mcDtl.wAgentCodeIn = mg.wAgentCodeIn
				WHERE mcDtl.wIsManagement = 'Y' And  isnull(mcDtl.wTelSMS,'') != '' AND mcDtl.wStatus = 'A'
					And convert(date, mcDtl.wCreateDateTime) <=  convert(date, @pOperateTranDtlCurDateTime)
					And (mcDtl.wTerminatedDatetime is null or convert(date,mcDtl.wTerminatedDatetime) >= convert(date, @pOperateTranDtlCurDateTime))
					--And st.RowID IS NULL

	--如果管理層無數據，需要加一條，正常不會
	IF NOT EXISTS(SELECT 1 FROM @sOperateShareTelList)
	BEGIN
		INSERT INTO @sOperateShareTelList
		(
		    rowID,
		    wOperateCompRID,
		    wCompCName,
		    wType,
		    wAgentCodeIn,
		    wShareCName,
		    wTelSMS,
		    wSMSLanguage,
		    wIsSMSShowAllRatio,
		    wIsSMSShowAgent,
		    wIsManagement,
		    wCompPortionStr,
		    wRemark,
		    wOperateAgent,
		    wCustomerCName,
		    wIsNewOpen,
		    wNewSeqNo
		)
		SELECT 0, 0, N'管理層', 'S', '', '','','','Y','Y','Y', cpAll.wCompPortionStr, '', 
			  (CASE WHEN @sOperateAgentCodeIn = '' THEN @sExternalAgentCodeName ELSE  @sOperateAgentCode_Display + ' ' + @sOperateAgentCName END) +
				(CASE WHEN @sOperateAgentCodeIn !='' Or @sExternalAgentCodeName != '' THEN  CHAR(10) ELSE '' END) +
				'(' + @sIntroAgentCode_Display + ' ' + @sIntroAgentCName + ')',
			  @sCustomerCName, 'N', 0
        FROM @sOperateCompPortion cpAll 
		WHERE cpAll.wOperateCompRID = -1
	END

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

	SELECT * 
	FROM @sOperateShareTelList 
	ORDER BY wType, wOperateCompRID, wIsSMSShowAgent, wIsSMSShowAllRatio, wIsManagement
END




GO
