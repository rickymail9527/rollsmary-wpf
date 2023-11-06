SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GenOperateDailySMS]
(
	/*
		版面:	營運每日信息表
		Remark: 生成提示短訊 		@OnGenSMSData  function
		exec [spa].[GenOperateDailySMS] '<DataSet></DataSet>','', 'DAILY', '2013/02/06', 'Y', 'mac01', 1000000000
		exec spaGenOperateDailySMS '1000010180', 'DAILY', '2013/02/06', 'Y', 'mac01', 1000000000
		exec spaGenOperateDailySMS '1000034042', 'DAILY', '2013/02/06', 'Y', 'mac01', 1000000124
	*/
	@pXML XML,
	@pAgentCodeIn	    as			varchar(14) = null,	
	@pSMSType			as			nvarchar(20)=null,
	@pDate				AS			DATETIME = NULL,	
	@pGenSMS varchar(1) = 'N',
	@pLocationGrp nvarchar(15),
	@pUpdBy bigint
)
AS
BEGIN
	SET NOCOUNT ON	
		
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;    	
	Create table #sOperateTranList
    (
		wSMSType nvarchar(20)  ,
		wRecType nvarchar(5)  ,
		-- Share Info
		wAgentCodeIn nvarchar(18)  ,
		wAgentCode nvarchar(20)   default '',
		wAgentName nvarchar(30)   default '',
		wOperateTelSMS nvarchar(200)   default '',
		wCurNoOfTran int,
		wCurNoOfSettleCur int,
		wCurNoOfSettleBF int,
		wTotalNoOfSettle int,
		wNoOfCustWin int,
		wNoOfCustLoss int,
		wCurNoOfOutstand int,
		wTotalNoOfOutstand int,
		txtMainCompWinLoss nvarchar(2000),
		wCurRolling numeric(18,4),
		wTotalRolling numeric(18,4),
		txtOtherCompWinLoss_HaveShare nvarchar(2000),
		wUpdateBy bigint,
		wUpdateByName nvarchar(30),
		txtDailyOperateSMSRemark nvarchar(50),
		-- Sorting
		wSort1 nvarchar(20)  ,
		wSort2 nvarchar(20)  ,
		wSort3 nvarchar(20)  ,
		wDnSort1 nvarchar(20)  ,
		wDnSort2 nvarchar(20)  ,
		wDnSort3 nvarchar(20)  				
    );
	Create table #sOperateSMS
    (			
		wAgentCodeIn nvarchar(18)  ,
		wAgentCode nvarchar(20)   default '',
		wMessage nvarchar(4000),
		wNeedNotSend varchar(1)  -- Need not Send
    );

	Create table #sSettle
	(
		wCurNoOfSettleCur int,
		wCurNoOfSettleBF int,
		wTotalNoOfSettle int,
		wNoOfCustWin int,
		wNoOfCustLoss int,
		wCurNoOfOutstand int,
		wTotalNoOfOutstand int
	);

	Create table #sTran
	(
		wCurNoOfTran int,
		wCurRolling int,
		wTotalRolling int
	)
	CREATE TABLE #sKeyList
	(
		wTableName   NVARCHAR(30),
	    wKey	NVARCHAR(100),
	    wValue  NVARCHAR(3000),
		wValue1 NVARCHAR(100),
		wValueAgentCode NVARCHAR(100),	
		wValueSort1 NVARCHAR(100),	
		wValueSort2 NVARCHAR(100),	
		wValueSort3 NVARCHAR(100)
	);
	
    -------------------------------------------------------------------------------
	DECLARE @sDocHandle	INT
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	
	INSERT INTO #sKeyList(wTableName,wKey,wValue, wValue1,wValueAgentCode,wValueSort1,wValueSort2,wValueSort3)
	SELECT
	    wTableName,wKey,wValue, wValue1,wValueAgentCode,wValueSort1,wValueSort2,wValueSort3
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wTableName   NVARCHAR(30),
	    wKey	NVARCHAR(100),
	    wValue  NVARCHAR(3000),
		wValue1 NVARCHAR(100),
		wValueAgentCode NVARCHAR(100),	
		wValueSort1 NVARCHAR(100),	
		wValueSort2 NVARCHAR(100),	
		wValueSort3 NVARCHAR(100)
	);

    Declare @sDefaultMainCompNo int, @sCutOffDate Datetime, @sBase int
	Declare @sCurDateTime datetime
	Declare @sAgentCode nvarchar(20)
	SET @sCurDateTime = getdate();
	SELECT @sDefaultMainCompNo=wValue  FROM #sKeyList WHERE wTableName='mCage' --dbo.fnGetMainCompNo(null, @pLocationGrp);
	SET @sBase = 10000;
	SET @sCutOffDate = @pDate;
	-------------------------------------------------------------------------------
	--Collect Data

		Insert into #sSettle
			(wCurNoOfSettleCur, wCurNoOfSettleBF, wTotalNoOfSettle,
			 wNoOfCustWin, wNoOfCustLoss, wCurNoOfOutstand, wTotalNoOfOutstand)
		Select 
			SUM(CASE WHEN @pDate = t.wEndDate AND t.wStatus IN ('2','3','4') THEN 1 ELSE 0 END) as wCurNoOfSettleCur,
			SUM(CASE WHEN @pDate > t.wEndDate AND t.wStatus IN ('2','3','4') THEN 1 ELSE 0 END) as wCurNoOfSettleBF,
			SUM(CASE WHEN @pDate >= t.wEndDate AND t.wStatus IN ('2','3','4') THEN 1 ELSE 0 END) as wTotalNoOfSettle,
			SUM(CASE WHEN ts.wRealWinLossHKD >= 0 AND t.wStatus IN ('2','3','4') THEN 1 ELSE 0 END) as wNoOfCustWin, 
			SUM(CASE WHEN ts.wRealWinLossHKD < 0  AND t.wStatus IN ('2','3','4') THEN 1 ELSE 0 END) as wNoOfCustLoss, 
			SUM(CASE WHEN t.wStatus IN ('2','3') AND @pDate = DATEADD(dd, DATEDIFF(dd, 0, ts.wDate), 0) THEN 1 ELSE 0 END) as wCurNoOfOutstand, 
			SUM(CASE WHEN t.wStatus IN ('2','3') THEN 1 ELSE 0 END) as wTotalNoOfOutstand
		From
			eOperateTranSettle ts
			INNER JOIN eOperateTran t ON ts.wOperateTranRID = t.RowID
		Where
			@pDate >= DATEADD(dd, DATEDIFF(dd, 0, t.wDate), 0)
			AND ts.wType NOT LIKE 'TEMP_%' --去掉臨時結算部分
		--select * from #sSettle; return;

		Insert into #sTran
			(wCurNoOfTran, wCurRolling, wTotalRolling)
		Select 
			SUM(CASE WHEN @pDate = DATEADD(dd, DATEDIFF(dd, 0, td.wDate), 0) THEN 1 ELSE 0 END) as wCurNoOfTran, 
			SUM(CASE WHEN @pDate = DATEADD(dd, DATEDIFF(dd, 0, td.wDate), 0) THEN td.wRolling ELSE 0 END) as wCurRolling, 
			SUM(td.wRolling) as wTotalRolling
		From
			eOperateTran t
			INNER JOIN eOperateTranDtl td on t.RowID = td.wOperateTranRID
		Where
			@pDate >= DATEADD(dd, DATEDIFF(dd, 0, t.wDate), 0)
		--select * from #sTran; return;

		Insert into #sOperateTranList
			(wSMSType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, 
			wOperateTelSMS,
			 wUpdateBy, wUpdateByName,
			 wSort1, wSort2, wSort3, wDnSort1, wDnSort2, wDnSort3,
			 txtMainCompWinLoss, txtOtherCompWinLoss_HaveShare, txtDailyOperateSMSRemark)
		Select 
			'DAILY', 'COMP', ag.wValue1, ag.wValueAgentCode as wAgentCode, ag.wValue as wAgentName, 
			compd.wTelSMS as wOperateTelSMS,
			t.wUpdBy as wUpdateBy, upby.wValue as wUpdateByName,
			ag.wValueSort1, ag.wValueSort2, ag.wValueSort3, ag.wValueSort1, ag.wValueSort2, ag.wValueSort3,
			'', '', ''
		From
			eOperateTran t		
			inner join mOperateCompDtl compd on compd.wAgentCodeIn = t.wAgentCodeIn
			inner join #sKeyList ag on t.wAgentCodeIn = ag.wValue1 AND ag.wTableName='mAgent'
			inner join #sKeyList upby on t.wUpdBy = upby.wKey AND upby.wTableName='mUsr'
			--inner join mAgent ag on t.wAgentCodeIn = ag.wAgentCodeIn
			--inner join mUsr upby on t.wUpdBy = upby.RowID
		Where
			(@pAgentCodeIn = '' or t.wAgentCodeIn = @pAgentCodeIn)
			AND @pDate >= DATEADD(dd, DATEDIFF(dd, 0, t.wDate), 0)
		Group by
			ag.wValue1, ag.wValueAgentCode, ag.wValue, compd.wTelSMS,
			t.wUpdBy, upby.wValue, ag.wValueSort1, ag.wValueSort2, ag.wValueSort3

		Update #sOperateTranList
		SET 
			wCurNoOfSettleCur = ts.wCurNoOfSettleCur,
			wCurNoOfSettleBF = ts.wCurNoOfSettleBF,
			wTotalNoOfSettle = ts.wTotalNoOfSettle,
			wNoOfCustWin = ts.wNoOfCustWin,
			wNoOfCustLoss = ts.wNoOfCustLoss,
			wCurNoOfOutstand = ts.wCurNoOfOutstand,
			wTotalNoOfOutstand = ts.wTotalNoOfOutstand
		From
			#sSettle ts

		Update #sOperateTranList
		SET 
		wCurNoOfTran = t.wCurNoOfTran,
		wCurRolling = t.wCurRolling,
		wTotalRolling = t.wTotalRolling
		From
			#sTran t		

		--select * from #sOperateTranList; return;
		-----------------------------------------------------------------------------------------------------	

	-- Generate SMS Message
	if @pGenSMS = 'Y' begin
		Declare @sTemplate_Hdr nvarchar(1000), @sTemplate_Dtl nvarchar(1000), @sSMS nvarchar(4000), @sSMS_Dtl nvarchar(4000), @sSMS_DtlTmp nvarchar(4000)
		Declare @sCompanyGrpName varchar(30), @sCompanyGrpId varchar(30)
		--Select @sCompanyGrpName = wValue from mSysTable Where wItemCode ='COMPANY_GROUP'	
		--Select @sCompanyGrpId = wValue from mSysTable Where wItemCode ='COMPANY_GROUP_ID'	
		SELECT @sCompanyGrpName = wValue  FROM #sKeyList WHERE wTableName='mSysTable' AND wKey = 'COMPANY_GROUP'
		SELECT @sCompanyGrpId = wValue  FROM #sKeyList WHERE wTableName='mSysTable' AND wKey = 'COMPANY_GROUP_ID'
		Declare @cAgentCode nvarchar(20), @cAgentCodeIn nvarchar(18), @cAgentName nvarchar(20)
		Declare @cCurNoOfTran int, @cCurNoOfSettleCur int, @cCurNoOfSettleBF int, 
		@cTotalNoOfSettle int, @cNoOfCustWin int, @cNoOfCustLoss int, @cCurNoOfOutstand int, @cTotalNoOfOutstand int, 
		@cCurRolling decimal(18,4), @cTotalRolling decimal(18,4), @cUpdateBy bigint, @cUpdateByName nvarchar(20)
			
		-----------------------------------------------------------------------------------------------------------
		/*********************************************************************************************************/

		--Set @sTemplate_Hdr = '<wOperateCompName><txtOperateDateTime>報表:'
		Set @sTemplate_Dtl = N'太股公司<txtOperateDateTime>報表:
