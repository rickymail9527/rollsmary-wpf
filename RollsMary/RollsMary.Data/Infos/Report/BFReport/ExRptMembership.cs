using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.SUNERP.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 新會籍 OP#28419,報表--食津累數報表->會籍部報表   
    ///  ExRptMembership
    /// </summary>
    public class ExRptMembership : BaseExcelReport, IExcelReport {

        public ExRptMembership(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            //2019-10-08 新會籍 OP#28419,報表--食津累數報表->會籍部報表
            string pMembershipCard = "";
            string pInlucdeAgentType_Company = "";
            string pInlucdeAgentType_Oversea = "";
            string pInlucdeAgentType_Sleep_A = "";
            string pInlucdeAgentType_Sleep_G = "";
            string pInlucdeAgentType_Notype = "";
            string pInlucdeAgentType_Expense = "";
            string pHighDeposit = "";
            string pYearMth = "";
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();  //戶口
            if (__valCollect["pMemberShipCard"] is string) pMembershipCard = __valCollect["pMemberShipCard"].ToString(); //會籍卡
            if (__valCollect["pInlucdeAgentType_Company"] is string) pInlucdeAgentType_Company = __valCollect["pInlucdeAgentType_Company"].ToString();//公司戶口
            if (__valCollect["pInlucdeAgentType_Oversea"] is string) pInlucdeAgentType_Oversea = __valCollect["pInlucdeAgentType_Oversea"].ToString();//外團戶口
            if (__valCollect["pInlucdeAgentType_Sleep_A"] is string) pInlucdeAgentType_Sleep_A = __valCollect["pInlucdeAgentType_Sleep_A"].ToString();//尊盈卡休息戶口
            if (__valCollect["pInlucdeAgentType_Sleep_G"] is string) pInlucdeAgentType_Sleep_G = __valCollect["pInlucdeAgentType_Sleep_G"].ToString();//尊悅卡休息戶口
            if (__valCollect["pInlucdeAgentType_Notype"] is string) pInlucdeAgentType_Notype = __valCollect["pInlucdeAgentType_Notype"].ToString();//未分類戶口
            if (__valCollect["pInlucdeAgentType_Expense"] is string) pInlucdeAgentType_Expense = __valCollect["pInlucdeAgentType_Expense"].ToString();//消費戶口
            if (__valCollect["pHighDeposit"] is string) pHighDeposit = __valCollect["pHighDeposit"].ToString();//大額
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());//開戶時間
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());//開戶時間
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptMembership.xlsx";

            try {
                //*wcf start
                ReportInfo _info = new ReportInfo();
                List<GetRptMembershipResult> _allLst = new List<GetRptMembershipResult>();
                Dictionary<string, List<GetRptMembershipResult>> _dict = new Dictionary<string, List<GetRptMembershipResult>>();
                _allLst = _info.GetRptMembership(pAgentCodeIn, pMembershipCard, pInlucdeAgentType_Company, pInlucdeAgentType_Oversea, pInlucdeAgentType_Sleep_A, pInlucdeAgentType_Sleep_G, pInlucdeAgentType_Notype, pInlucdeAgentType_Expense, pHighDeposit, pFDate, pTDate, pLineGrp);
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                _tempWS.Cells["A1"].Value = Lang.typeRMEMBERSHIPRPT_Report;
                if (pYearMth != "" && pYearMth.Length == 6) {
                    _tempWS.Cells["F1"].Value = pYearMth.Substring(0, 4) + "年" + pYearMth.Substring(4, 2) + "月";//週期
                }
                _tempWS.Cells["I1"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm");//最后更新日期

                int _tempStartRow = 4;

                if (_allLst != null && _allLst.Count > 0) {
                    string _sRow = "";

                    foreach (var _item in _allLst) {
                        _sRow = _tempStartRow.ToString();
                        _tempWS.Cells["A" + _sRow].Value = _item.AgentCode_Display;//戶口
                        _tempWS.Cells["B" + _sRow].Value = _item.AgentCName;//姓名
                        _tempWS.Cells["C" + _sRow].Value = _item.AgentTypeName;//身份
                        _tempWS.Cells["D" + _sRow].Value = _item.AccountTypeName;//會籍  
                        _tempWS.Cells["E" + _sRow].Value = _item.MemberDate; //會籍日期   
                        _tempWS.Cells["F" + _sRow].Value = _item.IsShare;//股東
                        _tempWS.Cells["G" + _sRow].Value = _item.AccountSubTypeName;//層級
                        _tempWS.Cells["H" + _sRow].Value = (_item.LevelDate == null) ? "" : (_item.LevelDate.Value.ToString(ConstantString.STR_DATE) == ConstantString.STR_VALID_DATE_PERMANENT) ? Lang.DatePermanent : _item.LevelDate.Value.ToString(ConstantString.STR_DATEMINUTE);//級別日期&時間
                        _tempWS.Cells["I" + _sRow].Value = _item.UpLvlAgentCode_Display; //上線
                        _tempWS.Cells["J" + _sRow].Value = _item.IsAccounTypeHigherThanUpLvl; //是否高級過上線
                        _tempWS.Cells["K" + _sRow].Value = _item.IsDontContact; //不打擾接觸
                        _tempWS.Cells["L" + _sRow].Value = _item.DoNotDistrubList;//會籍部不打擾名單
                        _tempWS.Cells["M" + _sRow].Value = _item.DoNotDistrubReason;//會籍部不打擾原因
                        _tempWS.Cells["N" + _sRow].Value = _item.LangCName;//語言
                        _tempWS.Cells["O" + _sRow].Value = _item.NationalityCName;//國籍(地區)
                        _tempWS.Cells["P" + _sRow].Value = _item.ProviceCName;//省(直轄市)
                        _tempWS.Cells["Q" + _sRow].Value = _item.CityCName;//市
                        _tempWS.Cells["R" + _sRow].Value = (_item.BirthDate == null) ? "" : ((DateTime)_item.BirthDate).ToString(ConstantString.STR_DATE);//生日日期
                        _tempWS.Cells["S" + _sRow].Value = (_item.PassptExpiry == null) ? "" : ((DateTime)_item.PassptExpiry).ToString(ConstantString.STR_DATE);//證件到期日 
                        _tempWS.Cells["T" + _sRow].Value = _item.IsActivated;//查數易激活 
                        _tempWS.Cells["U" + _sRow].Value = _item.HasAgentCard;//是否已開會員卡  
                        _tempWS.Cells["V" + _sRow].Value = _item.AuthCnt;//授權人數目
                        _tempWS.Cells["W" + _sRow].Value = _item.SubAgentCardCnt;//附屬卡張數
                        _tempWS.Cells["X" + _sRow].Value = _item.CrtCageCName;//開戶地點
                        _tempWS.Cells["Y" + _sRow].Value = _item.CreateDate.ToString(ConstantString.STR_DATE);//開戶日期  
                        _tempWS.Cells["Z" + _sRow].Value = _item.CreateUserID;// 開戶經手人員工號碼

                        _tempWS.Cells["AA" + _sRow].Value = _item.MainCageCName;//主場館
                        _tempWS.Cells["AB" + _sRow].Value = _item.ExpAutoTransfer;//消費自動轉帳
                        _tempWS.Cells["AC" + _sRow].Value = _item.HasCardExpWithin180Days;//180天內有卡消費
                        _tempWS.Cells["AD" + _sRow].Value = _item.HasCCRMExpWithin180Days;//180天內有訂務消費
                        _tempWS.Cells["AE" + _sRow].Value = _item.ExpCredit.ToString(ConstantString.STR_AMT_FORMAT);//消費批額
                        _tempWS.Cells["AF" + _sRow].Value = _item.HasMthInterest;//是否有月息
                        _tempWS.Cells["AG" + _sRow].Value = _item.HighDepositAmt.ToString(ConstantString.STR_AMT_FORMAT);//存卡加月息總額
                        _tempWS.Cells["AH" + _sRow].Value = _item.IsHighDeposit_5000;//大額5000	 
                        _tempWS.Cells["AI" + _sRow].Value = _item.IsHighDeposit_3000;//大額3000	 
                        _tempWS.Cells["AJ" + _sRow].Value = _item.IsHighDeposit_1000;//大額1000	
                        //_tempWS.Cells["AJ" + _sRow].Value = _item.IsNearlyDown;//將降級 
                        //_tempWS.Cells["AK" + _sRow].Value = (_item.ReceiveSMSDT == null) ? "" : ((DateTime)_item.ReceiveSMSDT).ToString(ConstantString.STR_DATE);//收到SMS時間
                        _tempWS.Cells["AK" + _sRow].Value = (_item.RollingAmtWithDownlineHKD_10K_ThisMonth == null) ? "" : _item.RollingAmtWithDownlineHKD_10K_ThisMonth.Value.ToString(ConstantString.STR_AMT_FORMAT);//本月本戶連下線轉碼（萬）
                        _tempWS.Cells["AL" + _sRow].Value = (_item.RollingAmtWithDownlineHKD_10K_Pre1Month == null) ? "" : _item.RollingAmtWithDownlineHKD_10K_Pre1Month.Value.ToString(ConstantString.STR_AMT_FORMAT);//上月本戶連下線轉碼（萬）
                        _tempWS.Cells["AM" + _sRow].Value = (_item.RollingAmtWithDownlineHKD_10K_Pre2Month == null) ? "" : _item.RollingAmtWithDownlineHKD_10K_Pre2Month.Value.ToString(ConstantString.STR_AMT_FORMAT);//上上月本戶連下線轉碼（萬）
                        _tempWS.Cells["AN" + _sRow].Value = _item.RollingDay_ThisMonth;//本戶本月轉碼日數
                        _tempWS.Cells["AO" + _sRow].Value = _item.RollingDay_Pre1Month;//本戶上月轉碼日數
                        _tempWS.Cells["AP" + _sRow].Value = _item.RollingDay_Pre2Month;//本戶上上月轉碼日數
                        _tempWS.Cells["AQ" + _sRow].Value = _item.IOUOverDayWithDownline;//最長欠M天數 (現有的全線MARKER單最長欠M天數)
                        _tempWS.Cells["AR" + _sRow].Value = (_item.RollingAmtOnGameMaxHKD_10K_ThisMonth == null) ? "" : _item.RollingAmtOnGameMaxHKD_10K_ThisMonth.Value.ToString(ConstantString.STR_AMT_FORMAT);//本月單場最高轉碼（萬）
                        _tempWS.Cells["AS" + _sRow].Value = (_item.RollingAmtOnGameMaxHKD_10K_Pre1Month == null) ? "" : _item.RollingAmtOnGameMaxHKD_10K_Pre1Month.Value.ToString(ConstantString.STR_AMT_FORMAT);//上月單場最高轉碼（萬）
                        _tempWS.Cells["AT" + _sRow].Value = (_item.RollingAmtOnGameMaxHKD_10K_Pre2Month == null) ? "" : _item.RollingAmtOnGameMaxHKD_10K_Pre2Month.Value.ToString(ConstantString.STR_AMT_FORMAT);//上上月單場最高轉碼（萬）
                        _tempWS.Cells["AU" + _sRow].Value = (_item.RollingAmtOnGameMaxHKD_10K_Pre3Month == null) ? "" : _item.RollingAmtOnGameMaxHKD_10K_Pre3Month.Value.ToString(ConstantString.STR_AMT_FORMAT);//上上上月單場最高轉碼（萬）
                        _tempWS.Cells["AV" + _sRow].Value = (_item.RollingAmtHKD_10K_ThisMonth == null) ? "" : _item.RollingAmtHKD_10K_ThisMonth.Value.ToString(ConstantString.STR_AMT_FORMAT);//本月累計轉碼（萬）
                        _tempWS.Cells["AW" + _sRow].Value = (_item.RollingAmtHKD_10K_Pre1Month == null) ? "" : _item.RollingAmtHKD_10K_Pre1Month.Value.ToString(ConstantString.STR_AMT_FORMAT);//上月累計轉碼（萬）
                        _tempWS.Cells["AX" + _sRow].Value = (_item.RollingAmtHKD_10K_Pre2Month == null) ? "" : _item.RollingAmtHKD_10K_Pre2Month.Value.ToString(ConstantString.STR_AMT_FORMAT);//上上月累計轉碼（萬）
                        _tempWS.Cells["AY" + _sRow].Value = (_item.RollingAmtHKD_10K_Pre3Month == null) ? "" : _item.RollingAmtHKD_10K_Pre3Month.Value.ToString(ConstantString.STR_AMT_FORMAT);//上上上月累計轉碼（萬）
                        _tempWS.Cells["AZ" + _sRow].Value = _item.IsSpecialAccountTypeCond1_ThisMonth;//本月是否符合特批條件1
                        _tempWS.Cells["BA" + _sRow].Value = _item.IsSpecialAccountTypeCond1_Pre1Month;//上月是否符合特批條件1
                        _tempWS.Cells["BB" + _sRow].Value = (_item.SpecialAccountTypeCond1LastDate == null) ? "" : _item.SpecialAccountTypeCond1LastDate.Value.ToString(ConstantString.STR_DATE);//最后一次特批條件1日期
                        _tempWS.Cells["BC" + _sRow].Value = _item.SpecialAccountTypeCond1Count;//總特批條件1次數
                        _tempWS.Cells["BD" + _sRow].Value = (_item.WinLossHKD_10K_ThisMonth == null) ? "" : _item.WinLossHKD_10K_ThisMonth.Value.ToString(ConstantString.STR_AMT_FORMAT);//本月累積下水（萬）
                        _tempWS.Cells["BE" + _sRow].Value = (_item.WinLossHKD_10K_Pre1Month == null) ? "" : _item.WinLossHKD_10K_Pre1Month.Value.ToString(ConstantString.STR_AMT_FORMAT);//上月累積下水（萬）
                        _tempWS.Cells["BF" + _sRow].Value = (_item.WinLossHKD_10K_Pre2Month == null) ? "" : _item.WinLossHKD_10K_Pre2Month.Value.ToString(ConstantString.STR_AMT_FORMAT);//上上月累積下水（萬）
                        _tempWS.Cells["BG" + _sRow].Value = (_item.SpecialAccountTypeCond2LastDate == null) ? "" : _item.SpecialAccountTypeCond2LastDate.Value.ToString(ConstantString.STR_DATE);//最后一次特批條件2日期
                        _tempWS.Cells["BH" + _sRow].Value = _item.SpecialAccountTypeCond2Count;//總特批條件2次數
                        _tempWS.Cells["BI" + _sRow].Value = (_item.WinLossHKD_10K_PreYear == null) ? "" : _item.WinLossHKD_10K_PreYear.Value.ToString(ConstantString.STR_AMT_FORMAT);//上年度累計下水（萬）
                        _tempWS.Cells["BJ" + _sRow].Value = (_item.LevelDate == null) ? "" : (_item.LevelDate.Value.ToString(ConstantString.STR_DATE) == ConstantString.STR_VALID_DATE_PERMANENT) ? Lang.DatePermanent : _item.LevelDate.Value.ToString(ConstantString.STR_DATE); ;//身份層級到期日

                        _tempWS.Cells["BK" + _sRow].Value = _item.RelateAgentStr;//相關戶口
                        _tempWS.Cells["BL" + _sRow].Value = _item.OtherAgentStr;//其他戶口
                        _tempWS.Cells["BM" + _sRow].Value = _item.AgentTypeStr;//基本會籍類別
                        _tempWS.Cells["BN" + _sRow].Value = _item.AgentStatus;//狀態
                        _tempWS.Cells["BO" + _sRow].Value = _item.AgentSex;//姓別
                        _tempWS.Cells["BP" + _sRow].Value = (_item.AgentGiftStatus == null) ? "" : (_item.AgentGiftStatus == "FREEZE_GIFT") ? "特批凍結" : (_item.AgentGiftStatus == "DE_FREEZE_GIFT") ? "特批解凍" : (_item.AgentGiftStatus == "sys_FREEZE") ? "系統凍結" : "正常使用";//禮遇狀態
                        _tempWS.Cells["BQ" + _sRow].Value = (_item.AgentGiftStatus == null) ? "" : (_item.AgentGiftStatus == "FREEZE_GIFT") ? "特批凍結" : (_item.AgentGiftStatus == "DE_FREEZE_GIFT") ? "特批解凍" : (_item.AgentGiftStatus == "sys_FREEZE") ? "系統凍結" : "正常使用";//服務狀態
                        _tempWS.Cells["BR" + _sRow].Value = (string.IsNullOrEmpty(_item.AgentFollowMD)) ? "" : "MD | " + _item.AgentFollowMD;//MD助理(主)
                        _tempWS.Cells["BS" + _sRow].Value = (string.IsNullOrEmpty(_item.AgentFollowVIP)) ? "" : "VIP | " + _item.AgentFollowVIP;//VIP助理(主)
                        _tempWS.Cells["BT" + _sRow].Value = (string.IsNullOrEmpty(_item.AgentFollowMD)) ? "" : "MEM | " + _item.AgentFollowMD;//MEM助理(主)

                        //OP#42619, 會籍部報表新增欄位
                        _tempWS.Cells["BU" + _sRow].Value = (_item.AgentIsCF_INACTIVE != null && _item.AgentIsCF_INACTIVE == 'Y')? "Y" : "";          //合資不活躍
                        _tempWS.Cells["BV" + _sRow].Value = (_item.AgentIsCF_NON_STANDARD != null && _item.AgentIsCF_NON_STANDARD == 'Y') ? "Y" : ""; //合資不達標

                        _tempStartRow++;
                    }
                } else {
                    _tempWS.Cells["A" + _tempStartRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                // Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
