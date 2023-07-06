SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spa].[SetPitTranLog]
(
	/*
	N'<DataSet><Record RowID="0" PitTranRID="80000000010011" CompNo="80" CageCodeIn="8000000001" AgentCodeIn="" Step="1" OperationType="10" UUID="20181129171441707_8000_PIT" PitAuthType="" AgentType="" TableRID="" SeatType="STAND" SeatID="" SeatStatus="A" CapitalRemark="" LeaveRemark="" CurrCode="" WinLoss="0" RollingAmt="0" TableAmt="0" TmpTableAmt="0" TableUpAmt="0" AuthName="" CustName="" FromFollowBy="" ToFollowBy="" OperateType="" Remark="" SMSRemark="" FollowBy="" UpdBy="" UpdDT="2019-02-12 00:00:00.0000000" StartDT="" EndDT="" PitStatus="A"/></DataSet>'
	*/
	@pXML		    XML  ,
	@pActionType	CHAR(1) , -- I/U/D
	@pMainCompNo	INT ,
	@pNonceToken	VARCHAR(64) , 
	@pRtnRowID		BIGINT = 0		OUTPUT,
	@pErrCode		INT = 0			OUTPUT,
	@pErrMsg		NVARCHAR(200)	OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'PitTranLog', -- For RowID
		@sCompNo				INT = 0,
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@sStep					INT = 1,
		@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now()
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	/*  wOperationType:
		-- old list
		--1	位置類型  SeatType
		--2	位置  SeatID, tableRID
		--3	位置status  SeatStatus
		--4	升紅  TableUpAmt
		--5	本金 CapitalRemark
		--6	枱面數  TableAmt
		--7 	上下數  WinLoss
		--8	轉碼數  RollingAmt
		--9	新增客人  PitAuthType
		--10 	離場 PitStatus
		--11	交接  FromFollowBy  ToFollowBy
		--12	重新入場	PitStatus
		--13	離枱數  LeaveRemark
		--14  備註    Remark
		--15  SMS備註 SMSRemark

		
		new list as of 17/02/2021
		1 更改座位 ChangeSeatType
		2 確認更改座位 ChangeSeatType
		3 拒絕/取消更改座位 ChangeSeatType
		4 升紅 TableUpAmt
		5 加彩/更改本金 CapitalRemark
		6 枱面數  TableAmt
		7 上下數 WinLoss
		8 轉碼數  RollingAmt
		9 新數入場  
		10 離場  PitStatus
		11 交接  FromFollowBy  ToFollowBy
		12 重新入場  (PitStatus = A, OrgVal = 'T')
		13 離枱數 LeaveRemark 
		14 備註 Remark
		15 SMS備註 SMSRemark
		16 實名客人名稱 CustNickName/ CustName + CustType = 'CUST'
		17 實名客人出生日期 CustBirthDate
		18 編輯操作人/客人 (CustReferRID/ AuthName) and spname = SetProcessPitTranCustEdit
		19 刪除場面數記錄 (PitStatus = D)
		20 恢復埸面數記錄 (PitStatus = A, OrgVal = 'D')
		21 修改入埸更期 PitDate
		22 聯絡方式 Contact		 
		23 客人備註 CustomerRemark		
		24 賭場會籍 MemberClubCode
		25 實名客人特徵 CustRemark + CustType = 'CUST'
		26 證件類型 ID
		27 國藉 Nationality/ProvinceCode/CityCode/CountyCode
		28 入場編號 AdmissionID
		29 新增下更離場 IsNextShiftCheckOut
		30 入埸時間 StartDT
		31 離埸時間 EndDT
		32 街客名稱 CustNickName/ CustName + CustType = 'WALKIN'
		33 街客特徵 CustRemark + CustType = 'WALKIN'
		34 修改前上下數  (修改上更/之前的上下數)
		35 修改前枱面數	(修改上更/之前的枱面數)
		36 營運類型 OperateType 
		37 下更入場 IsNextShiftCheckIn
		38 場面備註 PitRemark

	*/

	--SELECT * FROM @sReturnRowID
	--RETURN

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    

	  	DECLARE @vDataSet_PitTranLog TABLE  
	   (
		wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY ,RowID BIGINT , PitTranRID BIGINT ,CompNo INT, CageCodeIn VARCHAR(14), AgentCodeIn VARCHAR(14) , Step INT , OperationType varchar(400), UUID VARCHAR(30) , PitAuthType VARCHAR(10), 
		AgentType VARCHAR(15), TableRID BIGINT, SeatType varchar(5), SeatID int , SeatStatus CHAR(1), CapitalRemark nvarchar(1000), 
		LeaveRemark nvarchar(400), CurrCode VARCHAR(3), WinLoss NUMERIC(18,4), RollingAmt NUMERIC(18,4), TableAmt NUMERIC(18,4),
		TmpTableAmt NUMERIC(18,4),TableUpAmt NUMERIC(18,4), AuthName NVARCHAR(100),CustName NVARCHAR(50), FromFollowBy BIGINT, ToFollowBy BIGINT, 
		 OperateType VARCHAR(5), Remark NVARCHAR(500), SMSRemark NVARCHAR(500), FollowBy BIGINT,UpdBy BIGINT, UpdDT DATETIME2, StartDT DATETIME2,
		EndDT DATETIME2, PitStatus CHAR(1), CustNickName  NVARCHAR(50) , CapitalAmt NUMERIC(18,4), ChangeSeatType CHAR(1) , CustBirthDate DATE, CustType VARCHAR(10),
		CustReferRID  bigint,MemberClubCode  nvarchar(200),CustRemark  nvarchar(500),ID  nvarchar(100), Nationality  varchar(3),ProvinceCode  varchar(14),
		CityCode  varchar(14),CountyCode  varchar(14),CustomerRemark  nvarchar(500),AdmissionID  bigint,IsNextShiftCheckIn  char(1),IsNextShiftCheckOut  char(1)
		,PitDate  date,CheckoutPitDate  date,Contact  nvarchar(2000),SPName  varchar(100),InputType  varchar(10) , PitTranRollPitDate DATE, WinLossOld NUMERIC(18,4), TableAmtOld NUMERIC(18,4), PitRemark NVARCHAR(500)
	);

	INSERT INTO @vDataSet_PitTranLog
	(
		RowID, PitTranRID, CompNo, CageCodeIn, AgentCodeIn, Step, OperationType, UUID, PitAuthType, AgentType, TableRID, SeatType, 
		SeatID, SeatStatus, CapitalRemark, LeaveRemark, CurrCode, WinLoss, RollingAmt, TableAmt, TmpTableAmt, TableUpAmt, AuthName, 
		CustName, FromFollowBy, ToFollowBy, OperateType, Remark, SMSRemark, FollowBy, UpdBy, UpdDT, StartDT, EndDT, PitStatus, CustNickName, 
		CapitalAmt, ChangeSeatType, CustBirthDate, CustType, CustReferRID, MemberClubCode, CustRemark, ID, Nationality, ProvinceCode, CityCode, 
		CountyCode, CustomerRemark, AdmissionID, IsNextShiftCheckIn, IsNextShiftCheckOut, PitDate, CheckoutPitDate, Contact, SPName, InputType,
		PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
	)
	SELECT RowID = T.tmp.value('@RowID', 'BIGINT'),
		   PitTranRID = T.tmp.value('@PitTranRID', 'BIGINT'),
		   CompNo = T.tmp.value('@CompNo', 'INT'),
		   CageCodeIn = T.tmp.value('@CageCodeIn', 'VARCHAR(14)'),
		   AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
		   Step = T.tmp.value('@Step', 'INT'),
		   OperationType = T.tmp.value('@OperationType', 'VARCHAR(400)'),
		   UUID = T.tmp.value('@UUID', 'VARCHAR(30)'),
		   PitAuthType = T.tmp.value('@PitAuthType', 'VARCHAR(10)'),
		   AgentType = T.tmp.value('@AgentType', 'VARCHAR(15)'),
		   TableRID = T.tmp.value('@TableRID', 'BIGINT'),
		   SeatType = T.tmp.value('@SeatType', 'VARCHAR(5)'),
		   SeatID = T.tmp.value('@SeatID', 'INT'),
		   SeatStatus = T.tmp.value('@SeatStatus', 'CHAR(1)'),
		   CapitalRemark = T.tmp.value('@CapitalRemark', 'NVARCHAR(1000)'),
		   LeaveRemark = T.tmp.value('@LeaveRemark', 'NVARCHAR(400)'),
		   CurrCode = T.tmp.value('@CurrCode', 'VARCHAR(3)'),
		   WinLoss = T.tmp.value('@WinLoss', 'NUMERIC(18, 4)'),
		   RollingAmt = T.tmp.value('@RollingAmt', 'NUMERIC(18, 4)'),
		   TableAmt = T.tmp.value('@TableAmt', 'NUMERIC(18, 4)'),
		   TmpTableAmt = T.tmp.value('@TmpTableAmt', 'NUMERIC(18, 4)'),
		   TableUpAmt = T.tmp.value('@TableUpAmt', 'NUMERIC(18, 4)'),
		   AuthName = T.tmp.value('@AuthName', 'NVARCHAR(100)'),
		   CustName = T.tmp.value('@CustName', 'NVARCHAR(50)'),
		   FromFollowBy = T.tmp.value('@FromFollowBy', 'BIGINT'),
		   ToFollowBy = T.tmp.value('@ToFollowBy', 'BIGINT'),
		   OperateType = T.tmp.value('@OperateType', 'VARCHAR(5)'),
		   Remark = T.tmp.value('@Remark', 'NVARCHAR(500)'),
		   SMSRemark = T.tmp.value('@SMSRemark', 'NVARCHAR(500)'),
		   FollowBy = T.tmp.value('@FollowBy', 'BIGINT'),
		   UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
		   UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
		   StartDT = T.tmp.value('@StartDT', 'DATETIME2(7)'),
		   EndDT = T.tmp.value('@EndDT', 'DATETIME2(7)'),
		   PitStatus = T.tmp.value('@PitStatus', 'CHAR(1)'),
		   CustNickName = T.tmp.value('@CustNickName', 'NVARCHAR(50)'),
		   CapitalAmt = T.tmp.value('@CapitalAmt', 'NUMERIC(18, 4)'), -- added on 18/02/2020
		   ChangeSeatType = T.tmp.value('@ChangeSeatType', 'CHAR(1)'), -- added on 18/02/2020
		   CustBirthDate = T.tmp.value('@CustBirthDate', 'DATE'), -- added on 29/06/2020
		   CustType  = T.tmp.value('@CustType','VARCHAR(10)'), -- added on 29/06/2020
		   CustReferRID  = T.tmp.value('@CustReferRID','BIGINT'),
		   MemberClubCode  = T.tmp.value('@MemberClubCode','NVARCHAR(200)'),
		   CustRemark  = T.tmp.value('@CustRemark','NVARCHAR(500)'),
		   ID  = T.tmp.value('@ID','NVARCHAR(100)'),
		   Nationality  = T.tmp.value('@Nationality','VARCHAR(3)'),
		   ProvinceCode  = T.tmp.value('@ProvinceCode','VARCHAR(14)'),
		   CityCode  = T.tmp.value('@CityCode','VARCHAR(14)'),
		   CountyCode  = T.tmp.value('@CountyCode','VARCHAR(14)'),
		   CustomerRemark  = T.tmp.value('@CustomerRemark','NVARCHAR(500)'),
		   AdmissionID  = T.tmp.value('@AdmissionID','BIGINT'),
		   IsNextShiftCheckIn  = T.tmp.value('@IsNextShiftCheckIn','CHAR(1)'),
		   IsNextShiftCheckOut  = T.tmp.value('@IsNextShiftCheckOut','CHAR(1)'),
		   PitDate  = T.tmp.value('@PitDate','DATE'),
		   CheckoutPitDate  = T.tmp.value('@CheckoutPitDate','DATE'),
		   Contact  = T.tmp.value('@Contact','nvarchar(2000)'),
		   SPName  = T.tmp.value('@SPName','VARCHAR(100)'),
		   InputType = T.tmp.value('@InputType','VARCHAR(10)'),
		   PitTranRollPitDate = T.tmp.value('@PitTranRollPitDate','DATE'),
		   WinLossOld = T.tmp.value('@WinLossOld','NUMERIC(18, 4)'),
		   TableAmtOld = T.tmp.value('@TableAmtOld','NUMERIC(18, 4)'),
		   PitRemark = T.tmp.value('@PitRemark','NVARCHAR(500)')
	FROM @pXML.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;

	UPDATE @vDataSet_PitTranLog
	SET CapitalRemark = REPLACE(CapitalRemark, 'NEW', ''),
	LeaveRemark = REPLACE(LeaveRemark, 'NEW', '') FROM @vDataSet_PitTranLog
	


	SELECT TOP 1
	@sCompNo = vdsptl.CompNo
	FROM @vDataSet_PitTranLog vdsptl

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
		
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	        
	    IF @pActionType = 'I' BEGIN
		
			IF (SELECT  COUNT(0) FROM dbo.PitTranLog	
					WHERE PitTranRID IN (SELECT PitTranRID FROM @vDataSet_PitTranLog)) > 0 BEGIN
				SELECT  TOP 1   @sStep = ISNULL(Step,1) + 1 
					FROM dbo.PitTranLog 
				WHERE PitTranRID IN (SELECT PitTranRID FROM @vDataSet_PitTranLog)
				AND OperationType <> '11' --default step = 1 if OperationType = 11 
				ORDER BY Step DESC
			END
			 		
			-- Set RowID by Sequence
			SELECT @sRecCount = COUNT(*) FROM @vDataSet_PitTranLog;
			
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @sCompNo, @sThisTableName, @sRowID OUTPUT
					
				UPDATE @vDataSet_PitTranLog SET RowID = @sRowID ,Step = @sStep WHERE wRowNum = @sRuningIndex
	            SET @sRuningIndex = @sRuningIndex + 1;
			END    	

		       
			INSERT INTO dbo.PitTranLog
			(
			    RowID, PitTranRID, CompNo, CageCodeIn, AgentCodeIn, Step, OperationType, UUID, PitAuthType, AgentType, TableRID, SeatType, 
				SeatID, SeatStatus, CapitalRemark, LeaveRemark, CurrCode, WinLoss, RollingAmt, TableAmt, TmpTableAmt, TableUpAmt, AuthName, 
				CustName, FromFollowBy, ToFollowBy, OperateType, Remark, SMSRemark, FollowBy, UpdBy, UpdDT, StartDT, EndDT, PitStatus, CustNickName, 
				CapitalAmt, ChangeSeatType, CustBirthDate, CustType, CustReferRID, MemberClubCode, CustRemark, ID, Nationality, ProvinceCode, CityCode, 
				CountyCode, CustomerRemark, AdmissionID, IsNextShiftCheckIn, IsNextShiftCheckOut, PitDate, CheckoutPitDate, Contact, SPName, InputType,
				PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark

			)
			SELECT 
			RowID, PitTranRID, CompNo, CageCodeIn, AgentCodeIn, Step, OperationType, UUID, PitAuthType, AgentType, TableRID, SeatType, 
			SeatID, SeatStatus, CapitalRemark, LeaveRemark, CurrCode, WinLoss, RollingAmt, TableAmt, TmpTableAmt, TableUpAmt, AuthName, 
			CustName, FromFollowBy, ToFollowBy, OperateType, Remark, SMSRemark, FollowBy, UpdBy, @sUpdDT, StartDT, EndDT, PitStatus, CustNickName, 
			CapitalAmt, ChangeSeatType, CustBirthDate, CustType, CustReferRID, MemberClubCode, CustRemark, ID, Nationality, ProvinceCode, CityCode, 
			CountyCode, CustomerRemark, AdmissionID, IsNextShiftCheckIn, IsNextShiftCheckOut, PitDate, CheckoutPitDate, Contact, SPName, InputType,
			PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
			FROM @vDataSet_PitTranLog

				  
			
	    END
	    ELSE IF @pActionType = 'U' BEGIN


			UPDATE ptl SET
				   PitTranRID = tmp.PitTranRID , ptl.CompNo = tmp.CompNo, ptl.CageCodeIn = tmp.CageCodeIn, ptl.AgentCodeIn = tmp.AgentCodeIn, 
				   Step = tmp.Step, OperationType = tmp.OperationType, UUID = tmp.UUID, PitAuthType = tmp.PitAuthType, AgentType = tmp.AgentType, 
				   TableRID = tmp.TableRID, SeatType = tmp.SeatType, SeatID = tmp.SeatID, CapitalRemark = tmp.CapitalRemark, LeaveRemark = tmp.LeaveRemark, 
				   CurrCode = tmp.CurrCode, WinLoss = tmp.WinLoss, RollingAmt = tmp.RollingAmt, TableAmt = tmp.TableAmt, TmpTableAmt = tmp.TmpTableAmt, 
				   TableUpAmt = tmp.TableUpAmt, AuthName = tmp.AuthName, CustName = tmp.CustName, FromFollowBy = tmp.FromFollowBy, ToFollowBy = tmp.ToFollowBy, 
				   OperateType = tmp.OperateType, Remark = tmp.Remark, SMSRemark = tmp.SMSRemark, FollowBy = tmp.FollowBy, UpdBy = tmp.UpdBy, UpdDT = @sUpdDT, 
				   StartDT = tmp.StartDT, EndDT = tmp.EndDT, ptl.PitStatus = tmp.PitStatus, CustNickName = tmp.CustNickName, CapitalAmt = tmp.CapitalAmt, 
				   ChangeSeatType = tmp.ChangeSeatType, CustBirthDate = tmp.CustBirthDate, CustType = tmp.CustType, CustReferRID = tmp.CustReferRID, 
				   MemberClubCode = tmp.MemberClubCode, CustRemark = tmp.CustRemark, ID = tmp.ID, Nationality = tmp.Nationality, ProvinceCode = tmp.ProvinceCode, 
				   CityCode = tmp.CityCode, CountyCode = tmp.CountyCode, CustomerRemark = tmp.CustomerRemark, AdmissionID = tmp.AdmissionID, 
				   IsNextShiftCheckIn = tmp.IsNextShiftCheckIn, IsNextShiftCheckOut = tmp.IsNextShiftCheckOut, PitDate = tmp.PitDate, CheckoutPitDate = tmp.CheckoutPitDate, 
				   Contact = tmp.Contact, SPName = tmp.SPName, InputType = tmp.InputType, PitTranRollPitDate = tmp.PitTranRollPitDate, WinLossOld = tmp.WinLossOld, TableAmtOld = tmp.TableAmtOld,
				   PitRemark = tmp.PitRemark
			FROM dbo.PitTranLog AS ptl
			INNER JOIN @vDataSet_PitTranLog AS tmp ON ptl.RowId = tmp.RowID
		

	    END
	    ELSE IF @pActionType = 'D' BEGIN
	       		
			-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
			SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	
		--output RowID
		SELECT TOP 1 @pRtnRowID = RowID FROM @vDataSet_PitTranLog;

	
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

		-- Return RowID affected
		--SELECT
	 --       RowID = RowID
	 --   FROM
	 --      #sDataSet_CustWinLossTranLog 
			
	
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	END CATCH
	
	--IF OBJECT_ID('tempdb..#sDataSet_PitTranLog') IS NOT NULL
	-- DROP TABLE #sDataSet_PitTranLog
END






GO
