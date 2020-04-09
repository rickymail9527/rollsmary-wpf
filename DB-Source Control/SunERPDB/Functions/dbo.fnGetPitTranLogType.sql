SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetPitTranLogType]
(
/*
	版面: 
	Remark : Task #35630 日誌log 
	exec   [dbo].[fnGetPitTranLogType] N'<DataSet><Record RowID="0" PitTranRID="80000000010011" OperationType="9" UUID="20181129171441707_8000_PIT" PitAuthType="AUTH" AgentType="AGENT" TableRID="1000020030" SeatType="SIT" SeatID="6" SeatStatus="A" CapitalRemark="100C" LeaveRemark="" CurrCode="HKD" WinLoss="0" RollingAmt="0" TableAmt="0" TmpTableAmt="0" TableUpAmt="0" CustName="" FromFollowBy="0" ToFollowBy="0" OperateType="" UpdBy="" UpdDT="2019-02-12 10:00:00.0000000" StartDT="" EndDT=""/></DataSet>',
				N'<DataSet><Record RowID="0" PitTranRID="80000000010011" OperationType="9" UUID="20181129171441707_8000_PIT" PitAuthType="AUTH" AgentType="AGENT" TableRID="1000020030" SeatType="SIT" SeatID="7" SeatStatus="A" CapitalRemark="100C" LeaveRemark="" CurrCode="HKD" WinLoss="0" RollingAmt="0" TableAmt="0" TmpTableAmt="0" TableUpAmt="0" CustName="" FromFollowBy="0" ToFollowBy="0" OperateType="" UpdBy="" UpdDT="2019-02-12 00:00:00.0000000" StartDT="" EndDT=""/></DataSet>',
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
		INSERT INTO @sTableProperty VALUES('PitTranLog','SeatType') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','SeatID') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','SeatStatus') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','TableRID') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','TableUpAmt') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','CapitalRemark') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','TableAmt') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','WinLoss') 		
		INSERT INTO @sTableProperty VALUES('PitTranLog','RollingAmt') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','PitAuthType') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','PitStatus') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','FromFollowBy') 
		INSERT INTO @sTableProperty VALUES('PitTranLog','LeaveRemark') 

	

	

	END

	IF @pXmlNew IS NULL
		RETURN '';
	
		/*  wOperationType:
		1	位置類型  SeatType
		2	位置  SeatID, tableRID
		3	位置狀態 SeatStatus
		4	升紅  TableUpAmt
		5	本金 CapitalRemark
		6	枱面數  TableAmt
		7 	上下數  WinLoss
		8	轉碼數  RollingAmt
		9	新增客人  PitAuthType
		10 	離場 PitStatus
		11	交接  FromFollowBy  ToFollowBy
		12  重新入場	PitStatus
		13 	離枱數 LeaveRemark 
	*/

	IF @pTableName = 'PitTranLog' BEGIN    
		SELECT @sCount = COUNT(0) FROM @sTableProperty;
		WHILE @sIndex <= @sCount BEGIN
		
			SELECT @sFieldName = propertyName ,@sNewVal = '' FROM @sTableProperty WHERE RowNum = @sIndex
		
			SELECT @sNewVal =  @pXmlNew.value('(/*/*[sql:variable("@pNewIndex")]/@*[local-name()=sql:variable("@sFieldName")])[1]' , 'nvarchar(max)')
			SELECT @sOrgVal =  @pXMLOrg.value('(/*/*[sql:variable("@pOrgIndex")]/@*[local-name()=sql:variable("@sFieldName")])[1]' , 'nvarchar(max)');
			DECLARE @sPitStatus CHAR(1) = 'A'
			SET @sPitStatus = @pXmlNew.value('(/DataSet/Record/@PitStatus)[1]', 'char(1)' )  
			IF(@sFieldName <> 'RowID' AND @sFieldName IS NOT NULL) BEGIN
				IF @sFieldName = 'SeatType' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '1'  
				END
				ELSE IF (@sFieldName = 'SeatID' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'')) BEGIN					
					SET @sLogType = @sLogType + ',' + '2'  
				END
				ELSE IF (@sFieldName = 'TableRID' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'')) BEGIN	
					IF CHARINDEX('2', @sLogType) <= 0 BEGIN 				
						SET @sLogType = @sLogType + ',' + '2'  
					END
				END
				ELSE IF @sFieldName = 'SeatStatus' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '3'  
				END
				ELSE IF @sFieldName = 'TableUpAmt' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '4'  
				END          
				ELSE IF @sFieldName = 'CapitalRemark' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'')  BEGIN			
					IF ISNULL(@sNewVal,'') <> ''	BEGIN	
					SET @sLogType = @sLogType + ',' + '5'  
					END
				END
				ELSE IF @sFieldName = 'TableAmt' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					IF ISNULL(@sNewVal,'') <> ''	BEGIN	
					SET @sLogType = @sLogType + ',' + '6'  
					END
				END
				ELSE IF @sFieldName = 'WinLoss' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '7'  
				END				
				ELSE IF @sFieldName = 'RollingAmt' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '8'  
				END
				ELSE IF @sFieldName = 'PitAuthType' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '9'  
				END
				ELSE IF @sFieldName = 'PitStatus' AND @sPitStatus = 'T' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '10'  
				END
				ELSE IF @sFieldName = 'FromFollowBy' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '11'  
				END								
				ELSE IF @sFieldName = 'PitStatus' AND @sPitStatus = 'A' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '12' 
				END
				ELSE IF @sFieldName = 'LeaveRemark' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'')  BEGIN			
					IF ISNULL(@sNewVal,'') <> ''	BEGIN	
					SET @sLogType = @sLogType + ',' + '13'  
					END
				END
			END

			SET @sIndex = @sIndex + 1;
		END

	END

	RETURN @sLogType;
END












GO
