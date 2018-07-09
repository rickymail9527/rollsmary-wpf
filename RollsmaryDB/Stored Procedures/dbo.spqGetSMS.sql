SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetSMS] 

(
	/*
		exec dbo.spqGetSMS -1, '',0,'','', '', '','', '', '','05/01/2015', '06/10/2015', 'N',''
		exec dbo.spqGetSMS -1, '',0,'','', '', '','', '', '',null, null, 'Y','%SMS_TELB_%'
		exec dbo.spqGetSMS -1, '',0,'','', '', '','', '', '','06/01/2015', '06/10/2015', 'Y'
		exec dbo.spqGetSMS -1, '',0,'','', '', '','', '', '','04/01/2015', '06/10/2015', 'Y','%SMS_TELB_%'

	*/
	@pRowID			 as bigint=-1,
	@pSeqNo			 as varchar(30)='',
	@pCompNo		 as int=0,
	@pCageCodeIn	 as varchar(14)='',
	@pAgentCodeIn	 as varchar(14)='',
	@pType			 as varchar(30)='',
	@pTel			 as varchar(50)='',
	@pLineGrp		 as nvarchar(10)='',
	@pAgentLineGrp	 as nvarchar(10)='',
	@pAgentViewGrp   as nvarchar(10)='',
	@pFromDateTime	 as datetime2(7)=null,
	@pToDateTime	 as datetime2(7)=null,
	@pIsSpecialType  as varchar(1)='N',
	@pSMSType		 as varchar(30)=''		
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
           wSMSLang		varchar(50)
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
            cast(null as varchar(30)) as wType, 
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
			cast(null as varchar(50)) as wSMSLang	
	return 
	*/

	-------------------------------------------------------
	create table #sTmpSMS
        (
		   RowID bigint,
		)
	create table #sTmpSMSStatus
        (
		   wRefRowID bigint,
		   wTranID varchar(1),
		   wSeqNo varchar(30),
		   wSuccessCnt int,
		   wFailCnt int,
		   wNotSendCnt int
		   UNIQUE Clustered (wRefRowID, wTranID, wSeqNo)
		 )
	-------------------------------------------------------
	declare @sReferRID bigint;
	DECLARE @sIsUAT varchar(1)='Y'

	if isnull(@pTel,'')='' and isnull(@pSeqNo,'')<>''
		Select Top 1 @sReferRID=RowID from eSMSDtl where wSeqNo like '%'+@pSeqNo 
	else if isnull(@pTel,'')<>''	
		Select Top 1 @sReferRID=wRefRowID from eSMSDtl where (replace(wTel,'-','') like '%'+@pTel+'%') and (wSeqNo like '%'+@pSeqNo)


	set @sReferRID =isnull(@sReferRID, 0)
		--goto ResultHandle

	-------------------------------------------------------
	if @pIsSpecialType='Y'
	begin		
		Insert into #sTmpSMS
			Select RowID			
				From eSMS s WITH (NOLOCK)
				Where
					(@pRowID=-1 or s.RowID =@pRowID )
					and (@sReferRID=0 or s.RowID =@sReferRID )
					and (s.wCurDateTime between @pFromDateTime and @pToDateTime)
					and (@pCompNo=0 or s.wCompNo=@pCompNo)
					and (@pCageCodeIn='' or s.wCageCodeIn =@pCageCodeIn)
					and (@pAgentCodeIn='' or s.wSendGrp like '%'+@pAgentCodeIn +'%')
					and (@pType ='' or s.wType=@pType)
					and (@pSMSType='' or s.wType like @pSMSType)
	end
	else if @pIsSpecialType='N'
	begin		
		Insert into #sTmpSMS
			Select RowID			
				From eSMS s WITH (NOLOCK)				
				Where
					(@pRowID=-1 or s.RowID =@pRowID )
					and (@sReferRID=0 or s.RowID =@sReferRID )
					and (s.wCurDateTime between @pFromDateTime and @pToDateTime)
					and (@pCompNo=0 or s.wCompNo=@pCompNo)
					and (@pCageCodeIn='' or s.wCageCodeIn =@pCageCodeIn)
					and (@pAgentCodeIn='' or s.wSendGrp like '%'+@pAgentCodeIn +'%')
					and (@pType ='' or s.wType=@pType)
					and s.wType not like 'SMS_OPERATE_%'
					and s.wType not like 'SMS_FOREIGN_%'
					and s.wType not like 'SMS_BPLAY_%'
					and s.wType not like '%SMS_TELB_%'
	end
	-------------------------------------------------------
	Insert into #sTmpSMSStatus
		Select wRefRowID, wTranID = '', wSeqNo, [C1] as wSuccessCnt, [F] as wFailCnt, [O] as wNotSendCnt
			From (Select sd.wRefRowID, wTranID = '', sd.wSeqNo, sd.wStatus From eSMSDtl sd WITH (NOLOCK)
					Where sd.wRefRowID In (Select RowID From #sTmpSMS)
			) as p			
			PIVOT (COUNT(p.wStatus) FOR p.wStatus IN ([C1], [F], [O])) as pvt

	-------------------------------------------------------	
	/*
	--insert into #tmpSMS (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wSendGrp, wMessage, wSendDateTime, 
 --                           wType, wLineGrp, wStatus, wUpdBy, wUpdDt, wRelatedAgentCodeIn, wIsSentUpLvl, wAgentLevel, wBatchNo, 
 --                           wRoomId, wReferRid, wActionDt, wSuccessCnt, wFailCnt, wNotSendCnt, wTranID, wSeqNo, wUpdByCName, 
 --                           wAgentLineGrp, wAgentViewGrp, wSMSLang)
	*/
	SELECT  s.RowID, 
			s.wCompNo, s.wCageCodeIn, s.wDate, s.wCurDateTime, s.wShift, s.wSendGrp, 
			(CASE WHEN @sIsUAT='N' And s.wType in ('SMS_TELB_NEWCUSTOMER','SMS_TELB_RESETPW','SMS_TELB_AGENT_WEBPW','SMS_TELB_OTBUYCHIP')
				THEN '' ELSE s.wMessage END) AS wMessage,					
			s.wSendDateTime, s.wType, s.wLineGrp, s.wStatus, 
			s.wUpdBy, s.wUpdDt, s.wRelatedAgentCodeIn, s.wIsSentUpLvl, s.wAgentLevel, s.wBatchNo, s.wRoomId, s.wReferRid,
			s.wActionDt, 
			sd.wSuccessCnt, sd.wFailCnt, sd.wNotSendCnt, sd.wTranID, sd.wSeqNo,
			u.wCName AS wUpdByCName,
			a.wLineGrp AS wAgentLineGrp, a.wViewGrp AS wAgentViewGrp, a.wWrittenLang AS wSMSLang
		FROM #sTmpSMS ts			
			Left Join
				eSMS s on s.RowID=ts.RowID		 
			LEFT JOIN
				mAgent a WITH (NOLOCK) ON LEFT(s.wSendGrp, 10) = a.wAgentCodeIn
			LEFT JOIN
   				mUsr u ON s.wUpdBy = u.RowID
			Left join 
				#sTmpSMSStatus as sd on sd.wRefRowID = s.RowID
		--WHERE (s.wLineGrp ='' or s.wLineGrp =@pLineGrp or a.wLineGrp=@pLineGrp or a.wViewGrp =@pLineGrp )				
		WHERE (@pLineGrp= '' OR( s.wLineGrp =@pLineGrp or a.wLineGrp=@pLineGrp or a.wViewGrp =@pLineGrp) )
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

END


GO
