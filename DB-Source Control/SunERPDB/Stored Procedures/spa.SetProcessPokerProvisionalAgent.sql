SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPokerProvisionalAgent]
	(	

	@pPokerProvisionalAgentRID BIGINT,
	@pAgentCodeIn VARCHAR(14),
	@pPokerBetLimitRID bigint,
	@pProvisionalDate date,
	@pPokerGameType varchar(20),
	@pLanguage VARCHAR(10),
	@pRecordState varchar(1),
	@pMainCompNo			INT,
    @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'PokerProvisionalAgent', -- For RowID
    	@sBeginTranCount		INT = 0,  
		@sNow					DATETIME2 = dbo.fnUTC8Now(),
		@sPokerAgent XML,
		@sPokerProvisionalAgent XML,
		@sPokerSessionRID BIGINT,
		@sIsNewPokerAgent BIT=0,
		@sCompNo BIGINT=0;

 
		SELECT @sCompNo=CompNo FROM dbo.PokerBetLimitSet WHERE RowID=@pPokerBetLimitRID


		 DECLARE @sReturnRowID TABLE (
	    		RowID		BIGINT
		 )
	
    DECLARE @vDataSet_SetPokerProvisionalAgent  TABLE
    (
        RowNum      BIGINT,
		[RowID] [bigint] ,
		[AgentCodeIn] [varchar] (14),
		[PokerBetLimitRID] [bigint] ,
		[ProvisionalDate] [date] ,
		[PokerGameType] [varchar] (20) ,
		[RecStatus] [char] (1),
		[UpdBy] [bigint],
		[UpdDT]  datetime2(7),
		[CrtBy] [bigint],
		[CrtTimestamp] datetime2(7),
		RecordState VARCHAR(1)
    );
	
	

    SET @sBeginTranCount = @@trancount;
	
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END	
		 
		IF @pRecordState='I' BEGIN
		                       
		              		
				IF(ISNULL(@pPokerProvisionalAgentRID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @pPokerProvisionalAgentRID OUTPUT;                           
				END				
						

				;WITH ctePokerProvisionalAgent AS(
					SELECT @pPokerProvisionalAgentRID AS RowID,
                           @pAgentCodeIn AS AgentCodeIn,
                           @pPokerBetLimitRID AS  PokerBetLimitRID,
                           @pProvisionalDate as  ProvisionalDate,
                           @pPokerGameType as  PokerGameType,
                           'A'    RecStatus,
                           0 AS UpdBy,
                           @sNow UpdDT,
                           0 AS CrtBy,
                           @sNow AS CrtTimestamp,
						   @pRecordState AS RecordState							
				)
					SELECT @sPokerProvisionalAgent= (  
							SELECT ctepa.RowID,
                                  ctepa.AgentCodeIn,
                                  ctepa.PokerBetLimitRID,
                                  ctepa.ProvisionalDate,
                                  ctepa.PokerGameType,
                                  ctepa.RecStatus,
                                  ctepa.UpdBy,
                                  ctepa.UpdDT,
                                  ctepa.CrtBy,
                                  ctepa.CrtTimestamp,
                                  ctepa.RecordState
							 --  'I' AS RecordState
						FROM ctePokerProvisionalAgent AS ctepa
						FOR XML RAW('Record'), ROOT('DataSet')
						)
                
               	EXEC spa.SetPokerProvisionalAgent @pXML = @sPokerProvisionalAgent,                 -- xml
	                                  @pMainCompNo = @pMainCompNo,             -- int
	                                  @pTestMode = 0,               -- int
	                                  @pNonceToken = '',            -- varchar(64)
	                                  @pErrCode = @pErrCode OUTPUT, -- int
	                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	


	      END	ELSE IF @pRecordState='D' BEGIN

		  
				;WITH ctePokerProvisionalAgent AS(
					SELECT ppa.RowID,
                           ppa.AgentCodeIn,
                           ppa.PokerBetLimitRID,
                           ppa.ProvisionalDate,
                           ppa.PokerGameType,
                           ppa.RecStatus,
                           ppa.UpdBy,
                           @sNow AS UpdDT,
                           ppa.CrtBy,
                           ppa.CrtTimestamp,
						   @pRecordState AS RecordState							
				   FROM dbo.PokerProvisionalAgent ppa 
				   WHERE ppa.RowID=@pPokerProvisionalAgentRID			
				)
					SELECT @sPokerProvisionalAgent= (  
							SELECT ctepa.RowID,
                                  ctepa.AgentCodeIn,
                                  ctepa.PokerBetLimitRID,
                                  ctepa.ProvisionalDate,
                                  ctepa.PokerGameType,
                                  ctepa.RecStatus,
                                  ctepa.UpdBy,
                                  ctepa.UpdDT,
                                  ctepa.CrtBy,
                                  ctepa.CrtTimestamp,
                                  ctepa.RecordState
							 --  'I' AS RecordState
						FROM ctePokerProvisionalAgent AS ctepa
						FOR XML RAW('Record'), ROOT('DataSet')
						)
                
               	EXEC spa.SetPokerProvisionalAgent @pXML = @sPokerProvisionalAgent,                 -- xml
	                                  @pMainCompNo = @pMainCompNo,             -- int
	                                  @pTestMode = 0,               -- int
	                                  @pNonceToken = '',            -- varchar(64)
	                                  @pErrCode = @pErrCode OUTPUT, -- int
	                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		  END

		 

		  ;WITH ctePokerAgent AS (
				SELECT	PokerNickName,
						CASE WHEN ISNULL(AgentCodeIn,'')='' THEN CAST(RowID AS VARCHAR(50))  ELSE AgentCodeIn  END AS AgentCodeIn,
						ProfilePic,
						PreferLang
				FROM dbo.PokerAgent
			)
		  SELECT PPA.RowID AS PokerProvisionalAgentRID,
			   ppa.AgentCodeIn,
			   pa.PokerNickName,
			   ma.wAgentCode AS AgentCode,
			   ma.wAgentCode_Display AS AgentCode_Display,
			   ma.wCName AS AgentCName,
			   ma.wEName AS AgentEName,
			   pbls.CompNo,
			   ISNULL(mul.wTitle,'') AS CompName,
			   pbls.CageCodeIn,
			   pbls.CurrCode,
			   ppa.ProvisionalDate,			
			   ppa.PokerGameType,
			   pbls.BigBlind,
			   pbls.SmallBlind,
			   pbls.MinCapital,
			   pbls.RowID AS PokerBetLimitRID,
			   pa.ProfilePic,
			   pa.PreferLang,			   
			   ISNULL(pl.RecLevel,1) AS RecLevel,
		       ISNULL(pl.RecExp,0) AS RecExp,
			   ISNULL(pel.FromExp,0) AS FromExp,
		       ISNULL(pel.ToExp,0) AS ToExp
		 FROM dbo.PokerProvisionalAgent ppa
		 INNER JOIN dbo.PokerBetLimitSet pbls ON pbls.RowID=ppa.PokerBetLimitRID
		 INNER JOIN ctePokerAgent pa ON pa.AgentCodeIn=ppa.AgentCodeIn
		 LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn = ppa.AgentCodeIn
		 LEFT JOIN dbo.PokerExpLevel pel ON pel.RecLevel = ISNULL(pl.RecLevel,1)
		 LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=pa.AgentCodeIn
		 LEFT JOIN RollsMary.dbo.mLookUpLang mul ON mul.wCode=pbls.CompNo AND  mul.wType='TT_COMPANY' AND  mul.wLang= ISNULL(@pLanguage,'zh-TW')
		--		 WHERE  ppa.RowID=@pPokerProvisionalAgentRID
		WHERE (pbls.CompNo=@sCompNo OR ISNULL(@sCompNo,0)=0) AND ppa.RecStatus = 'A'
			--(ppa.ProvisionalDate=@pProvisionalDate OR ISNULL(@pProvisionalDate,'')='')　AND 
          

		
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
	

END








GO
