SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SupportTools_CloneAgentLine]
(
/*
版面: OP#35573 複製某Agent的下線到新的上線
2020-03-05_10:55:30 加限制：不能Clone戶口有重覆戶口號
2020-02-28 增加複製 eUsrSMSTel 和 eUsrSMSGroupSet
2020-03-09 增加授權人也需要複製表 mAgentRemarkHis, mAgentExt, eUsrSMSTel 和 eUsrSMSGroupSet
2020-04-28 增加@pIsTargetAgentCopy參數, Y時複製包括自己
*/
	@pAgentCode		NVARCHAR(20), 
	@pAgentCodeNew	NVARCHAR(20),
	@pIsTargetAgentCopy VARCHAR(1), ---Y/N  Y包括自己， N不包括自己
	@pIsUpdate		VARCHAR(1) = 'N',--N/Y,  N: Prview, Y: Update, ?: Test Model, 會顯示額外的信息
	@pUpdBy			BIGINT,
    @pRtnCode		INT				OUTPUT,
	@pErrMessage	NVARCHAR(2000)  OUTPUT
/*
DECLARE @pRtnCode INT, @pErrMessage NVARCHAR(2000);
EXEC Rollsmary.[spa].[SupportTools_CloneAgentLine] @pAgentCode=N'2100042455', -- nvarchar(20)
    @pAgentCodeNew=N'AA20', -- nvarchar(20)
	@pIsTargetAgentCopy = 'N', -- varchar(1)
    @pIsUpdate='N', -- varchar(1)
    @pUpdBy=1000000022, -- bigint
    @pRtnCode=@pRtnCode OUTPUT, -- int
    @pErrMessage=@pErrMessage OUTPUT -- nvarchar(2000)
SELECT @pRtnCode AS RtnCode, @pErrMessage AS ErrMessage

*/

)
 /*
 OP#35573 2020-02-13_10:24:35
OP#35573.P1 SP 用SUPPORT TOOLS 的改名方法開(參考[Rollsmary].[spa].[SupportTools_ChangeAgentNo])
OP#35573.P2 兩個限制 1) 如果複製目標 下線有2線股東組 就THROW ERROR
OP#35573.P3 兩個限制 2) 如果複製目標連下線到新線組後 有重覆戶口號需要THROW ERROR
OP#35573.P4 複製mAgent:重設置wAccountType='N01', 
OP#35573.P5 複製mAgentExt
OP#35573.P6 複製mAgentLevel(AgentLevel 需要計算後 再排列)
OP#35573.P7 複製 mAgentRemarkHis(Ivr password 照clone)
OP#35573.P8 複製 eUsrSMSTel
OP#35573.P9 複製 eUsrSMSGroupSet
OP#35573.P10 處理有什麼api要Call出去的, 因爲加了Agent
OP#35573.P11 寫SupportLog Log
OP#35573.P12 (a)mAgent wCreateDate 放CURDATE, (b)STATUS IN ('I', 'A') 的AGENT 才CLONE, (c)wIOUContractNo清一下, (d)wIsDirectCreditAcc轉N
OP#35573.P13 授權人也要CLONE 
 */
