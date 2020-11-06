SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerAgent]
    @pXML        XML,
    @pMainCompNo INT,
    @pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pReturnResult	CHAR(1) = 'Y',
    @pNonceToken VARCHAR(64),
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

	 --for dbml		
    /*
	DECLARE @dbml AS TABLE(
		RowID bigint
	)
	SELECT * FROM  @dbml
	RETURN 
	--	*/

    DECLARE @sThisTableName VARCHAR(50) = 'PokerAgent', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sBatchGuid VARCHAR(30);


    DECLARE @vDataSet_SetPokerAgent  TABLE
    (
        RowNum      BIGINT,
		[RowID]     BIGINT,
        [AgentCodeIn] [varchar] (14),
		[PokerNickName] [nvarchar] (50),
		[IsActivatePoker] [char] (1),
		IsInsurePoker [char] (1)  ,
		IsPokerMNotic [char] (1)  ,
		[ExcludePokerComm] [char] (1),
		[PokerShowWinPercent] [char] (1),
		[ProfilePic] [varchar] (50) ,
		[PreferLang] [varchar] (50),
		[ChatID] [varchar] (64),
		[ChatPW] [varchar] (50),
		[ChatToken] [varchar] (255),
		[ChatAuth] [varchar] (255),
		[IsActivateAgent] [char] (1)  ,
		[UserId] [varchar] (64),
		[Password] [varchar] (50),
		[Tel] [nvarchar] (50),
		[PassportName] [nvarchar] (50),
		[PassportId] [varchar] (64),
		[BirthDate] DATE,
		[UpdBy] [BIGINT],
		[UpdDT] datetime2(7),
		RecStatus CHAR(1),
		RecordState VARCHAR(1)
    );
	

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetPokerAgent
    (
        RowNum,    
		RowID,
        AgentCodeIn,
        PokerNickName,
        IsActivatePoker,
		IsInsurePoker,
        IsPokerMNotic,
        ExcludePokerComm,
        [PokerShowWinPercent],
        [ProfilePic],
        [PreferLang],
        [ChatID],
        [ChatPW],
        [ChatToken],
        [ChatAuth],
		[IsActivateAgent],
		[UserId],
		[Password],
		[Tel], 
		[PassportName],
		[PassportId],
		[BirthDate],
        [UpdBy],
        [UpdDT],
		RecStatus,
		RecordState
    )  
    SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@RowID', 'bigint')) AS RowNum, 
	  	   T.tmp.value('@RowID', 'bigint')                    AS RowID, 
		   T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')         AS AgentCodeIn,      
           T.tmp.value('@PokerNickName', 'nvarchar(50)')	  AS PokerNickName,
		   T.tmp.value('@IsActivatePoker', 'char(1)')		  AS IsActivatePoker,
		   T.tmp.value('@IsInsurePoker', 'char(1)')			  AS IsInsurePoker,
		   T.tmp.value('@IsPokerMNotic', 'char(1)')			  AS IsPokerMNotic,
		   T.tmp.value('@ExcludePokerComm', 'char(1)')		  AS ExcludePokerComm,
		   T.tmp.value('@PokerShowWinPercent', 'char(1)')     AS PokerShowWinPercent,
		   T.tmp.value('@ProfilePic', 'varchar(50)')		  AS ProfilePic,
		   T.tmp.value('@PreferLang', 'varchar(50)')		  AS PreferLang,		    
           T.tmp.value('@ChatID', 'varchar(64)')			  AS ChatID,
		   T.tmp.value('@ChatPW', 'varchar(50)')			  AS ChatPW,      
		   T.tmp.value('@ChatToken', 'varchar(255)')		  AS ChatToken,
           T.tmp.value('@ChatAuth', 'varchar(255)')			  AS ChatAuth,
		   T.tmp.value('@IsActivateAgent', 'char(1)')		  AS IsActivateAgent,
		   T.tmp.value('@UserId', 'varchar(64)')		      AS UserId,		    
           T.tmp.value('@Password', 'varchar(50)')			  AS Password,
		   T.tmp.value('@Tel', 'nvarchar(50)')			      AS Tel,      
		   T.tmp.value('@PassportName', 'nvarchar(50)')		  AS PassportName,
           T.tmp.value('@PassportId', 'varchar(64)')		  AS PassportId,
		   T.tmp.value('@BirthDate', 'Date')			      AS BirthDate,
		   T.tmp.value('@UpdBy', 'bigint')					  AS UpdBy,
		   T.tmp.value('@UpdDT', 'datetime2(7)')			  AS UpdDT,
		   T.tmp.value('@RecStatus', 'char(1)')			  AS RecStatus,
		   T.tmp.value('@RecordState', 'VARCHAR(1)')		  AS RecordState
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
    WHERE T.tmp.value('@RowID', 'bigint') IS NOT NULL;



    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerAgent))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerAgent
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN

			    SELECT @sRowID = RowID
                FROM @vDataSet_SetPokerAgent
                WHERE RowNum = @sLoopStart

				IF(ISNULL(@sRowID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;  
					   UPDATE @vDataSet_SetPokerAgent SET RowID =@sRowID WHERE RowNum = @sLoopStart                     
				END		
	
	    
                INSERT INTO dbo.PokerAgent
                (
                    RowID,
				    AgentCodeIn,
                    PokerNickName,
                    IsActivatePoker,
                    IsInsurePoker,
                    IsPokerMNotic,
                    ExcludePokerComm,
                    PokerShowWinPercent,
                    ProfilePic,
                    PreferLang,
                    ChatID,
                    ChatPW,
                    ChatToken,
                    ChatAuth,
					IsActivateAgent,
		            UserId,
		            Password,
		            Tel, 
		            PassportName,
		            PassportId,
		            BirthDate,
                    UpdBy,
                    UpdDT,
					RecStatus
                )         
              SELECT 
			         RowID,
                     AgentCodeIn,
                     PokerNickName,
                     IsActivatePoker,
					 IsInsurePoker,
                     IsPokerMNotic,
                     ExcludePokerComm,
                     PokerShowWinPercent,
                     ProfilePic,
                     PreferLang,
                     ChatID,
                     ChatPW,
                     ChatToken,
                     ChatAuth,
					 IsActivateAgent,
		             UserId,
		             Password,
		             Tel, 
		             PassportName,
		             PassportId,
		             BirthDate,
                     UpdBy,
                     UpdDT,
					 'A'
                FROM @vDataSet_SetPokerAgent
                WHERE RowNum = @sLoopStart;
				                
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerAgent
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN
			

                UPDATE pa	
                SET pa.AgentCodeIn=ISNULL(tmp.AgentCodeIn, pa.AgentCodeIn),
                    pa.PokerNickName=ISNULL(tmp.PokerNickName, pa.PokerNickName),
                    pa.IsActivatePoker=ISNULL(tmp.IsActivatePoker, pa.IsActivatePoker),
                    pa.IsInsurePoker=ISNULL(tmp.IsInsurePoker, pa.IsInsurePoker),
                    pa.IsPokerMNotic=ISNULL(tmp.IsPokerMNotic, pa.IsPokerMNotic),
                    pa.ExcludePokerComm=ISNULL(tmp.ExcludePokerComm, pa.ExcludePokerComm),
                    pa.PokerShowWinPercent=ISNULL(tmp.PokerShowWinPercent, pa.PokerShowWinPercent),
                    pa.ProfilePic=ISNULL(tmp.ProfilePic, pa.ProfilePic),
                    pa.PreferLang=ISNULL(tmp.PreferLang, pa.PreferLang),
                    pa.ChatID=ISNULL(tmp.ChatID, pa.ChatID),
                    pa.ChatPW=ISNULL(tmp.ChatPW, pa.ChatPW),
                    pa.ChatToken=ISNULL(tmp.ChatToken, pa.ChatToken),
                    pa.ChatAuth=ISNULL(tmp.ChatAuth, pa.ChatAuth),
					pa.IsActivateAgent = ISNULL(tmp.IsActivateAgent, pa.IsActivatePoker),
		            pa.UserId = ISNULL(tmp.UserId, pa.UserId),
		            pa.Password = ISNULL(tmp.Password, pa.Password),
		            pa.Tel = ISNULL(tmp.Tel, pa.Tel), 
		            pa.PassportName = ISNULL(tmp.PassportName, pa.PassportName),
		            pa.PassportId = ISNULL(tmp.PassportId, pa.PassportId),
		            pa.BirthDate = ISNULL(tmp.BirthDate, pa.BirthDate),
                    pa.UpdBy=tmp.UpdBy,
                    pa.UpdDt=ISNULL(tmp.UpdDT, SYSDATETIME()),
					pa.RecStatus = ISNULL(tmp.RecStatus, pa.RecStatus)
                FROM dbo.PokerAgent                AS pa
                INNER JOIN @vDataSet_SetPokerAgent AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pa.RowID = tmp.RowID;

            END;
          /*
	 ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerLevel
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN

                UPDATE pl
                SET pl.RecStatus = 'T',
                    pl.UpdBy = tmp.UpdBy,
                    pl.UpdDT = tmp.UpdDT
                FROM dbo.PokerNews                AS pl
                INNER JOIN @vDataSet_SetPokerLevel AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;
            END;
				  */ 

            SET @sLoopStart = @sLoopStart + 1;

        END;

	

        -- Return RowID 
	  IF (@pReturnResult = 'Y') BEGIN
      SELECT
           	RowID = RowID
             FROM
             	@vDataSet_SetPokerAgent
	  End
				
        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;

    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;

            -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo,
                                   @pMainCompNo,
                                   'DB',
                                   'ERROR',
                                   @sProcedureName,
                                   @pErrMsg,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;
        END;
        ELSE
            THROW;
    END CATCH;



END;









GO
