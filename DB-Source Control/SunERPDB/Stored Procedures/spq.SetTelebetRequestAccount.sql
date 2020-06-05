SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[SetTelebetRequestAccount]
(
	/*
	 DECLARE   @pErrCode INT = 0 ,
      @pErrMsg NVARCHAR(200);
	 exec  [spq].[SetTelebetRequestAccount] N'<DataSet><Record RowID="1" CrtTimestamp="2018-11-15T00:00:00" LastName="三隆" FirstName="李" TelbDisplayName="dgsds" TelbDialCode="020" TelbTel="3523232" Ratio="0.5000" CurrCode="HKD" CreditAmount="200.0000" IsReadyRemittance="Y" ContactIM="QQ" IVRPwd="123" TelbPwd="123" ApprovedStatus="I" WorldCheckStatus="I" RecStatus="I" Address="sdfgsdgwse" Remark="sdgdssdfs" UpdBy="1" UpdDT="2018-11-15T00:00:00" RecordState="I" /></DataSet>'
	 ,10,0,'','Y', @pErrCode OUTPUT, @pErrMsg OUTPUT
 SELECT @pErrCode, @pErrMsg
	*/
      @pXML XML ,      
	  @pMainCompNo INT ,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  @pNonceToken VARCHAR(64) ,
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
  BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

		 DECLARE  @sThisTableName	VARCHAR(50) = 'TelebetRequestAccount', -- For RowID
            @sBeginTranCount	INT = 0 ,
            @sDocHandle			INT,
            @sRecCount			INT = 0,
	        @sCurrIndex		    INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
    
		DECLARE @vDataSet_TemDataForSet TABLE(
			wRowNum  BIGINT IDENTITY(1, 1) PRIMARY KEY,
			RowID BIGINT, 
			[CrtTimestamp] DATETIME2(7), 
			[LastName] NVARCHAR(50),
			[FirstName] NVARCHAR(50), 
			[TelbDisplayName] NVARCHAR(50), 
			[TelbDialCode] VARCHAR(5), 
			[TelbTel] VARCHAR(20), 
			[Ratio] NUMERIC(18,4),
			[CurrCode] VARCHAR(3), 
			[CreditAmount]  NUMERIC(18,4),
			[IsReadyRemittance] VARCHAR(1),
			[ContactIM] VARCHAR(20),
			[IVRPwd] VARCHAR(64),
			[TelbPwd] VARCHAR(64),
			[ApprovedStatus] VARCHAR(1),
			[WorldCheckStatus] VARCHAR(1),
			[RecStatus] VARCHAR(1),
			[Address] NVARCHAR(100),
			[Remark] NVARCHAR(200),
			UpdBy BIGINT, 
			UpdDT DATETIME2, 
			RecordState VARCHAR(1)
		)
        
		INSERT INTO @vDataSet_TemDataForSet(
		    [RowID] , 
			[CrtTimestamp] , 
			[LastName] ,
			[FirstName] , 
			[TelbDisplayName] , 
			[TelbDialCode] , 
			[TelbTel] , 
			[Ratio] ,
			[CurrCode] , 
			[CreditAmount] ,
			[IsReadyRemittance] ,
			[ContactIM] ,
			[IVRPwd] ,
			[TelbPwd] ,
			[ApprovedStatus] ,
			[WorldCheckStatus] ,
			[RecStatus] ,
			[Address] ,
			[Remark] ,
			UpdBy , 
			UpdDT , 
			RecordState 
		)
	 SELECT [RowID]             = T.tmp.value('@RowID',			'BIGINT'), 
			[CrtTimestamp]      = T.tmp.value('@CrtTimestamp',  'DATETIME2(7)'),
			[LastName]          = T.tmp.value('@LastName',		'NVARCHAR(50)'),
			[FirstName]         = T.tmp.value('@FirstName',		'NVARCHAR(50)'), 
			[TelbDisplayName]   = T.tmp.value('@TelbDisplayName','NVARCHAR(50)'),
			[TelbDialCode]      = T.tmp.value('@TelbDialCode',  'VARCHAR(5)'),
			[TelbTel]           = T.tmp.value('@TelbTel',		'VARCHAR(20)'), 
			[Ratio]             = T.tmp.value('@Ratio',			'NUMERIC(18,4)'),
			[CurrCode]          = T.tmp.value('@CurrCode',		'VARCHAR(3)'), 
			[CreditAmount]      = T.tmp.value('@CreditAmount',	'NUMERIC(18,4)'),
			[IsReadyRemittance] = T.tmp.value('@IsReadyRemittance','VARCHAR(1)'),
			[ContactIM]         = T.tmp.value('@ContactIM',		'VARCHAR(20)'),
			[IVRPwd]            = T.tmp.value('@IVRPwd',		'VARCHAR(64)'),
			[TelbPwd]           = T.tmp.value('@TelbPwd',		'VARCHAR(64)'),
			[ApprovedStatus]    = T.tmp.value('@ApprovedStatus','VARCHAR(1)'),
			[WorldCheckStatus]  = T.tmp.value('@WorldCheckStatus','VARCHAR(1)'),
			[RecStatus]         = T.tmp.value('@RecStatus',		'VARCHAR(1)'),
			[Address]           = T.tmp.value('@Address',		'NVARCHAR(100)'), 
			[Remark]            = T.tmp.value('@Remark',		'NVARCHAR(200)'),
			UpdBy               = T.tmp.value('@UpdBy',			'BIGINT'), 
			UpdDT               = T.tmp.value('@UpdDT',			'DATETIME2(7)'), 
			RecordState         = T.tmp.value('@RecordState',	'VARCHAR(1)')
	    FROM @pXML.nodes('/DataSet/Record') T (tmp)
		        
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM    @vDataSet_TemDataForSet
						WHERE   RecordState = 'I' )
                BEGIN
					SELECT @sRecCount = COUNT(*) FROM @vDataSet_TemDataForSet WHERE RecordState = 'I'
					EXEC RollsMary.spa.GetRowID_Mut @pMainCompNo, @sThisTableName, @sRecCount, @sRowID OUTPUT
					SET @sRowID = @sRowID - @sRecCount

					UPDATE @vDataSet_TemDataForSet SET RowID = wRowNum + @sRowID WHERE RecordState = 'I' ;

					INSERT  INTO [dbo].[TelebetRequestAccount]
					(RowID,CrtTimestamp, LastName, FirstName, TelbDisplayName, TelbDialCode, TelbTel, Ratio, CurrCode, CreditAmount, IsReadyRemittance, ContactIM, IVRPwd, TelbPwd, ApprovedStatus, WorldCheckStatus, RecStatus, [Address], Remark, UpdBy, UpdDT)
					SELECT  RowID,CrtTimestamp, LastName, FirstName, TelbDisplayName, TelbDialCode, TelbTel, Ratio, CurrCode, CreditAmount, IsReadyRemittance, ContactIM, IVRPwd, TelbPwd, ApprovedStatus, WorldCheckStatus, RecStatus, [Address], Remark, UpdBy, UpdDT
					FROM @vDataSet_TemDataForSet
					WHERE RecordState = 'I' 
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    @vDataSet_TemDataForSet
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE oth_t SET CrtTimestamp = tmp.CrtTimestamp, LastName = tmp.LastName, FirstName = tmp.FirstName, TelbDisplayName = tmp.TelbDisplayName, TelbDialCode = tmp.TelbDialCode, 
					                 TelbTel = tmp.TelbTel, Ratio = tmp.Ratio, CurrCode = tmp.CurrCode, CreditAmount = tmp.CreditAmount, IsReadyRemittance = tmp.IsReadyRemittance, ContactIM = tmp.ContactIM, 
									 IVRPwd = tmp.IVRPwd, TelbPwd = tmp.TelbPwd, ApprovedStatus = tmp.ApprovedStatus, WorldCheckStatus = tmp.WorldCheckStatus, RecStatus = tmp.RecStatus, [Address] = tmp.[Address], 
									 Remark = tmp.Remark, UpdBy = tmp.UpdBy, UpdDt = @sNow 
					FROM [dbo].[TelebetRequestAccount] oth_t INNER JOIN @vDataSet_TemDataForSet tmp ON oth_t.RowID = tmp.RowID					
                    WHERE tmp.RecordState = 'U';
                END;

		--      IF EXISTS ( SELECT  1
		--                  FROM #sDataSet_TemDataForSet
					--WHERE RecordState = 'D' )
		--          BEGIN			
		--   		UPDATE [dbo].[TelebetRequestAccount] SET wStatus = 'T' WHERE RowID IN (SELECT RowID FROM  #sDataSet_TemDataForSet WHERE RecordState = 'D');
		--   	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	             
		--      END
	
			-- Return RowID affected
			IF (@pReturnResultSet = 'Y')
		    BEGIN
				SELECT
	        		RowID
				FROM
	        		@vDataSet_TemDataForSet
	        END

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
	        END
			
	    END TRY
	    BEGIN CATCH
			DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	    END CATCH
END



GO