AS
BEGIN

	BEGIN TRY
		SET NOCOUNT ON;
		--OP#35573.P1 SP 用SUPPORT TOOLS 的改名方法開(參考[Rollsmary].[spa].[SupportTools_ChangeAgentNo])

		-----Declare--------------
		BEGIN
			PRINT('Declare')
			----Current  Agent--------
			DECLARE @sAgentCodeIn VARCHAR(14),
					@sAgentCode NVARCHAR(20),
					@sIsShareGrp VARCHAR(1),
					@sAgentLevel INT, 
					@sLineGrp NVARCHAR(10),
					@sShareLevel INT,
					@sGroupNo NVARCHAR(15),
					@sShareGrp NVARCHAR(10),
					@sAgentCode_Display NVARCHAR(30);


			--Current Agent 上線
			DECLARE	@sUpLvl_AgentCodeIn VARCHAR(14), 
					@sUpLvl_AgentLevel int


			-----New  Agent---------------
			DECLARE @sNewAgentCodeIn VARCHAR(14),
					@sNewAgentCode NVARCHAR(20), 
					@sNewAgentLevel INT,
					@sNewLineGrp NVARCHAR(10),
					@sNewShareLevel INT,
					@sNewGroupNo NVARCHAR(15),
					@sNewShareGrp NVARCHAR(10), 
					@sNewAllLevelAgentCodeIn VARCHAR(200),
					@sNewAgentCode_Display NVARCHAR(30);

			--Agent Display Format
			DECLARE @sAgentCode_Format_Group_Default NVARCHAR(50),
					@sAgentCode_Format_Src NVARCHAR(50),
					@sAgentCode_Format_Group NVARCHAR(50),
					@sAgentCode_Format_Display NVARCHAR(50),
					@sFormatLineGrp  NVARCHAR(10) = '';

			--Other
			DECLARE @sIsSuncityAgent VARCHAR(1) = 'Y',
					@sIsNewAgentLineGrpOld VARCHAR(1),--Clone到新的Agent 舊Line(舊 LineGrp, 1000034672)
					@sNow                 DATETIME2(7) = dbo.fnUTC8Now();

			DECLARE  @sBeginTranCount	INT = @@trancount;

			CREATE TABLE #sAgentList (
				wIndex INT IDENTITY(1,1) PRIMARY KEY,
				wAgentCodeIn_From VARCHAR(14),
				wGroupNo_From NVARCHAR(15),
				wAgentNo_From NVARCHAR(20),
				wAgentCode_From NVARCHAR(20),
				wAgentCode_Src_From NVARCHAR(20),
				wAgentCode_Display_From NVARCHAR(30),
				wAgentCode_Old_From NVARCHAR(20),
				wShareLevel_From int,
				wAgentLevel_From INT,
				wUpLvlAgentCodeIn_From VARCHAR(14),--用於找新的上線, 1.如果原本的上線爲@sAgentCodeIn, 則換爲@sNewAgentCodeIn  2.否則就是下線, 即找新上線wUpLvlAgentCodeInn_From=wAgentCodeIn_From, 找wAgentCodeIn
				wAllLevelAgentCodeIn_From VARCHAR(200), 
				RowID		BIGINT,
				wAgentCodeIn VARCHAR(14), 
				wGroupNo	NVARCHAR(15),
				wAgentNo	 NVARCHAR(20),
				wAgentCode	 NVARCHAR(20),
				wAgentCode_Src NVARCHAR(20),
				wAgentCode_Display NVARCHAR(30),
				wAgentCode_Old NVARCHAR(20),
				wShareGrp	NVARCHAR(10),
				wShareLevel	 int,
				wAgentLevel INT,
				wUpLvlAgentCodeIn VARCHAR(14),
				wAllLevelAgentCodeIn VARCHAR(200)
			);

			CREATE TABLE #sAuthList (
				wIndex INT IDENTITY(1,1) PRIMARY KEY,
				wAgentCodeIn_From VARCHAR(14),
				wUpLvlAgentCodeIn_From VARCHAR(14),
				RowID		BIGINT,
				wAgentCodeIn VARCHAR(14)
			);

		END
		-----END Declare------------

		SET @pIsTargetAgentCopy = ISNULL(@pIsTargetAgentCopy,'N')

		IF ISNULL(@pIsUpdate, '') <> '?' AND  @sBeginTranCount = 0 BEGIN
			 BEGIN TRAN
		END


		----Base Check------------
		BEGIN
			PRINT('Check')

			--Check @pUpdBy
			IF (@pUpdBy IS NOT NULL) AND (SELECT COUNT(1) FROM dbo.mUsr AS mu WHERE mu.RowID = @pUpdBy) <> 1
			BEGIN
				SET @pRtnCode = 4
				SET @pErrMessage = 'No related user found'
				RAISERROR(@pErrMessage, 11, 1)
			END
			
			--Check @pAgentCode 
			IF ISNULL(@pAgentCode, '') = ''
			BEGIN
				SET @pRtnCode = 1
				SET @pErrMessage = 'Agent Not Found'
				RAISERROR(@pErrMessage, 11, 1)
			END

			IF (SELECT COUNT(1) FROM dbo.mAgent AS ma WHERE ma.wType = 'AGENT' AND ma.wStatus IN ('A','I')  AND(ma.wAgentCode = @pAgentCode OR ma.wAgentCode_Old = @pAgentCode OR ma.wAgentCode_Src = @pAgentCode OR ma.wAgentCodeIn = @pAgentCode)) = 0
			BEGIN
				SET @pRtnCode = 2
				SET @pErrMessage = 'Agent Not Found'
				RAISERROR (@pErrMessage, 11, 1)
			END
			
			--Check @pAgentCodeNew
			IF ISNULL(@pAgentCodeNew, '') = ''
			BEGIN
				SET @pRtnCode = 1
				SET @pErrMessage = 'Agent New Not Found'
				RAISERROR(@pErrMessage, 11, 1)
			END

			IF (SELECT COUNT(1) FROM dbo.mAgent AS ma WHERE ma.wType = 'AGENT' AND ma.wStatus IN ('A','I')  AND(ma.wAgentCode = @pAgentCodeNew OR ma.wAgentCode_Old = @pAgentCodeNew OR ma.wAgentCode_Src = @pAgentCodeNew OR ma.wAgentCodeIn = @pAgentCodeNew)) = 0
			BEGIN
				SET @pRtnCode = 2
				SET @pErrMessage = 'Agent Not Found'
				RAISERROR (@pErrMessage, 11, 1)
			END

			----Current  Agent--------
			SELECT @sAgentCodeIn = ma.wAgentCodeIn 
				FROM  dbo.mAgent AS ma WHERE ma.wType = 'AGENT' AND ma.wStatus IN ('A','I') AND(ma.wAgentCode = @pAgentCode OR ma.wAgentCode_Old = @pAgentCode OR ma.wAgentCode_Src = @pAgentCode OR ma.wAgentCodeIn = @pAgentCode);


			-------New  Agent-------------
			SELECT @sNewAgentCodeIn = ma.wAgentCodeIn 
				FROM  dbo.mAgent AS ma WHERE ma.wType = 'AGENT' AND ma.wStatus IN ('A','I') AND(ma.wAgentCode = @pAgentCodeNew OR ma.wAgentCode_Old = @pAgentCodeNew OR ma.wAgentCode_Src = @pAgentCodeNew OR ma.wAgentCodeIn = @pAgentCodeNew);


			--OP#35573.P2 兩個限制 1) 如果複製目標 下線有2線股東組 就THROW ERROR
			IF (SELECT COUNT(1) 
						FROM dbo.mAgent AS ma
						INNER JOIN dbo.mAgentLevel AS mal ON mal.wAgentCodeIn = ma.wAgentCodeIn AND  mal.wExpireYearMth = ''
						WHERE ma.wShareLevel = 2 
						  AND (@pIsTargetAgentCopy = 'Y' OR (@pIsTargetAgentCopy = 'N' AND mal.wLvlAgentCodeIn <> mal.wAgentCodeIn)) 
						  AND mal.wLvlAgentCodeIn = @sAgentCodeIn AND EXISTS(
										SELECT * FROM dbo.mAgentBal AS mab 
										WHERE mab.wCapitalAmt > 0 OR mab.wForeignCapitalAmt > 0 AND mab.wAgentCodeIn = ma.wAgentCodeIn)) > 1
			BEGIN
				SET @pRtnCode = 11
				SET @pErrMessage = N'Agent 複製目標 下線有2線股東組'
				RAISERROR (@pErrMessage, 11, 1)

			END



		END
		-----End Base Check-----------------

		------Get Agent-------------
		BEGIN
			PRINT('Get Agent')
			--Current Agent
			SELECT 	@sAgentCode = ma.wAgentCode,
					@sIsShareGrp = ma.wIsShareGrp,
					@sAgentLevel  = ma.wAgentLevel, 
					@sLineGrp = ma.wLineGrp,
					@sShareLevel = ma.wShareLevel,
					@sGroupNo  = ma.wGroupNo, 
					@sShareGrp = ma.wShareGrp,
					@sUpLvl_AgentCodeIn = ma.wUpLvlAgentCodeIn,
					@sAgentCode_Display = ma.wAgentCode_Display
				FROM dbo.mAgent AS ma
				WHERE ma.wAgentCodeIn = @sAgentCodeIn;
		
		   --Current Agent 上線
		   SELECT @sUpLvl_AgentLevel = ma.wAgentLevel FROM dbo.mAgent AS ma WHERE ma.wAgentCodeIn = @sUpLvl_AgentCodeIn;

	       --New Agent
		   SELECT	@sNewAgentCode  = ma.wAgentCode, 
					@sNewAgentLevel = ma.wAgentLevel,
					@sNewLineGrp = ma.wLineGrp,
					@sNewShareLevel = ma.wShareLevel ,
					@sNewGroupNo  = ma.wGroupNo,
					@sNewShareGrp = ma.wShareGrp,
					@sNewAllLevelAgentCodeIn = ma.wAllLevelAgentCodeIn, 
					@sNewAgentCode_Display = ma.wAgentCode_Display
				FROM dbo.mAgent AS ma
				WHERE ma.wAgentCodeIn = @sNewAgentCodeIn;

			--Check  is ShareGrp
			IF ISNULL(@sIsShareGrp, '') = 'Y'
			BEGIN
				SET @sNewGroupNo = @sGroupNo;
				SET @sNewShareLevel = @sShareLevel;
			END



		END
		------End Get Agent-----------

		------Agent display Format------------
		BEGIN
			SET @sIsSuncityAgent = IIF(@sGroupNo <> '' AND @sLineGrp NOT IN('V'), 'Y','N');

			--舊
			IF @sNewAgentCodeIn = '1000034672'
			BEGIN
				IF @sIsSuncityAgent = 'Y'
				BEGIN
					SET @sAgentCode_Format_Group_Default = N'<wGroupNo>組 <wAgentNo>';
				END
				ELSE 
				BEGIN
					SET @sAgentCode_Format_Group_Default = N'<wGroupNo><wAgentNo>';
				END	
			END

			--舊LineGrp
			SET @sIsNewAgentLineGrpOld = 'N';
			IF @sNewAgentCodeIn = '1000034672' OR EXISTS(SELECT * 
														FROM dbo.mAgentLevel AS mal 
														WHERE mal.wExpireYearMth = '' AND mal.wAgentCodeIn = @sNewAgentCodeIn AND mal.wLvlAgentCodeIn = '1000034672')
			BEGIN
			    SET @sIsNewAgentLineGrpOld = 'Y';
				--複製到舊Agent看起來是沒必要的, 先封
				SET @pRtnCode = 11
				SET @pErrMessage = N'Agent 不能複製目標爲舊Agent'
				RAISERROR (@pErrMessage, 11, 1)

			END



			IF EXISTS(SELECT * FROM dbo.mCompanyLineGrp AS mclg WHERE mclg.wExpireYearMth = '' AND mclg.wLineGrp = @sNewLineGrp)
			BEGIN
				SET @sFormatLineGrp = @sNewLineGrp
			END

			SET @sAgentCode_Format_Group = @sAgentCode_Format_Group_Default;
			IF @sAgentCode_Format_Group IS NULL
			BEGIN
				SELECT @sAgentCode_Format_Group = mst.wValue
					FROM dbo.mSysTable AS mst
					WHERE mst.wType = 'COMP_CTRL' AND mst.wItemCode  In ('AGENTCODE_FORMAT_GROUP'+
													(CASE WHEN @sFormatLineGrp <> '' THEN '_'+@sFormatLineGrp ELSE '' END));
				
				IF @sAgentCode_Format_Group IS NULL
				BEGIN
					SET @sAgentCode_Format_Group = '<wGroupNo><wAgentNo>';
				END			
			END

			SELECT @sAgentCode_Format_Src = mst.wValue
				FROM dbo.mSysTable AS mst
				WHERE mst.wType = 'COMP_CTRL' AND mst.wItemCode  In ('AGENTCODE_FORMAT_SRC'+
													(CASE WHEN @sFormatLineGrp <> '' THEN '_'+@sFormatLineGrp ELSE '' END));

			SELECT @sAgentCode_Format_Display = mst.wValue
				FROM dbo.mSysTable AS mst
				WHERE mst.wType = 'COMP_CTRL' AND mst.wItemCode  In ('AGENTCODE_FORMAT_DISPLAY'+
													(CASE WHEN @sFormatLineGrp <> '' THEN '_'+@sFormatLineGrp ELSE '' END));


		END
		-------End Agent display Format -------

		IF @pIsUpdate = '?'
		BEGIN
			    SELECT @sAgentCodeIn;
				  SELECT '##001',ma.wAgentCodeIn AS wAgentCodeIn_From, 
						  ma.wAgentNo AS wAgentNo,--要處理一些Case(...)
						  IIF(ma.wIsShareGrp = 'Y',ma.wShareGrp,@sNewShareGrp) AS wShareGrp,
						   REPLACE(REPLACE(@sAgentCode_Format_Group, '<wGroupNo>', @sNewGroupNo), '<wAgentNo>', ma.wAgentNo) AS wAgentCode
				FROM dbo.mAgent AS ma
				INNER JOIN dbo.mAgentLevel AS mal ON ma.wAgentCodeIn = mal.wAgentCodeIn AND mal.wExpireYearMth = ''
				WHERE mal.wLvlAgentCodeIn = @sAgentCodeIn  AND ma.wStatus IN('A','I') 
				  AND (@pIsTargetAgentCopy = 'Y' OR (@pIsTargetAgentCopy = 'N' AND mal.wLvlAgentCodeIn <> mal.wAgentCodeIn)) 
		END
	
		--取得要Copy的Agent下線
		IF ISNULL(@sIsNewAgentLineGrpOld, '') <> 'Y'
		BEGIN
			;WITH cteNewAgentList AS (
						  SELECT ma.wAgentCodeIn AS wAgentCodeIn_From, 
						  ma.wAgentNo AS wAgentNo,--要處理一些Case(...)
						  IIF(ma.wIsShareGrp = 'Y',ma.wShareGrp,@sNewShareGrp) AS wShareGrp,
						   REPLACE(REPLACE(@sAgentCode_Format_Group, '<wGroupNo>', @sNewGroupNo), '<wAgentNo>', ma.wAgentNo) AS wAgentCode
				FROM dbo.mAgent AS ma
				INNER JOIN dbo.mAgentLevel AS mal ON ma.wAgentCodeIn = mal.wAgentCodeIn AND mal.wExpireYearMth = ''
				WHERE mal.wLvlAgentCodeIn = @sAgentCodeIn AND ma.wStatus IN('A','I') --OP#35573.P10 (b)STATUS IN ('I', 'A') 的AGENT 才CLONE
			      AND (@pIsTargetAgentCopy = 'Y' OR (@pIsTargetAgentCopy = 'N' AND mal.wLvlAgentCodeIn <> mal.wAgentCodeIn)) 
			)
			INSERT INTO #sAgentList(wAgentCodeIn_From, wGroupNo_From, wAgentNo_From, wAgentCode_From,wAgentCode_Src_From, wAgentCode_Display_From, wAgentCode_Old_From, wShareLevel_From, 
				wAgentLevel_From, wUpLvlAgentCodeIn_From, wAllLevelAgentCodeIn_From,
				wAgentCodeIn, wGroupNo, wAgentNo, wAgentCode, wAgentCode_Src, wAgentCode_Display, wAgentCode_Old, wShareGrp, wShareLevel, wAgentLevel)
			  SELECT --From
					 ma.wAgentCodeIn, ma.wGroupNo, ma.wAgentNo, ma.wAgentCode, ma.wAgentCode_Src, ma.wAgentCode_Display, ma.wAgentCode_Old, ma.wShareLevel, 
					 ma.wAgentLevel, ma.wUpLvlAgentCodeIn, ma.wAllLevelAgentCodeIn,
						 --Copy To
					NULL AS wAgentCodeIn, 
					@sNewGroupNo AS wGroupNo, 
					ma.wAgentNo AS wAgentNo,
					maNew.wAgentCode,
					wAgentCode_Src = REPLACE(REPLACE(@sAgentCode_Format_Src, '<wGroupNo>', @sNewGroupNo), '<wAgentNo>', maNew.wAgentNo)  ,
				    wAgentCode_Display = REPLACE(REPLACE(@sAgentCode_Format_Display, '<wShareGrp>',maNew.wShareGrp),'<wAgentCode>',maNew.wAgentCode) ,
				    wAgentCode_Old = (CASE WHEN @sNewGroupNo <> '' THEN  maNew.wShareGrp + maNew.wAgentNo 
										ELSE maNew.wAgentNo END) ,
					maNew.wShareGrp,
				   wShareLevel = @sNewShareLevel ,
				   wAgentLevel = (ma.wAgentLevel - @sAgentLevel + @sNewAgentLevel)  + IIF(@pIsTargetAgentCopy = 'Y', 1, 0)
				FROM dbo.mAgent AS ma
				INNER JOIN cteNewAgentList maNew ON ma.wAgentCodeIn = maNew.wAgentCodeIn_From;


			 INSERT INTO #sAuthList(wAgentCodeIn_From, wUpLvlAgentCodeIn_From, RowID, wAgentCodeIn)
			 SELECT maOrg.wAgentCodeIn, maOrg.wUpLvlAgentCodeIn,NULL,NULL
				FROM #sAgentList AS sal
							INNER JOIN dbo.mAgent AS maOrg ON sal.wAgentCodeIn_From = maOrg.wUpLvlAgentCodeIn
						WHERE maOrg.wType <> 'AGENT' AND maOrg.wStatus IN('A', 'I');
		END
		ELSE 
		BEGIN
			PRINT('舊Line')

		END



		--OP#35573.P3 兩個限制 2) 如果複製目標連下線到新線組後 有重覆戶口號需要THROW ERROR
		;WITH cteCurrNewAgentList AS (
			SELECT ma.*
				FROM dbo.mAgent AS ma
				WHERE ma.wType = 'AGENT' and ma.wStatus In ('A','I')
				--INNER JOIN dbo.mAgentLevel AS mal ON ma.wAgentCodeIn = mal.wAgentCodeIn AND mal.wExpireYearMth = ''
				--WHERE mal.wLvlAgentCodeIn = @sNewAgentCodeIn AND mal.wLvlAgentCodeIn <> mal.wAgentCodeIn
		)
		SELECT sal.*
		INTO #sDuplicateAgentList
			FROM #sAgentList AS sal
			INNER JOIN cteCurrNewAgentList curr ON sal.wAgentCode = curr.wAgentCode 

		IF @pIsUpdate = '?'
		BEGIN
			SELECT @sAgentCodeIn AS AgentCodeIn, @sNewAgentCodeIn AS NewAgentCodeIn, 
				@sAgentCode_Format_Group AS AgentCode_Format_Group;
					
		   IF EXISTS(SELECT * FROM #sDuplicateAgentList)
		   BEGIN
				SELECT '##sDuplicateAgentList',*
					FROM #sDuplicateAgentList;
			END
		END

		IF NOT EXISTS(SELECT * FROM #sAgentList)
		BEGIN
			SET @pRtnCode = 12
			SET @pErrMessage = N'Agent 複製目標沒有下線'
			RAISERROR (@pErrMessage, 11, 1)
		END

		IF EXISTS(SELECT * FROM #sDuplicateAgentList)
		BEGIN
			SET @pRtnCode = 11
			SET @pErrMessage = N'Agent 複製目標連下線到新線組後 有重覆戶口號'
			RAISERROR (@pErrMessage, 11, 1)
		END

		-- 2020-03-05_10:55:30 加限制：不能Clone戶口有重覆戶口號
		IF EXISTS(SELECT 1
					FROM #sAgentList sal 
					GROUP BY sal.wAgentCode 
					HAVING COUNT(sal.wAgentCode) > 1)
		BEGIN
			SET @pRtnCode = 12;
			SET @pErrMessage = N'Agent 複製戶口有重覆戶口號';
			RAISERROR (@pErrMessage, 11, 1)	;
		END

		IF ISNULL(@pIsUpdate, '') = '?'
		BEGIN
		    PRINT('Test Model')
			--SELECT * FROM #sAgentList AS sal

		END
		ELSE 
		BEGIN
			
			--------Update AgentRowID----------------
			BEGIN
				DECLARE @sRecCount AS INT , @sRID BIGINT, @sStartRID BIGINT, @pRowCompNo INT ;
				SELECT @sRecCount = COUNT(1) FROM #sAgentList AS sal

				SELECT @pRowCompNo = ma.wCompNo FROM dbo.mAgent AS ma WHERE ma.wAgentCodeIn = @sNewAgentCodeIn
       
				EXEC spa.GetRowID_MutV2 @pRowCompNo, 'mAgent', @sRecCount, @pReturnRID = @sRID output;

				SET @sStartRID = @sRID - (@sRecCount)

				UPDATE sal
					SET sal.wAgentCodeIn = @sStartRID + wIndex,
						sal.RowID = @sStartRID + wIndex
					FROM #sAgentList AS sal		


				SELECT @sRecCount = COUNT(1) FROM #sAuthList AS sal;
				SET @sRID  = NULL;
				EXEC spa.GetRowID_MutV2 @pRowCompNo, 'mAgent', @sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount)

				UPDATE sal
					SET sal.wAgentCodeIn = @sStartRID + wIndex,
						sal.RowID = @sStartRID + wIndex
					FROM #sAuthList AS  sal		
			END
			--------End Update AgentRowID------------

	


			--Update wUpLvlAgentCodeIn &  wAllLevelAgentCodeIn
			BEGIN
				--1.上線爲@pAgentCode的更新爲新上線@pAgentCodeNew
				UPDATE sal
					SET sal.wUpLvlAgentCodeIn =  @sNewAgentCodeIn, 
						sal.wAllLevelAgentCodeIn = @sNewAllLevelAgentCodeIn + sal.wAgentCodeIn + '|'
					FROM #sAgentList AS sal
					WHERE (@pIsTargetAgentCopy = 'N' AND sal.wUpLvlAgentCodeIn_From = @sAgentCodeIn) 
					   OR (@pIsTargetAgentCopy = 'Y' AND sal.wAgentCodeIn_From = @sAgentCodeIn)

				--2.否則就是下線, 即找新上線wLvlAgentCodeIn_From=wAgentCodeIn_From, 找wAgentCodeIn
				UPDATE sal
						SET sal.wUpLvlAgentCodeIn = Uplvl.wAgentCodeIn					
					FROM #sAgentList AS sal
					INNER JOIN #sAgentList AS Uplvl ON sal.wUpLvlAgentCodeIn_From = Uplvl.wAgentCodeIn_From
					WHERE (@pIsTargetAgentCopy = 'N' AND sal.wUpLvlAgentCodeIn_From <> @sAgentCodeIn)
					  OR  (@pIsTargetAgentCopy = 'Y' AND sal.wAgentCodeIn_From <> @sAgentCodeIn)


				;WITH cteAllLevelAgent AS (
					SELECT sal.wAgentCodeIn, sal.wAllLevelAgentCodeIn
						FROM #sAgentList AS sal
						WHERE (@pIsTargetAgentCopy = 'N' AND sal.wUpLvlAgentCodeIn_From = @sAgentCodeIn)
						   OR (@pIsTargetAgentCopy = 'Y' AND sal.wAgentCodeIn_From = @sAgentCodeIn)
					UNION ALL
					SELECT sal.wAgentCodeIn, wAllLevelAgentCodeIn = CAST(upLvl.wAllLevelAgentCodeIn + sal.wAgentCodeIn + '|' AS VARCHAR(200))
						FROM #sAgentList sal 
						INNER JOIN cteAllLevelAgent upLvl ON sal.wUpLvlAgentCodeIn = upLvl.wAgentCodeIn
				)
				UPDATE sal
					SET sal.wAllLevelAgentCodeIn = upd.wAllLevelAgentCodeIn
					FROM #sAgentList AS sal
					INNER JOIN cteAllLevelAgent upd ON sal.wAgentCodeIn = upd.wAgentCodeIn
					WHERE  (@pIsTargetAgentCopy = 'N' AND sal.wUpLvlAgentCodeIn_From <> @sAgentCodeIn)
					   OR  (@pIsTargetAgentCopy = 'Y' AND sal.wAgentCodeIn_From <> @sAgentCodeIn)
			END

			IF @pIsUpdate = '?'
			BEGIN
				SELECT '###sAgentList Before Insert into mAgent',* FROM #sAgentList

			END

			--OP#35573.P4 複製mAgent:重設置wAccountType='N01', 
			----OP#35573.P10 (a).wCreateDate 放CURDATE, (b)STATUS IN ('I', 'A') 的AGENT 才CLONE, (c)wIOUContractNo清一下, (d)wIsDirectCreditAcc轉N
			--------Insert into mAgent---------------
			BEGIN
				INSERT INTO dbo.mAgent(RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn, wCName, wEName, wNickName, wSex, 
							wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wIDType, wIDNo, wNationality, wProvince, wLang1, 
							wLang2, wEmail, wRemark, wGroupRemark, wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark, 
							wAllLevelAgentCodeIn, wMemberCardNo, wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, 
							wAuOtherRemark, wRelateAgentCodeIn, wAccountType, wAccountType1, wCreateDate, wTerminateDate, wLineGrp, wStatus, wCurAgentCodeIn, wCurAgentCode, 
							wType, wUpdBy, wUpdDt, wTelSMS_IOU, wStoreLock, wStoreNegative, wSort1, wSort2, wSort3, 
							wShareJoinDate, wIsShareGrp, wShareLevel, wStoreAmt, wStoreNoInt, wTelSMS_Exp, wSmsSingleRoom, wTelOther, wIntroducerStaff, wAuthIdentity, 
							wCity, wAuthBy, wInternalRemark, wGroupNo, wAgentNo, wAgentCode_Src, wAgentCode_Old, wShareGrp, wAgentCode_Display, 
							wInternalUse, wAcctType, wAppliedBy, wTitle, wTitleOther, wLastName, wFirstName, wPinyin, wPhoneOthers, wPhoneSameAsSms,
							wSmsTested, wWeibo, wQQ, wFacebook, wOtherSocialMedia, wPostalCode, wStaffReferral, wSpokenLang, wSpokenOther, wWrittenLang, 
							wContactMethod, wHasNameCard, wDtCrt, wDtApproved, wCountry, wTempAppId, wPassptExpiry, wApprovedby, wCrtby, wCanBeElite, 
							wIsInterestedInGoft, wIsBindingMobileSunApps, wIsNameCardProvided, wOverseasVIPExp, wOverseasVIPExpDtl, wAgentType, wLevelType, wHoldStoreCashChip, wOperateAppsPwd, 
							wFailCnt, wOperateAppsDeviceID, wTelSMS_OpIntroducer, wStoreNegativeAmt, wIVRPwd, wOccupation, wAssetsReport, wOverseasTimes, wOverseasArea, wOverseasFrequency, 
							wOtherCageCredit, wOtherCage, wOtherCageType, wPost, wAuShopping, wTelSMS_Foreign, wCounty, wIOUContractNo, wCashIOUContractNo, wRelation, 
							wRelativeName, wRelativeDepartment, wAgentCreateAmt, wOperateBidPwd, wPercentAgent, wPercentPlayer, wIsDirectCreditAcc, wNoIVR, wImportRid, wFormNumber,
							wViewGrp, wWeChat, wIDExpireDate, wExpTerminate, wExpAutoTransfer, wSMS_Remark, wWhatsapp, wLine, wExpireDatetime, wEliteMember,
							wOthersIDType, wTelebetCurrCode, wIsSysTelbPw, wTelbCashType, wLvl2CreditContractNo, wLineGrp_CompCName, wGroupID)
					SELECT  sal.RowID, maNewLvl.wCompNo, maNewLvl.wCageCodeIn, sal.wAgentCode, maOrg.wSubCode, sal.wAgentCodeIn, maOrg.wCName, maOrg.wEName, maOrg.wNickName, maOrg.wSex, 
							maOrg.wBirthDate, maOrg.wAddress, maOrg.wTel, maOrg.wTelSMS, maOrg.wTelSMS_Roll, maOrg.wIDType, maOrg.wIDNo, maOrg.wNationality, maOrg.wProvince, maOrg.wLang1, 
							maOrg.wLang2, maOrg.wEmail, maOrg.wRemark, maOrg.wGroupRemark, maOrg.wWebPassword, sal.wAgentLevel, 
							sal.wUpLvlAgentCodeIn,
							maOrg.wIntroducerCodeIn, 
							maOrg.wIntroducerCodeIn2, maOrg.wIntroducerRemark, sal.wAllLevelAgentCodeIn, maOrg.wMemberCardNo, maOrg.wAuComm, maOrg.wAuStore, maOrg.wAuIOU, maOrg.wAuRoom, 
							maOrg.wAuTicket, maOrg.wAuExp, maOrg.wAuStoreBook, maOrg.wAuOther, maOrg.wAuOtherRemark, maOrg.wRelateAgentCodeIn, wAccountType = 'N01', maOrg.wAccountType1, 
							wCreateDate = IIF(@pIsTargetAgentCopy = 'Y',maOrg.wCreateDate, @sNow), 
							maOrg.wTerminateDate, 
							maNewLvl.wLineGrp,
							maOrg.wStatus, maOrg.wCurAgentCodeIn, maOrg.wCurAgentCode, maOrg.wType,
							wUpdBy = IIF(ISNULL(@pUpdBy,0) > 0, @pUpdBy, maOrg.wUpdBy), 
							wUpdDt = @sNow, 
							maOrg.wTelSMS_IOU, maOrg.wStoreLock, 
							maOrg.wStoreNegative, maOrg.wSort1, maOrg.wSort2, maOrg.wSort3, maOrg.wShareJoinDate, maOrg.wIsShareGrp, maOrg.wShareLevel, maOrg.wStoreAmt, maOrg.wStoreNoInt, maOrg.wTelSMS_Exp, 
							maOrg.wSmsSingleRoom, maOrg.wTelOther, maOrg.wIntroducerStaff, maOrg.wAuthIdentity, maOrg.wCity, maOrg.wAuthBy, maOrg.wInternalRemark, sal.wGroupNo, sal.wAgentNo, sal.wAgentCode_Src, 
							sal.wAgentCode_Old, sal.wShareGrp, sal.wAgentCode_Display, maOrg.wInternalUse, maOrg.wAcctType, maOrg.wAppliedBy, maOrg.wTitle, maOrg.wTitleOther, maOrg.wLastName, maOrg.wFirstName, 
							maOrg.wPinyin, maOrg.wPhoneOthers, maOrg.wPhoneSameAsSms, maOrg.wSmsTested, maOrg.wWeibo, maOrg.wQQ, maOrg.wFacebook, maOrg.wOtherSocialMedia, maOrg.wPostalCode, maOrg.wStaffReferral,
							maOrg.wSpokenLang, maOrg.wSpokenOther, maOrg.wWrittenLang, maOrg.wContactMethod, maOrg.wHasNameCard, maOrg.wDtCrt, maOrg.wDtApproved, maOrg.wCountry, maOrg.wTempAppId, maOrg.wPassptExpiry, 
							maOrg.wApprovedby, maOrg.wCrtby, maOrg.wCanBeElite, maOrg.wIsInterestedInGoft, maOrg.wIsBindingMobileSunApps, maOrg.wIsNameCardProvided, maOrg.wOverseasVIPExp, maOrg.wOverseasVIPExpDtl, 
							maOrg.wAgentType, maOrg.wLevelType, maOrg.wHoldStoreCashChip, maOrg.wOperateAppsPwd, maOrg.wFailCnt, maOrg.wOperateAppsDeviceID, maOrg.wTelSMS_OpIntroducer, maOrg.wStoreNegativeAmt, 
							maOrg.wIVRPwd, maOrg.wOccupation, maOrg.wAssetsReport, maOrg.wOverseasTimes, maOrg.wOverseasArea, maOrg.wOverseasFrequency, maOrg.wOtherCageCredit, maOrg.wOtherCage, maOrg.wOtherCageType,
							maOrg.wPost, maOrg.wAuShopping, maOrg.wTelSMS_Foreign, maOrg.wCounty, 
							wIOUContractNo = null,
							maOrg.wCashIOUContractNo, maOrg.wRelation, maOrg.wRelativeName, maOrg.wRelativeDepartment,
							maOrg.wAgentCreateAmt, maOrg.wOperateBidPwd, maOrg.wPercentAgent, maOrg.wPercentPlayer, 
							wIsDirectCreditAcc = 'N',
							maOrg.wNoIVR, wImportRid = null, maOrg.wFormNumber, 
							maNewLvl.wViewGrp,
							maOrg.wWeChat, maOrg.wIDExpireDate, maOrg.wExpTerminate, maOrg.wExpAutoTransfer, maOrg.wSMS_Remark, maOrg.wWhatsapp, maOrg.wLine, maOrg.wExpireDatetime, maOrg.wEliteMember, 
							maOrg.wOthersIDType, maOrg.wTelebetCurrCode, maOrg.wIsSysTelbPw, maOrg.wTelbCashType, maOrg.wLvl2CreditContractNo, maOrg.wLineGrp_CompCName, maOrg.wGroupID
			    
						FROM #sAgentList AS sal
							INNER JOIN dbo.mAgent AS maOrg ON sal.wAgentCodeIn_From = maOrg.wAgentCodeIn
							INNER JOIN dbo.mAgent AS maNewLvl ON maNewLvl.wAgentCodeIn = @sNewAgentCodeIn



				  ---Insert into mAgent Auth
				  INSERT INTO dbo.mAgent(RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn, wCName, wEName, wNickName, wSex, 
							wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wIDType, wIDNo, wNationality, wProvince, wLang1, 
							wLang2, wEmail, wRemark, wGroupRemark, wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark, 
							wAllLevelAgentCodeIn, wMemberCardNo, wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, 
							wAuOtherRemark, wRelateAgentCodeIn, wAccountType, wAccountType1, wCreateDate, wTerminateDate, wLineGrp, wStatus, wCurAgentCodeIn, wCurAgentCode, 
							wType, wUpdBy, wUpdDt, wTelSMS_IOU, wStoreLock, wStoreNegative, wSort1, wSort2, wSort3, 
							wShareJoinDate, wIsShareGrp, wShareLevel, wStoreAmt, wStoreNoInt, wTelSMS_Exp, wSmsSingleRoom, wTelOther, wIntroducerStaff, wAuthIdentity, 
							wCity, wAuthBy, wInternalRemark, wGroupNo, wAgentNo, wAgentCode_Src, wAgentCode_Old, wShareGrp, wAgentCode_Display, 
							wInternalUse, wAcctType, wAppliedBy, wTitle, wTitleOther, wLastName, wFirstName, wPinyin, wPhoneOthers, wPhoneSameAsSms,
							wSmsTested, wWeibo, wQQ, wFacebook, wOtherSocialMedia, wPostalCode, wStaffReferral, wSpokenLang, wSpokenOther, wWrittenLang, 
							wContactMethod, wHasNameCard, wDtCrt, wDtApproved, wCountry, wTempAppId, wPassptExpiry, wApprovedby, wCrtby, wCanBeElite, 
							wIsInterestedInGoft, wIsBindingMobileSunApps, wIsNameCardProvided, wOverseasVIPExp, wOverseasVIPExpDtl, wAgentType, wLevelType, wHoldStoreCashChip, wOperateAppsPwd, 
							wFailCnt, wOperateAppsDeviceID, wTelSMS_OpIntroducer, wStoreNegativeAmt, wIVRPwd, wOccupation, wAssetsReport, wOverseasTimes, wOverseasArea, wOverseasFrequency, 
							wOtherCageCredit, wOtherCage, wOtherCageType, wPost, wAuShopping, wTelSMS_Foreign, wCounty, wIOUContractNo, wCashIOUContractNo, wRelation, 
							wRelativeName, wRelativeDepartment, wAgentCreateAmt, wOperateBidPwd, wPercentAgent, wPercentPlayer, wIsDirectCreditAcc, wNoIVR, wImportRid, wFormNumber,
							wViewGrp, wWeChat, wIDExpireDate, wExpTerminate, wExpAutoTransfer, wSMS_Remark, wWhatsapp, wLine, wExpireDatetime, wEliteMember,
							wOthersIDType, wTelebetCurrCode, wIsSysTelbPw, wTelbCashType, wLvl2CreditContractNo, wLineGrp_CompCName, wGroupID)
					SELECT  sau.RowID, maNewLvl.wCompNo, maNewLvl.wCageCodeIn, sal.wAgentCode, maOrg.wSubCode, sau.wAgentCodeIn, maOrg.wCName, maOrg.wEName, maOrg.wNickName, maOrg.wSex, 
							maOrg.wBirthDate, maOrg.wAddress, maOrg.wTel, maOrg.wTelSMS, maOrg.wTelSMS_Roll, maOrg.wIDType, maOrg.wIDNo, maOrg.wNationality, maOrg.wProvince, maOrg.wLang1, 
							maOrg.wLang2, maOrg.wEmail, maOrg.wRemark, maOrg.wGroupRemark, maOrg.wWebPassword, sal.wAgentLevel, 
							sal.wAgentCodeIn,
							maOrg.wIntroducerCodeIn, 
							maOrg.wIntroducerCodeIn2, maOrg.wIntroducerRemark, 
							sal.wAllLevelAgentCodeIn + + sau.wAgentCodeIn +'|', 
							maOrg.wMemberCardNo, maOrg.wAuComm, maOrg.wAuStore, maOrg.wAuIOU, maOrg.wAuRoom, 
							maOrg.wAuTicket, maOrg.wAuExp, maOrg.wAuStoreBook, maOrg.wAuOther, maOrg.wAuOtherRemark, maOrg.wRelateAgentCodeIn, wAccountType = 'N01', maOrg.wAccountType1, 
							wCreateDate =  IIF(@pIsTargetAgentCopy = 'Y', maOrg.wCreateDate, @sNow), 
							maOrg.wTerminateDate, 
							maNewLvl.wLineGrp,
							maOrg.wStatus, maOrg.wCurAgentCodeIn, maOrg.wCurAgentCode, maOrg.wType,
							wUpdBy = IIF(ISNULL(@pUpdBy,0) > 0, @pUpdBy, maOrg.wUpdBy), 
							wUpdDt = @sNow, 
							maOrg.wTelSMS_IOU, maOrg.wStoreLock, 
							maOrg.wStoreNegative, maOrg.wSort1, maOrg.wSort2, maOrg.wSort3, maOrg.wShareJoinDate, maOrg.wIsShareGrp, maOrg.wShareLevel, maOrg.wStoreAmt, maOrg.wStoreNoInt, maOrg.wTelSMS_Exp, 
							maOrg.wSmsSingleRoom, maOrg.wTelOther, maOrg.wIntroducerStaff, maOrg.wAuthIdentity, maOrg.wCity, maOrg.wAuthBy, maOrg.wInternalRemark, sal.wGroupNo, sal.wAgentNo, sal.wAgentCode_Src, 
							sal.wAgentCode_Old, sal.wShareGrp, sal.wAgentCode_Display, maOrg.wInternalUse, maOrg.wAcctType, maOrg.wAppliedBy, maOrg.wTitle, maOrg.wTitleOther, maOrg.wLastName, maOrg.wFirstName, 
							maOrg.wPinyin, maOrg.wPhoneOthers, maOrg.wPhoneSameAsSms, maOrg.wSmsTested, maOrg.wWeibo, maOrg.wQQ, maOrg.wFacebook, maOrg.wOtherSocialMedia, maOrg.wPostalCode, maOrg.wStaffReferral,
							maOrg.wSpokenLang, maOrg.wSpokenOther, maOrg.wWrittenLang, maOrg.wContactMethod, maOrg.wHasNameCard, maOrg.wDtCrt, maOrg.wDtApproved, maOrg.wCountry, maOrg.wTempAppId, maOrg.wPassptExpiry, 
							maOrg.wApprovedby, maOrg.wCrtby, maOrg.wCanBeElite, maOrg.wIsInterestedInGoft, maOrg.wIsBindingMobileSunApps, maOrg.wIsNameCardProvided, maOrg.wOverseasVIPExp, maOrg.wOverseasVIPExpDtl, 
							maOrg.wAgentType, maOrg.wLevelType, maOrg.wHoldStoreCashChip, maOrg.wOperateAppsPwd, maOrg.wFailCnt, maOrg.wOperateAppsDeviceID, maOrg.wTelSMS_OpIntroducer, maOrg.wStoreNegativeAmt, 
							maOrg.wIVRPwd, maOrg.wOccupation, maOrg.wAssetsReport, maOrg.wOverseasTimes, maOrg.wOverseasArea, maOrg.wOverseasFrequency, maOrg.wOtherCageCredit, maOrg.wOtherCage, maOrg.wOtherCageType,
							maOrg.wPost, maOrg.wAuShopping, maOrg.wTelSMS_Foreign, maOrg.wCounty, 
							wIOUContractNo = null,
							maOrg.wCashIOUContractNo, maOrg.wRelation, maOrg.wRelativeName, maOrg.wRelativeDepartment,
							maOrg.wAgentCreateAmt, maOrg.wOperateBidPwd, maOrg.wPercentAgent, maOrg.wPercentPlayer, 
							wIsDirectCreditAcc = 'N',
							maOrg.wNoIVR, wImportRid = null, maOrg.wFormNumber, 
							maNewLvl.wViewGrp,
							maOrg.wWeChat, maOrg.wIDExpireDate, maOrg.wExpTerminate, maOrg.wExpAutoTransfer, maOrg.wSMS_Remark, maOrg.wWhatsapp, maOrg.wLine, maOrg.wExpireDatetime, maOrg.wEliteMember, 
							maOrg.wOthersIDType, maOrg.wTelebetCurrCode, maOrg.wIsSysTelbPw, maOrg.wTelbCashType, maOrg.wLvl2CreditContractNo, maOrg.wLineGrp_CompCName, maOrg.wGroupID
			    
						FROM #sAgentList AS sal
							INNER JOIN dbo.mAgent AS maOrg ON sal.wAgentCodeIn_From = maOrg.wUpLvlAgentCodeIn
							INNER JOIN #sAuthList sau ON maOrg.wAgentCodeIn = sau.wAgentCodeIn_From
							INNER JOIN dbo.mAgent AS maNewLvl ON maNewLvl.wAgentCodeIn = @sNewAgentCodeIn
						WHERE maOrg.wType <> 'AGENT' AND maOrg.wStatus IN('A', 'I')


				----Update Sort
				IF @pIsUpdate = 'Y'
				BEGIN
					DECLARE @ssCurrIndex INT = 1,
							@ssMaxIndex INT,
							@ssCurAgentCodeIn VARCHAR(14);

					SELECT @ssMaxIndex = MAX(sal.wIndex) FROM #sAgentList AS sal;

					WHILE(@ssCurrIndex <= @ssMaxIndex)
					BEGIN
						SET @ssCurAgentCodeIn = NULL;
						SELECT @ssCurAgentCodeIn = sal.wAgentCodeIn FROM #sAgentList AS sal WHERE sal.wIndex = @ssCurrIndex
						IF ISNULL(@ssCurAgentCodeIn, '') <> ''
						BEGIN
							EXEC util.spzCreateAgentSeq @ssCurAgentCodeIn, 'N', 0 
						END
						SET @ssCurrIndex = @ssCurrIndex + 1;
					END
				END

			END
			--------Insert into mAgent---------------

			--OP#35573.P5 複製mAgentExt
			-------Insert into mAgentExt------------------------
			BEGIN
			;WITH cteAllAgent AS (
			   SELECT wAgentCodeIn_From,wAgentCodeIn FROM #sAgentList
			   UNION ALL
			   SELECT wAgentCodeIn_From,wAgentCodeIn FROM #sAuthList
			)
				INSERT INTO dbo.mAgentExt(wAgentCodeIn, wOutsideCreditRemark, wIntroducerCredit, wUpdBy, wUpdDt, wStopM, wStopSettleTran, wCreditBlackList, wLastSettleDt, wLastOverdueSettleDt, 
						wExpCreditAmt, wStopExp, wExpAutoPay, wMarketLevelType, wAccAppFormData, wAccAppFormSignRID, wSmallAmount, wRollSMSUnderAgent, wDownloadSunCityApp, wSubscribeSunCity, 
						wIntroSunChat, wDoNotDistrubList, wCardValidFrom, wFirstChoiceMessage, wMembershipClubRemark, wStopMRecoverCount, wInternalUse, wPlaceOfIssue, wBindingSunAppTel, 
						wIsSupremacy, wStoreOutPeriodLimit, wStoreOutPeriodLimitAmt, wStoreOutOneTimeLimit, wStoreOutOneTimeLimitAmt, wIsManualAgentType, wIsPatron, wIsMDCount, wMDAdjust, 
						wIsNewsSubscripted, wIsIntroSunChat, wIsOnDontDisturbList, wAgentTypeRemark, wExtGrpProfitRate, wIsExtGrp, wLabelCashSecretPlay, wLabelCreditSecretPlay, wLabelIsFreeMargin, 
						wIsFamous, wSunAppTransferLimit, wIsSunAppTransfer, wIsSpecApprovedCredit, wProvinceCode, wCityCode, wCountyCode, wStreetCode, wIsCompRelate, wAgentCodeIn_CompRelate, wStatusRecoverCount, wFollowByUsrID, 
						wAuRemark, wAuRemarkValue, wIsSpecialCreateAcct, wSpecialCreateDept, wSpecialCreateContent, wIsSpecialCreateQualified, wOtherLineGrpStoreNegative, wOtherLineGrpStoreNegativeAmt,wIsCFTransfer)
				SELECT sal.wAgentCodeIn, maeOrg.wOutsideCreditRemark, maeOrg.wIntroducerCredit, wUpdBy = IIF(ISNULL(@pUpdBy,0) > 0, @pUpdBy, maeOrg.wUpdBy), wUpdDt = @sNow, maeOrg.wStopM, maeOrg.wStopSettleTran,
					maeOrg.wCreditBlackList, maeOrg.wLastSettleDt, maeOrg.wLastOverdueSettleDt, maeOrg.wExpCreditAmt, maeOrg.wStopExp, maeOrg.wExpAutoPay, maeOrg.wMarketLevelType,
					maeOrg.wAccAppFormData, maeOrg.wAccAppFormSignRID, maeOrg.wSmallAmount, maeOrg.wRollSMSUnderAgent, maeOrg.wDownloadSunCityApp, maeOrg.wSubscribeSunCity, maeOrg.wIntroSunChat, 
					maeOrg.wDoNotDistrubList, maeOrg.wCardValidFrom, maeOrg.wFirstChoiceMessage, maeOrg.wMembershipClubRemark, maeOrg.wStopMRecoverCount, maeOrg.wInternalUse, maeOrg.wPlaceOfIssue, 
					maeOrg.wBindingSunAppTel, maeOrg.wIsSupremacy, maeOrg.wStoreOutPeriodLimit, maeOrg.wStoreOutPeriodLimitAmt, maeOrg.wStoreOutOneTimeLimit, maeOrg.wStoreOutOneTimeLimitAmt, 
					maeOrg.wIsManualAgentType, maeOrg.wIsPatron, maeOrg.wIsMDCount, maeOrg.wMDAdjust, maeOrg.wIsNewsSubscripted, maeOrg.wIsIntroSunChat, maeOrg.wIsOnDontDisturbList, maeOrg.wAgentTypeRemark, 
					maeOrg.wExtGrpProfitRate, maeOrg.wIsExtGrp, maeOrg.wLabelCashSecretPlay, maeOrg.wLabelCreditSecretPlay, maeOrg.wLabelIsFreeMargin, maeOrg.wIsFamous, maeOrg.wSunAppTransferLimit, maeOrg.wIsSunAppTransfer,
					maeOrg.wIsSpecApprovedCredit, maeOrg.wProvinceCode, maeOrg.wCityCode, maeOrg.wCountyCode, maeOrg.wStreetCode, maeOrg.wIsCompRelate, maeOrg.wAgentCodeIn_CompRelate, maeOrg.wStatusRecoverCount, 
					maeOrg.wFollowByUsrID, maeOrg.wAuRemark, maeOrg.wAuRemarkValue, maeOrg.wIsSpecialCreateAcct, maeOrg.wSpecialCreateDept, maeOrg.wSpecialCreateContent, maeOrg.wIsSpecialCreateQualified, 
					maeOrg.wOtherLineGrpStoreNegative, maeOrg.wOtherLineGrpStoreNegativeAmt, maeOrg.wIsCFTransfer
					FROM dbo.mAgentExt AS maeOrg
					INNER JOIN cteAllAgent AS sal ON sal.wAgentCodeIn_From = maeOrg.wAgentCodeIn;
			END
			-------End Insert into mAgentExt------------------------

		    IF @pIsUpdate = '?'
			BEGIN
				  ;WITH cteNewAgentLevel AS (
					 SELECT  malOrg.RowID, sal.wAgentCodeIn,malOrg.wAgentLevel,malOrg.wLvlAgentCodeIn,
							 malOrg.wType,malOrg.wEffectYearMth, malOrg.wExpireYearMth, malOrg.wIsShareGrp, malOrg.wShareLevel,malOrg.wGroupHasCapital
					 FROM  dbo.mAgentLevel AS malOrg
					 LEFT JOIN #sAgentList AS sal ON 1=1 
					 WHERE malOrg.wAgentCodeIn = @sNewAgentCodeIn AND malOrg.wAgentCodeIn <> malOrg.wLvlAgentCodeIn
					 UNION ALL
					 SELECT malOrg.RowID, sal.wAgentCodeIn, 
						  wAgentLevel = malOrg.wAgentLevel + (@sNewAgentLevel - @sAgentLevel),
						  wLvlAgentCodeIn = CASE WHEN malOrg.wLvlAgentCodeIn = @sAgentCodeIn THEN @sNewAgentCodeIn ELSE sal2.wAgentCodeIn END,
						  malOrg.wType,malOrg.wEffectYearMth, malOrg.wExpireYearMth, malOrg.wIsShareGrp, malOrg.wShareLevel,malOrg.wGroupHasCapital
					 FROM dbo.mAgentLevel AS malOrg
					 INNER JOIN #sAgentList AS sal ON malOrg.wAgentCodeIn = sal.wAgentCodeIn_From
					 INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = sal.wAgentCodeIn_From
					 LEFT JOIN #sAgentList AS sal2 ON sal2.wAgentCodeIn_From = malOrg.wLvlAgentCodeIn
					 WHERE malOrg.wAgentLevel >= @sAgentLevel
				 )
				-- INSERT INTO dbo.mAgentLevel(RowID, wAgentCodeIn, wAgentLevel, wLvlAgentCodeIn, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wGroupHasCapital)
				 SELECT '##mAgentLevel',@sStartRID + (ROW_NUMBER() OVER (ORDER BY nal.RowID)) AS RowID,
				        nal.wAgentCodeIn, nal.wAgentLevel, nal.wLvlAgentCodeIn,nal.wType,nal.wEffectYearMth, nal.wExpireYearMth, nal.wIsShareGrp, nal.wShareLevel,nal.wGroupHasCapital
				 FROM cteNewAgentLevel nal



			END

			--OP#35573.P6 複製mAgentLevel(AgentLevel 需要計算後 再排列)
			---------Insert into mAgentLevel--------------
			BEGIN
				SELECT @sRecCount = COUNT(*)
						FROM (
						     SELECT 1 RowNo FROM  dbo.mAgentLevel AS malOrg
							 LEFT JOIN #sAgentList AS sal ON 1=1 
							 WHERE malOrg.wAgentCodeIn = @sNewAgentCodeIn AND malOrg.wExpireYearMth = ''
							   AND (@pIsTargetAgentCopy = 'Y' OR (@pIsTargetAgentCopy = 'N' AND malOrg.wAgentCodeIn <> malOrg.wLvlAgentCodeIn))
							UNION ALL
							 SELECT 1 RowNo FROM dbo.mAgentLevel AS malOrg
							 INNER JOIN #sAgentList AS sal ON malOrg.wAgentCodeIn = sal.wAgentCodeIn_From
							 INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = sal.wAgentCodeIn_From
							 LEFT JOIN #sAgentList AS sal2 ON sal2.wAgentCodeIn_From = malOrg.wLvlAgentCodeIn
							 WHERE malOrg.wAgentLevel >= @sAgentLevel
						) AS mal

				EXEC spa.GetRowID_MutV2 @pRowCompNo, 'mAgentLevel', @sRecCount, @pReturnRID = @sRID output;

				SET @sStartRID = @sRID - (@sRecCount)

               ;WITH cteNewAgentLevel AS (
					 SELECT  malOrg.RowID, sal.wAgentCodeIn,malOrg.wAgentLevel,malOrg.wLvlAgentCodeIn,
							 malOrg.wType,malOrg.wEffectYearMth, malOrg.wExpireYearMth, malOrg.wIsShareGrp, malOrg.wShareLevel,malOrg.wGroupHasCapital
					 FROM  dbo.mAgentLevel AS malOrg
					 LEFT JOIN #sAgentList AS sal ON 1=1 
					 WHERE malOrg.wAgentCodeIn = @sNewAgentCodeIn AND malOrg.wExpireYearMth = ''
					  AND (@pIsTargetAgentCopy = 'Y' OR (@pIsTargetAgentCopy = 'N' AND malOrg.wAgentCodeIn <> malOrg.wLvlAgentCodeIn))
					 UNION ALL
					 SELECT malOrg.RowID, sal.wAgentCodeIn, 
						  wAgentLevel = malOrg.wAgentLevel + (CASE WHEN @pIsTargetAgentCopy = 'N' THEN (@sNewAgentLevel - @sAgentLevel) ELSE (@sNewAgentLevel - @sAgentLevel + 1) END),
						  wLvlAgentCodeIn = CASE WHEN malOrg.wLvlAgentCodeIn = @sAgentCodeIn THEN IIF(@pIsTargetAgentCopy = 'N',@sNewAgentCodeIn,sal2.wAgentCodeIn) ELSE sal2.wAgentCodeIn END,
						  malOrg.wType,malOrg.wEffectYearMth, malOrg.wExpireYearMth, malOrg.wIsShareGrp, malOrg.wShareLevel,malOrg.wGroupHasCapital
					 FROM dbo.mAgentLevel AS malOrg
					 INNER JOIN #sAgentList AS sal ON malOrg.wAgentCodeIn = sal.wAgentCodeIn_From
					 INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = sal.wAgentCodeIn_From
					 LEFT JOIN #sAgentList AS sal2 ON sal2.wAgentCodeIn_From = malOrg.wLvlAgentCodeIn
					 WHERE malOrg.wAgentLevel >= @sAgentLevel AND malOrg.wExpireYearMth = ''
				 )
				 INSERT INTO dbo.mAgentLevel(RowID, wAgentCodeIn, wAgentLevel, wLvlAgentCodeIn, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wGroupHasCapital)
				 SELECT @sStartRID + (ROW_NUMBER() OVER (ORDER BY nal.RowID)) AS RowID,
				        nal.wAgentCodeIn, nal.wAgentLevel, nal.wLvlAgentCodeIn,nal.wType,nal.wEffectYearMth, nal.wExpireYearMth, nal.wIsShareGrp, nal.wShareLevel,nal.wGroupHasCapital
				 FROM cteNewAgentLevel nal
			END
			---------End Insert into mAgentLevel--------------

			--OP#35573.P7 複製 mAgentRemarkHis(Ivr password 照clone)
			-----------Insert into mAgentRemarkHis------------------------------
			BEGIN		
				;WITH cteAllAgent AS (
				   SELECT wAgentCodeIn_From,wAgentCodeIn FROM #sAgentList
				   UNION ALL
				   SELECT wAgentCodeIn_From,wAgentCodeIn FROM #sAuthList
				)
				INSERT INTO dbo.mAgentRemarkHis(wCompNo, wCageCodeIn, wAgentCodeIn, wCurDateTime, wForCompNo, wRemark, wLocation, wImportance, 
						wExpireDatetime, wCrtBy, wUserLineGrp, wType, wUpdBy, wUpdDt, wCrtDept, wForFunction, wIsIncludeSubLevel)
					SELECT  marhOrg.wCompNo, marhOrg.wCageCodeIn,--mAgentRemarkHis的wCompNo &  wCageCodeIn不用變
							sal.wAgentCodeIn, 
							marhOrg.wCurDateTime,
							marhOrg.wForCompNo, 
							marhOrg.wRemark, marhOrg.wLocation, marhOrg.wImportance, marhOrg.wExpireDatetime, marhOrg.wCrtBy, marhOrg.wUserLineGrp, marhOrg.wType, 
							wUpdBy = IIF(ISNULL(@pUpdBy,0) > 0, @pUpdBy,marhOrg.wUpdBy), 
							wUpdDt = @sNow, 
						marhOrg.wCrtDept, marhOrg.wForFunction, marhOrg.wIsIncludeSubLevel
					 FROM dbo.mAgentRemarkHis AS marhOrg
					 INNER JOIN cteAllAgent AS sal ON sal.wAgentCodeIn_From = marhOrg.wAgentCodeIn
					 INNER JOIN dbo.mAgent AS maNewLvl ON maNewLvl.wAgentCodeIn = @sNewAgentCodeIn
			END
			-----------End Insert into mAgentRemarkHis------------------------------

			--OP#35573.P8 複製eUsrSMSTel
            -----------Insert into eUsrSMSTel------------------------------
			BEGIN	
			   SELECT @sRecCount = COUNT(*)
						FROM (
						     SELECT 1 RowNo FROM dbo.eUsrSMSTel ust
								INNER JOIN #sAgentList AS sal ON ust.wAgentCodeIn = sal.wAgentCodeIn_From
								WHERE  wStatus <> 'T'  AND (wSMSGrp like 'TEL_%' OR wSMSGrp like 'SMS_%')
								UNION ALL 
                             SELECT 1 RowNo FROM dbo.eUsrSMSTel ust
								INNER JOIN #sAuthList AS sal ON ust.wAgentCodeIn = sal.wAgentCodeIn_From
								WHERE  wStatus <> 'T'  AND (wSMSGrp like 'TEL_%' OR wSMSGrp like 'SMS_%')
						) AS d

				EXEC spa.GetRowID_MutV2 @pRowCompNo, 'eUsrSMSTel', @sRecCount, @pReturnRID = @sRID output;

				SET @sStartRID = @sRID - (@sRecCount)

				;WITH cteAllAgent AS (
				   SELECT wAgentCodeIn_From,wAgentCodeIn FROM #sAgentList
				   UNION ALL
				   SELECT wAgentCodeIn_From,wAgentCodeIn FROM #sAuthList
				)
				INSERT INTO [dbo].[eUsrSMSTel]([RowID], [wAgentCodeIn], [wCustomerRid], [wType], [wUserLineGrp], [wDialCode], [wTel], [wSMSGrp], [wManageLvlAgentCodeIn], [wSeq], [wCountryCode], [wSunBinding], [wUpdBy], [wUpdDt], [wStatus])
				SELECT  @sStartRID + (ROW_NUMBER() OVER (ORDER BY telOrg.RowID)) AS RowID,
				        [wAgentCodeIn] = sal.wAgentCodeIn, telOrg.[wCustomerRid], telOrg.[wType], telOrg.[wUserLineGrp], telOrg.[wDialCode], telOrg.[wTel], telOrg.[wSMSGrp], telOrg.[wManageLvlAgentCodeIn], telOrg.[wSeq], telOrg.[wCountryCode], telOrg.[wSunBinding], 
						 wUpdBy = IIF(ISNULL(@pUpdBy,0) > 0, @pUpdBy,telOrg.wUpdBy), 
						 wUpdDt = @sNow, 
						 telOrg.[wStatus]
					FROM  dbo.eUsrSMSTel telOrg
					INNER JOIN cteAllAgent AS sal ON telOrg.wAgentCodeIn = sal.wAgentCodeIn_From
					WHERE  telOrg.wStatus <> 'T'  AND (telOrg.wSMSGrp like 'TEL_%' OR telOrg.wSMSGrp like 'SMS_%')

			END
			-----------End Insert into eUsrSMSTel------------------------------

			--OP#35573.P9 複製eUsrSMSGroupSet
            -----------Insert into eUsrSMSGroupSet------------------------------
			BEGIN	
			   SELECT @sRecCount = COUNT(*)
						FROM (
						     SELECT 1 RowNo FROM dbo.eUsrSMSGroupSet ust
								INNER JOIN #sAgentList AS sal ON ust.wAgentCodeIn = sal.wAgentCodeIn_From
								UNION ALL 
                             SELECT 1 RowNo FROM dbo.eUsrSMSGroupSet ust
								INNER JOIN #sAuthList AS sal ON ust.wAgentCodeIn = sal.wAgentCodeIn_From
						) AS d

				EXEC spa.GetRowID_MutV2 @pRowCompNo, 'eUsrSMSGroupSet', @sRecCount, @pReturnRID = @sRID output;

				SET @sStartRID = @sRID - (@sRecCount)

				;WITH cteAllAgent AS (
				   SELECT wAgentCodeIn_From,wAgentCodeIn FROM #sAgentList
				   UNION ALL
				   SELECT wAgentCodeIn_From,wAgentCodeIn FROM #sAuthList
				)
				INSERT INTO [dbo].[eUsrSMSGroupSet]([RowID], [wSMSGrp], [wAgentCodeIn], [wCustomerRid], [wOutputType], [wStatus], [wUpdBy], [wUpdDt])
				SELECT  @sStartRID + (ROW_NUMBER() OVER (ORDER BY sgOrg.RowID)) AS RowID, sgOrg.[wSMSGrp], 
				        [wAgentCodeIn] = sal.wAgentCodeIn, sgOrg.[wCustomerRid], sgOrg.[wOutputType], sgOrg.[wStatus],
						 wUpdBy = IIF(ISNULL(@pUpdBy,0) > 0, @pUpdBy,sgOrg.wUpdBy), 
						 wUpdDt = @sNow
			    FROM  dbo.eUsrSMSGroupSet sgOrg
				INNER JOIN cteAllAgent AS sal ON sgOrg.wAgentCodeIn = sal.wAgentCodeIn_From
			END
			-----------End Insert into eUsrSMSGroupSet------------------------------

			--OP#35573.P10 處理有什麼api要Call出去的, 因爲加了Agent
			--------Call API-----------------------------
			BEGIN
				PRINT('Call API')
				--#sAgentList
				DECLARE @sSyncOtherPartAgentListJson NVARCHAR(MAX);
				SELECT @sSyncOtherPartAgentListJson = (SELECT DISTINCT ss.wAgentCodeIn AS wAgentCodeIn FROM #sAgentList AS ss FOR JSON PATH);
                EXEC Rollsmary.[util].[SynAgentListToOtherParties] @sSyncOtherPartAgentListJson, @pRtnCode OUTPUT,@pErrMessage OUTPUT;
			END
			--------End Call API-----------------------------


			--OP#35573.P11 寫SupportLog Log
			--------SupportLog Log-----------------------------
			BEGIN
			--2020-02-12 Support tools log 經手人  
				DECLARE	@pErrCode	INT = 0 ,@pErrMsg	NVARCHAR(200) ;
				DECLARE @sDataXmlNew xml;
				DECLARE @sCompNo int, @sCageCodeIn varchar(10);
				SELECT @sCompNo = wCompNo,@sCageCodeIn = wCageCodeIn from dbo.mAgent where wAgentCodeIn = @sAgentCodeIn
				SELECT @sDataXmlNew = (SELECT @sNewAgentCode AS wAgentCode,@sAgentCodeIn AS wAgentCodeIn, 
					@sCompNo as wCompNo ,@sCageCodeIn as wCageCodeIn FOR XML RAW('Record'), ROOT('DataSet'));
				DECLARE @sDataXmlOrg xml;
				SELECT @sDataXmlOrg = (SELECT @sAgentCode AS wAgentCode  FOR XML RAW('Record'), ROOT('DataSet'));
				DECLARE @sDataDtlXmlNew xml;---這裡的數據應該從#sAgentList拿
				SELECT @sDataDtlXmlNew =  (SELECT wAgentCode,wGroupNo,wAgentNo,wAgentCodeIn,wUpLvlAgentCodeIn,wAllLevelAgentCodeIn FROM #sAgentList FOR XML RAW('Record'), ROOT('DataSet'))
				DECLARE @sDataDtlXmlOrg xml;
				SELECT @sDataDtlXmlOrg = (SELECT wAgentCode_From,wGroupNo_From,wAgentNo_From,wAgentCodeIn_From,wUpLvlAgentCodeIn_From,wAllLevelAgentCodeIn_From FROM #sAgentList FOR XML RAW('Record'), ROOT('DataSet'))
				EXEC [spa].[WriteSupportToolsLog] 'CLONE_AGENTLINE','mAgent',@pUpdBy,@sDataXmlNew,@sDataXmlOrg,@sDataDtlXmlNew,@sDataDtlXmlOrg,@pErrCode OUTPUT,@pErrMsg OUTPUT
			END
			--------End SupportLog Log-----------------------------

		END

		IF @pIsUpdate = '?'
		BEGIN
			SELECT '##sAgentList',* FROM #sAgentList

			SELECT * FROM #sAuthList;
		END

		/*
		SELECT IIF(@pIsUpdate = 'Y','Copy Done','Preview') AS UpdateStatus,wType = 'AGENT',sal.wIndex, sal.wAgentCodeIn_From, sal.wAgentCode_From, sal.wAgentCode_Src_From, 
			sal.wAgentCode_Display_From, sal.wAgentCode_Old_From, sal.wShareLevel_From, sal.wAgentLevel_From, sal.wUpLvlAgentCodeIn_From, 
			sal.wAgentCodeIn, sal.wAgentCode, sal.wAgentCode_Src, 
			sal.wAgentCode_Display, sal.wAgentCode_Old,  sal.wShareLevel, sal.wAgentLevel, sal.wUpLvlAgentCodeIn 
		FROM #sAgentList sal
		UNION ALL
		SELECT IIF(@pIsUpdate = 'Y','Copy Done','Preview') AS UpdateStatus,maOrg.wType,sau.wIndex, sau.wAgentCodeIn_From, sal.wAgentCode_From, sal.wAgentCode_Src_From, 
			sal.wAgentCode_Display_From, sal.wAgentCode_Old_From, sal.wShareLevel_From, sal.wAgentLevel_From, sau.wUpLvlAgentCodeIn_From, 
			sau.wAgentCodeIn, sal.wAgentCode, sal.wAgentCode_Src, 
			sal.wAgentCode_Display, sal.wAgentCode_Old,  sal.wShareLevel, sal.wAgentLevel, wUpLvlAgentCodeIn = sal.wAgentCodeIn
		FROM  #sAgentList AS sal
				INNER JOIN dbo.mAgent AS maOrg ON sal.wAgentCodeIn_From = maOrg.wUpLvlAgentCodeIn
				INNER JOIN #sAuthList sau ON maOrg.wAgentCodeIn = sau.wAgentCodeIn_From
		*/
		--公司	戶口號碼	中文名字	別名	性別	戶口類型	會員級別	層數	狀態
		;WITH cteAgentList AS (
			(SELECT sal.wAgentCodeIn_From, sal.wAgentCodeIn FROM #sAgentList AS sal)
			UNION ALL
			(SELECT sal.wAgentCodeIn_From, sal.wAgentCodeIn FROM #sAuthList AS sal)
		)
		SELECT IIF(@pIsUpdate = 'Y','Done','Preview') AS CloneStatus,@sAgentCode_Display AS CloneFrom, @sNewAgentCode_Display AS CloneTo, mc.wCName AS wCageCName,maOrg.wAgentCodeIn,maOrg.wAgentCode, maOrg.wAgentCode_Display,maOrg.wAgentCode_Old,  maOrg.wCName, maOrg.wNickName,maOrg.wSex, maOrg.wType, 
				maOrg.wAccountType, maOrg.wAgentLevel,maOrg.wStatus,
				ma.wAgentCodeIn AS wNewAgentCodeIn,ma.wAgentCode AS wNewAgentCode, ma.wAgentCode_Display AS wNewAgentCode_Display, ma.wAgentCode_Old AS wNewAgentCode_Old,  ma.wAccountType AS wNewAccountType, ma.wAgentLevel AS wNewAgentLevel,
				maOrg.wAllLevelAgentCodeIn, ma.wAllLevelAgentCodeIn AS wNewAllLevelAgentCodeIn
			FROM cteAgentList sal
			INNER JOIN dbo.mAgent AS ma ON sal.wAgentCodeIn = ma.wAgentCodeIn
			INNER JOIN dbo.mAgent AS maOrg ON sal.wAgentCodeIn_From = maOrg.wAgentCodeIn
			LEFT OUTER JOIN dbo.mCage AS mc ON maOrg.wCageCodeIn = mc.wCageCodeIn
			ORDER BY maOrg.wAgentCode;


		IF ISNULL(@pIsUpdate, '') <> '?' AND  @sBeginTranCount = 0 AND @@trancount > 0
		BEGIN
			IF @pIsUpdate = 'Y'
				COMMIT
			ELSE 
				ROLLBACK

		END

	
		SET @pRtnCode = 0;
		SET @pErrMessage = '';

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

		--OP#17353 && OP#17113_Fixbug 20180321 
		IF ISNULL(@pIsUpdate, '') <> '?' AND @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
			PRINT('@xstate')
			PRINT(@xstate)
			PRINT('end @xstate')
			ROLLBACK;
		END
		PRINT(@pRtnCode)
		SET @pRtnCode = -1
		SET @pErrMessage = ERROR_MESSAGE();	
	END CATCH

	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		 DROP TABLE #sAgentList;
	IF OBJECT_ID('tempdb..#sDuplicateAgentList') IS NOT NULL
		DROP TABLE #sDuplicateAgentList;
	IF OBJECT_ID('tempdb..#sAuthList') IS NOT NULL
		DROP TABLE #sAuthList;

END
GO