是日交易單數:<wCurNoOfTran>單;
是日結帳單數:<wCurNoOfSettleCur>單;
是日結帳前單數:<wCurNoOfSettleBF>單;
總結帳單數:<wTotalNoOfSettle>單;
客戶贏單數:<wNoOfCustWin>單;
客戶輸單數:<wNoOfCustLoss>單;
沒結帳單數:<wCurNoOfOutstand>單;
累積未結單數:<wTotalNoOfOutstand>單;
<txtMainCompWinLoss>;
是日轉碼數:<wCurRolling>;
累積轉碼數:<wTotalRolling>;
<txtOtherCompWinLoss_HaveShare>;
經手人:<wUpdateBy>
<txtDailyOperateSMSRemark>' 
/*
太股公司12月3日報表:
是日交易單數:55單;
是日結帳單數:45單;
是日結帳前單數:16單;
總結帳單數:61單;
客戶贏單數:40單;
客戶輸單數:21單;
沒結帳單數:10單;
累積未結單數:13單;
太股日下8163,月下13148;(殺數比例-8.0%);
是日轉碼數:102056;
累積轉碼數:163963;
永勝日下341,月下2903(太股佔10%);
創興日上93,月上93(太股佔8.1%);
經手人: XXXX
(是日之上下數只計算已結帳之交易)
*/
			-- Generate
			DECLARE smscursor CURSOR FOR
				SELECT s.wAgentCode, s.wAgentCodeIn, s.wAgentName,
						 s.wCurNoOfTran, s.wCurNoOfSettleCur, s.wCurNoOfSettleBF, s.wTotalNoOfSettle,
						 s.wNoOfCustWin, s.wNoOfCustLoss, s.wCurNoOfOutstand, s.wTotalNoOfOutstand,
						 s.wCurRolling, s.wTotalRolling, s.wUpdateBy, s.wUpdateByName
				FROM #sOperateTranList s --inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
				WHERE wRecType= 'COMP'
				--ORDER by s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cAgentCode, @cAgentCodeIn, @cAgentName,
						 @cCurNoOfTran, @cCurNoOfSettleCur, @cCurNoOfSettleBF, @cTotalNoOfSettle,
						 @cNoOfCustWin, @cNoOfCustLoss, @cCurNoOfOutstand, @cTotalNoOfOutstand,
						 @cCurRolling, @cTotalRolling, @cUpdateBy, @cUpdateByName
			WHILE @@FETCH_STATUS = 0
			BEGIN
				Set @sTemplate_Dtl = REPLACE(@sTemplate_Dtl, '<txtOperateDateTime>', isnull(
																 CONVERT(CHAR(2), @pDate, 110) + N'月'+
				  											     CONVERT(CHAR(2), @pDate, 113) + N'日',''))
				Set @sTemplate_Dtl = REPLACE(@sTemplate_Dtl, '<wCurNoOfTran>', isnull(@cCurNoOfTran,''))
				Set @sTemplate_Dtl = REPLACE(@sTemplate_Dtl, '<wCurNoOfSettleCur>', isnull(@cCurNoOfSettleCur,''))
				Set @sTemplate_Dtl = REPLACE(@sTemplate_Dtl, '<wCurNoOfSettleBF>', isnull(@cCurNoOfSettleBF,''))
				Set @sTemplate_Dtl = REPLACE(@sTemplate_Dtl, '<wTotalNoOfSettle>', isnull(@cTotalNoOfSettle,''))
				Set @sTemplate_Dtl = REPLACE(@sTemplate_Dtl, '<wNoOfCustWin>', isnull(@cNoOfCustWin,''))
				Set @sTemplate_Dtl = REPLACE(@sTemplate_Dtl, '<wNoOfCustLoss>', isnull(@cNoOfCustLoss,''))
				Set @sTemplate_Dtl = REPLACE(@sTemplate_Dtl, '<wCurNoOfOutstand>', isnull(@cCurNoOfOutstand,''))
				Set @sTemplate_Dtl = REPLACE(@sTemplate_Dtl, '<wTotalNoOfOutstand>', isnull(@cTotalNoOfOutstand,''))
				Set @sTemplate_Dtl = REPLACE(@sTemplate_Dtl, '<wUpdateBy>', isnull(@cUpdateByName,''))
				Set @sTemplate_Dtl = REPLACE(@sTemplate_Dtl, '<wCurRolling>', dbo.FormatNumber(@cCurRolling, default, default))
				Set @sTemplate_Dtl = REPLACE(@sTemplate_Dtl, '<wTotalRolling>', dbo.FormatNumber(@cTotalRolling, default, default))

				Set @sSMS = @sTemplate_Dtl
				Insert into #sOperateSMS Select @cAgentCodeIn, @cAgentCode, @sSMS, ''

				FETCH NEXT FROM smscursor INTO @cAgentCode, @cAgentCodeIn, @cAgentName,
						 @cCurNoOfTran, @cCurNoOfSettleCur, @cCurNoOfSettleBF, @cTotalNoOfSettle,
						 @cNoOfCustLoss, @cNoOfCustLoss, @cCurNoOfOutstand, @cTotalNoOfOutstand,
						 @cCurRolling, @cTotalRolling, @cUpdateBy, @cUpdateByName
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;
		end
		-----------------------------------------------------------------------------
		--- Update data

		BEGIN TRY
			BEGIN TRAN	
			--- Clear Old Data
			Update w set wStatus = 'X'
				From eOperateTranSMS w
					inner Join #sKeyList ag on ag.wValue1 = w.wAgentCodeIn AND ag.wTableName='mAgent'
					--inner Join mAgent ag on ag.wAgentCodeIn = w.wAgentCodeIn
				Where wDate = @pDate and wSMSType = @pSMSType
					And (@pAgentCodeIn = '' or w.wAgentCodeIn = @pAgentCodeIn)
			--- Update Need Not Send to 'N'
			Update #sOperateSMS Set wNeedNotSend = 'N'
			--- Find Last Status of SMS List of each agent (some agent need to set to Not Send)
			;With TmpOperateList as (
				Select wSMSType, wAgentCodeIn, max(wDate) as wLastDate 
					From eOperateTranSMS Where wSMSType = @pSMSType 
					Group by wSMSType, wAgentCodeIn
			)
			Update s Set wNeedNotSend = 'Y'
				From #sOperateSMS s
					Left Join TmpOperateList tw on tw.wSMSType = @pSMSType And tw.wAgentCodeIn = s.wAgentCodeIn
					Left join eOperateTranSMS iw on iw.wSMSType = @pSMSType And iw.wAgentCodeIn = s.wAgentCodeIn And iw.wDate = tw.wLastDate And iw.wNeedNotSend = 'Y'
				Where iw.RowID is not null
			--- Insert SMS Message (Status - S [Send], O [Have Not Send])
			Insert into eOperateTranSMS 
				(wDate, wSMSType, wRecType, wAgentCodeIn, wOperateTranRID, wOperateTranDtlRID, wSMSRID, wMessage, wSendDateTime, wStatus, wUpdBy, wUpdDt, wNeedNotSend)
			Select @pDate, @pSMSType, 'COMP', s.wAgentCodeIn, 0, 0, 0, s.wMessage, @sCurDateTime, 'O', @pUpdBy, @sCurDateTime, s.wNeedNotSend
				From #sOperateSMS s
				--	Left join eOperateTranSMS iw on iw.wSMSType = wSMSType And iw.wAgentCodeIn = s.wAgentCodeIn And iw.wDate = @pDate And iw.wStatus != 'X'
				--Where iw.RowID is null
			-----------------------------------------------------------------------------
			COMMIT;			
		END TRY
		BEGIN CATCH
			if @@TRANCOUNT <> 0 ROLLBACK;
		END CATCH
	-------------------------------------------------------------------------------------------------------------
	Select s.* from #sOperateTranList s
		Where wRecType In ('COMP')
		--Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
		Order by s.wSort1, s.wSort2, s.wSort3, wRecType

	--Select * from #sOperateSMS; return
	-------------------------------------------------------------------------------------------------------------
	-- Add Log when update
	declare @sCageCodeIn nvarchar(10),
			@sAgentCodeIn VARCHAR(20),
			@sContentNew NVARCHAR(1000),
			@sUpdDt DATETIME2(7),
			@sLogRtnCode NVARCHAR(1000),
			@sLogErrMsg NVARCHAR(1000)
	--Select @sCageCodeIn = wCageCodeIn From mCage Where wCompNo = @sDefaultMainCompNo
	Select @sCageCodeIn =wValue1 From #sKeyList WHERE wTableName='mCage' --wCompNo = @sDefaultMainCompNo
	SET @sAgentCodeIn = isnull(@pAgentCodeIn,'')
	SET @sContentNew = 'pAgentCodeIn:' + fns.ToString(@pAgentCodeIn) + ','  + 
							  'pSMSType:' + fns.ToString(@pSMSType)  + ',' +
							  'pDate:' + fns.ToString(@pDate)  + ',' +							
							  'pGenSMS:' + fns.ToString(@pGenSMS) + ',' + 
							  'pUpdBy:' + fns.ToString(@pUpdBy)
	SET @sUpdDt = GETDATE()
	--
	exec spa.WriteTableLog @sDefaultMainCompNo, @sCageCodeIn, @sAgentCodeIn, 0, 'spaGenOperateDailySMS', null, @sContentNew, 'i', @pUpdBy, @sUpdDt, 
								   @sLogRtnCode output, @sLogErrMsg output
	----------------------------------------------------------------------------
	--/* for edmx */
	--Declare @sOperateTranList table
 --   (
	--	wSMSType nvarchar(20)  ,
	--	wRecType nvarchar(5)  ,
	--	-- Share Info
	--	wAgentCodeIn varchar(14)  ,
	--	wAgentCode nvarchar(20)   default '',
	--	wAgentName nvarchar(30)   default '',
	--	wOperateTelSMS nvarchar(200)   default '',
	--	wCurNoOfTran int,
	--	wCurNoOfSettleCur int,
	--	wCurNoOfSettleBF int,
	--	wTotalNoOfSettle int,
	--	wNoOfCustWin int,
	--	wNoOfCustLoss int,
	--	wCurNoOfOutstand int,
	--	wTotalNoOfOutstand int,
	--	txtMainCompWinLoss nvarchar(2000),
	--	wCurRolling numeric(18,4),
	--	wTotalRolling numeric(18,4),
	--	txtOtherCompWinLoss_HaveShare nvarchar(2000),
	--	wUpdateBy bigint,
	--	wUpdateByName nvarchar(30),
	--	txtDailyOperateSMSRemark nvarchar(50),
	--	-- Sorting
	--	wSort1 nvarchar(20)  ,
	--	wSort2 nvarchar(20)  ,
	--	wSort3 nvarchar(20)  ,
	--	wDnSort1 nvarchar(20)  ,
	--	wDnSort2 nvarchar(20)  ,
	--	wDnSort3 nvarchar(20)  				
 --   );
	--Select * From @sOperateTranList

	IF OBJECT_ID('tempdb..#sOperateTranList') IS NOT NULL
		DROP TABLE #sOperateTranList
	IF OBJECT_ID('tempdb..#sOperateSMS') IS NOT NULL
		DROP TABLE #sOperateSMS
	IF OBJECT_ID('tempdb..#sSettle') IS NOT NULL
		DROP TABLE #sSettle
	IF OBJECT_ID('tempdb..#sTran') IS NOT NULL
		DROP TABLE #sTran
	IF OBJECT_ID('tempdb..#sKeyList') IS NOT NULL
		DROP TABLE #sKeyList  

END
GO
