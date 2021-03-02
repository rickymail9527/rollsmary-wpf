SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiSet].[SUNVIP_SetVIPRealTimeWorkRecord] (
    /*
		SUNVIP SUNVIP_SetVIPRealTimeWorkRecord
	*/
    @pXML AS  XML,
	@pXMLDtl AS XML,
	@pXMLStaff AS XML,
	@pXMLAgent AS XML,
	@pActionType	CHAR(1), -- I/U/D
    @pErrCode INT		   = 0 OUTPUT,
    @pErrMsg  NVARCHAR(200) = '' OUTPUT
)
AS
BEGIN

/*
	Declare @pXML AS  XML;
	set @pXML = N'<DataSet><Record RowID="99000000010111" wLatitude="0" wLongitude="0" wPublicIP="" wCurDateTime="2018-08-15 13:56:00.000000" wUpdDt="2018-08-29 09:46:53.911632" wUpdBy="1000000124" wIsAPI="N" wUsrRId="1000002230" bActionType="0" bRowID="0" IsDirty="False" bCompNo="0"/></DataSet>';
	
	Declare @pXMLDtl AS  XML;
	set @pXML = N'<DataSet><Record RowID="99000000010139" wCurDateTime="2018-08-15 13:57:15.487000" wRecordDatetime="2018-08-15 13:56:00.000000" wVIPRealTimeWorkRid="99000000010111" wType="ONDUTY" wTypeCName="上班" wWorkType="" wRemark="ff" wCompNo="10" wLocationType="COMPNO" wLocationCompNo="10" wLocationName="" wToLocationType="COMPNO" wToLocationCompNo="10" wToLocationName="" wAgentCodeIn="1000010182" wUpdDt="2018-08-29 09:46:53.911632" wUpdUsrId="1000000124" wUsrRid="1000002230" wUpdUsrEmpNo="01080015" wUpdUsrCName="黃為明" wUpdUsrEName="Terry" wCompCName="星際" wWorkTypeDisplay="上班" wFromLocatDisplay="場館 | 星際" wToLocatDisplay="場館 | 星際" wUserLst="ACS.IT Admin" wTeamRid="10000000010040" wTeamName="Team Z" wAgentList="AA11 | 戶口姓名AA11"/></DataSet>';

	Declare @pDtlStaffXML AS  XML;
	set @pDtlStaffXML = N'<DataSet><Record RowID="99000000010452" wTableRid="99000000010139" wTableName="eVIPRealTimeWorkDtl" wUsrRID="1000000124" wUsrId="admin10" wEName="administrator" wCName="ACS.IT Admin" wTitle="Administrator 01"/></DataSet>';

	Declare @pDtlAgentXML AS  XML;
	set @pDtlStaffXML = N'<DataSet><Record RowID="0" wTableRid="99000000010139" wTableName="eVIPRealTimeWorkDtl" wAgentCodeIn="1000010182" wAgentCode="001組 11" wAgentCode_Old="AA11" wAgentCode_Display="(AA) 001組 11" wAgentCName="戶口姓名AA11"/></DataSet>';

	Declare @pErrCode INT		   = 0;
	Declare @pErrMsg  NVARCHAR(200) = '';

	exec [apiSet].[SUNVIP_SetVIPRollTranInTouchRecord] @pXML,@pXMLDtl,@pDtlStaffXML,@pDtlAgentXML,'I',@pErrCode output,@pErrMsg output

	select @pErrCode,@pErrMsg

	SELECT * FROM eVIPRealTimeWork
	SELECT * FROM eVIPRealTimeWorkDtl
*/


    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    DECLARE
	   @sDocHandle	  INT,
	   @sDtlDocHandle			INT,
	   @sBeginTranCount INT   = 0,
	   @sRecCount	  INT	  = 0,
	   @sRuningIndex INT	  = 1,
	   @sRowID	  BIGINT	  = 0,
	   @sMDContactRid BIGINT = 0,
	   @sNow		  DATETIME2 = dbo.fnUTC8Now();

    DECLARE @sRtn TABLE (RowID BIGINT);

    --SELECT RowID FROM @sRtn AS sr; RETURN;

    declare @RowIDTmp TABLE (
	    	RowID		BIGINT
	    );
	declare @RowIDTmp_Dtl TABLE (
	    	RowID		BIGINT
	    );

	declare @RowIDTmp_Ignore TABLE (
	    	RowID		BIGINT
	    );


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
				RowID BIGINT,
                wLatitude numeric(11, 6),
                wLongitude numeric(11, 6),
                wPublicIP varchar(20),
                wCurDateTime datetime2(7),
                wUpdDt datetime2(7),
                wUpdBy bigint,
                wIsAPI char(1),
				wUsrRId bigint
	)
	
	EXEC sp_xml_preparedocument @sDtlDocHandle OUTPUT, @pXMLDtl
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet_Dtl
	FROM OPENXML (@sDtlDocHandle, 'DataSet/Record', 1)
	WITH (
				RowID BIGINT,
                 wVIPRealTimeWorkRid BIGINT,
				 wType varchar(50),
                 wWorkType varchar(50),
                 wRemark nvarchar(200),
                 wCompNo int,
                 wLocationType varchar(50),
                 wLocationCompNo int,
                 wLocationName nvarchar(50),
                 wToLocationType varchar(50),
                 wToLocationCompNo int,
                 wToLocationName nvarchar(50),
                 wAgentCodeIn varchar(14),
				 wRecordDatetime DATETIME2(7)
	)

	EXEC sp_xml_preparedocument @sDtlDocHandle OUTPUT, @pXMLStaff
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet_Staff
	FROM OPENXML (@sDtlDocHandle, 'DataSet/Record', 1)
	WITH (
				[RowID] bigint
			,[wTableRid] bigint
			,[wTableName] VARCHAR(50)
			,[wUsrRID] bigint
	)

	EXEC sp_xml_preparedocument @sDtlDocHandle OUTPUT, @pXMLAgent
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet_Agent
	FROM OPENXML (@sDtlDocHandle, 'DataSet/Record', 1)
	WITH (
				[RowID] bigint
			,[wTableRid] bigint
			,[wTableName] VARCHAR(50)
			,[wAgentCodeIn]  VARCHAR(50)
	)
		
	
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		IF (@pActionType = 'I') BEGIN
				IF NOT EXISTS (SELECT * FROM #sDataSet WHERE RowID <> 0) BEGIN
					insert into @RowIDTmp EXEC [spa].[SetVIPRealTimeWork]
					@pXML, @pActionType,
					@pErrCode = @pErrCode OUTPUT, -- int
					@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)
				END 
				ELSE BEGIN
					 INSERT INTO @RowIDTmp 
					 SELECT RowID FROM #sDataSet
				END

				UPDATE #sDataSet_Dtl SET wVIPRealTimeWorkRid = (select top 1 RowID from @RowIDTmp)
				SET @pXMLDtl = (SELECT * from #sDataSet_Dtl FOR XML RAW('Record'), ROOT('DataSet'))
				
				INSERT INTO @RowIDTmp_Dtl EXEC [spa].[SetVIPRealTimeWorkDtl]
				@pXMLDtl, @pActionType,
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

				UPDATE #sDataSet_Staff SET [wTableRid] = (select top 1 RowID from @RowIDTmp), wTableName = 'eVIPRealTimeWork'
				SET @pXMLStaff = (SELECT * from #sDataSet_Staff FOR XML RAW('Record'), ROOT('DataSet'))

				INSERT INTO @RowIDTmp_Ignore EXEC [spa].[SetVIPServiceStaff] 
				@pXMLStaff, null, @pActionType,
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

				UPDATE #sDataSet_Agent SET [wTableRid] = (select top 1 RowID from @RowIDTmp_Dtl), wTableName = 'eVIPRealTimeWorkDtl'
				SET @pXMLAgent = (SELECT * from #sDataSet_Agent FOR XML RAW('Record'), ROOT('DataSet'))

				INSERT INTO @RowIDTmp_Ignore EXEC [spa].[SetVIPServiceAgent] 
				@pXMLAgent, null, @pActionType,
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)


		END
		ELSE IF (@pActionType = 'U') BEGIN
			INSERT into @RowIDTmp EXEC [spa].[SetVIPRealTimeWork]
				@pXML, @pActionType,
				@pErrCode = @pErrCode OUTPUT, -- int
			    @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)
				
				INSERT INTO @RowIDTmp_Dtl EXEC [spa].[SetVIPRealTimeWorkDtl]
				@pXMLDtl, @pActionType,
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

				UPDATE #sDataSet_Staff SET [wTableRid] = (select top 1 RowID from @RowIDTmp)
				SET @pXMLStaff = (SELECT * from #sDataSet_Staff FOR XML RAW('Record'), ROOT('DataSet'))

				INSERT INTO @RowIDTmp_Ignore EXEC [spa].[SetVIPServiceStaff] 
				@pXMLStaff, null, @pActionType,
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

				UPDATE #sDataSet_Agent SET [wTableRid] = (select top 1 RowID from @RowIDTmp_Dtl)
				SET @pXMLAgent = (SELECT * from #sDataSet_Agent FOR XML RAW('Record'), ROOT('DataSet'))

				INSERT INTO @RowIDTmp_Ignore EXEC [spa].[SetVIPServiceAgent] 
				@pXMLAgent, null, @pActionType,
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)
		END
		ELSE IF (@pActionType = 'D') BEGIN
				RAISERROR ('Deleted operation is not allowed', 16, 1);	
		END

			SELECT
	        	RowID = RowID
	        FROM
	        	@RowIDTmp 

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END
    
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	END CATCH

    EXEC sp_xml_removedocument @sDocHandle;

	IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL
			DROP TABLE #sDataSet

	IF OBJECT_ID('tempdb..#sDataSet_Dtl') IS NOT NULL
		DROP TABLE #sDataSet_Dtl

	IF OBJECT_ID('tempdb..#sDataSet_Staff') IS NOT NULL
		DROP TABLE #sDataSet_Staff

	IF OBJECT_ID('tempdb..#sDataSet_Agent') IS NOT NULL
	DROP TABLE #sDataSet_Agent

END;



GO
