SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SupportTools_ChangeAgentNo]
	/*
		DECLARE	@pRenRtn int, @pRenErrMessage nvarchar(2000)
		--EXEC [util].[spzChangeAgentNo] @pAgentCode='V543V212', @pAgentNo_New='F212', @pIsUpdate='N', @pRtnCode = @pRenRtn OUTPUT, @pErrMessage = @pRenErrMessage OUTPUT
		EXEC [util].[spzChangeAgentNo] @pAgentCode='AA424', @pAgentNo_New='425', @pIsUpdate='N', @pRtnCode = @pRenRtn OUTPUT, @pErrMessage = @pRenErrMessage OUTPUT
		SELECT @pRenRtn as N'@pRtn', @pRenErrMessage as N'@pErrMessage'
	*/
	/*
	2019-04-25    添加更新轉戶口number記錄插入到日誌表中
	*/
	@pAgentCode NVARCHAR(20) = '',
	@pAgentNo_New NVARCHAR(20) = '',
	@pIsUpdate VARCHAR(1) = 'N',
	@pUpdBy BIGINT,
    @pRtnCode		int output,
	@pErrMessage	nvarchar(2000) output
AS
BEGIN 
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @sGroupNo NVARCHAR(15), @sShareGrp NVARCHAR(10), @sIsShareGrp CHAR(1), @sAgentCodeIn VARCHAR(14), @sLineGrp NVARCHAR(10)
		DECLARE @sNewAgentCode_Old NVARCHAR(20), @sNewAgentCode NVARCHAR(20), @sNewAgentCode_Src NVARCHAR(20), @sNewAgentCode_Display NVARCHAR(30), @sNewAgentNo NVARCHAR(20)
		DECLARE @sAgentCode_GroupFormat NVARCHAR(50), @sAgentCode_SrcFormat NVARCHAR(50), @sAgentCode_DisplayFormat NVARCHAR(50), @sCheckLineGrp NVARCHAR(10)
		   
	    /*2019-04-25   添加定義mAgent表更新前的數據變量*/
		declare	@sDataXmlOrg	xml;
		
		/* Checking */
		----------------------------------------------------------------------------------------------
		IF(@pUpdBy != '') BEGIN
			IF (SELECT COUNT(1) FROM dbo.mUsr mu
			WHERE mu.RowID = @pUpdBy ) <> 1 BEGIN
				SET @pRtnCode = 4
				SET @pErrMessage = 'No related user found'
				RAISERROR(@pErrMessage, 11, 1)
			END
		END
		
		IF (@pAgentCode ='' OR @pAgentNo_New ='') BEGIN
			SET @pRtnCode = 1
			SET @pErrMessage = '@pAgentCode And @pAgentNo_New must be input'
			RAISERROR (@pErrMessage, 11, 1)
		END
	
		IF (SELECT COUNT(*) FROM mAgent WHERE wType='AGENT' AND (wAgentCode=@pAgentCode OR wAgentCode_Old=@pAgentCode OR wAgentCode_Src=@pAgentCode)) = 0 BEGIN
			SET @pRtnCode = 2
			SET @pErrMessage = 'Agent Not Found'
			RAISERROR (@pErrMessage, 11, 1)
		END
		ELSE BEGIN
			SET @sNewAgentNo = @pAgentNo_New;
			SELECT @sGroupNo= wGroupNo, @sShareGrp= wShareGrp, @sIsShareGrp= wIsShareGrp, @sLineGrp= wLineGrp, @sAgentCodeIn = wAgentCodeIn
			FROM mAgent 
			WHERE wType='AGENT' AND (wAgentCode=@pAgentCode OR wAgentCode_Old=@pAgentCode OR wAgentCode_Src=@pAgentCode);
			--
			SELECT wAgentCodeIn
			INTO #sAgentList
			FROM dbo.mAgent			
			WHERE (wAgentCode=@pAgentCode OR wAgentCode_Old=@pAgentCode OR wAgentCode_Src=@pAgentCode);
			
			--
			SET @sCheckLineGrp = '';
			IF (SELECT COUNT(*) FROM mCompanyLineGrp WHERE wExpireYearMth = '' AND wLineGrp = @sLineGrp) > 0
			BEGIN
				SET @sCheckLineGrp = @sLineGrp;
			END

			/*2019-04-25   添加獲取mAgent表更新前的數據*/
            SELECT @sDataXmlOrg =(SELECT TOP 1 * FROM [dbo].[mAgent] WHERE wAgentCodeIn = @sAgentCodeIn FOR XML RAW('Record'), ROOT('DataSet'));
		END

		/* Show Original */
		----------------------------------------------------------------------------------------------	
		--SELECT /*'Original',*/ wType, wAgentCode, wAgentCode_Display, wAgentCode_Old, wAgentCode_Src, wCName, wShareGrp, wGroupNo, wAgentNo, wSort1, wSort2, wSort3, wShareLevel, wAgentLevel, wStatus
		--FROM mAgent a
		--WHERE a.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentList)
		--ORDER BY a.wType, a.wAgentCodeIn

		/* Gen & Show New AgentCode */
		----------------------------------------------------------------------------------------------
		-- **** For wAgentCode_Old *****
		-- wGroupNo != '' (SunCity lineGrp) And wIsShareGrp='N' And wAgentCode_Old = '', then generate the AgentCode_Old
		IF (ISNULL(@sGroupNo, '') != '' AND ISNULL(@sNewAgentCode_Old, '') = '' AND @sIsShareGrp != 'Y')
		   BEGIN
			  IF @sIsShareGrp IS NOT NULL
				 BEGIN
					SET @sNewAgentCode_Old = @sShareGrp + @sNewAgentNo;
				 END
		   END
		SET @sNewAgentCode_Old = (CASE WHEN @sNewAgentCode_Old IS NULL THEN '' ELSE @sNewAgentCode_Old END);
		-------------
		-- **** For wAgentCode *****	
		SELECT
			@sAgentCode_GroupFormat = wValue
		FROM mSysTable
		WHERE wType = 'COMP_CTRL'
		AND wItemCode IN ('AGENTCODE_FORMAT_GROUP' + (CASE WHEN @sCheckLineGrp <> '' THEN '_' + @sCheckLineGrp ELSE '' END));
		print @sAgentCode_GroupFormat;
		IF (@sAgentCode_GroupFormat IS NULL OR isnull(@sGroupNo, '')='') BEGIN
			SET @sAgentCode_GroupFormat = '<wGroupNo>組 <wAgentNo>'
		END
		print @sAgentCode_GroupFormat;
		SET @sNewAgentCode = REPLACE(REPLACE(@sAgentCode_GroupFormat, '<wGroupNo>', @sGroupNo), '<wAgentNo>', @sNewAgentNo);
		print @sNewAgentCode;
		-------------
		-- **** For wAgentCode_Src *****
		SELECT
			@sAgentCode_SrcFormat = wValue
		FROM mSysTable
		WHERE wType = 'COMP_CTRL'
		AND wItemCode IN ('AGENTCODE_FORMAT_SRC' + (CASE WHEN @sCheckLineGrp <> '' THEN '_' + @sCheckLineGrp ELSE '' END));

		IF (@sAgentCode_SrcFormat IS NULL) BEGIN
			SET @sAgentCode_SrcFormat = '<wGroupNo><wAgentNo>'
		END
		SET @sNewAgentCode_Src = REPLACE(REPLACE(@sAgentCode_SrcFormat, '<wGroupNo>', @sGroupNo), '<wAgentNo>', @sNewAgentNo);
		-------------
		-- **** For wAgentCode_Display [(<wShareGrp>) <wAgentCode>] *****	
		SELECT
			@sAgentCode_DisplayFormat = wValue
		FROM mSysTable
		WHERE wType = 'COMP_CTRL'
		AND wItemCode IN ('AGENTCODE_FORMAT_DISPLAY' + (CASE WHEN @sCheckLineGrp <> '' THEN '_' + @sCheckLineGrp ELSE '' END));
	
		IF (@sAgentCode_DisplayFormat IS NULL) BEGIN
			SET @sAgentCode_DisplayFormat = '<wAgentCode>'
		END
		SET @sNewAgentCode_Display = REPLACE(REPLACE(@sAgentCode_DisplayFormat, '<wShareGrp>', @sShareGrp), '<wAgentCode>', @sNewAgentCode);
		-------------
		-- check New AgentCode Exist or Not
		IF (SELECT COUNT(*) FROM mAgent WHERE (wAgentCode=@sNewAgentCode_Src OR wAgentCode_Old=@sNewAgentCode_Src OR wAgentCode_Src=@sNewAgentCode_Src)) > 0 BEGIN
			--SELECT * 
			--FROM mAgent 
			--WHERE (wAgentCode=@sNewAgentCode_Src OR wAgentCode_Old=@sNewAgentCode_Src OR wAgentCode_Src=@sNewAgentCode_Src)
			---
			SET @pRtnCode = 3
			SET @pErrMessage = 'New Agent Existed'
			RAISERROR (@pErrMessage, 11, 1)
		END

		IF EXISTS(SELECT 1 FROM dbo.mAgentCategory ac WHERE ac.wValue=@sNewAgentCode_Old AND ac.wType = 'RESERVED_ACC_NO' AND (ac.wYearMth = '' OR ac.wYearMth >= FORMAT(dbo.fnUTC8Now(), 'yyyyMM'))) BEGIN
			SELECT * 
			FROM dbo.mAgentCategory ac
			WHERE ac.wValue=@sNewAgentCode_Old AND ac.wType = 'RESERVED_ACC_NO' AND (ac.wYearMth = '' OR ac.wYearMth >= FORMAT(dbo.fnUTC8Now(), 'yyyyMM'))
			---
			SET @pRtnCode = 3
			SET @pErrMessage = 'New Agent Code exsits on mAgentCategory.wType = ''RESERVED_ACC_NO''';
			RAISERROR (@pErrMessage, 11, 1)
		END
		-------------
		-- generate Agent Sort1, Sort2, Sort3
		DECLARE @vSortCount INT, @vSortLen INT, @vSortSwitch INT, @vSortCurType INT, @vSortGetType INT
		DECLARE @vSort1 NVARCHAR(20), @vSort2 NVARCHAR(20), @vSort3 NVARCHAR(20), @vPartChar NVARCHAR(1)		
		-- 
		SET @vSortCount = 0;
		SET @vSortLen = LEN(@pAgentNo_New);
		SET @vSortSwitch = 0;
		SET @vSortCurType = 0;
		SET @vSortGetType = 0;
		SET @vSort1 = N'';
		SET @vSort2 = N'';
		SET @vSort3 = N'';
		SET @vPartChar = N'';
		--	
		IF (@sGroupNo != '')
		BEGIN
			-- SET @sSort1 = isnull(@sShareGrp,'') + @sGroupNo;  -- if want to use wAgentCode_Display for sorting
			SET @vSort1 = @sGroupNo;
			SET @vSortSwitch = 1;
		END
		-- Set Switch
		WHILE @vSortCount <= @vSortLen
		BEGIN
			SET @vSortCount = @vSortCount + 1;
			SET @vPartChar = SUBSTRING(@pAgentNo_New, @vSortCount, 1)
			-- Compare the Type Change
			SET @vSortCurType = (CASE WHEN @vPartChar BETWEEN 'a' AND 'z' THEN 1
							WHEN @vPartChar BETWEEN '0' AND '9' THEN 2 ELSE 3 END)
			IF @vSortGetType <> @vSortCurType
			BEGIN
				SET @vSortGetType = @vSortCurType;
				SET @vSortSwitch = @vSortSwitch + 1;
			END
			-- Base on Switch No to assign value to field
			IF (@vSortSwitch = 1)
			BEGIN
				SET @vSort1 = @vSort1 + @vPartChar;
				END
			ELSE 
			BEGIN 
				IF (@vSortSwitch = 2)
				BEGIN
					SET @vSort2 = @vSort2 + @vPartChar;
				END
				ELSE 
				BEGIN 
					IF (@vSortSwitch >= 3)
					BEGIN
						SET @vSort3 = @vSort3 + @vPartChar;
					END
				END
			END
		END

		/* Update & Display Result */
		----------------------------------------------------------------------------------------------	
		IF (@pIsUpdate = 'N') BEGIN
			SELECT 
				--'Change To',
				wType, 
				@sNewAgentCode AS wAgentCode, 
				@sNewAgentCode_Display AS wAgentCode_Display, 
				@sNewAgentCode_Old AS wAgentCode_Old, 
				@sNewAgentCode_Src AS wAgentCode_Src, 
				wShareGrp, 
				wGroupNo, 
				@sNewAgentNo AS wAgentNo, 
				wSort1= dbo.fnFillZero_Opt(@vSort1, 10, 'Y'), 
				wSort2= dbo.fnFillZero_Opt(@vSort2, 10, 'Y'), 
				wSort3= dbo.fnFillZero_Opt(@vSort3, 10, 'Y'), 
				wShareLevel, 
				wAgentLevel, 
				wStatus
			FROM mAgent a
			WHERE a.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentList)
			ORDER BY a.wType, a.wAgentCodeIn
			
	
		END 
		ELSE BEGIN
			/* --- AgentCode should not be reused --- */
			DECLARE @vXMLAgentCategory XML
			SET @vXMLAgentCategory = (
				SELECT
					DISTINCT
					wType = 'RESERVED_ACC_NO',
					wValue = m.wAgentCode_Old,
					wYearMth = '',
					wUpdBy = 1000000000,
					wRemark = CONCAT(N'轉線 SP, 新戶號: ', @sNewAgentCode_Old)
				FROM
					dbo.mAgent m 
				INNER JOIN
					#sAgentList e ON e.wAgentCodeIn = m.wAgentCodeIn 
				WHERE 
					m.wAgentCode <> @sNewAgentCode
				FOR XML RAW('Record'), ROOT('DataSet') 
			)

			IF @vXMLAgentCategory IS NOT NULL
				EXEC [spa].[SetAgentCategory] @vXMLAgentCategory, 'I', 10, '', 0, '', 0;
			/* --- END AgentCode should not be reused --- */

			-- Update
			UPDATE a SET			
				wAgentCode = @sNewAgentCode,
				wAgentCode_Display = @sNewAgentCode_Display, 
				wAgentCode_Old = @sNewAgentCode_Old, 
				wAgentCode_Src = @sNewAgentCode_Src, 
				wAgentNo = @sNewAgentNo, 
				wSort1 = dbo.fnFillZero_Opt(@vSort1, 10, 'Y'), 
				wSort2 = dbo.fnFillZero_Opt(@vSort2, 10, 'Y'), 
				wSort3 = dbo.fnFillZero_Opt(@vSort3, 10, 'Y')
				--wUpdBy = @pUpdBy
			FROM mAgent a
			WHERE a.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentList)	
			
			/*
			   2019-04-25   添加查詢mAgent表更新后的數據；
			                將更新的數據記錄插入到SupportToolsLog日誌表中；
			*/
			--Tran Log
			-- 2019-04-29  将查询条件 Rowid 改为 wAgentCodeIn  
			declare	@sDataXmlNew  xml;
			SELECT @sDataXmlNew =	(SELECT TOP 1 * FROM [dbo].[mAgent]	WHERE wAgentCodeIn =@sAgentCodeIn FOR XML RAW('Record'), ROOT('DataSet'));
           
			EXEC [spa].[WriteSupportToolsLog] 'CHANGE_AGENTNO' ,'mAgent',@pUpdBy,@sDataXmlNew, @sDataXmlOrg, '','' ,@pRtnCode OUTPUT,@pErrMessage OUTPUT
	
			--
			SELECT /*'Change To',*/ wType, wAgentCode, wAgentCode_Display, wAgentCode_Old, wAgentCode_Src, wCName, wShareGrp, wGroupNo, wAgentNo, wSort1, wSort2, wSort3, wShareLevel, wAgentLevel, wStatus
			FROM mAgent a
			WHERE a.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentList)
			ORDER BY a.wType, a.wAgentCodeIn
		END

		SET @pRtnCode = 0;
		SET @pErrMessage = '';

	END TRY
	BEGIN CATCH
		SET @pRtnCode = -1
		SET @pErrMessage = ERROR_MESSAGE();	
	END CATCH

	-------------------------------------------------
	IF object_id('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList		
END


GO
