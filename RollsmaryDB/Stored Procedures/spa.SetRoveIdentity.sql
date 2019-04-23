SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetRoveIdentity] (
    @pXML			XML,
    @pMainCompNo	INT,
    @pUpdBy			BIGINT,
    @pErrCode		INT		 = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT,
    @pRtnTable		CHAR(1)		 = 'Y',
	@pRtnRowID		BIGINT = 0 OUTPUT ,
    @pRtnType		varchar(10) = ''

	
)
AS
BEGIN
	RETURN -- Off by jacky confirm by LUIS 2018-03-20
    /*
		版面：戶口 > 巨額報表管理
	*/
    SET NOCOUNT ON;
    DECLARE
	   @sThisTableName	VARCHAR(50) = 'eRoveIdentity', -- For RowID
	   @sBeginTranCount INT		  = 0,
	   @sRecCount		INT		  = 0,
	   @sRuningIndex	INT		  = 1,
	   @sRowID		BIGINT	  = 0,
	   @sDocHandle		INT,
	   @sLoopStart		INT		  = 1,
	   @sUpdDt		DATETIME2	  = dbo.fnUTC8Now();

    DECLARE @sReturnRowID TABLE (RowID BIGINT);
    --SELECT
    --    *
    --FROM
    --    @sReturnRowID;

    DECLARE @sNow DATETIME2(7);
    DECLARE @sUpdBy BIGINT;

    SET @sNow = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet_SetRoveIdentity
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wAgentCodeIn VARCHAR(14),
			  wCustomerRid BIGINT,
			  wCurDateTime DATETIME2,
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2,
			  wStatus CHAR(1),
			  wType VARCHAR(10),
			  wMembershipNo VARCHAR(50),
			  wCName NVARCHAR(30),
			  wEName NVARCHAR(60),
			  wELastName NVARCHAR(30),
			  wEFirstName NVARCHAR(30),
			  wGender CHAR(1),
			  wIDType VARCHAR(10),
			  wOtherIDType NVARCHAR(50),
			  wIDIssuePlace VARCHAR(30),
			  wIDExpiryDate DATE,
			  wIDNo VARCHAR(30),
			  wNationality VARCHAR(30),
			  wOccupation NVARCHAR(30),
			  wProfessionType VARCHAR(10),
			  wOtherProfessionType NVARCHAR(50),
			  wCountry NVARCHAR(20),
			  wProvince NVARCHAR(20),
			  wCity NVARCHAR(20),
			  wStreet NVARCHAR(20),
			  wDoorNo NVARCHAR(20),
			  wBuilding NVARCHAR(20),
			  wFloor NVARCHAR(20),
			  wFlat NVARCHAR(20),
			  wBirthDate DATE,
			  wBirthPlace NVARCHAR(20),
			  wDocRowIdID BIGINT,
			  wDocRowIdPassport BIGINT,
			  wIsBlacklist CHAR(1),
			  wDate DATE,
			  RecordState VARCHAR(1)
		   );

    BEGIN TRY

	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   SET @sLoopStart = 1;
	   WHILE (@sLoopStart <= (SELECT COUNT(*)FROM #sDataSet_SetRoveIdentity))
	   BEGIN

		  IF (SELECT RecordState FROM #sDataSet_SetRoveIdentity WHERE wRowNum = @sLoopStart) = 'I'
		  BEGIN

			 EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

			 UPDATE #sDataSet_SetRoveIdentity
			 SET
				RowID = @sRowID,
				wCurDateTime = @sNow,
				wUpdDt = @sNow
			 FROM #sDataSet_SetRoveIdentity AS sdssrtd
			 WHERE sdssrtd.wRowNum = @sLoopStart;

			 INSERT INTO dbo.eRoveIdentity (	RowID,
										wAgentCodeIn,
										wCustomerRid,
										wCurDateTime,
										wUpdBy,
										wUpdDt,
										wStatus,
										wType,
										wMembershipNo,
										wCName,
										wEName,
										wELastName,
										wEFirstName,
										wGender,
										wIDType,
										wOtherIDType,
										wIDIssuePlace,
										wIDExpiryDate,
										wIDNo,
										wNationality,
										wOccupation,
										wProfessionType,
										wOtherProfessionType,
										wCountry,
										wProvince,
										wCity,
										wStreet,
										wDoorNo,
										wBuilding,
										wFloor,
										wFlat,
										wBirthDate,
										wBirthPlace,
										wDocRowIdID,
										wDocRowIdPassport,
										wIsBlacklist,
										wDate
									 )
			 SELECT
				-- Can use SELECT dbo.fnGetAllFieldNameInTable('eRoveIdentity','','Y','N','N','') to get below string
				cwlt.RowID,
				cwlt.wAgentCodeIn,
				cwlt.wCustomerRid,
				@sUpdDt,
				cwlt.wUpdBy,
				@sUpdDt,
				cwlt.wStatus,
				cwlt.wType,
				cwlt.wMembershipNo,
				cwlt.wCName,
				cwlt.wEName,
				cwlt.wELastName,
				cwlt.wEFirstName,
				cwlt.wGender,
				cwlt.wIDType,
				cwlt.wOtherIDType,
				cwlt.wIDIssuePlace,
				cwlt.wIDExpiryDate,
				cwlt.wIDNo,
				cwlt.wNationality,
				cwlt.wOccupation,
				cwlt.wProfessionType,
				cwlt.wOtherProfessionType,
				cwlt.wCountry,
				cwlt.wProvince,
				cwlt.wCity,
				cwlt.wStreet,
				cwlt.wDoorNo,
				cwlt.wBuilding,
				cwlt.wFloor,
				cwlt.wFlat,
				cwlt.wBirthDate,
				cwlt.wBirthPlace,
				cwlt.wDocRowIdID,
				cwlt.wDocRowIdPassport,
				cwlt.wIsBlacklist,
				cwlt.wDate
			 FROM #sDataSet_SetRoveIdentity cwlt
			 WHERE cwlt.wRowNum = @sLoopStart;

		  END;
		  ELSE IF (SELECT RecordState FROM #sDataSet_SetRoveIdentity WHERE wRowNum = @sLoopStart) = 'U'
		  BEGIN

			 UPDATE ertd
			 SET
				ertd.wAgentCodeIn = tmp.wAgentCodeIn,
				ertd.wCustomerRid = tmp.wCustomerRid,
				ertd.wUpdBy = tmp.wUpdBy,
				ertd.wUpdDt = tmp.wUpdDt,
				ertd.wStatus = tmp.wStatus,
				ertd.wType = tmp.wType,
				ertd.wMembershipNo = tmp.wMembershipNo,
				ertd.wCName = tmp.wCName,
				ertd.wEName = tmp.wEName,
				ertd.wELastName = tmp.wELastName,
				ertd.wEFirstName = tmp.wEFirstName,
				ertd.wGender = tmp.wGender,
				ertd.wIDType = tmp.wIDType,
				ertd.wOtherIDType = tmp.wOtherIDType,
				ertd.wIDIssuePlace = tmp.wIDIssuePlace,
				ertd.wIDExpiryDate = tmp.wIDExpiryDate,
				ertd.wIDNo = tmp.wIDNo,
				ertd.wNationality = tmp.wNationality,
				ertd.wOccupation = tmp.wOccupation,
				ertd.wProfessionType = tmp.wProfessionType,
				ertd.wOtherProfessionType = tmp.wOtherProfessionType,
				ertd.wCountry = tmp.wCountry,
				ertd.wProvince = tmp.wProvince,
				ertd.wCity = tmp.wCity,
				ertd.wStreet = tmp.wStreet,
				ertd.wDoorNo = tmp.wDoorNo,
				ertd.wBuilding = tmp.wBuilding,
				ertd.wFloor = tmp.wFloor,
				ertd.wFlat = tmp.wFlat,
				ertd.wBirthDate = tmp.wBirthDate,
				ertd.wBirthPlace = tmp.wBirthPlace,
				ertd.wDocRowIdID = tmp.wDocRowIdID,
				ertd.wDocRowIdPassport = tmp.wDocRowIdPassport,
				ertd.wIsBlacklist = tmp.wIsBlacklist,
				ertd.wDate = tmp.wDate
			 FROM dbo.eRoveIdentity ertd
			 INNER JOIN #sDataSet_SetRoveIdentity tmp ON ertd.RowID = tmp.RowID
			 WHERE tmp.wRowNum = @sLoopStart
				  AND ertd.wStatus = 'A'
				  AND (ertd.wAgentCodeIn != tmp.wAgentCodeIn
					or ertd.wCustomerRid != tmp.wCustomerRid
					or ertd.wType != tmp.wType
					OR ertd.wStatus != tmp.wStatus
					or ertd.wMembershipNo != tmp.wMembershipNo
					or ertd.wCName != tmp.wCName
					or ertd.wEName != tmp.wEName
					or ertd.wELastName != tmp.wELastName
					or ertd.wEFirstName != tmp.wEFirstName
					or ertd.wGender != tmp.wGender
					or ertd.wIDType != tmp.wIDType
					or ertd.wOtherIDType != tmp.wOtherIDType
					or ertd.wIDIssuePlace != tmp.wIDIssuePlace
					or ertd.wIDExpiryDate != tmp.wIDExpiryDate
					or ertd.wIDNo != tmp.wIDNo
					or ertd.wNationality != tmp.wNationality
					or ertd.wOccupation != tmp.wOccupation
					or ertd.wProfessionType != tmp.wProfessionType
					or ertd.wOtherProfessionType != tmp.wOtherProfessionType
					or ertd.wCountry != tmp.wCountry
					or ertd.wProvince != tmp.wProvince
					or ertd.wCity != tmp.wCity
					or ertd.wStreet != tmp.wStreet
					or ertd.wDoorNo != tmp.wDoorNo
					or ertd.wBuilding != tmp.wBuilding
					or ertd.wFloor != tmp.wFloor
					or ertd.wFlat != tmp.wFlat
					or ertd.wBirthDate != tmp.wBirthDate
					or ertd.wBirthPlace != tmp.wBirthPlace
					or ertd.wDocRowIdID != tmp.wDocRowIdID
					or ertd.wDocRowIdPassport != tmp.wDocRowIdPassport
					or ertd.wIsBlacklist != tmp.wIsBlacklist
					or ertd.wDate != tmp.wDate)


		  END;
		  --ELSE IF (SELECT RecordState FROM #sDataSet_SetRoveIdentity WHERE wRowNum = @sLoopStart) = 'D'
		  --BEGIN

		  --UPDATE dbo.eRoveIdentity
		  --SET wIsVoid = 'Y'
		  --FROM dbo.eRoveIdentity ct
		  --INNER JOIN #sDataSet_SetRoveIdentity tmp ON ct.RowID = tmp.RowID
		  --WHERE tmp.wRowNum = @sLoopStart;

		  --END;

		  SET @sLoopStart = @sLoopStart + 1;

	   END;

	   -- Return RowID affected
	   IF (@pRtnTable = 'Y')
	   BEGIN
		  SELECT RowID = RowID, wType = wType FROM #sDataSet_SetRoveIdentity;
	   END
	   ELSE 
	   BEGIN
		  SELECT @pRtnRowID = RowID FROM #sDataSet_SetRoveIdentity WHERE wType = @pRtnType;
	   END

	   IF @sBeginTranCount = 0
		 AND @@trancount > 0
	   BEGIN
		  COMMIT;
	   END;

    END TRY
    BEGIN CATCH
	   DECLARE
		  @sErrorNum		  INT,
		  @sCatchErrorMessage NVARCHAR(4000),
		  @xstate			  INT,
		  @sProcedureName	  VARCHAR(100),
		  @sRtnCodeLog		  INT,
		  @sErrMessageLog	  NVARCHAR(4000);

	   SELECT
		  @sErrorNum = ERROR_NUMBER(),
		  @sCatchErrorMessage = ERROR_MESSAGE(),
		  @xstate = XACT_STATE(),
		  @sProcedureName = OBJECT_NAME(@@PROCID);

	   IF ISNULL(@pErrCode, 0) = 0
	   BEGIN
		  SET @pErrCode = 999;
	   END;
	   SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	   IF @sBeginTranCount = 0
		 AND (   @xstate = 1
			    OR @xstate = -1
			)
	   BEGIN
		  -- transaction created within this sp
		  ROLLBACK;
	   END;

	   -- Write Log
	   EXEC spa.WriteErrorLog
		  @pMainCompNo,
		  @pMainCompNo,
		  @sProcedureName,
		  @pErrMsg,
		  @sRtnCodeLog OUTPUT,
		  @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sys.sp_xml_removedocument @sDocHandle;
END;







GO
