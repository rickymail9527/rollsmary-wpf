SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetPitTranLogType]
(
/*
	版面: 
	Remark : Task #35630 日誌log 
	exec   [dbo].[fnGetPitTranLogType] N'<DataSet><Record RowID="0" PitTranRID="80000000010011" OperationType="9" UUID="20181129171441707_8000_PIT" PitAuthType="AUTH" AgentType="AGENT" TableRID="1000020030" SeatType="SIT" SeatID="6" SeatStatus="A" CapitalRemark="100C" LeaveRemark="" CurrCode="HKD" WinLoss="0" RollingAmt="0" TableAmt="0" TmpTableAmt="0" TableUpAmt="0" CustName="" FromFollowBy="0" ToFollowBy="0" OperateType="" Remark="" SMSRemark="" UpdBy="" UpdDT="2019-02-12 10:00:00.0000000" StartDT="" EndDT=""/></DataSet>',
				N'<DataSet><Record RowID="0" PitTranRID="80000000010011" OperationType="9" UUID="20181129171441707_8000_PIT" PitAuthType="AUTH" AgentType="AGENT" TableRID="1000020030" SeatType="SIT" SeatID="7" SeatStatus="A" CapitalRemark="100C" LeaveRemark="" CurrCode="HKD" WinLoss="0" RollingAmt="0" TableAmt="0" TmpTableAmt="0" TableUpAmt="0" CustName="" FromFollowBy="0" ToFollowBy="0" OperateType="" Remark="" SMSRemark="" UpdBy="" UpdDT="2019-02-12 00:00:00.0000000" StartDT="" EndDT=""/></DataSet>',
											   1,1, 'PitTranLog'
*/
    @pXmlNew	XML,
	@pXMLOrg	XML,
	@pNewIndex	INT,
	@pOrgIndex  INT,
	@pTableName  VARCHAR(100)
)
RETURNS VARCHAR(100)
AS
BEGIN

    DECLARE @sCount			INT = 0,
			@sIndex			INT = 1,
			@sLogType		VARCHAR(100) = '';
		
	DECLARE @sTableProperty TABLE(
		RowNum			INT  IDENTITY(1,1) ,
	    tableName		VARCHAR(100),
		propertyName	VARCHAR(50)
	);

	DECLARE @sFieldName VARCHAR(50),
	    @sNewVal  NVARCHAR(MAX),
		@sOrgVal  NVARCHAR(MAX)


	--eCustWinLossTran
	IF(@pTableName = 'PitTranLog') BEGIN
		--INSERT INTO @sTableProperty VALUES('PitTranLog','SeatType') 
		--INSERT INTO @sTableProperty VALUES('PitTranLog','SeatID') 
		--INSERT INTO @sTableProperty VALUES('PitTranLog','SeatStatus') 
		--INSERT INTO @sTableProperty VALUES('PitTranLog','TableRID') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','TableUpAmt') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','CapitalRemark') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','TableAmt') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','WinLoss') 		
		INSERT INTO @sTableProperty VALUES('PitTranLog','RollingAmt') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','PitAuthType') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','PitStatus') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','FromFollowBy') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','LeaveRemark') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','Remark') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','SMSRemark') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','CustNickName')
		INSERT INTO @sTableProperty VALUES('PitTranLog','CustName')
		-- INSERT INTO @sTableProperty VALUES('PitTranLog','CapitalAmt')
		INSERT INTO @sTableProperty VALUES('PitTranLog','ChangeSeatType')
		INSERT INTO @sTableProperty VALUES('PitTranLog','CustBirthDate')
		INSERT INTO @sTableProperty VALUES('PitTranLog','CustType')
		INSERT INTO @sTableProperty VALUES('PitTranLog','CustReferRID')
		INSERT INTO @sTableProperty VALUES('PitTranLog','AuthName')
		INSERT INTO @sTableProperty VALUES('PitTranLog','SPName')
		INSERT INTO @sTableProperty VALUES('PitTranLog','PitDate')
		INSERT INTO @sTableProperty VALUES('PitTranLog','CustomerRemark')
		INSERT INTO @sTableProperty VALUES('PitTranLog','MemberClubCode')
		INSERT INTO @sTableProperty VALUES('PitTranLog','CustRemark')
		INSERT INTO @sTableProperty VALUES('PitTranLog','ID')
		INSERT INTO @sTableProperty VALUES('PitTranLog','Nationality')	
		INSERT INTO @sTableProperty VALUES('PitTranLog','ProvinceCode')
		INSERT INTO @sTableProperty VALUES('PitTranLog','CityCode')
		INSERT INTO @sTableProperty VALUES('PitTranLog','CountyCode')
		INSERT INTO @sTableProperty VALUES('PitTranLog','AdmissionID')
		INSERT INTO @sTableProperty VALUES('PitTranLog','IsNextShiftCheckOut')
		INSERT INTO @sTableProperty VALUES('PitTranLog','Contact')
		INSERT INTO @sTableProperty VALUES('PitTranLog','StartDT')
		INSERT INTO @sTableProperty VALUES('PitTranLog','EndDT')
		-- INSERT INTO @sTableProperty VALUES('PitTranLog','PitTranRollPitDate')
		INSERT INTO @sTableProperty VALUES('PitTranLog','WinLossOld')
		INSERT INTO @sTableProperty VALUES('PitTranLog','TableAmtOld')
		INSERT INTO @sTableProperty VALUES('PitTranLog','OperateType')
		INSERT INTO @sTableProperty VALUES('PitTranLog','IsNextShiftCheckIn')
		INSERT INTO @sTableProperty VALUES('PitTranLog','PitRemark')
	END

	IF @pXmlNew IS NULL
		RETURN '';
	
		/*  wOperationType:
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

	IF @pTableName = 'PitTranLog' BEGIN    
	
		SELECT @sCount = COUNT(0) FROM @sTableProperty;
		WHILE @sIndex <= @sCount BEGIN
	
			SELECT @sFieldName = propertyName ,@sNewVal = '' FROM @sTableProperty WHERE RowNum = @sIndex
		
			SELECT @sNewVal =  @pXmlNew.value('(/*/*[sql:variable("@pNewIndex")]/@*[local-name()=sql:variable("@sFieldName")])[1]' , 'nvarchar(max)')
			SELECT @sOrgVal =  @pXMLOrg.value('(/*/*[sql:variable("@pOrgIndex")]/@*[local-name()=sql:variable("@sFieldName")])[1]' , 'nvarchar(max)');
			

			DECLARE 
					@sOldSeaID NVARCHAR(MAX),
					@sNewSeaID NVARCHAR(MAX),
					@sOldTableRID NVARCHAR(MAX),
					@sNewTableRID NVARCHAR(MAX),
					@sOldCustReferRID BIGINT,
					@sNewCustReferRID BIGINT,
					@sSPName varchar(100),
					@sCustType VARCHAR(10),
					@sOldPitTranRollPitDate DATE,
					@sNewPitTranRollPitDate DATE
					--,
					-- @SeatIDFieldName VARCHAR(20) = 'SeatID'

					SELECT @sNewSeaID =  @pXmlNew.value('(/DataSet/Record/@SeatID)[1]' , 'nvarchar(max)')
					SELECT @sOldSeaID =  @pXMLOrg.value('(/DataSet/Record/@SeatID)[1]' , 'nvarchar(max)');

					SELECT @sOldTableRID =  @pXmlNew.value('(/DataSet/Record/@TableRID)[1]' , 'nvarchar(max)')
					SELECT @sNewTableRID =  @pXMLOrg.value('(/DataSet/Record/@TableRID)[1]' , 'nvarchar(max)');

					SELECT @sNewCustReferRID = @pXmlNew.value('(/DataSet/Record/@CustReferRID)[1]' , 'bigint')
					SELECT @sOldCustReferRID = @pXMLOrg.value('(/DataSet/Record/@CustReferRID)[1]' , 'bigint')

					SELECT @sSPName = @pXMLNew.value('(/DataSet/Record/@SPName)[1]' , 'varchar(100)')
					SELECT @sCustType = @pXmlNew.value('(/DataSet/Record/@CustType)[1]' , 'varchar(10)')

					SELECT @sNewPitTranRollPitDate = @pXmlNew.value('(/DataSet/Record/@PitTranRollPitDate)[1]' , 'date')
					SELECT @sOldPitTranRollPitDate = @pXMLOrg.value('(/DataSet/Record/@PitTranRollPitDate)[1]' , 'date')
				

			IF(@sFieldName <> 'RowID' AND @sFieldName IS NOT NULL) BEGIN
				IF @sFieldName = 'ChangeSeatType' AND (ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal, '') OR @sNewSeaID <> @sOldSeaID OR @sOldTableRID <> @sNewTableRID) BEGIN					
					IF @sNewVal = 'A' BEGIN -- 普通Assign位置
						SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '1' 
					END
					IF @sNewVal = 'C' BEGIN --  確認新座位
						SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '2' 
					END
					IF @sNewVal IN ('R', 'B')  BEGIN --  拒絕/ 取消轉枱
						SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '3' 
					END
				END
				ELSE IF @sFieldName = 'TableUpAmt' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '4'  
				END          
				ELSE IF @sFieldName = 'CapitalRemark' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'')  BEGIN								
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '5'  					
				END
				ELSE IF @sFieldName = 'TableAmt' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					IF ISNULL(@sNewVal,'') <> ''	BEGIN	
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '6'  
					END
				END
				ELSE IF @sFieldName = 'WinLoss' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '7'  
				END				
				ELSE IF @sFieldName = 'RollingAmt' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '8'  
				END
				--ELSE IF @sFieldName = 'PitAuthType' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
				--	SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '9'  
				--END
				ELSE IF @sFieldName = 'PitStatus' AND @sNewVal = 'T' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '10'  
				END
				ELSE IF @sFieldName = 'FromFollowBy' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '11'  
				END								
				ELSE IF @sFieldName = 'PitStatus' AND @sNewVal = 'A' AND @sOrgVal = 'T' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '12' 
				END
				ELSE IF @sFieldName = 'LeaveRemark' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'')  BEGIN								
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '13'  
				END
				ELSE IF @sFieldName = 'Remark' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'')  BEGIN								
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '14'  
				END
				ELSE IF @sFieldName = 'SMSRemark' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'')  BEGIN								
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '15'  
				END
				IF @sFieldName = 'CustName' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'')  AND @sNewCustReferRID = @sOldCustReferRID BEGIN	
					IF @sSPName = 'SetProcessPitTranCustEdit' AND @sCustType = 'WALKIN' BEGIN --for街客轉街客case
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '18'  
					END
					ELSE IF CHARINDEX('16', @sLogType) <= 0 AND @sCustType = 'CUST' BEGIN 
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '16'  
					END
					ELSE IF CHARINDEX('32', @sLogType) <= 0 AND @sCustType = 'WALKIN' BEGIN 
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '32'  
					END
				END
				ELSE IF @sFieldName = 'CustNickName' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'')  AND @sNewCustReferRID = @sOldCustReferRID BEGIN
					IF CHARINDEX('18', @sLogType) <= 0 BEGIN
						IF CHARINDEX('16', @sLogType) <= 0 AND @sCustType = 'CUST' BEGIN 
						SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '16'  
						END
						ELSE IF CHARINDEX('32', @sLogType) <= 0 AND @sCustType = 'WALKIN' BEGIN 
						SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '32'  
						END
					END
				END
				ELSE IF @sFieldName = 'CustBirthDate' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'')   AND @sNewCustReferRID = @sOldCustReferRID BEGIN	
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '17'  
				END
				ELSE IF @sFieldName = 'CustReferRID' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') AND @sOrgVal IS NOT NULL BEGIN
					IF CHARINDEX('18', @sLogType) <= 0 BEGIN 
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '18'  
					END
				END
				ELSE IF @sFieldName = 'AuthName' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') AND @sOrgVal IS NOT NULL BEGIN 
					IF CHARINDEX('18', @sLogType) <= 0 BEGIN 
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '18'  
					END
				END
				ELSE IF @sFieldName = 'PitStatus' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') AND @sNewVal = 'D' BEGIN
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '19'  
				END
				ELSE IF @sFieldName = 'PitStatus' AND @sNewVal = 'A' AND @sOrgVal = 'D' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '20' 
				END
				ELSE IF @sFieldName = 'PitDate' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') AND @sSPName <> 'UpdatePitTranShiftDate_ByRowID' AND @sOrgVal IS NOT NULL BEGIN	-- 下更入場 1定會改到PitDate 唔洗2個出晒
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '21' 
				END
				ELSE IF @sFieldName = 'Contact' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') AND @sNewCustReferRID = @sOldCustReferRID  BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '22' 
				END
				IF @sFieldName = 'CustomerRemark' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') AND @sNewCustReferRID = @sOldCustReferRID BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '23' 
				END
				ELSE IF @sFieldName = 'MemberClubCode' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '24' 
				END
				ELSE IF @sFieldName = 'CustRemark' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') AND @sNewCustReferRID = @sOldCustReferRID  BEGIN	
					IF CHARINDEX('18', @sLogType) <= 0 BEGIN
						IF  @sCustType = 'CUST' BEGIN
						SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '25' 
						END
						ELSE IF @sCustType = 'WALKIN' BEGIN
						SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '33' 
						END
					END
				END
				ELSE IF @sFieldName = 'ID' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') AND @sNewCustReferRID = @sOldCustReferRID BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '26' 
				END
				ELSE IF @sFieldName = 'Nationality' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') AND @sNewCustReferRID = @sOldCustReferRID BEGIN		
					IF CHARINDEX('27', @sLogType) <= 0 BEGIN 
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '27' 
					END
				END
				ELSE IF @sFieldName = 'ProvinceCode' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') AND @sNewCustReferRID = @sOldCustReferRID BEGIN				
					IF CHARINDEX('27', @sLogType) <= 0 BEGIN 
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '27' 
					END
				END
				ELSE IF @sFieldName = 'CityCode' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') AND @sNewCustReferRID = @sOldCustReferRID BEGIN				
					IF CHARINDEX('27', @sLogType) <= 0 BEGIN 
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '27' 
					END
				END
				ELSE IF @sFieldName = 'CountyCode' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') AND @sNewCustReferRID = @sOldCustReferRID BEGIN					
					IF CHARINDEX('27', @sLogType) <= 0 BEGIN 
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '27' 
					END
				END				
				ELSE IF @sFieldName = 'AdmissionID' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '28' 
				END
				ELSE IF @sFieldName = 'IsNextShiftCheckOut' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') AND @sOrgVal IS NOT NULL BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '29' 
				END
				ELSE IF @sFieldName = 'StartDT' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '30' 
				END
				ELSE IF @sFieldName = 'EndDT' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '31' 
				END
				ELSE IF @sFieldName = 'WinLossOld' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') AND @sNewPitTranRollPitDate = @sOldPitTranRollPitDate  BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '34' 
				END
				ELSE IF @sFieldName = 'TableAmtOld' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') AND @sNewPitTranRollPitDate = @sOldPitTranRollPitDate BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '35' 
				END
				ELSE IF @sFieldName = 'OperateType' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '36' 
				END
				ELSE IF @sFieldName = 'IsNextShiftCheckIn' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') AND @sOrgVal IS NOT NULL BEGIN					
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '37' 
				END
				ELSE IF @sFieldName = 'PitRemark' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'')  BEGIN								
					SET @sLogType = @sLogType + CASE WHEN @sLogType = '' THEN '' ELSE ',' END + '38'  
				END
			END

			SET @sIndex = @sIndex + 1;
		END

	END

	RETURN @sLogType;
END
GO
