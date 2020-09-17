SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustomer]
    @pXML XML,
    @pActionType CHAR(1), -- I/U/D
    @pMainCompNo INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64) ,
    @pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) OUTPUT
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
        DECLARE 
			@sThisTableName		VARCHAR(50) = 'Customer' , -- For RowID
            @sBeginTranCount	INT = 0 ,
            @sRecCount			INT = 0 ,
            @sRuningIndex		INT = 1 ,
            @sRowID				BIGINT = 0,
			@sCustomerID		VARCHAR(15) = '';

        DECLARE @vDataSet_SetCustomer TABLE
        (
            wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY ,
            RowID BIGINT ,
            CustomerID VARCHAR(14) ,
            CustName NVARCHAR(50) ,
            NickName NVARCHAR(50) ,
            BirthDate DATE ,
            Nationality VARCHAR(3) ,
            PlaceOfBirth VARCHAR(3) ,
            Sex CHAR(1) ,
            Lang VARCHAR(3) ,
            SMSLang VARCHAR(3) ,
            IsOwner CHAR(1) ,
            Introducer BIGINT ,
            CustRemark NVARCHAR(500) ,
			ProvinceCode VARCHAR(14),
			CityCode VARCHAR(14),
			CountyCode VARCHAR(14),
			Remark nvarchar(500),  -- 客人備註
            RecStatus CHAR(1) ,
            UpdBy BIGINT ,
            UpdDt DATETIME2(7)
        );

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';


        INSERT INTO @vDataSet_SetCustomer
        ( 
			RowID ,
            CustomerID ,
            CustName ,
            NickName ,
            BirthDate ,
            Nationality ,
            PlaceOfBirth ,
            Sex ,
            Lang ,
            SMSLang ,
            IsOwner ,
            Introducer ,
            CustRemark ,
			ProvinceCode,
			CityCode,
			CountyCode,
			Remark,
            RecStatus ,
            UpdBy ,
            UpdDt
	    )
        SELECT  
			RowID = T.tmp.value('@RowID', 'BIGINT') ,
            CustomerID = T.tmp.value('@CustomerID', 'VARCHAR(14)') ,
            CustName = T.tmp.value('@CustName', 'NVARCHAR(50)') ,
            NickName = T.tmp.value('@NickName', 'NVARCHAR(50)') ,
            BirthDate = T.tmp.value('@BirthDate', 'DATE') ,
            Nationality = T.tmp.value('@Nationality', 'VARCHAR(3)') ,
            PlaceOfBirth = T.tmp.value('@PlaceOfBirth', 'VARCHAR(3)') ,
            Sex = T.tmp.value('@Sex', 'CHAR(1)') ,
            Lang = T.tmp.value('@Lang', 'VARCHAR(3)') ,
            SMSLang = T.tmp.value('@SMSLang', 'VARCHAR(3)') ,
            IsOwner = T.tmp.value('@IsOwner', 'CHAR(1)') ,
            Introducer = T.tmp.value('@Introducer', 'BIGINT') ,
            CustRemark = T.tmp.value('@CustRemark', 'NVARCHAR(500)') ,
			ProvinceCode = T.tmp.value('@ProvinceCode', 'VARCHAR(14)') ,
			CityCode = T.tmp.value('@CityCode', 'VARCHAR(14)') ,
			CountyCode = T.tmp.value('@CountyCode', 'VARCHAR(14)') ,
			Remark = T.tmp.value('@Remark', 'NVARCHAR(500)') ,
            RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)') ,
            UpdBy = T.tmp.value('@UpdBy', 'BIGINT') ,
            UpdDt = T.tmp.value('@UpdDt', 'DATETIME2(7)')
        FROM @pXML.nodes('/DataSet/Record') T ( tmp )
		WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
    
	
        BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;
        
            IF @pActionType = 'I'
            BEGIN
				-- Set RowID by Sequence
                UPDATE  @vDataSet_SetCustomer
                SET     RowID = 0;
                SELECT  @sRecCount = COUNT(*)
                FROM    @vDataSet_SetCustomer;
                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
				
					DECLARE @rtn VARCHAR(15);
					EXEC [spa].[GetAutoGenRefNo] @pCompNo = 0,       -- int
					                             @pCageCodeIn = '',  -- varchar(14)
					                             @pLocationGrp = '', -- varchar(15)
					                             @pType = 'CUST',        -- varchar(20)
					                             @rtn = @sCustomerID OUTPUT  -- varchar(15)
					
					UPDATE @vDataSet_SetCustomer
                    SET     
						RowID = @sRowID,
						CustomerID = @sCustomerID
                    WHERE wRowNum = @sRuningIndex;
                    SET @sRuningIndex = @sRuningIndex + 1;
                END;    		        
			
				-- MAIN Logic here, example here is inserting dataset to eChipTran
				INSERT  INTO dbo.Customer
				(
				    RowID,
				    CustomerID,
				    CustName,
				    NickName,
				    BirthDate,
				    CrtTimestamp,
				    Nationality,
				    PlaceOfBirth,
				    Sex,
				    Lang,
				    SMSLang,
				    IsOwner,
				    Introducer,
				    CustRemark,
				    ProvinceCode,
				    CityCode,
				    CountyCode,
					Remark,
				    RecStatus,
				    UpdBy,
				    UpdDT
				)
				SELECT  
					RowID ,
					CustomerID ,
					CustName ,
					NickName ,
					BirthDate ,
					dbo.fnUTC8Now() ,
					Nationality ,
					PlaceOfBirth ,
					Sex ,
					Lang ,
					SMSLang ,
					IsOwner ,
					Introducer ,
					CustRemark ,
					ProvinceCode,
				    CityCode,
				    CountyCode,
					Remark,
					RecStatus ,
					UpdBy ,
					UpdDt
				FROM @vDataSet_SetCustomer;

				EXEC spa.SetCreatePersonRelation @pRefTable = 'Customer',              -- varchar(20)
	                                        @pRefRid = @sCustomerID,                 -- bigint
	                                        @pMainCompNo = @pMainCompNo,             -- int
	                                        @pErrCode = @pErrCode OUTPUT, -- int
	                                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
            END;
            ELSE
                IF @pActionType = 'U'
                BEGIN
        			-- Comment field(s) not allow to update
        			-- For exmaple Here, wCashChip & wNNChip is not allowed to update
                    UPDATE  c
                    SET     
						RowID = tmp.RowID ,
                        CustomerID = tmp.CustomerID ,
                        CustName = tmp.CustName ,
                        NickName = tmp.NickName ,
                        BirthDate = tmp.BirthDate ,
                        Nationality = tmp.Nationality ,
                        PlaceOfBirth = tmp.PlaceOfBirth ,
                        Sex = tmp.Sex ,
                        Lang = tmp.Lang ,
                        SMSLang = tmp.SMSLang ,
                        IsOwner = tmp.IsOwner ,
                        Introducer = tmp.Introducer ,
                        CustRemark = tmp.CustRemark ,
						ProvinceCode = tmp.ProvinceCode,
						CityCode = tmp.CityCode,
						CountyCode = tmp.CountyCode,
						Remark = tmp.Remark,
                        RecStatus = tmp.RecStatus ,
                        UpdBy = tmp.UpdBy ,
                        UpdDt = tmp.UpdDt
                    FROM dbo.Customer c
                    INNER JOIN @vDataSet_SetCustomer tmp 
						ON c.RowID = tmp.RowID;
                    END;
                ELSE
                IF @pActionType = 'D'
                BEGIN
        			--DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
        			-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
                    SET @pErrCode = 1;
                    RAISERROR ('Deleted operation is not allowed', 16, 1);
                END;

			-- Return RowID affected
            SELECT  RowID = RowID
            FROM    @vDataSet_SetCustomer;

            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
				IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
            END;
		
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 999;
            END;
			SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

            IF @sBeginTranCount = 0
            BEGIN
                IF @xstate <> 0
                    ROLLBACK;
        
				-- Write Log
                EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
            ELSE
                THROW;
        END CATCH;

		   

    END;


GO
