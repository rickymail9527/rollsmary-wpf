SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranLogList]
/*
	Description:
	************
	OP#27099 - [場面V3] 新增操作記錄版面 Get SP

	Remarks: 
	********


	Example Execution:
	******************
	EXEC [spq].[GetPitTranLogList] 10000000010489 , 1, -1
	10000000010493

	*/
	@pPitTranRID			BIGINT,
	@pPageNum				INT = 1,
    @pPageSize				INT = 20
    
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		PitTranRID			BIGINT,
		OperationType		INT,
		OperationTypeDisplay	NVARCHAR(50),
		ChangeTypeDisplay	NVARCHAR(1), -- 增/刪/改
		OldValue			NVARCHAR(3000),
		NewValue			NVARCHAR(3000),
		UpdDT				DATETIME2(7),
		InputType			VARCHAR(10),
		UpdByCName			NVARCHAR(30)
	)
	
	SELECT * FROM @sResult
	RETURN;
	*/
	


	DECLARE	 
	@sPitTranRID BIGINT = @pPitTranRID,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	
	CREATE TABLE #sPitTranLog (
		RowID BIGINT , PitTranRID BIGINT ,CompNo INT, CageCodeIn VARCHAR(14), AgentCodeIn VARCHAR(14) , Step INT , OperationType varchar(400), UUID VARCHAR(30) , PitAuthType VARCHAR(10), 
		AgentType VARCHAR(15), TableRID BIGINT, SeatType varchar(5), SeatID int , SeatStatus CHAR(1), CapitalRemark nvarchar(1000), 
		LeaveRemark nvarchar(400), CurrCode VARCHAR(3), WinLoss NUMERIC(18,4), RollingAmt NUMERIC(18,4), TableAmt NUMERIC(18,4),
		TmpTableAmt NUMERIC(18,4),TableUpAmt NUMERIC(18,4), AuthName NVARCHAR(100),CustName NVARCHAR(50), FromFollowBy BIGINT, ToFollowBy BIGINT, 
		 OperateType VARCHAR(5), Remark NVARCHAR(500), SMSRemark NVARCHAR(500), FollowBy BIGINT,UpdBy BIGINT, UpdDT DATETIME2, StartDT DATETIME2,
		EndDT DATETIME2, PitStatus CHAR(1), CustNickName  NVARCHAR(50) , CapitalAmt NUMERIC(18,4), ChangeSeatType CHAR(1) , CustBirthDate DATE, CustType VARCHAR(10),
		CustReferRID  bigint,MemberClubCode  nvarchar(200),CustRemark  nvarchar(500),ID  nvarchar(100), Nationality  varchar(3),ProvinceCode  varchar(14),
		CityCode  varchar(14),CountyCode  varchar(14),CustomerRemark  nvarchar(500),AdmissionID  bigint,IsNextShiftCheckIn  char(1),IsNextShiftCheckOut  char(1)
		,PitDate  date,CheckoutPitDate  date,Contact  nvarchar(2000),SPName  varchar(100),InputType  varchar(10), PitTranRollPitDate DATE, WinLossOld NUMERIC(18,4), TableAmtOld NUMERIC(18,4), PitRemark NVARCHAR(500)
	)


	CREATE TABLE #sPitTranLogResult (
		PitTranRID			BIGINT,
		OperationTypeDisplay		NVARCHAR(10),
		ChangeTypeDisplay	NVARCHAR(1), -- 增/刪/改
		OldValue			NVARCHAR(3000),
		NewValue			NVARCHAR(3000),
		UpdDT				DATETIME2(7),
		InputType			VARCHAR(10),
		UpdBy				BIGINT
	)

	CREATE TABLE #sPitTranLogOperation (
		PitTranRID				BIGINT,
		Step						INT,
		OperationType				INT
	)

	CREATE TABLE #sRawIDs (
		RowID		BIGINT,
		ID_Old		NVARCHAR(100),
		ID_New		NVARCHAR(100)
		
	)

	CREATE TABLE #sParsedIDs (
		RowID		BIGINT,
		RecType		VARCHAR(10),
		IDType		NVARCHAR(10),
		IDNo		VARCHAR(30)
	)

	CREATE TABLE #sRawContacts (
		RowID		BIGINT,
		Contact_Old		NVARCHAR(2000),
		Contact_New		NVARCHAR(2000)
		
	)

	CREATE TABLE #sParsedContacts (
		RowID		BIGINT,
		RecType		VARCHAR(10),
		ExtType		NVARCHAR(30),
		ExtValue	NVARCHAR(200)
	)

	CREATE TABLE #sCountry (
		wCountryCode	CHAR(3),
		wCName			NVARCHAR(100)
	)

	CREATE TABLE #sCountryDtl (
		wCountryDtlCode	VARCHAR(14),
		wCName			NVARCHAR(120) -- wCName + wCSuffix
	)

	INSERT INTO #sCountry
	(
	    wCountryCode,
	    wCName
	)
	SELECT
	wCountryCode,
	mc.wCName
	FROM RollsMary.dbo.mCountry AS mc

	INSERT INTO #sCountryDtl
	(
	    wCountryDtlCode,
	    wCName
	)
	SELECT
	wCountryDtlCode,
	wCName + wCSuffix AS wCName
	FROM ROllsMary.dbo.mCountryDtl

	-- GET PitTranLog by PitTranRID
	INSERT INTO #sPitTranLog
	(
	    RowID, PitTranRID, CompNo, CageCodeIn, AgentCodeIn, Step, OperationType, UUID, PitAuthType, AgentType, TableRID, SeatType, SeatID, SeatStatus, CapitalRemark, LeaveRemark, CurrCode, 
		WinLoss, RollingAmt, TableAmt, TmpTableAmt, TableUpAmt, AuthName, CustName, FromFollowBy, ToFollowBy, OperateType, Remark, SMSRemark, FollowBy, UpdBy, UpdDT, StartDT, 
		EndDT, PitStatus, CustNickName, CapitalAmt, ChangeSeatType, CustBirthDate, CustType, CustReferRID, MemberClubCode, CustRemark, ID, Nationality, ProvinceCode, CityCode, 
		CountyCode, CustomerRemark, AdmissionID, IsNextShiftCheckIn, IsNextShiftCheckOut, PitDate, CheckoutPitDate, Contact, SPName, InputType, PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
	)
	SELECT
	ptl.RowID, ptl.PitTranRID, ptl.CompNo, ptl.CageCodeIn, ptl.AgentCodeIn, ptl.Step, ptl.OperationType, ptl.UUID, ptl.PitAuthType, ptl.AgentType, ptl.TableRID, ptl.SeatType, ptl.SeatID, ptl.SeatStatus, ptl.CapitalRemark, ptl.LeaveRemark, ptl.CurrCode, 
	ptl.WinLoss, ptl.RollingAmt, ptl.TableAmt, ptl.TmpTableAmt, ptl.TableUpAmt, ptl.AuthName, ptl.CustName, ptl.FromFollowBy, ptl.ToFollowBy, ptl.OperateType, ptl.Remark, ptl.SMSRemark, ptl.FollowBy, ptl.UpdBy, ptl.UpdDT, ptl.StartDT, 
	ptl.EndDT, ptl.PitStatus, ptl.CustNickName, ptl.CapitalAmt, ptl.ChangeSeatType, ptl.CustBirthDate, ptl.CustType, ptl.CustReferRID, ptl.MemberClubCode, ptl.CustRemark, ptl.ID, ptl.Nationality, ptl.ProvinceCode, ptl.CityCode,
	ptl.CountyCode, ptl.CustomerRemark, ptl.AdmissionID, ptl.IsNextShiftCheckIn, ptl.IsNextShiftCheckOut, ptl.PitDate, ptl.CheckoutPitDate, ptl.Contact, ptl.SPName, ptl.InputType, 
	ptl.PitTranRollPitDate, ptl.WinLossOld, ptl.TableAmtOld, PitRemark
	FROM dbo.PitTranLog AS ptl
	WHERE PitTranRID = @sPitTranRID

	-- SELECT * FROM #sPitTranLog

	INSERT INTO #sPitTranLogOperation
	(
	    PitTranRID,
	    Step,
	    OperationType
	)
	SELECT
    sptl.PitTranRID,
	sptl.Step,
	CAST(value AS INT) AS OperationType
	FROM #sPitTranLog AS sptl
	CROSS APPLY STRING_SPLIT(sptl.OperationType, ',')

	--SELECT 
	--* FROM #sPitTranLogOperation AS sptlo

	-- 每個  OperationType Handle 做左簡單CHAGNE SIN
	-- 簡單CHAGNE 係呢個INSERT 做
	INSERT INTO #sPitTranLogResult
	(
	    PitTranRID,
	    OperationTypeDisplay, -- 項目
	    ChangeTypeDisplay,
	    OldValue,
	    NewValue,
	    UpdDT,
	    InputType,
	    UpdBy
	)
	SELECT
	sptl.PitTranRID,
	CASE 
		-- 1. 新增客人場面記錄
		WHEN sptlo.OperationType = 9 THEN  
		N'客人記錄'
		-- 2. 編輯操作人/客人
		WHEN sptlo.OperationType = 18 THEN
		N'編輯操作人/客人'
		-- 3. 離場及重新入場記錄
		WHEN sptlo.OperationType = 10 THEN
        N'離場'
		WHEN sptlo.OperationType = 12 THEN
        N'重新入場'
		-- 4. 刪除場面數記錄
		WHEN sptlo.OperationType = 19 THEN
        N'客人記錄'
		-- 5. 客人姓名 (16)
		WHEN sptlo.OperationType = 16 THEN
		N'客人姓名'
		-- 6. 客人特徵 (25)
		WHEN sptlo.OperationType = 25 THEN
		N'客人特徵'

		-- 9. 出生日期 (17)
		WHEN sptlo.OperationType = 17 THEN
		N'出生日期'

		-- 11. 街客名稱 (32) (客人姓名 + 客人暱稱 group 埋)
		WHEN sptlo.OperationType = 32 THEN
		N'街客名稱'
		-- 13. 街客特徵 
		WHEN sptlo.OperationType = 33 THEN
		N'街客特徵'

		-- 16. 入場編號 (28)
		WHEN sptlo.OperationType = 28 THEN
		N'入場編號'
		-- 17. 升紅 (4)
		WHEN sptlo.OperationType = 4 THEN
		N'升紅(萬)'
		-- 18. 訊息備註 (15)
		WHEN sptlo.OperationType = 15 THEN
		N'訊息備註'
		-- 19. 內部備註 (14)
		WHEN sptlo.OperationType = 14 THEN
		N'內部備註'
		-- 20. 本金 (5)
		WHEN sptlo.OperationType = 5 THEN
		N'本金'
		-- 21. 離枱 (13)
		WHEN sptlo.OperationType = 13 THEN 
		N'離枱'

		-- 23. 轉碼數 (8)
		WHEN sptlo.OperationType = 8 THEN 
		N'轉碼數'

		-- 25. 本日上下數 (7)
		WHEN sptlo.OperationType = 7 THEN
        N'本日上下數'
		-- 26. 入場時間 (30)
		WHEN sptlo.OperationType = 30 THEN
        N'入場時間'
		-- 28. 離場時間 (31)
		WHEN sptlo.OperationType = 31 THEN
        N'離場時間'
		-- 30. 下更離場 (29)
		WHEN sptlo.OperationType = 29 THEN
		N'下更離場'
		-- 31. 恢復埸面數記錄 (20)
		WHEN sptlo.OperationType = 20 THEN
		N'恢復埸面數記錄'
		-- 32. 修改入埸更期 PitDate (21)
		WHEN sptlo.OperationType = 21 THEN
		N'修改入埸更期'
		-- 34. 客人備註 (23)
		WHEN sptlo.OperationType = 23 THEN
		N'客人備註'
		-- 35. 枱面數 (6)
		WHEN sptlo.OperationType = 6 THEN
		N'枱面數'
		WHEN sptlo.OperationType = 2 THEN
		N'確認更改座位'
		WHEN sptlo.OperationType = 3 THEN
		N'拒絕/取消更改座位'
		WHEN sptlo.OperationType = 37 THEN
		N'下更入場' 
		WHEN sptlo.OperationType = 38 THEN
		N'場面備註'
		ELSE N'' 
		
	END AS OperationTypeDisplay,
    -----------------------------------------------------------
	CASE 
		-- 1. 新增客人場面記錄, 拒絕/取消更改座位, 離場及重新入場記錄 , 恢復埸面數記錄,   確認更改座位
		WHEN	(sptlo.OperationType IN (2, 3, 9, 10, 12, 20 ) )
				OR 
				--  客人特徵 / 街客特徵
				(sptlo.OperationType IN (25, 33) AND sptl_Old.CustRemark = N'' AND sptl.CustRemark <> N'')
				OR
				-- 訊息備註
				(sptlo.OperationType = 15 AND sptl_Old.SMSRemark = N'' AND sptl.SMSRemark <> N'')
				OR
				-- 內部備註
				(sptlo.OperationType = 14 AND sptl_Old.Remark = N'' AND sptl.Remark <> N'')
				OR 
				-- 客人備註
				(sptlo.OperationType = 23 AND sptl_Old.CustomerRemark = N'' AND sptl.CustomerRemark <> N'')
				OR
				-- 本金
                (sptlo.OperationType = 5 AND sptl_Old.CapitalRemark = N'' AND sptl.CapitalRemark <> N'')
				OR
				-- 離枱
				(sptlo.OperationType = 13 AND sptl_Old.LeaveRemark = N'' AND sptl.LeaveRemark <> N'')
				OR 
				-- 場面備註
				(sptlo.OperationType = 38 AND sptl_Old.PitRemark = N'' AND sptl.PitRemark <> N'')
		THEN
		N'增'
		-- 2. 編輯操作人/客人, 客人姓名, 出生日期, 街客名稱, 入場編號, 升紅(萬), 轉碼數, 本日上下數, 入場時間, 離場時間, 下更離場, 修改入埸更期, 枱面數, 下更入場
		WHEN	(sptlo.OperationType IN (4, 6, 7, 8, 16, 17, 18, 21, 28, 29, 30, 31, 32, 37))
				OR 
				--  客人特徵 / 街客特徵
				(sptlo.OperationType IN (25, 33) AND sptl_Old.CustRemark <> N'' AND sptl.CustRemark <> N'')
				OR
				-- 訊息備註
				(sptlo.OperationType = 15 AND sptl_Old.SMSRemark <> N'' AND sptl.SMSRemark <> N'')
				OR
				-- 內部備註
				(sptlo.OperationType = 14 AND sptl_Old.Remark <> N'' AND sptl.Remark <> N'')
				OR 
				-- 客人備註
				(sptlo.OperationType = 23 AND sptl_Old.CustomerRemark <> N'' AND sptl.CustomerRemark <> N'')
				OR
				-- 本金
                (sptlo.OperationType = 5 AND sptl_Old.CapitalRemark <> N'' AND sptl.CapitalRemark <> N'')
				OR
				-- 離枱
				(sptlo.OperationType = 13 AND sptl_Old.LeaveRemark <> N'' AND sptl.LeaveRemark <> N'')
				OR
				-- 場面備註
				(sptlo.OperationType = 38 AND sptl_Old.PitRemark <> N'' AND sptl.PitRemark <> N'')
		THEN 
		N'改'
		-- 刪除場面數記錄
		WHEN	(sptlo.OperationType = 19)
				OR 
				--  客人特徵 / 街客特徵
				(sptlo.OperationType IN (25, 33) AND sptl_Old.CustRemark <> N'' AND sptl.CustRemark = N'')
				OR
				-- 訊息備註
				(sptlo.OperationType = 15 AND sptl_Old.SMSRemark <> N'' AND sptl.SMSRemark = N'')
				OR
				-- 內部備註
				(sptlo.OperationType = 14 AND sptl_Old.Remark <> N'' AND sptl.Remark = N'')
				OR 
				-- 客人備註
				(sptlo.OperationType = 23 AND sptl_Old.CustomerRemark <> N'' AND sptl.CustomerRemark = N'')
				OR
				-- 本金
                (sptlo.OperationType = 5 AND sptl_Old.CapitalRemark <> N'' AND sptl.CapitalRemark = N'')
				OR
				-- 離枱
				(sptlo.OperationType = 13 AND sptl_Old.LeaveRemark <> N'' AND sptl.LeaveRemark = N'')
				OR
				-- 場面備註
				(sptlo.OperationType = 38 AND sptl_Old.PitRemark <> N'' AND sptl.PitRemark = N'')
		THEN
		N'刪'

		ELSE N''
	END AS ChangeTypeDisplay,
	-----------------------------------------------------------
	CASE 
		-- 1. 新增客人場面記錄, 離場及重新入場記錄 , 刪除場面數記錄, 確認更改座位, 拒絕/取消更改座位
		WHEN sptlo.OperationType IN ( 2, 3, 9, 10, 12, 19, 20 ) THEN
			N'-'
		-- 2. 編輯操作人/客人
		WHEN sptlo.OperationType = 18 THEN
			CASE 
				-- AUTH + CUST / AUTH + (OWNER/BOSS)
				WHEN (sptl_Old.AgentType = 'AGENT' AND sptl_Old.PitAuthType <> 'NONE') OR (sptl_Old.AgentType = 'GAMBLERS' AND sptl_Old.PitAuthType = 'AUTH') THEN 
				N'操作人: ' + sptl_Old.AuthName
				WHEN sptl_Old.AgentType = 'GAMBLERS' AND sptl_Old.PitAuthType <> 'AUTH'  THEN 
				N'戶主幕老自賭: ' + sptl_Old.CustName + CASE WHEN sptl_Old.CustNickName <> N'' THEN N' (' + sptl_Old.CustNickName + N')' ELSE N'' END
				ELSE N'' 
			END 
			+
			CASE 
				WHEN sptl_Old.PitAuthType IN ('AUTH','OWNER','BOSS') THEN 
				N'(' + 
				CASE 
					WHEN sptl_Old.PitAuthType = 'AUTH' THEN
					N'授權人'
					WHEN sptl_Old.PitAuthType = 'OWNER' THEN
					N'戶主'
					WHEN sptl_Old.PitAuthType = 'BOSS' THEN
					N'幕老'
				END
				+ N')'
				ELSE
                N''
			END
			+ 
			CASE 
			-- AUTH + CUST / AUTH + (OWNER/BOSS) / CUST
			WHEN sptl_Old.AgentType = 'AGENT' OR (sptl_Old.AgentType = 'GAMBLERS' AND sptl_Old.PitAuthType = 'AUTH') THEN 
				CASE 
					WHEN sptl_Old.PitAuthType <> 'NONE' THEN  
					N' | ' 
					ELSE 
					N'' 
				END +
				CASE 
					WHEN sptl_Old.AgentType = 'AGENT' AND sptl_Old.CustType = 'CUST' THEN
					N'實名客人: '
					WHEN sptl_Old.AgentType = 'AGENT' AND sptl_Old.CustType = 'WALKIN' THEN
					N'街客: '
					WHEN sptl_Old.AgentType = 'GAMBLERS' AND sptl_Old.CustType = 'OWNER' THEN
					N'戶主自賭: '
					WHEN sptl_Old.AgentType = 'GAMBLERS' AND sptl_Old.CustType = 'BOSS' THEN
					N'幕老自賭: '
				END  
				+ sptl_Old.CustName + CASE WHEN sptl_Old.CustNickName <> N'' THEN N' (' + sptl_Old.CustNickName + N')' ELSE N'' END
				ELSE N'' 
		END -- End Of Case  2. 編輯操作人/客人
		-- 客人姓名 / 街客名稱
		WHEN sptlo.OperationType IN (16, 32) THEN
			sptl_Old.CustName + CASE WHEN sptl_Old.CustNickName <> N'' THEN N' (' + sptl_Old.CustNickName + N')' ELSE N'' END
		-- 客人特徵 / 街客特徵
		WHEN sptlo.OperationType IN (25, 33) THEN
			sptl_Old.CustRemark
		-- 出生日期 
		WHEN sptlo.OperationType = 17 THEN 
			CAST( sptl_Old.CustBirthDate AS NVARCHAR(10))
		-- 入場編號
		WHEN sptlo.OperationType = 28 THEN
			CAST(sptl_Old.AdmissionID AS NVARCHAR(30))
		-- 升紅(萬)
		WHEN sptlo.OperationType = 4 THEN 
			FORMAT(sptl_Old.TableUpAmt / 10000, '0.####')
		-- 訊息備註
		WHEN sptlo.OperationType = 15 THEN
			sptl_Old.SMSRemark
		-- 內部備註
		WHEN sptlo.OperationType = 14 THEN
			sptl_Old.Remark
		-- 本金
		WHEN sptlo.OperationType = 5 THEN
			sptl_Old.CapitalRemark
		-- 離枱
		WHEN sptlo.OperationType = 13 THEN 
			sptl_Old.LeaveRemark
		-- 轉碼數
		WHEN sptlo.OperationType = 8 THEN
			FORMAT(sptl_Old.RollingAmt / 10000, '0.####')
		-- 本日上下數
		WHEN sptlo.OperationType = 7 THEN
			FORMAT(sptl_Old.WinLoss / 10000, '0.####') 
		-- 入場時間
		WHEN sptlo.OperationType = 30 THEN
			FORMAT( sptl_Old.StartDT, 'yyyy-MM-dd HH:mm')
		-- 離場時間
		WHEN sptlo.OperationType = 31 THEN
			ISNULL(FORMAT( sptl_Old.EndDT, 'yyyy-MM-dd HH:mm'), N'-')
		-- 下更離場
		WHEN sptlo.OperationType = 29 THEN
			CASE
				WHEN sptl_Old.IsNextShiftCheckOut = 'Y' THEN
				N'是'
				ELSE 
				N'否'
				END
		-- 修改入埸更期
		WHEN sptlo.OperationType = 21 THEN
			CAST( sptl_Old.PitDate AS NVARCHAR(10))
		-- 客人備註
		WHEN sptlo.OperationType = 23 THEN
			sptl_Old.CustomerRemark
		-- 枱面數
		WHEN sptlo.OperationType = 6 THEN
			FORMAT( sptl_Old.TableAmt / 10000, '0.####')
		-- 下更入場
		WHEN sptlo.OperationType = 37 THEN
			CASE
				WHEN sptl_Old.IsNextShiftCheckIn = 'Y' THEN
				N'是'
				ELSE 
				N'否'
				END
		-- 場面備註
		WHEN sptlo.OperationType = 38 THEN
			sptl_Old.PitRemark
		ELSE 
			N'-'
	END AS Oldvalue,
	-----------------------------------------------------------
	CASE 
		-- 1. 新增客人場面記錄, 離場及重新入場記錄, 確認更改座位, 拒絕/取消更改座位
		WHEN sptlo.OperationType IN ( 2, 3, 9, 10, 12, 19, 20 ) THEN
			N'-'
		-- 2. 編輯操作人/客人
		WHEN sptlo.OperationType = 18 THEN
			CASE 
				-- AUTH + CUST / AUTH + (OWNER/BOSS)
				WHEN (sptl.AgentType = 'AGENT' AND sptl.PitAuthType <> 'NONE') OR (sptl.AgentType = 'GAMBLERS' AND sptl.PitAuthType = 'AUTH') THEN 
				N'操作人: ' + sptl.AuthName
				WHEN sptl.AgentType = 'GAMBLERS' AND sptl.PitAuthType <> 'AUTH'  THEN 
				N'戶主幕老自賭: ' + sptl.CustName + CASE WHEN sptl.CustNickName <> N'' THEN N' (' + sptl.CustNickName + N')' ELSE N'' END
				ELSE N'' 
			END 
			+
			CASE 
				WHEN sptl.PitAuthType IN ('AUTH','OWNER','BOSS') THEN 
				N'(' + 
				CASE 
					WHEN sptl.PitAuthType = 'AUTH' THEN
					N'授權人'
					WHEN sptl.PitAuthType = 'OWNER' THEN
					N'戶主'
					WHEN sptl.PitAuthType = 'BOSS' THEN
					N'幕老'
				END
				+ N')'
				ELSE
				N''
			END
			+ 
			CASE 
			-- AUTH + CUST / AUTH + (OWNER/BOSS) / CUST
			WHEN sptl.AgentType = 'AGENT'  OR (sptl.AgentType = 'GAMBLERS' AND sptl.PitAuthType = 'AUTH') THEN 
				CASE 
					WHEN sptl.PitAuthType <> 'NONE' THEN  
					N' | ' 
					ELSE 
					N'' 
				END +
				CASE 
					WHEN sptl.AgentType = 'AGENT' AND sptl.CustType = 'CUST' THEN
					N'實名客人: '
					WHEN sptl.AgentType = 'AGENT' AND sptl.CustType = 'WALKIN' THEN
					N'街客: '
					WHEN sptl.AgentType = 'GAMBLERS' AND sptl.CustType = 'OWNER' THEN
					N'戶主自賭: '
					WHEN sptl.AgentType = 'GAMBLERS' AND sptl.CustType = 'BOSS' THEN
					N'幕老自賭: '
				END  
				+ sptl.CustName + CASE WHEN sptl.CustNickName <> N'' THEN N' (' + sptl.CustNickName + N')' ELSE N'' END
				ELSE N'' 
		END  -- End Of Case  2. 編輯操作人/客人
		-- 客人姓名 / 街客名稱
		WHEN sptlo.OperationType IN (16, 32) THEN
			sptl.CustName + CASE WHEN sptl.CustNickName <> N'' THEN N' (' + sptl.CustNickName + N')' ELSE N'' END
		-- 客人特徵 / 街客特徵
		WHEN sptlo.OperationType IN (25, 33) THEN
			sptl.CustRemark
		-- 出生日期 
		WHEN sptlo.OperationType = 17 THEN 
			CAST( sptl.CustBirthDate AS NVARCHAR(10))
		-- 入場編號
		WHEN sptlo.OperationType = 28 THEN
			CAST(sptl.AdmissionID AS NVARCHAR(30))
		-- 升紅(萬)
		WHEN sptlo.OperationType = 4 THEN 
			FORMAT( sptl.TableUpAmt / 10000, '0.####')
		-- 訊息備註
		WHEN sptlo.OperationType = 15 THEN
			sptl.SMSRemark
		-- 內部備註
		WHEN sptlo.OperationType = 14 THEN
			sptl.Remark
		-- 本金
		WHEN sptlo.OperationType = 5 THEN
			sptl.CapitalRemark
		-- 離枱
		WHEN sptlo.OperationType = 13 THEN 
			sptl.LeaveRemark
		-- 轉碼數
		WHEN sptlo.OperationType = 8 THEN
			FORMAT(sptl.RollingAmt / 10000, '0.####')
		-- 本日上下數
		WHEN sptlo.OperationType = 7 THEN
			FORMAT(sptl.WinLoss / 10000, '0.####')
		-- 入場時間
		WHEN sptlo.OperationType = 30 THEN
			FORMAT( sptl.StartDT, 'yyyy-MM-dd HH:mm')
		-- 離場時間
		WHEN sptlo.OperationType = 31 THEN
			ISNULL(FORMAT( sptl.EndDT, 'yyyy-MM-dd HH:mm'), N'-')
		-- 下更離場
		WHEN sptlo.OperationType = 29 THEN
			CASE	
				WHEN sptl.IsNextShiftCheckOut = 'Y' THEN
				N'是'
				ELSE 
				N'否'
				END
		-- 修改入埸更期
		WHEN sptlo.OperationType = 21 THEN
			CAST( sptl.PitDate AS NVARCHAR(10))
		-- 客人備註
		WHEN sptlo.OperationType = 23 THEN
			sptl.CustomerRemark
		-- 枱面數
		WHEN sptlo.OperationType = 6 THEN
			FORMAT(sptl.TableAmt / 10000, '0.####')
		-- 下更入場
		WHEN sptlo.OperationType = 37 THEN
			CASE
				WHEN sptl.IsNextShiftCheckIn = 'Y' THEN
				N'是'
				ELSE 
				N'否'
				END
		-- 場面備註
		WHEN sptlo.OperationType = 38 THEN
			sptl.PitRemark
		ELSE 
			N'-'
	END AS NewValue,
	sptl.UpdDT,
	sptl.InputType,
	sptl.UpdBy

	FROM #sPitTranLog AS sptl
	INNER JOIN #sPitTranLogOperation AS sptlo
		ON sptl.step = sptlo.Step AND sptl.PitTranRID = sptlo.PitTranRID
	LEFT JOIN #sPitTranLog AS sptl_Old
		ON sptl.PitTranRID = sptl_Old.PitTranRID AND sptl.Step = sptl_Old.step + 1
	-- LEFT JOIN RollsMary.dbo.mLookUp AS mluOld ON sptl_Old.OperateType = mluOld.wCode AND mluOld.wType = 'STAGE_OPER_TYPE'
	WHERE 
	sptlo.OperationType NOT IN (1, 11, 22, 24, 26, 27, 34, 35, 36) -- exclude type
	





	-- 14. 枱號+位置 (1) 如果係上面個INSERT JOIN mTable 會有好多多餘READ,所以分開INSERT
	INSERT INTO #sPitTranLogResult
	(
	    PitTranRID,
	    OperationTypeDisplay, -- 項目
	    ChangeTypeDisplay,
	    OldValue,
	    NewValue,
	    UpdDT,
	    InputType,
	    UpdBy
	)
	SELECT
	sptl.PitTranRID,
	N'枱號+位置' AS OperationTypeDisplay,
	N'改' AS ChangeTypeDisplay,
	-- 枱號+位置	
	CASE 
		WHEN mtOld.wTableCName IS NOT NULL THEN 
		mtOld.wTableCName + ' (' + CASE WHEN sptl_Old.SeatType = 'SIT' THEN CAST(sptl_Old.SeatID AS VARCHAR(1)) ELSE N'企' END + ')' 
		ELSE N'-' 
	END AS OldValue,
	CASE 
		WHEN mtNew.wTableCName IS NOT NULL THEN 
		mtNew.wTableCName + ' (' + CASE WHEN sptl.SeatType = 'SIT' THEN CAST(sptl.SeatID AS VARCHAR(1)) ELSE N'企' END + ')' 
		ELSE N'-' 
	END AS NewValue,
	sptl.UpdDT,
	sptl.InputType,
	sptl.UpdBy
	FROM #sPitTranLog AS sptl
	INNER JOIN #sPitTranLogOperation AS sptlo
		ON sptl.step = sptlo.Step AND sptl.PitTranRID = sptlo.PitTranRID
	INNER JOIN #sPitTranLog AS sptl_Old
		ON sptl.PitTranRID = sptl_Old.PitTranRID AND sptl.Step = sptl_Old.step + 1
	LEFT JOIN RollsMary.dbo.mTable mtNew 
		ON mtNew.RowID = sptl.TableRID
	LEFT JOIN RollsMary.dbo.mTable mtOld 
		ON mtOld.RowID = sptl_Old.TableRID
	WHERE 
	sptlo.OperationType = 1
	
	-- SELECT * FROM #sPitTranLogResult AS sptlr
	---------------------------------------------------------------------------------------------------------------
	-- 7. 證件類型 (26)
	

	INSERT INTO #sRawIDs
	(
	    RowID,
	    ID_Old,
	    ID_New
	)
	SELECT
    sptl.RowID,
	sptl_Old.ID AS ID_Old,
	sptl.ID AS ID_New
	FROM #sPitTranLog AS sptl
	INNER JOIN #sPitTranLogOperation AS sptlo
		ON sptl.step = sptlo.Step AND sptl.PitTranRID = sptlo.PitTranRID
	INNER JOIN #sPitTranLog AS sptl_Old
		ON sptl.PitTranRID = sptl_Old.PitTranRID AND sptl.Step = sptl_Old.step + 1
	WHERE 
	sptlo.OperationType = 26

	
	-- insert old parsed
	;WITH cteOldIDs AS (
		SELECT 
		cid.RowID,
		value AS ID
		FROM #sRawIDs cid
		CROSS APPLY STRING_SPLIT(cid.ID_Old, N'、')

	)
	INSERT INTO #sParsedIDs
	(
	    RowID,
	    RecType,
	    IDType,
	    IDNo
	)
	SELECT
	coid.RowID,
	'OLD' AS RecType,
	LEFT(coid.ID, CHARINDEX(':',coid.ID)-1) AS IDType,
	RIGHT(coid.ID, LEN(coid.ID) - CHARINDEX(':',coid.ID) ) AS IDNo
	FROM cteOldIDs AS coid

	-- insert new parsed
	;WITH cteNewIDs AS (
		SELECT 
		cid.RowID,
		value AS ID
		FROM #sRawIDs cid
		CROSS APPLY STRING_SPLIT(cid.ID_New, N'、')
	)
	INSERT INTO #sParsedIDs
	(
		RowID,
	    RecType,
	    IDType,
	    IDNo
	)
	SELECT
	cnid.RowID,
	'NEW' AS RecType,
	LEFT(cnid.ID, CHARINDEX(':',cnid.ID)-1) AS IDType,
	RIGHT(cnid.ID, LEN(cnid.ID) - CHARINDEX(':',cnid.ID) ) AS IDNo
	FROM cteNewIDs AS cnid
	
	-- 拎IDTYPE 名
	UPDATE spid
	SET
	IDType = lui.Title
	FROM #sParsedIDs spid
	INNER JOIN dbo.LookUpItem AS lui 
		ON spid.IDType = lui.RecCode
	WHERE 
	lui.RecType = 'PIT_PASSPTTYPE' AND lui.RecStatus = 'A'

	-- SELECT * FROM #sParsedIDs

	-- get insert operations
	;WITH cteInserted AS (
		SELECT
		newPar.RowID,
		N'-' AS OldValue,
		newPar.IDType + N':' + newPar.IDNo AS NewValue 
		FROM #sParsedIDs newPar
		LEFT JOIN #sParsedIDs oldPar
			ON newPar.RowID = oldPar.RowID
			AND oldPar.RecType = 'OLD'
			AND newPar.IDType = oldPar.IDType
		WHERE
        newPar.RecType = 'NEW'
		AND 
        oldPar.RowID IS NULL
	)
	INSERT INTO #sPitTranLogResult
	(
	    PitTranRID,
	    OperationTypeDisplay,
	    ChangeTypeDisplay,
	    OldValue,
	    NewValue,
	    UpdDT,
	    InputType,
	    UpdBy
	)
	SELECT
	sptl.PitTranRID,
	N'證件類型' AS OperationTypeDisplay,
	N'增' AS ChangeTypeDisplay,
	ci.OldValue,
	ci.NewValue,
	sptl.UpdDT,
	sptl.InputType,
	sptl.UpdBy
	FROM #sPitTranLog AS sptl
	INNER JOIN cteInserted AS ci
		ON sptl.RowID = ci.RowID

	-- get update operations
	;WITH cteUpdated AS (
		SELECT
		newPar.RowID,
		oldPar.IDType + N':' + oldPar.IDNo AS OldValue,
		newPar.IDType + N':' + newPar.IDNo AS NewValue
		FROM #sParsedIDs AS newPar
		INNER JOIN #sParsedIDs AS oldPar
			ON newPar.RowID = oldPar.RowID
			AND  newPar.IDType = oldPar.IDType
		WHERE 
		oldPar.IDNo <> newPar.IDNo
		AND oldPar.RecType = 'OLD'
		AND newPar.RecType = 'NEW'
	)
	INSERT INTO #sPitTranLogResult
	(
	    PitTranRID,
	    OperationTypeDisplay,
	    ChangeTypeDisplay,
	    OldValue,
	    NewValue,
	    UpdDT,
	    InputType,
	    UpdBy
	)
	SELECT
	sptl.PitTranRID,
	N'證件類型' AS OperationTypeDisplay,
	N'改' AS ChangeTypeDisplay,
	cu.OldValue,
	cu.NewValue,
	sptl.UpdDT,
	sptl.InputType,
	sptl.UpdBy
	FROM #sPitTranLog AS sptl
	INNER JOIN cteUpdated AS cu
		ON sptl.RowID = cu.RowID

	;WITH cteDeleted AS (
		SELECT
        oldPar.RowID,
		oldPar.IDType + N':' + oldPar.IDNo AS OldValue,
		N'-' AS NewValue
		FROM #sParsedIDs oldPar
		LEFT JOIN #sParsedIDs newPar
			ON newPar.RowID = oldPar.RowID
			AND newPar.RecType = 'NEW'
			AND  newPar.IDType = oldPar.IDType
		WHERE
		oldPar.RecType = 'OLD'
		AND
		newPar.RowID IS NULL
	)
	INSERT INTO #sPitTranLogResult
	(
	    PitTranRID,
	    OperationTypeDisplay,
	    ChangeTypeDisplay,
	    OldValue,
	    NewValue,
	    UpdDT,
	    InputType,
	    UpdBy
	)
	SELECT
	sptl.PitTranRID,
	N'證件類型' AS OperationTypeDisplay,
	N'刪' AS ChangeTypeDisplay,
	cd.OldValue,
	cd.NewValue,
	sptl.UpdDT,
	sptl.InputType,
	sptl.UpdBy
	FROM #sPitTranLog AS sptl
	INNER JOIN cteDeleted AS cd
		ON sptl.RowID = cd.RowID
	
	-- SELECT * FROM #sPitTranLogResult AS sptlr WHERE sptlr.OperationTypeDisplay = N'證件類型'

	------------------------------------------------------------------------------------------------------
	-- 10. 聯絡方式 (22)

	INSERT INTO #sRawContacts
	(
	    RowID,
	    Contact_Old,
	    Contact_New
	)
	SELECT
    sptl.RowID,
	sptl_Old.Contact AS Contact_Old,
	sptl.Contact AS Contact_New
	FROM #sPitTranLog AS sptl
	INNER JOIN #sPitTranLogOperation AS sptlo
		ON sptl.step = sptlo.Step AND sptl.PitTranRID = sptlo.PitTranRID
	INNER JOIN #sPitTranLog AS sptl_Old
		ON sptl.PitTranRID = sptl_Old.PitTranRID AND sptl.Step = sptl_Old.step + 1
	WHERE 
	sptlo.OperationType = 22

	-- SELECT * FROM #sRawContacts

	-- insert old parsed
	;WITH cteOldContacts AS (
		SELECT 
		cid.RowID,
		value AS Contact
		FROM #sRawContacts cid
		CROSS APPLY STRING_SPLIT(cid.Contact_Old, N'、')
		WHERE cid.Contact_Old <> N''

	)
	INSERT INTO #sParsedContacts
	(
	    RowID,
	    RecType,
	    ExtType,
	    ExtValue
	)
	SELECT
	coc.RowID,
	'OLD' AS RecType,
	LEFT(coc.Contact, CHARINDEX(':',coc.Contact)-1) AS ExtType,
	RIGHT(coc.Contact, LEN(coc.Contact) - CHARINDEX(':',coc.Contact) ) AS ExtValue
	FROM cteOldContacts AS coc

	-- insert new parsed
	;WITH cteNewContacts AS (
		SELECT 
		cid.RowID,
		value AS Contact
		FROM #sRawContacts cid
		CROSS APPLY STRING_SPLIT(cid.Contact_New, N'、')
		WHERE cid.Contact_New <> N'' 
	)
	INSERT INTO #sParsedContacts
	(
		RowID,
	    RecType,
	    ExtType,
	    ExtValue
	)
	SELECT
	cnc.RowID,
	'NEW' AS RecType,
	LEFT(cnc.Contact, CHARINDEX(':',cnc.Contact)-1) AS ExtType,
	RIGHT(cnc.Contact, LEN(cnc.Contact) - CHARINDEX(':',cnc.Contact) ) AS ExtValue
	FROM cteNewContacts AS cnc


	-- get title
	UPDATE spc
	SET
	spc.ExtType = CASE 
						WHEN spc.ExtType = 'EMAIL' THEN N'電郵'
						WHEN spc.ExtType = 'QQ' THEN N'QQ'
						WHEN spc.ExtType = 'WHATSAPP' THEN N'WhatsApp'
						WHEN spc.ExtType = 'TEL' THEN N'電話號碼'
						WHEN spc.ExtType = 'WECHAT' THEN N'微信'
						WHEN spc.ExtType = 'LINE' THEN N'Line'
						END
	FROM #sParsedContacts spc

	-- get insert operations
	;WITH cteInsertedContact AS (
		SELECT
		newPar.RowID,
		N'-' AS OldValue,
		newPar.ExtType + N':' + newPar.ExtValue AS NewValue 
		FROM #sParsedContacts newPar
		LEFT JOIN #sParsedContacts oldPar
			ON newPar.RowID = oldPar.RowID
			AND oldPar.RecType = 'OLD'
			AND newPar.ExtType = oldPar.ExtType
		WHERE
        newPar.RecType = 'NEW'
		AND 
        oldPar.RowID IS NULL
	)
	INSERT INTO #sPitTranLogResult
	(
	    PitTranRID,
	    OperationTypeDisplay,
	    ChangeTypeDisplay,
	    OldValue,
	    NewValue,
	    UpdDT,
	    InputType,
	    UpdBy
	)
	SELECT
	sptl.PitTranRID,
	N'聯絡方式' AS OperationTypeDisplay,
	N'增' AS ChangeTypeDisplay,
	cic.OldValue,
	cic.NewValue,
	sptl.UpdDT,
	sptl.InputType,
	sptl.UpdBy
	FROM #sPitTranLog AS sptl
	INNER JOIN cteInsertedContact AS cic
		ON sptl.RowID = cic.RowID

	-- get update operations
	;WITH cteUpdatedContact AS (
		SELECT
		newPar.RowID,
		oldPar.ExtType + N':' + oldPar.ExtValue AS OldValue,
		newPar.ExtType + N':' + newPar.ExtValue AS NewValue
		FROM #sParsedContacts AS newPar
		INNER JOIN #sParsedContacts AS oldPar
			ON newPar.RowID = oldPar.RowID
			AND  newPar.ExtType = oldPar.ExtType
		WHERE 
		oldPar.ExtValue <> newPar.ExtValue
		AND oldPar.RecType = 'OLD'
		AND newPar.RecType = 'NEW'
	)
	INSERT INTO #sPitTranLogResult
	(
	    PitTranRID,
	    OperationTypeDisplay,
	    ChangeTypeDisplay,
	    OldValue,
	    NewValue,
	    UpdDT,
	    InputType,
	    UpdBy
	)
	SELECT
	sptl.PitTranRID,
	N'聯絡方式' AS OperationTypeDisplay,
	N'改' AS ChangeTypeDisplay,
	cuc.OldValue,
	cuc.NewValue,
	sptl.UpdDT,
	sptl.InputType,
	sptl.UpdBy
	FROM #sPitTranLog AS sptl
	INNER JOIN cteUpdatedContact AS cuc
		ON sptl.RowID = cuc.RowID


	;WITH cteDeletedContact AS (
		SELECT
        oldPar.RowID,
		oldPar.ExtType + N':' + oldPar.ExtValue AS OldValue,
		N'-' AS NewValue
		FROM #sParsedContacts oldPar
		LEFT JOIN #sParsedContacts newPar
			ON newPar.RowID = oldPar.RowID
			AND newPar.RecType = 'NEW'
			AND  newPar.ExtType = oldPar.ExtType
		WHERE
		oldPar.RecType = 'OLD'
		AND
		newPar.RowID IS NULL
	)
	INSERT INTO #sPitTranLogResult
	(
	    PitTranRID,
	    OperationTypeDisplay,
	    ChangeTypeDisplay,
	    OldValue,
	    NewValue,
	    UpdDT,
	    InputType,
	    UpdBy
	)
	SELECT
	sptl.PitTranRID,
	N'聯絡方式' AS OperationTypeDisplay,
	N'刪' AS ChangeTypeDisplay,
	cdc.OldValue,
	cdc.NewValue,
	sptl.UpdDT,
	sptl.InputType,
	sptl.UpdBy
	FROM #sPitTranLog AS sptl
	INNER JOIN cteDeletedContact AS cdc
		ON sptl.RowID = cdc.RowID
	------------

	-- 33. 國藉 (27)
	INSERT INTO #sPitTranLogResult
	(
	    PitTranRID,
	    OperationTypeDisplay, -- 項目
	    ChangeTypeDisplay,
	    OldValue,
	    NewValue,
	    UpdDT,
	    InputType,
	    UpdBy
	)
	SELECT
    sptl.PitTranRID,
	N'國藉' AS OperationTypeDisplay,
	N'改' AS ChangeTypeDisplay,
	CASE 
		WHEN mc_Old.wCName IS NOT NULL THEN
			mc_Old.wCName + 
			CASE WHEN prov_Old.wCName IS NOT NULL THEN 
				N' > ' + prov_Old.wCName + 
				CASE WHEN city_Old.wCName IS NOT NULL THEN
					N' > ' + city_Old.wCName + CASE WHEN county_Old.wCName IS NOT NULL THEN
						N' > ' + county_Old.wCName
					ELSE
					N''
					END
				ELSE 
				N''
				END
			ELSE 
				N''
			END 
	ELSE 
	N'-' 
	END AS OldValue,
	------
	CASE 
		WHEN mc.wCName IS NOT NULL THEN
			mc.wCName + 
			CASE WHEN prov.wCName IS NOT NULL THEN 
				N' > ' + prov.wCName + 
				CASE WHEN city.wCName IS NOT NULL THEN
					N' > ' + city.wCName + CASE WHEN county.wCName IS NOT NULL THEN
						N' > ' + county.wCName
					ELSE
					N''
					END
				ELSE 
				N''
				END
			ELSE 
				N''
			END 
	ELSE 
	N'-' 
	END AS NewValue,
	sptl.UpdDT,
	sptl.InputType,
	sptl.UpdBy
	FROM #sPitTranLog AS sptl
	INNER JOIN #sPitTranLogOperation AS sptlo
		ON sptl.step = sptlo.Step AND sptl.PitTranRID = sptlo.PitTranRID
	INNER JOIN #sPitTranLog AS sptl_Old
		ON sptl.PitTranRID = sptl_Old.PitTranRID AND sptl.Step = sptl_Old.step + 1
	INNER JOIN #sCountry AS mc
		ON sptl.Nationality = mc.wCountryCode
	LEFT JOIN #sCountryDtl AS prov
		ON sptl.ProvinceCode = prov.wCountryDtlCode
		AND mc.wCountryCode = 'CHN'
	LEFT JOIN #sCountryDtl AS city
		ON sptl.CityCode = city.wCountryDtlCode
		AND mc.wCountryCode = 'CHN'
	LEFT JOIN #sCountryDtl AS County
		ON sptl.CountyCode = County.wCountryDtlCode
		AND mc.wCountryCode = 'CHN'
	LEFT JOIN #sCountry AS mc_Old
		ON sptl_Old.Nationality = mc_Old.wCountryCode
	LEFT JOIN #sCountryDtl AS prov_Old
		ON sptl_Old.ProvinceCode = prov_Old.wCountryDtlCode
		AND mc_Old.wCountryCode = 'CHN'
	LEFT JOIN #sCountryDtl AS city_Old
		ON sptl_Old.CityCode = city_Old.wCountryDtlCode
		AND mc_Old.wCountryCode = 'CHN'
	LEFT JOIN #sCountryDtl AS County_Old
		ON sptl_Old.CountyCode = county_Old.wCountryDtlCode
		AND mc_Old.wCountryCode = 'CHN'
	WHERE 
	sptlo.OperationType = 27

	-- 34. 修改前上下數 , 35. 修改前枱面數
	;WITH cteOldPitTranRoll AS (
		SELECT
		ROW_NUMBER() OVER (PARTITION BY sptl.RowID, osptl.PitTranRollPitDate ORDER BY osptl.Step Desc) AS RowNum,
        sptl.RowID,
		sptl.step,
		osptl.step AS OldStep,
		osptl.PitTranRollPitDate,
		osptl.WinLossOld,
		osptl.TableAmtOld
		FROM #sPitTranLog AS sptl
		INNER JOIN #sPitTranLog AS osptl
			ON osptl.PitTranRID = sptl.PitTranRID 
		WHERE
        sptl.step > osptl.step
		AND 
		sptl.PittranRollPitDate = osptl.PittranRollPitDate
		AND 
		sptl.PittranRollPitDate IS NOT NULL
		AND 
		(sptl.OperationType LIKE '%34%' OR sptl.OperationType LIKE '%35%')
	) 
	-- SELECT * FROM cteOldPitTranRoll
	INSERT INTO #sPitTranLogResult
	(
	    PitTranRID,
	    OperationTypeDisplay, -- 項目
	    ChangeTypeDisplay,
	    OldValue,
	    NewValue,
	    UpdDT,
	    InputType,
	    UpdBy
	)
	SELECT
	sptl.PitTranRID,
	CASE 
		WHEN sptlo.OperationType = 34 THEN
			N'修改前上下數'
		WHEN sptlo.OperationType = 35 THEN
			N'修改前枱面數'
	END AS OperationTypeDisplay,
	N'改' AS ChangeTypeDisplay,
	CASE 
		WHEN sptlo.OperationType = 34 THEN
			FORMAT(coptr.WinLossOld / 10000, '0.####')
		WHEN sptlo.OperationType = 35 THEN
			FORMAT(coptr.TableAmtOld / 10000, '0.####')
	END	AS OldValue,
	CASE 
		WHEN sptlo.OperationType = 34 THEN
			FORMAT(sptl.WinLossOld / 10000, '0.####')
		WHEN sptlo.OperationType = 35 THEN
			FORMAT(sptl.TableAmtOld / 10000, '0.####')
	END AS NewValue,
	sptl.UpdDT,
	sptl.InputType,
	sptl.UpdBy
	FROM #sPitTranLog AS sptl
	INNER JOIN #sPitTranLogOperation AS sptlo
		ON sptl.step = sptlo.Step AND sptl.PitTranRID = sptlo.PitTranRID
	INNER JOIN cteOldPitTranRoll AS coptr
		ON sptl.RowID = coptr.RowID
		AND sptl.PitTranRollPitDate = coptr.PitTranRollPitDate
	WHERE
    sptlo.OperationType IN (34, 35) 
	AND
    coptr.RowNum = 1


	-- 36. 營運類型
	INSERT INTO #sPitTranLogResult
	(
	    PitTranRID,
	    OperationTypeDisplay, -- 項目
	    ChangeTypeDisplay,
	    OldValue,
	    NewValue,
	    UpdDT,
	    InputType,
	    UpdBy
	)
	SELECT
	sptl.PitTranRID,
	N'營運類型' AS OperationTypeDisplay,
	N'改' AS ChangeTypeDisplay,
	ISNULL(mluOld.wTitle, N'') AS OldValue,
	ISNULL(mlu.wTitle, N'') AS NewValue,
	sptl.UpdDT,
	sptl.InputType,
	sptl.UpdBy
	FROM #sPitTranLog AS sptl
	INNER JOIN #sPitTranLogOperation AS sptlo
		ON sptl.step = sptlo.Step AND sptl.PitTranRID = sptlo.PitTranRID
	INNER JOIN #sPitTranLog AS sptl_Old
		ON sptl.PitTranRID = sptl_Old.PitTranRID AND sptl.Step = sptl_Old.step + 1
	LEFT JOIN RollsMary.dbo.mLookUp AS mluOld 
		ON sptl_Old.OperateType = mluOld.wCode AND mluOld.wType = 'STAGE_OPER_TYPE'
	LEFT JOIN RollsMary.dbo.mLookUp AS mlu
		ON sptl.OperateType = mlu.wCode AND mlu.wType = 'STAGE_OPER_TYPE'
	WHERE sptlo.OperationType = 36


	-- 24. 賭場會籍
	;WITH cteMemberClubCode AS (
		SELECT 
		sptl.RowID,
		LEFT(sptl.MemberClubCode, CHARINDEX('-',sptl.MemberClubCode)-1) AS MemberClubCode,
		RIGHT(sptl.MemberClubCode, LEN(sptl.MemberClubCode) - CHARINDEX('-',sptl.MemberClubCode) ) AS MemberCodeID
		FROM #sPitTranLog AS sptl
		WHERE sptl.MemberClubCode <> N''
	),
	cteMemberClubCodeParsed AS (
		SELECT
        cmcc.RowID,
		CASE	WHEN  cmcc.MemberClubCode = 'OTHERS' THEN 
				N'其他-' + cmcc.MemberCodeID
				ELSE 
					CASE 
					WHEN mlu.wTitle IS NOT NULL THEN
						mlu.wTitle + N'-' + cmcc.MemberCodeID 
					ELSE 
					N''
					END
		END AS MemberClubCode
		FROM cteMemberClubCode cmcc
		LEFT JOIN RollsMary.dbo.mLookUp AS mlu
		ON cmcc.MemberClubCode = mlu.wCode AND mlu.wType = 'MEMBERSHIP_CLUB'
	)
	INSERT INTO #sPitTranLogResult
	(
	    PitTranRID,
	    OperationTypeDisplay, -- 項目
	    ChangeTypeDisplay,
	    OldValue,
	    NewValue,
	    UpdDT,
	    InputType,
	    UpdBy
	)
	SELECT
	sptl.PitTranRID,
	N'賭場會籍' AS OperationTypeDisplay,
	N'改' AS ChangeTypeDisplay,
	ISNULL(cmccp_Old.MemberClubCode, N'不使用') AS OldValue,
	ISNULL(cmccp.MemberClubCode, N'不使用') AS NewValue,
	sptl.UpdDT,
	sptl.InputType,
	sptl.UpdBy
	FROM #sPitTranLog AS sptl
	INNER JOIN #sPitTranLogOperation AS sptlo
		ON sptl.step = sptlo.Step AND sptl.PitTranRID = sptlo.PitTranRID
	INNER JOIN #sPitTranLog AS sptl_Old
		ON sptl.PitTranRID = sptl_Old.PitTranRID AND sptl.Step = sptl_Old.step + 1
	LEFT JOIN cteMemberClubCodeParsed cmccp_Old
		ON cmccp_Old.RowID = sptl_Old.RowID
	LEFT JOIN cteMemberClubCodeParsed cmccp
		ON cmccp.RowID = sptl.RowID
	WHERE sptlo.OperationType = 24


	;WITH cteResult AS (
    	SELECT 
		sr.PitTranRID,
        sr.OperationTypeDisplay,
        sr.ChangeTypeDisplay,
        sr.OldValue,
        sr.NewValue,
        sr.UpdDT,
        sr.InputType,
        ISNULL(mu.wCName, N'') AS UpdByCName 
		FROM #sPitTranLogResult sr
		LEFT JOIN RollsMary.dbo.mUsr AS mu
			ON mu.RowID = sr.UpdBy
		
    ),
	cteCount AS (
    	SELECT RecordCount = COUNT(*) FROM cteResult
    )

	SELECT 
	cr.PitTranRID,
    cr.OperationTypeDisplay,
    cr.ChangeTypeDisplay,
    ISNULL(CASE WHEN cr.OldValue <> N'' THEN cr.OldValue ELSE N'-' END, N'-') AS OldValue,
    ISNULL(CASE WHEN cr.NewValue <> N'' THEN cr.NewValue ELSE N'-' END, N'-') AS NewValue,
    cr.UpdDT,
    cr.InputType,
    cr.UpdByCName,
	cc.RecordCount
	FROM cteResult cr, cteCount cc
    ORDER BY
    	cr.UpdDT
	OFFSET @sPageSize * (@sPageNum - 1) ROWS 
	FETCH NEXT @sPageSize ROWS ONLY;

	IF OBJECT_ID('tempdb..#sPitTranLog') IS NOT NULL
		DROP TABLE #sPitTranLog

	IF OBJECT_ID('tempdb..#sPitTranLogResult') IS NOT NULL
		DROP TABLE #sPitTranLogResult

	IF OBJECT_ID('tempdb..#sPitTranLogOperation') IS NOT NULL
		DROP TABLE #sPitTranLogOperation

	IF OBJECT_ID('tempdb..#sRawIDs') IS NOT NULL
		DROP TABLE #sRawIDs
	IF OBJECT_ID('tempdb..#sParsedIDs') IS NOT NULL
		DROP TABLE #sParsedIDs
	IF OBJECT_ID('tempdb..#sRawContacts') IS NOT NULL
		DROP TABLE #sRawContacts
	IF OBJECT_ID('tempdb..#sParsedContacts') IS NOT NULL
		DROP TABLE #sParsedContacts
	IF OBJECT_ID('tempdb..#sCountry') IS NOT NULL
		DROP TABLE #sCountry
	IF OBJECT_ID('tempdb..#sCountryDtl') IS NOT NULL
		DROP TABLE #sCountryDtl

END
GO
