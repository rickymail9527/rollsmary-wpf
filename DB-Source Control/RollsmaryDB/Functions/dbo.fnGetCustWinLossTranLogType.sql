SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetCustWinLossTranLogType]
(
/*
	版面: 
	Remark : Task #35630 日誌log 
	exec   [dbo].[fnGetCustWinLossTranLogType] N'<DataSet><Record RowID="10000000020664" wCompLocation="macau" wCompLocationGrp="mac01" wCompNo="10" wCageCodeIn="1000000001" wRollTranNo="10000000010009" wDate="2014-10-05 00:00:00.000000" wCustName="aw2" wCapitalAmt="40000.0000" wCapitalRemark="wCapitalRemark1" wLeaveRemark="wLeaveRemark1" wCustRemark="wCustRemark1" wLikeRemark="wLikeRemark1" wStartTime="2017-04-17 16:09:00.000000" wWinLoss="0.0000" wWinLossHKD="0.0000000000" wRealStartTime="2015-09-07 16:33:36.376851" wCurrCode="HKD" wFxRate="1.000000" wOperateType="OP" wPlayType="LIVE" wStatus="O" wUpdBy="1000000124" wUpdDt="2017-08-17 10:26:04.829712" wAgentCodeIn="1000010224" wAgentCode="001組 4" wCardCode="" wLineGrp="A" wAgentCName="黎同光" wAgentEName="--" wCreateDate="2010-07-31 00:00:00.000000" wAccountType="1" wSort1="0000000001" wSort2="0000000004" wSort3="" wMthInterestAmt="0" wShareAmt="0" wStoreCashChip="0" wCustomerRid="10000000010006" wAgentStaffName="aa2" wCompCName="星際" wRollingAmt="30000.0000" wBatchNo="1000140279" wAgentCode_Display="(AA) 001組 4" wEliteCodeIn="" wIsOperateTran=" " wRefNoBPlay="" wChipCode="HKD" wSeatID="1" wRelateCustWLTranRID="10000000019374" wIsShareGame="N" wIsGambleTableUp="N" wPotentialSMS="N" wTableCodeIn ="0001" wSeatType="STAND" wOccupiedTable="N" wShowSMSRemark="Y" wSMSRemark=""/></DataSet>',
											   N'<DataSet><Record RowID="10000000020664" wCompLocation="macau" wCompLocationGrp="mac01" wCompNo="10" wCageCodeIn="1000000001" wRollTranNo="10000000010009" wDate="2014-10-05 00:00:00.000000" wCustName="aw" wCapitalAmt="20000.0000" wCapitalRemark="wCapitalRemark2" wLeaveRemark="wLeaveRemark2" wCustRemark="wCustRemark2" wLikeRemark="wLikeRemark2" wStartTime="2017-04-17 16:09:00.000000" wWinLoss="0.0000" wWinLossHKD="0.0000000000" wRealStartTime="2015-09-07 16:33:36.376851" wCurrCode="HKD" wFxRate="1.000000" wOperateType="OP2" wPlayType="LIVE2" wStatus="O" wUpdBy="1000000124" wUpdDt="2017-08-17 10:26:04.829712" wAgentCodeIn="1000010224" wAgentCode="001組 4" wCardCode="" wLineGrp="A" wAgentCName="黎同光" wAgentEName="--" wCreateDate="2010-07-31 00:00:00.000000" wAccountType="1" wSort1="0000000001" wSort2="0000000004" wSort3="" wMthInterestAmt="0" wShareAmt="0" wStoreCashChip="0" wCustomerRid="10000000010007" wAgentStaffName="aa" wCompCName="星際" wRollingAmt="30000.0000" wBatchNo="1000140279" wAgentCode_Display="(AA) 001組 4" wEliteCodeIn="" wIsOperateTran=" " wRefNoBPlay="" wChipCode="HKD" wSeatID="0" wRelateCustWLTranRID="10000000019374" wIsShareGame="N" wIsGambleTableUp="N" wPotentialSMS="N" wSeatType="SIT" wTableCodeIn ="0002" wOccupiedTable="Y" wShowSMSRemark="Y" wSMSRemark=""/></DataSet>',
											   1,1, 'eCustWinLossTran'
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
	IF(@pTableName = 'eCustWinLossTran') BEGIN
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wTableCodeIn') 
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wSeatType') 
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wSeatID') 
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wOccupiedTable') 
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wCustomerRid') 
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wAgentStaffName') 
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wCustRemark') 
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wLikeRemark') 		
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wCapitalRemark') 
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wLeaveRemark') 
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wOperateType') 
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wPlayType') 
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wAgentNickName') 
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wStatus') 

		--Task #38494 場面app修改ver3_增加[dbo].[eCustWinLossDtl_Draft]並寫進log
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wWinLoss_IPad') 
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wStatus_IPad') 
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wEndTime_IPad') 
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wRemark_IPad') 
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wCapitalRemark_IPad') 
		INSERT INTO @sTableProperty VALUES('eCustWinLossTran','wLeaveRemark_IPad') 
	END

	IF @pXmlNew IS NULL
		RETURN '';
	
	/*
		eCustWinLossTranLog.wOperationType:
			0	賭枱 
			1	位置類型 
			2	位置 
			3	包枱 
			4	客人名稱 
			5	交易人名稱 
			6	客人特徵 
			7	客人喜好 
			8	本金備註 
			9	離枱備註 
			10	營運種類 
			11	投注方法 
			16  修改戶口暱稱
			19  離場
			20  IPAD輸贏數
			21  IPAD狀態
			22  IPAD結束日期
			23  IPAD內部備註
			24  IPAD本金備註
			25  IPAD離枱備註

	*/

	IF @pTableName = 'eCustWinLossTran' BEGIN    
		SELECT @sCount = COUNT(0) FROM @sTableProperty;
		WHILE @sIndex <= @sCount BEGIN
		
			SELECT @sFieldName = propertyName ,@sNewVal = '' FROM @sTableProperty WHERE RowNum = @sIndex
		
			SELECT @sNewVal =  @pXmlNew.value('(/*/*[sql:variable("@pNewIndex")]/@*[local-name()=sql:variable("@sFieldName")])[1]' , 'nvarchar(max)')
			SELECT @sOrgVal =  @pXMLOrg.value('(/*/*[sql:variable("@pOrgIndex")]/@*[local-name()=sql:variable("@sFieldName")])[1]' , 'nvarchar(max)');

			IF(@sFieldName <> 'RowID' AND @sFieldName IS NOT NULL) BEGIN
				IF @sFieldName = 'wTableCodeIn' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '0'  
				END
				ELSE IF @sFieldName = 'wSeatType' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '1'  
				END
				ELSE IF @sFieldName = 'wSeatID' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '2'  
				END
				ELSE IF @sFieldName = 'wOccupiedTable' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '3'  
				END
				ELSE IF @sFieldName = 'wCustomerRid' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '4'  
				END          
				ELSE IF @sFieldName = 'wAgentStaffName' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '5'  
				END
				ELSE IF @sFieldName = 'wCustRemark' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '6'  
				END
				ELSE IF @sFieldName = 'wLikeRemark' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '7'  
				END				
				ELSE IF @sFieldName = 'wCapitalRemark' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '8'  
				END
				ELSE IF @sFieldName = 'wLeaveRemark' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '9'  
				END
				ELSE IF @sFieldName = 'wOperateType' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '10'  
				END
				ELSE IF @sFieldName = 'wPlayType' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '11'  
				END
				ELSE IF @sFieldName = 'wAgentNickName' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '16'  
				END
				ELSE IF @sFieldName = 'wStatus' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') AND ISNULL(@sNewVal,'') = 'C'  BEGIN					
					SET @sLogType = @sLogType + ',' + '19'  
				END
				
				--Task #38494 場面app修改ver3_增加[dbo].[eCustWinLossDtl_Draft]並寫進log
				ELSE IF @sFieldName = 'wWinLoss_IPad' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '20'  
				END				 
				ELSE IF @sFieldName = 'wStatus_IPad' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '21'  
				END			
				ELSE IF @sFieldName = 'wEndTime_IPad' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '22'  
				END				 
				ELSE IF @sFieldName = 'wRemark_IPad' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '23'  
				END		
				ELSE IF @sFieldName = 'wCapitalRemark_IPad' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '24'  
				END				 
				ELSE IF @sFieldName = 'wLeaveRemark_IPad' AND ISNULL(@sNewVal,'') <> ISNULL(@sOrgVal,'') BEGIN					
					SET @sLogType = @sLogType + ',' + '25'  
				END		


			END

			SET @sIndex = @sIndex + 1;
		END

	END

	RETURN @sLogType;
END

GO
