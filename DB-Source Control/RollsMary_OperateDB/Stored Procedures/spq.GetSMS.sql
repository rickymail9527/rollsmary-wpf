SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetSMS] 
(
	/*
		版面:	SMS查詢
		Remark:  用於初始化數據		@LoadData  function

		exec [spq].[GetSMS]  -1, '',0,'','', '', '','', '', '','17/07/2016', '21/07/2016', 'Y','SMS_OPERATE_%',1,15
		exec dbo.spqGetSMS -1, '',0,'','', '', '','', '', '',null, null, 'Y','%SMS_TELB_%'
		exec dbo.spqGetSMS -1, '',0,'','', '', '','', '', '','06/01/2015', '06/10/2015', 'Y'
		exec [spq].[GetSMS] -1, '',0,'','', '', '','', '', '','20170601', '20170801', 'Y','SMS_OPERATE_%','','',1,900


		select * from eSMS


	*/
	@pRowID			 AS BIGINT=-1,
	@pSeqNo			 AS VARCHAR(30)='',
	@pCompNo		 AS INT=0,
	@pCageCodeIn	 AS VARCHAR(14)='',
	@pAgentCodeIn	 AS VARCHAR(14)='',
	@pType			 AS VARCHAR(30)='',
	@pTel			 AS VARCHAR(50)='',
	@pLineGrp		 AS NVARCHAR(10)='',
	@pAgentLineGrp	 AS NVARCHAR(10)='',
	@pAgentViewGrp   AS NVARCHAR(10)='',
	@pFromDateTime	 AS DATETIME2(7)=NULL,
	@pToDateTime	 AS DATETIME2(7)=NULL,
	@pIsSpecialType  AS VARCHAR(1)='N',
	@pSMSType		 AS VARCHAR(30)='',
	@pMessage		 AS NVARCHAR(4000)=N'',
	@pStatus         AS VARCHAR(6)='',
	@pRefNo			 AS VARCHAR(14)='',
	@pPageNum	     AS INT = 1,
	@pPageSize		 AS INT = 15		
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
	--*/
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
	--*/
    /*
	-- for wcf
		select
			cast(1 as bigint) as RowID, 
			cast('2015-06-01' as datetime2(7)) as wCurDateTime,
			cast(null as varchar(30)) as wType,
			cast('' as nvarchar(4000)) as wMessage,
			cast(null as varchar(2)) as wStatus,
			cast(null as varchar(10)) as wSendType,
			cast(0 as int) as wCnt
	RETURN
	--*/  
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
		wSendType VARCHAR(10)	
	)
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
		   wWaitSendCnt int,
		   wSysErrorCnt int,
		   wFailCnt int,
		   wSuccessCnt int,
		   wPushedCnt int,
		   wRequestNotSendCnt int,
		   wNotSendCnt int
		   UNIQUE Clustered (wRefRowID, wTranID, wSeqNo)
		 )

	Create Table #sRefNo(
		wReferRid bigint
	)
	-------------------------------------------------------
	declare @sReferRID BIGINT,@pType_Op  VARCHAR(30);
	DECLARE @sIsUAT varchar(1)='Y'
	
	IF(ISNULL(@pType,'')<>'')
		BEGIN
			SET @pType_Op=REPLACE(@pType,'_RM','')
		END
        
	if isnull(@pTel,'')='' and isnull(@pSeqNo,'')<>''
		Select Top 1 @sReferRID=RowID from eSMSDtl where wSeqNo like '%'+@pSeqNo 
	ELSE IF ISNULL(@pTel,'')<>''	
		SELECT TOP 1 @sReferRID=wRefRowID FROM eSMSDtl WHERE (REPLACE(wTel,'-','') LIKE '%'+@pTel+'%') AND (wSeqNo LIKE '%'+@pSeqNo)


	set @sReferRID =isnull(@sReferRID, 0)
		--goto ResultHandle

	-------------------------------------------------------
	if @pIsSpecialType='Y'
	begin
		if @pSMSType ='SMS_OPERATE_%'
		begin
			INSERT INTO #sRefNo (wReferRid) 
			SELECT otd.RowID FROM dbo.eOperateTran ot
			INNER JOIN dbo.eOperateTranDtl otd
			ON otd.wOperateTranRID = ot.RowID
			WHERE (ot.wRefNo = @pRefNo OR ISNULL(@pRefNo,'') = '')

			Insert into #sTmpSMS
			Select RowID			
				From eSMS s WITH (NOLOCK)
				Inner Join #sRefNo r
				ON r.wReferRid = s.wReferRid
				Where
					(@pRowID=-1 or s.RowID =@pRowID )
					and (@sReferRID=0 or s.RowID =@sReferRID )
					and (s.wCurDateTime between @pFromDateTime and @pToDateTime)
					and (@pCompNo=0 or s.wCompNo=@pCompNo)
					and (@pCageCodeIn='' or s.wCageCodeIn =@pCageCodeIn)
					and (@pAgentCodeIn='' or s.wSendGrp like '%'+@pAgentCodeIn +'%')
					and (@pType ='' or s.wType=@pType OR s.wType=@pType_Op)
					and (@pSMSType='' or (s.wType like @pSMSType OR (@pSMSType LIKE '%Telb%' AND s.wType = 'SMS_CUSTSTORE')))
		end
		else begin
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
					and (@pType ='' or s.wType=@pType OR s.wType=@pType_Op)
					and (@pSMSType='' or (s.wType like @pSMSType OR (@pSMSType LIKE '%Telb%' AND s.wType = 'SMS_CUSTSTORE')))
		end
	end
	ELSE IF @pIsSpecialType='N'
	BEGIN		
		INSERT INTO #sTmpSMS
			SELECT RowID			
				FROM eSMS s WITH (NOLOCK)				
				WHERE
					(@pRowID=-1 OR s.RowID =@pRowID )
					AND (@sReferRID=0 OR s.RowID =@sReferRID )
					AND (s.wCurDateTime BETWEEN @pFromDateTime AND @pToDateTime)
					AND (@pCompNo=0 OR s.wCompNo=@pCompNo)
					AND (@pCageCodeIn='' OR s.wCageCodeIn =@pCageCodeIn)
					AND (@pAgentCodeIn='' OR s.wSendGrp LIKE '%'+@pAgentCodeIn +'%')
					AND (@pType ='' OR s.wType=@pType)
					AND s.wType NOT LIKE 'SMS_OPERATE_%'
					AND s.wType NOT LIKE 'SMS_FOREIGN_%'
					AND s.wType NOT LIKE 'SMS_BPLAY_%'
					AND s.wType NOT LIKE '%SMS_TELB_%'
					AND s.wType NOT LIKE '%SMS_CUSTSTORE%'
	END
	--SELECT * FROM #sTmpSMS 
	--RETURN

	-------------------------------------------------------
	Insert into #sTmpSMSStatus
		Select wRefRowID, wTranID = '', wSeqNo, [O] as wWaitSendCnt,[T] AS wSysErrorCnt, [F] as wFailCnt, [C1] as wSuccessCnt,[A1] AS wPushedCnt, [R] AS wRequestNotSendCnt, [N] AS wNotSendCnt
			From (Select sd.wRefRowID, wTranID = '', sd.wSeqNo, (CASE WHEN sd.wStatus = 'O' AND sd.wSendSMS = 'N' THEN 'N' ELSE sd.wStatus END) AS wStatus From eSMSDtl sd WITH (NOLOCK)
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
			'' AS wUpdByCName,
			'' AS wAgentLineGrp, '' AS wAgentViewGrp, '' AS wSMSLang, ISNULL(s.wSendType,'') AS wSendType
	FROM #sTmpSMS ts			
		Left Join
			eSMS s on s.RowID=ts.RowID		 
		--LEFT JOIN
		--	mAgent a WITH (NOLOCK) ON LEFT(s.wSendGrp, 10) = a.wAgentCodeIn
		--LEFT JOIN
  -- 			mUsr u ON s.wUpdBy = u.RowID
		Left join 
			#sTmpSMSStatus as sd on sd.wRefRowID = s.RowID
--	WHERE (@pLineGrp= '' OR( s.wLineGrp =@pLineGrp or a.wLineGrp=@pLineGrp or a.wViewGrp =@pLineGrp) ) AND	
	WHERE (@pLineGrp= '' OR( s.wLineGrp =@pLineGrp ) ) AND	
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
		SELECT DISTINCT RowID,wCurDateTime,wType,wMessage,wStatus,wSendType,wSendGrp,wUpdBy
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
IF OBJECT_ID('tempdb..#sRefNo') IS NOT NULL
		DROP TABLE #sRefNo		
END









GO
