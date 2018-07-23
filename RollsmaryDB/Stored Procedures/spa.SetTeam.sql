SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****130- eIOUPenalty ****/
CREATE PROCEDURE [spa].[SetTeam]
    (
	 @pXML XML,
	 @pXMLDtl XML,
	 @pActionType CHAR(1), -- I/U/D
	 @pMainCompNo INT,
	 @pNonceToken VARCHAR(64),
	 @pErrCode INT = 0 OUTPUT,
	 @pErrMsg NVARCHAR(200) = '' OUTPUT
	
    )
AS
    BEGIN
	   SET NOCOUNT ON;
	   SET FMTONLY OFF;
		--dbml
     --   DECLARE @RtnResult AS TABLE
     --       (
     --         RowID BIGINT ,
     --         wCName NVARCHAR(30) ,
     --         wName NVARCHAR(40) ,
     --         wCountryCode CHAR(3) ,
     --         wUpdBy BIGINT ,
     --         wStatus CHAR(1) ,
     --         wDeptRID BIGINT,
			  --wGroupID NVARCHAR(50),
			  --wSunPeopleID varchar(50)
     --       );
     --   SELECT  *
     --   FROM    @RtnResult;
     --   RETURN;



	   DECLARE
		  @sThisTableName VARCHAR(50) = 'mTeam', -- For RowID
		  @sBeginTranCount INT = 0,
		  @sRecCount INT = 0,
		  @sRuningIndex INT = 1,
		  @sRowID BIGINT = 0,
		  @sDocHandle INT,
		  @sName	NVARCHAR(40),
		  @sNow DATETIME2 = dbo.fnUTC8Now();
			
	        
	   DECLARE @sReturnRowID TABLE ( RowID BIGINT );
	        
	   SET @sBeginTranCount = @@trancount;
	   SELECT
		  @pErrCode = 0,
		  @pErrMsg = '';
	    
	   EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  
	   SELECT
		  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
		  *
	   INTO
		  #sDataSet_SetTeam
	   FROM
		  OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
	    	RowID BIGINT,wCName NVARCHAR(30),wName NVARCHAR(40),wUpdBy BIGINT,wStatus CHAR(1),wDeptRID BIGINT,wGroupID NVARCHAR(50), wSunPeopleID varchar(50), wLocation varchar(50)
	    );

		

    
	     --better don't put everything within try, for example
	     --getting mSysTable value
	     --getting currency, period, mCompany ...
	    
	   BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
		  IF @sBeginTranCount = 0
			 BEGIN
				BEGIN TRAN;
			 END;

		
		  IF (SELECT t.RowID
				FROM dbo.mTeam AS t
				INNER JOIN #sDataSet_SetTeam AS data ON t.wName = data.wName 
				WHERE t.RowID <> data.RowID AND t.wDeptRID = data.wDeptRID  AND t.wGroupID = data.wGroupID AND t.wLocation = data.wLocation AND ISNULL(t.wYearMth ,'') = '') > 0 BEGIN			
					
					SELECT @sName = wName FROM #sDataSet_SetTeam
					SET @pErrMsg = CONCAT(N'組別名稱',@sName,N'已存在!')
					RAISERROR(@pErrMsg, 11, 1);

		  END

	        
		  IF @pActionType = 'I'
			 BEGIN
				-- Set RowID by Sequence
				UPDATE
				    #sDataSet_SetTeam
				SET
				    RowID = 0;
				SELECT
				    @sRecCount = COUNT(*)
				FROM
				    #sDataSet_SetTeam;
				WHILE @sRuningIndex <= @sRecCount
				    BEGIN
					   EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
					
					   UPDATE
						  #sDataSet_SetTeam
					   SET
						  RowID = @sRowID
					   WHERE
						  wRowNum = @sRuningIndex;
					   SET @sRuningIndex = @sRuningIndex + 1;
				    END;    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenalty
				INSERT  INTO dbo.mTeam
					   (RowID,
						wName,
						wDeptRID,
						wCreateDt,
						wStatus,
						wUpdBy,
						wUpdDt,
						wYearMth,
						wOrgRID,
                        wGroupID,
						wSunPeopleID,
						wLocation)
					   SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','N','') to get below string
						  s.RowID,
						  s.wName,
						  s.wDeptRID,
						  @sNow,
						  s.wStatus,
						  s.wUpdBy,
						  @sNow,
						  '',
						  s.RowID,
                          s.wGroupID,
						  s.wSunPeopleID,
						  s.wLocation
					   FROM
						  #sDataSet_SetTeam s;

				EXEC spa.SetTeamMember @pXMLDtl, -- xml
				    @sRowID, -- bigint
				    @pMainCompNo, -- int
				    '', -- varchar(64)
				    @pErrCode OUTPUT, -- int
				    @pErrMsg OUTPUT; -- nvarchar(200)
			 END;
		  ELSE
			 IF @pActionType = 'U'
			 -- Can use dbo.fnGetAllFieldNameInTable('mTeam','','N','N','Y','tmp') to get below string
				BEGIN
				    UPDATE
					   ct
				    SET
					   wName = tmp.wName,
					   wDeptRID = tmp.wDeptRID,
					   wStatus = tmp.wStatus,
					   wUpdBy = tmp.wUpdBy,
					   wUpdDt = @sNow,
                       ct.wGroupID = tmp.wGroupID,
					   ct.wSunPeopleID = tmp.wSunPeopleID,
					   ct.wLocation = tmp.wLocation
				    FROM
					   dbo.mTeam ct
					   INNER JOIN #sDataSet_SetTeam tmp ON ct.RowID = tmp.RowID
				    WHERE
					   ct.RowID = tmp.RowID;

				    SELECT
					   @sRowID = RowID
				    FROM
					   #sDataSet_SetTeam;

				    EXEC spa.SetTeamMember @pXMLDtl, -- xml
					   @sRowID, -- bigint
					   @pMainCompNo, -- int
					   '', -- varchar(64)
					   @pErrCode OUTPUT, -- int
					   @pErrMsg OUTPUT; -- nvarchar(200)

					   IF	@pErrCode <> 0
					   BEGIN
					   	RAISERROR (@pErrMsg, 11, 1)
					   END
				END;
			 ELSE
				IF @pActionType = 'D'
				    BEGIN
					   --UPDATE
						  --dbo.eTeamMembers
					   --SET
						  --wStatus = 'T'
					   --WHERE
						  --wTeamRID IN ( SELECT
								--	   RowID
								--	 FROM
								--	   #sDataSet_SetTeam );
					   UPDATE
						  dbo.mTeam
					   SET
						  wStatus = 'T'
					   WHERE
						  RowID IN ( SELECT
								    RowID
								   FROM
								    #sDataSet_SetTeam );


				    END;


	
		  IF @sBeginTranCount = 0 AND
			 @@trancount > 0
			 BEGIN
				COMMIT;
			 END;

		  SELECT
			 *
		  FROM
			 #sDataSet_SetTeam;
		  RETURN;
	   END TRY
	   BEGIN CATCH
		  DECLARE
			 @sErrorNum INT,
			 @sCatchErrorMessage NVARCHAR(4000),
			 @xstate INT,
			 @sProcedureName VARCHAR(100),
			 @sRtnCodeLog INT,
			 @sErrMessageLog NVARCHAR(4000);
	        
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
			
		  IF @sBeginTranCount = 0 AND
			 ( @xstate = 1 OR
			   @xstate = -1 )
			 BEGIN
				-- transaction created within this sp
				ROLLBACK;
			 END;
	        
	        -- Write Log
		  EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	   END CATCH;
	
	   EXEC sys.sp_xml_removedocument @sDocHandle;

		
		
    END;



GO
