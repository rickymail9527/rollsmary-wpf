SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[eForeignExpTypeUpdate]
(
	/*
		Select * from mLookUp p Where p.wType='FOREIGN_EXPTYPE'
		-----
		declare @sXML XML
		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		SET @sXML = 
		   '<result>\r\n
   <expenseTypes>\r\n    
   <expenseType>\r\n      <recordKey>1</recordKey>\r\n      <description>房間</description>\r\n   </expenseType>\r\n    
   <expenseType>\r\n      <recordKey>3</recordKey>\r\n      <description>車務</description>\r\n    </expenseType>\r\n    
   <expenseType>\r\n      <recordKey>4</recordKey>\r\n      <description>消費券</description>\r\n    </expenseType>\r\n    
   <expenseType>\r\n      <recordKey>5</recordKey>\r\n      <description>船票</description>\r\n    </expenseType>\r\n
   </expenseTypes>\r\n
   </result>'
		exec [spa].[eForeignExpType] @sXML, @sRtnCode output , @sErrMessage output
		Select @sRtnCode, @sErrMessage
	*/
	@pXMLExpTypeLst		XML,	
    @pRtnCode 				INT = 0 OUTPUT,
	@pErrMessage			NVARCHAR(MAX) = '' OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	Declare @sDefaultMainCompNo int
	DECLARE 
    	@sDocHandleExpType INT,
        @sDocHandleOperateTranComp	INT,
        @sDocHandleOperateTranIOU	INT		

    SELECT @pRtnCode = -1, @pErrMessage = 'START';
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')

    BEGIN TRY
	    EXEC sp_xml_preparedocument @sDocHandleExpType OUTPUT, @pXMLExpTypeLst
		-------
		SELECT
			*
		INTO
			#sExpTypeLst
		FROM OPENXML (@sDocHandleExpType, '/result/expenseTypes/expenseType', 2)
		WITH (
			recordKey nvarchar(15), description nvarchar(50)
		)
		-------
		BEGIN TRAN expTypeTran
			--- Update
			Update p Set wTitle=e.description			
				From mLookUp p
					inner join #sExpTypeLst e on e.recordKey = p.wCode
				Where p.wType='FOREIGN_EXPTYPE'

			--- Delete
			Delete from p 
				From mLookUp p
					Left join #sExpTypeLst e on e.recordKey = p.wCode
				Where p.wType='FOREIGN_EXPTYPE' And e.recordKey is null
					  And (select count(*) from eForeignTranDtlInOut Where wInOutType='EXP' And wExpType=p.wCode)=0

			--- Insert
			Insert into mLookup
				(wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode)
				Select 
					'FOREIGN_EXPTYPE', e.recordKey, '0', e.description, null, 'Y', 0, getdate(), '', null					
				From #sExpTypeLst e
					Left Join mLookUp p	on p.wCode = e.recordKey And p.wType='FOREIGN_EXPTYPE'
				Where p.RowID is null			
				Order by e.recordKey

			---
			SET @pRtnCode = 0;
			SET @pErrMessage = '';
	    COMMIT TRAN expTypeTran
    END TRY

    BEGIN CATCH
    	DECLARE @sMsg NVARCHAR(50);
        SET @sMsg = CAST(@@trancount AS NVARCHAR(10)) + ':' + CAST(XACT_STATE() AS NVARCHAR(10));
		IF XACT_STATE() != 0 AND @@trancount > 0 BEGIN
        	ROLLBACK TRANSACTION;
        END

		DECLARE @vLogInfo NVARCHAR(MAX), @sProc NVARCHAR(100)
        DECLARE @sRtnCodeLog INT;
        DECLARE @sErrMessageLog NVARCHAR(MAX)
		SET @vLogInfo = '<SessionInfo: ' + fns.ToString(getdate()) + '>'
    	SELECT @sProc = OBJECT_NAME(@@PROCID)		
        SET @pErrMessage = 'UNHANDLED_EXCEPTION';
		EXEC spa.WriteErrorLog @sDefaultMainCompNo, @sDefaultMainCompNo, @sProc, @vLogInfo, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		---
		SET @pRtnCode = -1;
        SET @pErrMessage += 'LOG: ' + CAST(@sRtnCodeLog AS NVARCHAR(5)) + @sErrMessageLog
    
    END CATCH
    
    -- Clean XML document In db
    EXEC sp_xml_removedocument @sDocHandleExpType
END





GO
