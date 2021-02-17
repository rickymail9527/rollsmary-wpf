SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetAgentContactMethod]
    (
      @pXML XML ,
      @pActionType CHAR(1) , -- I/U/D
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64),
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) = '' OUTPUT
	)
/* Case consideration
- Allow agent has same type record, as agent may have serveral wechat etc

*/
/* Test
DECLARE @vErrCode INT, @vErrMsg NVARCHAR(200)
EXEC spa.SetAgentContactMethod 
	N'<DataSet><Record RowID="-1" wAgentCodeIn="1000010180" wPriority="1" wType="WECHAT" wValue="jaywalkerhk" wRemark="這是測試 SP 備註" 
	wStatus="A" wCrtBy="1" wUpdBy="1"/></DataSet>',
	'I', 99, '', @vErrCode, @vErrMsg
SELECT @vErrCode, @vErrMsg
SELECT top 100 * FROM mAgentContactMethod order by wUpdDt
*/
AS
    BEGIN
        SET NOCOUNT ON;
	    DECLARE 
			@vThisTableName VARCHAR(50) = 'mAgentContactMethod' , -- For RowID 
            @vBeginTranCount INT = 0 ,
            @vRecCount INT = 0 ,
            @vRuningIndex INT = 1 ,
            @vRowID BIGINT = 0,
			@vRefNo BIGINT = 0,
            @vDocHandle INT;
	        
        SET @vBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 , @pErrMsg = '';
	    
        -- dbml
		--declare @vRtnList table (
		--	RowID bigint not null
		--)
		--Select * from @vRtnList
		--return

		EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pXML;
	    
	    --  
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_SetAgentContactMethod
        FROM    OPENXML (@vDocHandle, 'DataSet/Record', 1)
		WITH (
				-- PRINT [dbo].[fnGetAllFieldNameInTable]('mAgentContactMethod', '', 'Y', '', '', '')
			RowID BIGINT, wAgentCodeIn VARCHAR(14), wPriority INT, wType VARCHAR(30), wValue NVARCHAR(50), 
			wRemark NVARCHAR(100), wStatus CHAR(1), wCrtDt DATETIME2, wCrtBy BIGINT, wUpdDt DATETIME2, wUpdBy BIGINT
		);

		 --better don't put everything within try, for example
	     --getting mSysTable value
	     --getting currency, period, mCompany ...
	    
        BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
            IF @vBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence
				UPDATE  #sDataSet_SetAgentContactMethod
				SET     RowID = 0;
				SELECT  @vRecCount = COUNT(*)
				FROM    #sDataSet_SetAgentContactMethod;
				
                WHILE @vRuningIndex <= @vRecCount BEGIN
					EXEC dbo.spaGetRowID @pMainCompNo, @vThisTableName, 1, @vRowID OUTPUT;

					UPDATE  #sDataSet_SetAgentContactMethod
					SET     RowID = @vRowID
					WHERE   wRowNum = @vRuningIndex;
					SET @vRuningIndex = @vRuningIndex + 1;
				END;
				-- MAIN Logic here, example here is inserting dataset to mAgentContactMethod
				-- PRINT [dbo].[fnGetAllFieldNameInTable]('mAgentContactMethod', '', 'N', '', '', '')
                    INSERT  INTO dbo.[mAgentContactMethod]
                            (
								RowID, wAgentCodeIn, wPriority, wType, wValue, wRemark, wStatus, wCrtDt, wCrtBy, wUpdDt, wUpdBy
							)
                            SELECT
								-- PRINT [dbo].[fnGetAllFieldNameInTable]('mAgentContactMethod', '', 'N', '', 'Y', 's')
								RowID, wAgentCodeIn, wPriority, wType, wValue, wRemark, wStatus, dbo.fnUTC8Now(), wCrtBy, dbo.fnUTC8Now(), wUpdBy
                            FROM    
								#sDataSet_SetAgentContactMethod s;
                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
                        UPDATE  d
                        SET     -- PRINT [dbo].[fnGetAllFieldNameInTable]('mAgentContactMethod', '', 'N', '', 'Y', 'tmp')
							-- RowID = tmp.RowID, 
							wAgentCodeIn = tmp.wAgentCodeIn, 
							wPriority = tmp.wPriority, 
							wType = tmp.wType, 
							wValue = tmp.wValue, 
							wRemark = tmp.wRemark, 
							wStatus = tmp.wStatus, 
							--wCrtDt = tmp.wCrtDt, 
							--wCrtBy = tmp.wCrtBy, 
							wUpdDt = dbo.fnUTC8Now(), 
							wUpdBy = tmp.wUpdBy							
                        FROM    dbo.mAgentContactMethod AS d
                                INNER JOIN #sDataSet_SetAgentContactMethod tmp ON d.RowID = tmp.RowID
                        WHERE   d.RowID = tmp.RowID;
                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN						
							UPDATE 
								d
							SET 
								wStatus='T'
							FROM
								dbo.mAgentContactMethod d
							INNER JOIN 
								#sDataSet_SetAgentContactMethod t ON d.RowID = t.RowID
                        END;

            IF @vBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

			-- Return RowID affected
			IF @pReturnResultSet = 'Y'
				SELECT RowID FROM #sDataSet_SetAgentContactMethod;
            RETURN;
        END TRY
        BEGIN CATCH
            DECLARE @vErrorNum INT ,
                @vCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @vProcedureName VARCHAR(100) ,
                @vRtnCodeLog INT ,
                @vErrMessageLog NVARCHAR(4000);
	        
			SET  @vErrorNum = ERROR_NUMBER();
			SET  @vCatchErrorMessage = ERROR_MESSAGE();
			SET  @xstate = XACT_STATE();
			SET  @vProcedureName = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @vErrorNum, ') ',
                                  @vCatchErrorMessage);
			
			IF @vBeginTranCount = 0 BEGIN
				IF @xstate != 0
					ROLLBACK;
	            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @vProcedureName, @pErrMsg, @vRtnCodeLog OUTPUT, @vErrMessageLog OUTPUT;
			END
			ELSE
				THROW;

        END CATCH;
	
        EXEC sp_xml_removedocument @vDocHandle;

		IF OBJECT_ID('tempdb..#sDataSet_SetAgentContactMethod') IS NOT NULL
			DROP TABLE #sDataSet_SetAgentContactMethod
    END;
GO
