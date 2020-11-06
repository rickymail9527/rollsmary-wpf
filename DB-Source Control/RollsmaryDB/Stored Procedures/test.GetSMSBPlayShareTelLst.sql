SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetSMSBPlayShareTelLst]
(
	/*
		select * from eBPlayTranDtl where wBPlayTranRID In (select RowId from eBPlayTran where wRefNo='FTA000007')
		exec  [dbo].[spqGetSMSBPlayShareTelLst] 12
		exec  [dbo].[spqGetSMSBPlayShareTelLst] 1
		exec  [dbo].[spqGetSMSBPlayShareTelLst] 16		
		exec  [dbo].[spqGetSMSBPlayShareTelLst] 270
	*/
	@pRowID AS	BIGINT --wBPlayTranRID - RowID
)
AS
BEGIN
	SET NOCOUNT ON;

	declare @sBPlayShareTelList Table (
	   rowID bigint,
	   wBPlayTranRID bigint,
	   wAgentCName nvarchar(50),
	   wType varchar(5),  -- A-Agent, U-Upper Agent, S is Share (佔成)
	   wAgentCodeIn varchar(14),
	   wShareCName nvarchar(50),
	   wTelSMS nvarchar(1300),
	   wIsSMSShowAllRatio varchar(1),
	   wIsSMSShowAgent varchar(1),
	   wIsManagement varchar(1),
	   wAgentPortionStr nvarchar(100),
	   wBPlayAgent nvarchar(100),
	   wCustomerCName nvarchar(30)
	)
	/*
	 -- For edmx
		Select 
			rowID,
			wBPlayTranRID,
			wAgentCName,
			wType,
			wAgentCodeIn,
			wShareCName,
			wTelSMS,
			wIsSMSShowAllRatio,
			wIsSMSShowAgent,
			wIsManagement,
			wAgentPortionStr,
			wBPlayAgent,
			wCustomerCName
		 from @sBPlayShareTelList
		return
	*/

	Declare @sBPlayAgentPortion Table (
	   wAgentCodeIn varchar(14),
	   wType varchar(2),
	   wParticipantName nvarchar(40),
	   wParticipantType nvarchar(15),
	   wAgentPortionStr nvarchar(300)
	)

	declare 
    	@pBPlayTranDtlCurDateTime datetime,		
		@pBPlayTranRID bigint,
		@pBPlayStatus varchar(5),
		@pSeqNo int,
        @sSendAgentSMS varchar(1),
		@sBPlayAgentCodeIn VARCHAR(14),
		@sBPlayAgentCode_Display nvarchar(30),
		@sBPlayAgentCName nvarchar(30),
		@sIntroAgentCodeIn VARCHAR(14),
		@sIntroAgentCode_Display nvarchar(30),
		@sIntroAgentCName nvarchar(30),
		@sCustomerCName nvarchar(30),
		@sExternalAgentCodeName nvarchar(30),
		@sBPlayCompNo int,
		@sBPlayCageCodeIn varchar(14),
		@sBPlayTranDate datetime,
		@sSettlePeriod varchar(6)

     ;WITH cteAllBPlayTran AS (
	   SELECT wCustomerRID, wCustExtName, wCompNo, wCageCodeIn, wDate, RowID FROM dbo.eBPlayTran AS ebpt
	   UNION ALL
	   SELECT wCustomerRID, wCustExtName, wCompNo, wCageCodeIn, wDate, RowID FROM arch.vwBPlayTran AS vbpt
	),
	cteAllBPlayTranDtl AS (
	   SELECT RowID, wStatusBPlay, wSeqNo, wCurDateTime, wAgentCodeIn, wExternalAgentCodeName, wBPlayTranRID FROM dbo.eBPlayTranDtl AS ebptd
	   UNION ALL
	   SELECT RowID, wStatusBPlay, wSeqNo, wCurDateTime, wAgentCodeIn, wExternalAgentCodeName, wBPlayTranRID FROM arch.vwBPlayTranDtl AS vbptd
	)
	select @pBPlayStatus = d.wStatusBPlay, @pSeqNo = d.wSeqNo, @pBPlayTranDtlCurDateTime = d.wCurDateTime, 
			@sBPlayAgentCodeIn = isnull(d.wAgentCodeIn, ''),
			@sBPlayAgentCode_Display = isnull(m.wAgentCode_Display,''), @sBPlayAgentCName = isnull(m.wCName, ''),
			@sCustomerCName = (CASE WHEN isnull(t.wCustomerRID, 0) =0 THEN t.wCustExtName ELSE isnull(c.wCustCName, '') END),
			@sExternalAgentCodeName = isnull(d.wExternalAgentCodeName,''),
			@sBPlayCompNo = t.wCompNo,
			@sBPlayCageCodeIn = t.wCageCodeIn,
			@sBPlayTranDate = t.wDate
		From cteAllBPlayTranDtl d
		Left Join cteAllBPlayTran t on t.RowID = d.wBPlayTranRID
		Left Join dbo.mCustomer c on c.RowID = t.wCustomerRID
		Left Join dbo.mAgent m on m.wAgentCodeIn = d.wAgentCodeIn
		where d.RowID = @pRowID;

     WITH cteAllBPlayTranDtl AS (
	   SELECT wBPlayTranRID, wSendAgentSMS, RowID FROM dbo.eBPlayTranDtl AS ebptd
	   UNION ALL
	   SELECT wBPlayTranRID, wSendAgentSMS, RowID FROM arch.vwBPlayTranDtl AS vbptd
	)
	select @pBPlayTranRID = wBPlayTranRID, @sSendAgentSMS = wSendAgentSMS from cteAllBPlayTranDtl where RowID = @pRowID
	select @sSettlePeriod = (SELECT TOP 1 wYear+wMonth from dbo.mSettlePeriod where wCompNo=@sBPlayCompNo And wCageCodeIn = @sBPlayCageCodeIn And @sBPlayTranDate between wStartDate And wEndDate)
	--PRINT @sBPlayTranDate 

	--print @pBPlayTranRID
	--print @pSeqNo
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	declare @cuAgentCodeIn VARCHAR(14)
	declare @cuAgentName nvarchar(100)
	declare @cuRatio numeric(18,4), @cuParticipantName nvarchar(40), @cuParticipantType varchar(15), @cuAgentCode_Display nvarchar(30)
	declare @sAgentPortionStr nvarchar(300), @sPrevRatio numeric(18,4), @sCompCount int, @sRecCount int
	declare @sPrevAgentCodeIn VARCHAR(14), @cuAgentKey nvarchar(18)
	declare @sBAgentPortionStr nvarchar(300)
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Create Company Rate Portion (include all agentCode)
	SET @sCompCount = 0
	SET @sRecCount = 0
	DECLARE cuCompPortion CURSOR local static read_only		
	FOR 
		  WITH cteAllBPlayTranAgent AS (
			 SELECT wAgentCodeIn, wParticipantName, wParticipantType, wRatio, wShareRatio, wBPlayTranRID FROM dbo.eBPlayTranAgent AS ebpta
			 UNION ALL
			 SELECT wAgentCodeIn, wParticipantName, wParticipantType, wRatio, wShareRatio, wBPlayTranRID FROM arch.vwBPlayTranAgent AS vbpta
		  )
		Select tc.wAgentCodeIn, m.wCName, m.wAgentCode_Display, tc.wParticipantName, tc.wParticipantType, (tc.wRatio + tc.wShareRatio) AS wRatio
		From cteAllBPlayTranAgent tc 
			left join dbo.mAgent m on tc.wAgentCodeIn = m.wAgentCodeIn
		Where tc.wBPlayTranRID = @pBPlayTranRID
		AND (wRatio + tc.wShareRatio) > 0 --FOR CHECKING 偷食
		group by tc.wAgentCodeIn, m.wCName, m.wAgentCode_Display, tc.wParticipantName, tc.wParticipantType, wRatio , tc.wShareRatio
		UNION ALL 
		Select '9999999999', '', '', '', '', 999999
		Order by wRatio, m.wCName	
			
	OPEN cuCompPortion
	FETCH NEXT FROM cuCompPortion INTO @cuAgentCodeIn, @cuAgentName, @cuAgentCode_Display, @cuParticipantName, @cuParticipantType, @cuRatio
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		IF (@sRecCount = 0) BEGIN	-- Start Record
			SET @sAgentPortionStr = (CASE WHEN @cuAgentCodeIn = '' THEN @cuParticipantName ELSE @cuAgentCode_Display END)
			SET @sPrevRatio = @cuRatio
			SET @sCompCount = 1;
		END
		ELSE BEGIN	-- Process
			IF (@sPrevRatio !=@cuRatio) BEGIN

				SET @sAgentPortionStr = @sAgentPortionStr + (CASE WHEN @sCompCount > 1 THEN N'-各' + CAST(convert(int, @sPrevRatio) as varchar(10)) +'%'
																WHEN @sCompCount = 1 THEN '- ' + CAST(convert(int, @sPrevRatio) as varchar(10)) +'%' END) +
										(CASE WHEN @cuAgentCodeIn = '9999999999' THEN '' ELSE ', ' + 
												(CASE WHEN @cuAgentCodeIn = '' THEN @cuParticipantName ELSE @cuAgentCode_Display END) END)
				SET @sPrevRatio = @cuRatio;
				SET @sCompCount = 1;

				-- For keep agent ratio
				IF (@cuAgentCodeIn = @sBPlayAgentCodeIn)
				BEGIN
					SET @sBAgentPortionStr = @cuAgentCode_Display + (CASE WHEN @sCompCount > 1 THEN N'-各' + CAST(convert(int, @sPrevRatio) as varchar(10)) +'%'
																WHEN @sCompCount = 1 THEN '- ' + CAST(convert(int, @sPrevRatio) as varchar(10)) +'%' END)
				END

			END
			ELSE BEGIN
				SET @sAgentPortionStr = @sAgentPortionStr + ', ' + (CASE WHEN @cuAgentCodeIn = '' THEN @cuParticipantName ELSE @cuAgentCode_Display END)
				SET @sCompCount = @sCompCount + 1;
			END
		END
		SET @sRecCount = @sRecCount + 1;
		FETCH NEXT FROM cuCompPortion INTO @cuAgentCodeIn, @cuAgentName, @cuAgentCode_Display, @cuParticipantName, @cuParticipantType, @cuRatio
	END
	CLOSE cuCompPortion
	DEALLOCATE cuCompPortion
	---
 --print @pAgentPortionStr

	Insert into @sBPlayAgentPortion 
			(wAgentCodeIn, wType, wParticipantName, wParticipantType, wAgentPortionStr) 
		Select '', '', N'管理層', 'MANAGE', @sAgentPortionStr
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Create Company Rate Portion By Comp Group (base on AgentCodeIn)
	SET @sCompCount = 0
	SET @sRecCount = 0
	--select * from @sBPlayAgentPortion return; 
	DECLARE cuCompPortion CURSOR local static read_only
	FOR 
		  WITH cteAllBPlayTranAgent AS (
			 SELECT wParticipantName, wParticipantType, wRatio, wShareRatio, wAgentCodeIn, wBPlayTranRID FROM dbo.eBPlayTranAgent AS ebpta
			 UNION ALL
			 SELECT wParticipantName, wParticipantType, wRatio, wShareRatio, wAgentCodeIn, wBPlayTranRID FROM arch.vwBPlayTranAgent AS vbpta
		  )
		Select tc.wAgentCodeIn, m.wCName, m.wAgentCode_Display, tc.wParticipantName, tc.wParticipantType, (tc.wRatio + tc.wShareRatio) AS wRatio 
		From cteAllBPlayTranAgent tc 
			 inner join dbo.mAgent m on tc.wAgentCodeIn = m.wAgentCodeIn
		Where tc.wBPlayTranRID = @pBPlayTranRID
		AND (wRatio + tc.wShareRatio) > 0 --FOR CHECKING 偷食
		group by tc.wAgentCodeIn, tc.wBPlayTranRID, m.wCName, m.wAgentCode_Display, tc.wParticipantName, tc.wParticipantType, wRatio , tc.wShareRatio
		UNION ALL 
		Select '9999999999', '', '', '', '', 999999
		Order by wAgentCodeIn, wRatio, m.wCName	

	OPEN cuCompPortion
	FETCH NEXT FROM cuCompPortion INTO @cuAgentCodeIn, @cuAgentName, @cuAgentCode_Display, @cuParticipantName, @cuParticipantType, @cuRatio
	WHILE (@@FETCH_STATUS = 0)
	BEGIN

		IF (@sRecCount = 0) BEGIN	-- Start Record
			SET @sAgentPortionStr = @cuAgentCode_Display;
			SET @sPrevAgentCodeIn = @cuAgentCodeIn;
			SET @sPrevRatio = @cuRatio;			
			SET @cuAgentKey = @cuAgentCodeIn;
			SET @sCompCount = 1;						
		END
		ELSE BEGIN	-- Process
			IF (@cuAgentKey != @cuAgentCodeIn) BEGIN
				-- Insert into company group table 
				SET @sAgentPortionStr = @sAgentPortionStr + (CASE WHEN @sCompCount > 1 THEN N'-各' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%'
																WHEN @sCompCount = 1 THEN N'- ' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%' END) 
														  --For agent ratio
														  --+ (CASE WHEN @sPrevAgentCodeIn != @sBPlayAgentCodeIn THEN ', ' + isnull(@sBAgentPortionStr,'') ELSE '' END)
				Insert into @sBPlayAgentPortion 
						(wAgentCodeIn, wType, wParticipantName, wParticipantType, wAgentPortionStr) 
					Select @sPrevAgentCodeIn, 'S', @cuParticipantName, @cuParticipantType, @sAgentPortionStr

				-- reset all key
				SET @sAgentPortionStr = @cuAgentCode_Display;
				SET @sPrevAgentCodeIn = @cuAgentCodeIn;
				SET @sPrevRatio = @cuRatio;			
				SET @cuAgentKey = @cuAgentCodeIn;
				SET @sCompCount = 1;

			END
			ELSE BEGIN
				IF (@sPrevRatio !=@cuRatio) BEGIN
					SET @sAgentPortionStr = @sAgentPortionStr + (CASE WHEN @sCompCount > 1 THEN N'-各' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%'
																	WHEN @sCompCount = 1 THEN N'- ' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%' END) +
											(CASE WHEN @cuAgentCodeIn = '9999999999' THEN '' ELSE ', ' + @cuAgentCode_Display END)
					SET @sPrevAgentCodeIn = @cuAgentCodeIn;
					SET @sPrevRatio = @cuRatio;	
					SET @sCompCount = 1;
				END
				ELSE BEGIN
				--select @cuAgentCode_Display
					SET @sAgentPortionStr = @sAgentPortionStr + ', ' + @cuAgentCode_Display
					SET @sCompCount +=1;
				END

			END
		END
		SET @sRecCount += 1;
		FETCH NEXT FROM cuCompPortion INTO @cuAgentCodeIn, @cuAgentName, @cuAgentCode_Display, @cuParticipantName, @cuParticipantType, @cuRatio
	END
	CLOSE cuCompPortion
	DEALLOCATE cuCompPortion

  --select * from @sBPlayAgentPortion return; 

	Update @sBPlayAgentPortion Set wType = 'A'
		Where wType = 'S' And wAgentCodeIn = @sBPlayAgentCodeIn

	Update @sBPlayAgentPortion Set wAgentPortionStr='---' Where wAgentPortionStr =''

 --select * from @sBPlayAgentPortion; return;
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	--- Add Share Record -----------
	;WITH cteAllBPlayTranAgent AS (
			 SELECT wAgentCodeIn, wParticipantType, wBPlayTranRID FROM dbo.eBPlayTranAgent AS ebpta
			 UNION ALL
			 SELECT wAgentCodeIn, wParticipantType, wBPlayTranRID FROM arch.vwBPlayTranAgent AS vbpta
		  )
	insert into @sBPlayShareTelList
		select  
				mc.RowID, @pBPlayTranRID as wBPlayTranRID, mc.wCName, cpAll.wType, mc.wAgentCodeIn, mc.wCName,
				(CASE WHEN (substring(mc.wTelSMS,1,1) != '+') THEN  '+' + mc.wTelSMS ELSE mc.wTelSMS END ) as wTelSMS,
				'N', 'Y', 'N',
				 cpAll.wAgentPortionStr  as wAgentPortionStr, 
				 @sBPlayAgentCode_Display + ' ' + @sBPlayAgentCName  as wBPlayAgent, @sCustomerCName
			From @sBPlayAgentPortion cpAll
				 Left Join cteAllBPlayTranAgent fta on fta.wAgentCodeIn = cpAll.wAgentCodeIn And fta.wParticipantType = cpAll.wParticipantType And fta.wBPlayTranRID = @pBPlayTranRID 
				 LEFT JOIN dbo.mAgent mc on mc.wAgentCodeIn = cpAll.wAgentCodeIn
			WHERE cpAll.wAgentCodeIn != @sBPlayAgentCodeIn And cpAll.wType != ''
				  -- And isnull(mc.wTelSMS,'') != ''
		UNION ALL
		select 
				mc.RowID, @pBPlayTranRID, mc.wCName, cpAll.wType, mc.wAgentCodeIn, mc.wCName,
				--(CASE WHEN isnull(wTelSMS_Foreign,'') != '' THEN (CASE WHEN (substring(wTelSMS_Foreign,1,1) != '+') THEN  '+' + wTelSMS_Foreign ELSE wTelSMS_Foreign END) ELSE 
				--(CASE WHEN (substring(wTelSMS,1,1) != '+') THEN  '+' + wTelSMS ELSE wTelSMS END ) END) as wTelSMS,
				(CASE WHEN (substring(mc.wTelSMS,1,1) != '+') THEN  '+' + mc.wTelSMS ELSE mc.wTelSMS END ) as wTelSMS,
				'N', 'Y', 'N',
				 cpAll.wAgentPortionStr  as wAgentPortionStr, 
				 @sBPlayAgentCode_Display + ' ' + @sBPlayAgentCName  as wBPlayAgent, @sCustomerCName
			FROM dbo.mAgent mc
				 inner JOIN @sBPlayAgentPortion cpAll on cpAll.wAgentCodeIn = mc.wAgentCodeIn
			WHERE mc.wAgentCodeIn = @sBPlayAgentCodeIn

	--- Add Management Record -----------  (all Tran need to send to Management Tel)
	Declare @sManageTelNo nvarchar(1300)
	--SET @sManageTelNo = isnull((Select wValue From mSysTable Where wItemCode='OVERSEA_MANAGE_TOURSMS'), '')
	
	--SET @sManageTelNo = ISNULL((SELECT wTel + ','
	--							FROM mSMSManageTel Bl2
	--							WHERE wType='BPlay'
	--							GROUP BY Bl2.wTel
	--							ORDER BY Bl2.wTel
	--							FOR XML PATH('')),'')

	SET @sManageTelNo = ISNULL((SELECT tel.wTel + ',' From
								(Select Bl2.wTel as wTel
									FROM dbo.mSMSManageTel Bl2
									WHERE Bl2.wType='BPlay' And Bl2.wGroup!=N'場面' 
								 UNION ALL
								 Select wSmsStaffCage from 
									dbo.mCompany Where wCompNo=@sBPlayCompNo
								) as tel
								GROUP BY tel.wTel
								ORDER BY tel.wTel
								FOR XML PATH('')), '')

	SET @sManageTelNo = LEFT(@sManageTelNo ,LEN(@sManageTelNo) - 1)
--Select * from @sBPlayShareTelList;return;
	insert into @sBPlayShareTelList
		select 
			-1, @pBPlayTranRID, cpAll.wParticipantName, 'S', '', cpAll.wParticipantName, @sManageTelNo as wTelSMS,
			'Y', 'Y', 'Y',
			cpAll.wAgentPortionStr  as wAgentPortionStr, 
			@sBPlayAgentCode_Display + ' ' + @sBPlayAgentCName  as wBPlayAgent, @sCustomerCName
		FROM @sBPlayAgentPortion cpAll
		WHERE cpAll.wParticipantType = 'MANAGE'

--Select * from @sBPlayShareTelList;return;
				
	-- if Share Record exist, add last record to End the loop (For PopupSMSPreview.xaml - AddOperateSMS())
	IF ((Select Count(*) From @sBPlayShareTelList Where wType = 'S' or wType = 'A') > 0) BEGIN
		insert into @sBPlayShareTelList
			select 9999999999 as rowID, 999999 as wOperateCompRID, '' as wCompCName, 'S' as wType, '9999999999' as wAgentCodeIn, '' as wShareCName, '' as wTelSMS,
				'N' as wIsSMSShowAllRatio, 'N' as wIsSMSShowAgent, 'N' as wIsManagement, '' as wCompPortionStr, 
				'' as wOperateAgent, '' as wCustomerCName			
	END 
--Select * from @sOperateShareTelList
	DECLARE @sLevel3Agent TABLE (
		wLvlAgentCodeIn VARCHAR(14),
		wBPlayTranRID bigint
	)
	INSERT INTO @sLevel3Agent
	(
	    wLvlAgentCodeIn,
		wBPlayTranRID
	)
	SELECT mal.wLvlAgentCodeIn,@pBPlayTranRID FROM @sBPlayShareTelList cba
	INNER JOIN dbo.mAgentLevel AS mal ON cba.wAgentCodeIn = mal.wAgentCodeIn AND mal.wAgentLevel = 3 AND mal.wExpireYearMth = ''
	AND cba.wBPlayTranRID = @pBPlayTranRID
	GROUP BY mal.wLvlAgentCodeIn

	IF (SELECT COUNT(1) FROM @sLevel3Agent) = 1 AND 
		(SELECT COUNT(bsl.wAgentCodeIn) 
			FROM @sLevel3Agent la 
			LEFT JOIN @sBPlayShareTelList bsl ON bsl.wAgentCodeIn = la.wLvlAgentCodeIn) = 0 BEGIN
		insert into @sBPlayShareTelList
			select la.wLvlAgentCodeIn as rowID, @pBPlayTranRID, ma.wCName, 'S' as wType, la.wLvlAgentCodeIn as wAgentCodeIn, ma.wCName as wShareCName, '' as wTelSMS,
				'N' as wIsSMSShowAllRatio, 'Y' as wIsSMSShowAgent, 'N' as wIsManagement, bstl.wAgentPortionStr,
				@sBPlayAgentCode_Display + ' ' + @sBPlayAgentCName  as wBPlayAgent, @sCustomerCName
			FROM @sLevel3Agent la 
			INNER JOIN dbo.mAgent AS ma ON la.wLvlAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN @sBPlayShareTelList bstl ON bstl.rowID = -1 AND bstl.wBPlayTranRID = la.wBPlayTranRID
	END

	Declare @sMainOperateComp bigint
	Declare @sIntrodOperateCompRID bigint
	Declare @sIntroducer nvarchar(20)
	SET @sMainOperateComp = (Select RowID From dbo.mOperateComp Where wMain=1);
	SET @sIntrodOperateCompRID = 0;
	select * from @sBPlayShareTelList Order by wType, wBPlayTranRID, wIsSMSShowAgent, wIsSMSShowAllRatio, wIsManagement
	---------------------------------------------------------------------------------------------------------------------------------------------------------


END
GO
