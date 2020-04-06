SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetSMS] 
(
	/*
	declare @p22 int
	set @p22=0
	exec sp_executesql N'EXEC @RETURN_VALUE = [test].[GetSMS] @pRowID = @p0, @pSeqNo = @p1, @pCompNo = @p2, @pCageCodeIn = @p3, @pAgentCodeIn = @p4, @pType = @p5, @pTel = @p6, @pLineGrp = @p7, @pAgentLineGrp = @p8, @pAgentViewGrp = @p9, @pFromDateTime = @p10, @pToDateTime = @p11, @pIsSpecialType = @p12, @pSMSType = @p13, @pMessage = @p14, @pStatus = @p15, @pPageNum = @p16, @pPageSize = @p17, @pSource = @p18',N'@p0 bigint,@p1 varchar(8000),@p2 int,@p3 varchar(8000),@p4 varchar(8000),@p5 varchar(8000),@p6 varchar(8000),@p7 nvarchar(4000),@p8 nvarchar(4000),@p9 nvarchar(4000),@p10 datetime2(7),@p11 datetime2(7),@p12 varchar(8000),@p13 varchar(8000),@p14 nvarchar(4000),@p15 varchar(8000),@p16 int,@p17 int,@p18 varchar(8000),@RETURN_VALUE int output',@p0=-1,@p1='',@p2=0,@p3='',@p4='',@p5='SMS_SCMV3_TELB_AGENT_WEBPW',@p6='',@p7=N'',@p8=N'',@p9=N'',@p10='2019-05-09 00:00:00',@p11='2019-05-10 00:00:00',@p12='Y',@p13='%SMS_SCMV3_%',@p14=N'',@p15='',@p16=1,@p17=15,@p18='',@RETURN_VALUE=@p22 output
	select @p22
		exec SPQ.GetSMS -1, '',0,'','', '', '','', '', '','05/01/2015', '06/10/2017', 'N',''
		exec dbo.GetSMS -1, '',0,'','', '', '','', '', '',null, null, 'Y','%SMS_TELB_%'
		exec dbo.GetSMS -1, '',0,'','', '', '','', '', '','06/01/2015', '06/10/2015', 'Y'
		exec spq.GetSMS -1, '',0,'','', '', '','', '', '','04/01/2015', '06/10/2017', 'Y','%%'
		exec spq.GetSMS -1,'',0,'','','','','','','','20170922','20170928','N','operate'

	*/
	@pRowID			 as bigint=-1,
	@pSeqNo			 as varchar(30)='',
	@pCompNo		 as int=0,
	@pCageCodeIn	 as varchar(14)='',
	@pAgentCodeIn	 as varchar(14)='',
	@pType			 as varchar(60)='',
	@pTel			 as varchar(50)='',
	@pLineGrp		 as nvarchar(10)='',
	@pAgentLineGrp	 as nvarchar(10)='',
	@pAgentViewGrp   as nvarchar(10)='',
	@pFromDateTime	 as datetime2(7)=null,
	@pToDateTime	 as datetime2(7)=null,
	@pIsSpecialType  as varchar(1)='N',
	@pSMSType		 as varchar(30)='',
	@pMessage		 as nvarchar(4000)=N'',
	@pStatus         as varchar(6)='',
	@pPageNum	     as int = 1,
	@pPageSize		 as int = 15,	
	@pSource         as varchar(30)=''	
)
WITH RECOMPILE
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL  Read Uncommitted
	/*
	create table #tmpSMS
         (
		   RowID		bigint,
		   wCompNo		int,
           wCageCodeIn  varchar(14),
           wDate		datetime2(7),
           wCurDateTime	datetime2(7),
           wShift		varchar(1),
           wSendGrp		varchar(1000),
           wMessage		nvarchar(4000),
           wSendDateTime datetime2(7),
           wType		varchar(30),
           wLineGrp		nvarchar(10),
           wStatus		varchar(2),           wUpdBy		bigint,
           wUpdDt		datetime,
           wRelatedAgentCodeIn	varchar(1000),
           wIsSentUpLvl	varchar(2),
           wAgentLevel	smallint,
           wBatchNo		varchar(20),
           wRoomId		smallint,
           wReferRid	bigint,
           wActionDt	datetime2(7),
           wSuccessCnt	int,
           wFailCnt		int,
           wNotSendCnt	int,
           wTranID		varchar(1),
           wSeqNo		varchar(30),
           wUpdByCName	nvarchar(30),
           wAgentLineGrp nvarchar(10),
           wAgentViewGrp varchar(10),
           wSMSLang		varchar(50),
		   wSendType	varchar(10)
		 )
	*/
	-- EDMX
	/*
	Select 
			cast(1 as bigint) as RowID, 
			cast(0 as int ) as wCompNo, 
			cast(null as varchar(14)) as wCageCodeIn, 
			cast('2015-06-01' as datetime2(7)) as wDate, 
			cast('2015-06-01' as datetime2(7)) as wCurDateTime, 
			cast('' as varchar(10)) as wShift, 
			cast('' as varchar(1000)) as wSendGrp, 
			cast('' as nvarchar(4000)) as wMessage, 
			cast(null as datetime2(7)) as wSendDateTime, 
            cast(null as varchar(50)) as wType, 
			cast(null as nvarchar(10)) as wLineGrp, 
			cast(null as varchar(2)) as wStatus, 
			cast(null as bigint) as wUpdBy, 
			cast(null as datetime2(7)) as wUpdDt, 
			cast(null as varchar(1000)) as wRelatedAgentCodeIn, 
			cast(null as varchar(2)) as wIsSentUpLvl, 
			cast(null as smallint) as wAgentLevel, 
			cast(null as varchar(20)) as wBatchNo, 
            cast(null as smallint) as wRoomId, 
			cast(null as bigint) as wReferRid, 
			cast(null as datetime2(7)) as wActionDt, 
			cast(null as int) as wSuccessCnt, 
			cast(null as int) as wFailCnt, 
			cast(null as int) as wNotSendCnt, 
			cast(null as varchar(1)) as wTranID, 
			cast(null as varchar(30)) as wSeqNo, 
			cast(null as nvarchar(30)) as wUpdByCName, 
            cast(null as nvarchar(10)) as wAgentLineGrp, 
			cast(null as varchar(10)) as wAgentViewGrp, 
			cast(null as varchar(50)) as wSMSLang,
			cast(1 as bigint) as RowID, 
			cast('2015-06-01' as datetime2(7)) as wCurDateTime,
			cast(null as varchar(30)) as wType,
			cast('' as nvarchar(4000)) as wMessage,
			cast(null as varchar(2)) as wStatus,
			cast(0 as int) as wCnt,
			cast(null as varchar(10)) as wSendType
	return 
	*/
	/*
	-- for wcf --	*/  
	/*	select
			cast(1 as bigint) as RowID, 
			cast('2015-06-01' as datetime2(7)) as wCurDateTime,
			cast(null as varchar(30)) as wType,
			cast('' as nvarchar(4000)) as wMessage,
			cast(null as varchar(2)) as wStatus,
			cast(null as varchar(10)) as wSendType,
			cast(0 as int) as wCnt,
			cast(null as varchar(30)) as wSource
	RETURN */

	CREATE TABLE #sRtnList
	(
		RowID bigint, 
		wCompNo int, 
		wCageCodeIn varchar(14), 
		wDate datetime2(7), 
		wCurDateTime datetime2(7), 
		wShift varchar(10), 
		wSendGrp varchar(1000),
		wMessage nvarchar(4000), 
		wSendDateTime datetime2(7), 
        wType varchar(50), 
		wLineGrp nvarchar(10), 
		wStatus varchar(2), 
		wUpdBy bigint, 
		wUpdDt datetime2(7), 
		wRelatedAgentCodeIn varchar(1000), 
		wIsSentUpLvl varchar(2), 
		wAgentLevel smallint, 
		wBatchNo varchar(20), 
        wRoomId smallint, 
		wReferRid bigint, 
		wActionDt datetime2(7), 
		wWaitSendCnt int,
		wSysErrorCnt int,
		wFailCnt int,
		wSuccessCnt int,
		wPushedCnt int,
		wRequestNotSendCnt int,
		wNotSendCnt int,
		wTranID varchar(1), 
		wSeqNo varchar(30), 
		wUpdByCName nvarchar(30), 
        wAgentLineGrp nvarchar(10), 
		wAgentViewGrp varchar(10), 
		wSMSLang varchar(50),
		wSendType VARCHAR(10),
		wSource varchar(30)	
	)
	-------------------------------------------------------

	create table #sTmpSMS
        (
		   RowID bigint,
		   wSource varchar(30)
		)
	create table #sTmpSMSStatus
        (
		   wRefRowID bigint,
		   wTranID varchar(1),
		   wSeqNo varchar(30),
		   wWaitSendCnt int,
		   wSysErrorCnt int,
		   wFailCnt int,
		   wSuccessCnt int,
		   wPushedCnt int,
		   wRequestNotSendCnt int,
		   wNotSendCnt int
		   UNIQUE Clustered (wRefRowID, wTranID, wSeqNo)
		 )
	create table #sAllSMS
		(
			RowID bigint,
			wCompNo int,
			wCageCodeIn varchar(14),
			wDate date,
			wCurDateTime datetime2(7),
			wShift char(10),
			wSendGrp varchar(1000),
			wMessage nvarchar(4000),
			wSendDateTime datetime2(7),
			wType varchar(50),
			wLineGrp nvarchar(10),
			wStatus varchar(2),
			wUpdBy bigint,
			wUpdDt datetime2(7),
			wRelatedAgentCodeIn varchar(1000),
			wRoomId smallint,
			wIsSentUpLvl char(1),
			wBatchNo varchar(20),
			wAgentLevel int,
			wReferRid bigint,
			wActionDt datetime2(7),
			wSendType varchar(10),
			wSource varchar(30)
		)
	-------------------------------------------------------
	--declare @sReferRID bigint;
	DECLARE @sIsUAT varchar(1)='Y'

	--唯一碼..無用中
	--if isnull(@pTel,'')='' and isnull(@pSeqNo,'')<>''
	--	Select Top 1 @sReferRID=RowID from eSMSDtl where wSeqNo like '%'+@pSeqNo 
	--else if isnull(@pTel,'')<>''	
	--	Select Top 1 @sReferRID=wRefRowID from eSMSDtl where (replace(wTel,'-','') like '%'+@pTel+'%') and (wSeqNo like '%'+@pSeqNo)

	--set @sReferRID =isnull(@sReferRID, 0)
		--goto ResultHandle
		
	-------------------------------------------------------
	if @pIsSpecialType='Y'
	begin
		;With cteAllSMS AS
		(
			Select RowID, wCompNo, wCageCodeIn, wDate , wCurDateTime, wShift, wSendGrp, wMessage, wSendDateTime, wType,
			wLineGrp, wStatus, wUpdBy, wUpdDt, wRelatedAgentCodeIn, wRoomId, wIsSentUpLvl, wBatchNo, wAgentLevel, wReferRid,
			wActionDt, wSendType,wSource='RollsMary'
			from eSMS WITH (nolock)
			UNION ALL
			Select RowID, wCompNo, wCageCodeIn, wDate , wCurDateTime, wShift, wSendGrp, wMessage, wSendDateTime, wType,
			wLineGrp, wStatus, wUpdBy, wUpdDt, wRelatedAgentCodeIn, wRoomId, wIsSentUpLvl, wBatchNo, wAgentLevel, wReferRid,
			wActionDt, wSendType,wSource='RollsMary'
			from arch.vwSMS WITH (nolock)
			UNION ALL
			Select RowID, CompNo as wCompNo, CageCodeIn as wCageCodeIn, [Date] as wDate, CurDateTime as wCurDateTime, [Shift] as wShift, SendGrp as wSendGrp, [Message] as wMessage, SendDateTime as wSendDateTime, [Type] as wType,
			LineGrp as wLineGrp, RecStatus as wStatus, UpdBy as wUpdBy, UpdDt  as wUpdDt, RelatedAgentCodeIn as wRelatedAgentCodeIn, RoomId as wRoomId, IsSentUpLvl as wIsSentUpLvl, BatchNo as wBatchNo, AgentLevel as wAgentLevel, ReferRid as wReferRid,
			ActionDt as wActionDt, SendType as wSendType,wSource='SUNERP'
			from SUNERP.dbo.SMS WITH (nolock)			 
		)
		Insert Into #sAllSMS
			Select *			
				From cteAllSMS s WITH (NOLOCK)
				Where
					(@pRowID=-1 or s.RowID =@pRowID )
					--and (@sReferRID=0 or s.RowID =@sReferRID )
					and (s.wCurDateTime between @pFromDateTime and @pToDateTime)
					and (@pCompNo=0 or s.wCompNo=@pCompNo)
					and (@pCageCodeIn='' or s.wCageCodeIn =@pCageCodeIn)
					and (@pAgentCodeIn='' or s.wSendGrp like '%'+@pAgentCodeIn +'%')
					and (@pType ='' or s.wType=@pType)
					and (@pSMSType='' or (s.wType like @pSMSType OR (@pSMSType LIKE '%Telb%' AND s.wType = 'SMS_CUSTSTORE') or (@pSMSType LIKE '%Telb%' AND s.wType like 'SMS_EASYBET%') or (@pSMSType LIKE '%CRM%' AND s.wType like 'SMS_CRM_%') or (@pSMSType LIKE '%CRM%' AND s.wType like 'SMS_STORE_CRM_%') ))
					and (@pSource='' or s.wSource=@pSource)
	end
	else if @pIsSpecialType='N'
	begin
		;With cteAllSMS AS
		(
			Select RowID, wCompNo, wCageCodeIn, wDate , wCurDateTime, wShift, wSendGrp, wMessage, wSendDateTime, wType,
			wLineGrp, wStatus, wUpdBy, wUpdDt, wRelatedAgentCodeIn, wRoomId, wIsSentUpLvl, wBatchNo, wAgentLevel, wReferRid,
			wActionDt, wSendType,wSource='RollsMary'
			from eSMS WITH (nolock)
			UNION ALL
			Select RowID, wCompNo, wCageCodeIn, wDate , wCurDateTime, wShift, wSendGrp, wMessage, wSendDateTime, wType,
			wLineGrp, wStatus, wUpdBy, wUpdDt, wRelatedAgentCodeIn, wRoomId, wIsSentUpLvl, wBatchNo, wAgentLevel, wReferRid,
			wActionDt, wSendType,wSource='RollsMary' 
			from arch.vwSMS WITH (nolock)
			UNION ALL
			Select RowID, CompNo as wCompNo, CageCodeIn as wCageCodeIn, [Date] as wDate, CurDateTime as wCurDateTime, [Shift] as wShift, SendGrp as wSendGrp, [Message] as wMessage, SendDateTime as wSendDateTime, [Type] as wType,
			LineGrp as wLineGrp, RecStatus as wStatus, UpdBy as wUpdBy, UpdDt  as wUpdDt, RelatedAgentCodeIn as wRelatedAgentCodeIn, RoomId as wRoomId, IsSentUpLvl as wIsSentUpLvl, BatchNo as wBatchNo, AgentLevel as wAgentLevel, ReferRid as wReferRid,
			ActionDt as wActionDt, SendType as wSendType,wSource='SUNERP'
			from SUNERP.dbo.SMS WITH (nolock)	
		)
		Insert Into #sAllSMS
			Select *			
					From cteAllSMS s WITH (NOLOCK)		
					Where
						(@pRowID=-1 or s.RowID =@pRowID )
						--and (@sReferRID=0 or s.RowID =@sReferRID )
						and (s.wCurDateTime between @pFromDateTime and @pToDateTime)
						and (@pCompNo=0 or s.wCompNo=@pCompNo)
						and (@pCageCodeIn='' or s.wCageCodeIn =@pCageCodeIn)
						and (@pAgentCodeIn='' or s.wSendGrp like '%'+@pAgentCodeIn +'%')
						and (@pType ='' or s.wType=@pType)
						and s.wType not like 'SMS_OPERATE_%'
						and s.wType not like 'SMS_FOREIGN_%'
						and s.wType not like 'SMS_BPLAY_%'
						and s.wType not like '%SMS_TELB_%'
						AND s.wType NOT LIKE '%SMS_EASYBET%'
						AND s.wType NOT LIKE '%SMS_CUSTSTORE%'
						AND s.wType NOT LIKE 'SMS_CRM_%'
						and (@pSource='' or s.wSource=@pSource)	
	END

	-- This part very slow because filter using %xxxx%, no index can use, suggest use xxx%xx% if available....
	;With cteAllSMSDtl AS
	(
		Select wRefRowID, wSeqNo, wStatus, wSendSMS, wTel,wSource='RollsMary' from eSMSDtl dtl WITH (nolock) WHERE dtl.wSendDateTime > @pFromDateTime
		UNION ALL
		Select wRefRowID, wSeqNo, wStatus, wSendSMS, wTel,wSource='RollsMary' from arch.vwSMSDtl vdtl WITH (nolock) WHERE vdtl.wSendDateTime > @pFromDateTime
		UNION ALL
		Select RefRowID as wRefRowID, SeqNo as wSeqNo, RecStatus as wStatus, SendSMS as wSendSMS, Tel as wTel,wSource='SUNERP' from SUNERP.dbo.SMSDtl dtl WITH (nolock) WHERE dtl.SendDateTime > @pFromDateTime	
	)
	SELECT caSMSDtl.* INTO #sAllSMSDtl 
	FROM cteAllSMSDtl as caSMSDtl WITH (nolock)
	INNER JOIN #sAllSMS s WITH (nolock) ON s.RowID = caSMSDtl.wRefRowID
	AND s.wSource = caSMSDtl.wSource
	WHERE (replace(caSMSDtl.wTel,'-','') like '%'+@pTel+'%') OR isnull(@pTel,'') = ''
	

	SELECT * FROM #sAllSMS
	SELECT * FROM #sAllSMSDtl
	INSERT INTO #sTmpSMS
	SELECT s.RowID,s.wSource FROM #sAllSMS s INNER JOIN #sAllSMSDtl dtl WITH (NOLOCK) ON s.RowID = dtl.wRefRowID AND s.wSource = dtl.wSource

	SELECT * FROM #sTmpSMS 
	--RETURN

	-------------------------------------------------------
	Insert into #sTmpSMSStatus
		Select wRefRowID, wTranID = '', wSeqNo, [O] as wWaitSendCnt,[T] AS wSysErrorCnt, [F] as wFailCnt, [C1] as wSuccessCnt,[A1] AS wPushedCnt, [R] AS wRequestNotSendCnt, [N] AS wNotSendCnt
			From (Select sd.wRefRowID, wTranID = '', sd.wSeqNo, (CASE WHEN sd.wStatus = 'O' AND sd.wSendSMS = 'N' THEN 'N' ELSE sd.wStatus END) AS wStatus From #sAllSMSDtl sd WITH (NOLOCK)
					Where sd.wRefRowID In (Select RowID From #sTmpSMS)
			) as p			
			PIVOT (COUNT(p.wStatus) FOR p.wStatus IN ([O],[T],[F],[C1],[A1],[R],[N])) as pvt

	-------------------------------------------------------	
	/*
	--insert into #tmpSMS (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wSendGrp, wMessage, wSendDateTime, 
 --                           wType, wLineGrp, wStatus, wUpdBy, wUpdDt, wRelatedAgentCodeIn, wIsSentUpLvl, wAgentLevel, wBatchNo, 
 --                           wRoomId, wReferRid, wActionDt, wSuccessCnt, wFailCnt, wNotSendCnt, wTranID, wSeqNo, wUpdByCName, 
 --                           wAgentLineGrp, wAgentViewGrp, wSMSLang)
	*/

	--SELECT * FROM #sTmpSMSStatus 
	--RETURN

	INSERT INTO #sRtnList
	SELECT  s.RowID, 
			s.wCompNo, s.wCageCodeIn, s.wDate, s.wCurDateTime, s.wShift, 
			s.wSendGrp, 
			(CASE WHEN @sIsUAT='N' And s.wType in ('SMS_TELB_NEWCUSTOMER','SMS_TELB_RESETPW','SMS_TELB_AGENT_WEBPW','SMS_TELB_OTBUYCHIP')
				THEN '' ELSE s.wMessage END) AS wMessage,					
			s.wSendDateTime, 
			s.wType, 
			s.wLineGrp, 
			s.wStatus, 
			s.wUpdBy, s.wUpdDt, s.wRelatedAgentCodeIn, s.wIsSentUpLvl, s.wAgentLevel, s.wBatchNo, s.wRoomId, s.wReferRid,
			s.wActionDt, 
			sd.wWaitSendCnt, sd.wSysErrorCnt, sd.wFailCnt, sd.wSuccessCnt,sd.wPushedCnt,sd.wRequestNotSendCnt,sd.wNotSendCnt, sd.wTranID, sd.wSeqNo,
			u.wCName AS wUpdByCName,
			a.wLineGrp AS wAgentLineGrp, a.wViewGrp AS wAgentViewGrp, a.wWrittenLang AS wSMSLang, ISNULL(s.wSendType,'') AS wSendType,
			s.wSource AS wSource
	FROM #sTmpSMS ts			
		Left Join
			#sAllSMS s on s.RowID=ts.RowID AND s.wSource=ts.wSource		 
		LEFT JOIN
			mAgent a WITH (NOLOCK) ON LEFT(s.wSendGrp, 10) = a.wAgentCodeIn
		LEFT JOIN
   			mUsr u ON s.wUpdBy = u.RowID
		Left join 
			#sTmpSMSStatus as sd on sd.wRefRowID = s.RowID
	WHERE (@pLineGrp= '' OR( s.wLineGrp =@pLineGrp or a.wLineGrp=@pLineGrp or a.wViewGrp =@pLineGrp) ) AND	
			(ISNULL(@pStatus,'') = '' OR 
			(@pStatus = 'O' AND sd.wWaitSendCnt > 0) OR
			(@pStatus = 'C1' AND sd.wSuccessCnt > 0)  OR 
			(@pStatus = 'F' AND sd.wFailCnt > 0) OR 
			(@pStatus = 'R' AND sd.wRequestNotSendCnt > 0) OR
			(@pStatus = 'N' AND sd.wNotSendCnt > 0) OR
			(@pStatus IN ('T','A1'))) AND
			(ISNULL(@pMessage,'')='' OR wMessage Like '%' + @pMessage + '%');
				--and (@pRowID=-1 or s.RowID =@pRowID )
				--and (@pLineGrp ='' or s.wLineGrp =@pLineGrp )
				--and (@pAgentLineGrp='' or a.wLineGrp=@pAgentLineGrp)
				--and (@pAgentViewGrp='' or a.wViewGrp=@pAgentViewGrp)				
				--and ((@pIsSpecialType='N' and (t.wKey is null))
				--	    or (@pIsSpecialType='Y' and (t.wKey is not null)) )
				--and (@sReferRID=0 or s.RowID =@sReferRID )
				--and (s.wCurDateTime between @pFromDateTime and @pToDateTime)

	-- Not Show Password
		--update e set e.wMessage =''
		--from #tmpSMS e
		--where wType in ('SMS_TELB_NEWCUSTOMER','SMS_TELB_RESETPW','SMS_TELB_AGENT_WEBPW')
	--SELECT * FROM #sRtnList
	--RETURN

	
	WITH cteData
	AS(
		SELECT distinct RowID,wCurDateTime,wType,wMessage,wStatus,wSendType,wSource
		FROM #sRtnList
	),cteCnt
	AS(
		SELECT COUNT(RowID) AS wCnt
		FROM cteData
	)
	SELECT * FROM
	cteData,cteCnt
	ORDER BY wCurDateTime DESC	
	OFFSET (@pPageNum - 1) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY
	

	-- Return 

ResultHandle:	
--	Select 
--			RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wSendGrp, wMessage, wSendDateTime, 
--                            wType, wLineGrp, wStatus, wUpdBy, wUpdDt, wRelatedAgentCodeIn, wIsSentUpLvl, wAgentLevel, wBatchNo, 
--                            wRoomId, wReferRid, wActionDt, wSuccessCnt, wFailCnt, wNotSendCnt, wTranID, wSeqNo, wUpdByCName, 
--                            wAgentLineGrp, wAgentViewGrp, wSMSLang
--	from #tmpSMS


IF OBJECT_ID('tempdb..#tmpSMS') IS NOT NULL
		DROP TABLE #tmpSMS
IF OBJECT_ID('tempdb..#sTmpSMSStatus') IS NOT NULL
		DROP TABLE #sTmpSMSStatus
IF OBJECT_ID('tempdb..#sRtnList') IS NOT NULL
		DROP TABLE #sRtnList
IF OBJECT_ID('tempdb..#sAllSMS') IS NOT NULL
		DROP TABLE #sAllSMS
IF OBJECT_ID('tempdb..#sAllSMSDtl') IS NOT NULL
		DROP TABLE #sAllSMSDtl
END

GO
