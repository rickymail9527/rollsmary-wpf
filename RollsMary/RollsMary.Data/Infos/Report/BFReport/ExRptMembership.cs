using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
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
            string pNearlyUpDown = "";
            string pHighDeposit = "";
            string pYearMth = "";
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();                   //戶口
            if (__valCollect["pMemberShipCard"] is string) pMembershipCard = __valCollect["pMemberShipCard"].ToString();          //會籍卡
            if (__valCollect["pInlucdeAgentType_Company"] is string) pInlucdeAgentType_Company = __valCollect["pInlucdeAgentType_Company"].ToString();          //公司戶口
            if (__valCollect["pInlucdeAgentType_Oversea"] is string) pInlucdeAgentType_Oversea = __valCollect["pInlucdeAgentType_Oversea"].ToString();    //外團戶口
            if (__valCollect["pInlucdeAgentType_Sleep_A"] is string) pInlucdeAgentType_Sleep_A = __valCollect["pInlucdeAgentType_Sleep_A"].ToString();                //尊盈卡休息戶口
            if (__valCollect["pInlucdeAgentType_Sleep_G"] is string) pInlucdeAgentType_Sleep_G = __valCollect["pInlucdeAgentType_Sleep_G"].ToString();                //尊悅卡休息戶口
            if (__valCollect["pInlucdeAgentType_Notype"] is string) pInlucdeAgentType_Notype = __valCollect["pInlucdeAgentType_Notype"].ToString();          //未分類戶口
            if (__valCollect["pInlucdeAgentType_Expense"] is string) pInlucdeAgentType_Expense = __valCollect["pInlucdeAgentType_Expense"].ToString();                      //消費戶口
            if (__valCollect["pNearlyUpDown"] is string) pNearlyUpDown = __valCollect["pNearlyUpDown"].ToString();          //將升降級戶口
            if (__valCollect["pHighDeposit"] is string) pHighDeposit = __valCollect["pHighDeposit"].ToString();          //大額
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());             //開戶時間
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());             //開戶時間
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptMembership.xlsx";

            try {
                //*wcf start
                ReportInfo _info = new ReportInfo();
                List<GetRptMembershipResult> _allLst = new List<GetRptMembershipResult>();
                Dictionary<string, List<GetRptMembershipResult>> _dict = new Dictionary<string, List<GetRptMembershipResult>>();
                _allLst = _info.GetRptMembership(pAgentCodeIn, pMembershipCard, pInlucdeAgentType_Company, pInlucdeAgentType_Oversea, pInlucdeAgentType_Sleep_A, pInlucdeAgentType_Sleep_G, pInlucdeAgentType_Notype, pInlucdeAgentType_Expense, pNearlyUpDown, pHighDeposit, pFDate, pTDate, pLineGrp);
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                _tempWS.Cells["A1"].Value = Lang.typeRMEMBERSHIPRPT_Report;
                if (pYearMth != "" && pYearMth.Length == 6) {
                    _tempWS.Cells["F1"].Value = pYearMth.Substring(0, 4) + "年" + pYearMth.Substring(4, 2) + "月";  //週期
                }
                _tempWS.Cells["I1"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm");                    //最后更新日期

                int _tempStartRow = 4;

                if (_allLst != null && _allLst.Count > 0) {
                    string _sRow = "";

                    foreach (var _item in _allLst) {
                        _sRow = _tempStartRow.ToString();
                        _tempWS.Cells["A" + _sRow].Value = _item.AgentCode_Display;                //戶口
                        _tempWS.Cells["B" + _sRow].Value = _item.AgentCName;                            //姓名
                        _tempWS.Cells["C" + _sRow].Value = _item.AgentTypeName;                   //身份
                        _tempWS.Cells["D" + _sRow].Value = _item.AccountTypeName;                  //會籍  
                        _tempWS.Cells["E" + _sRow].Value = _item.MemberDate; //會籍日期   
                        _tempWS.Cells["F" + _sRow].Value = _item.IsShare;//股東
                        _tempWS.Cells["G" + _sRow].Value = _item.AccountSubTypeName;                       //層級
                        _tempWS.Cells["H" + _sRow].Value = _item.LevelDate;         //級別日期
                        _tempWS.Cells["I" + _sRow].Value = _item.UpLvlAgentCode_Display;         //上線
                        _tempWS.Cells["J" + _sRow].Value = _item.IsAccounTypeHigherThanUpLvl;                //是否高級過上線
                        _tempWS.Cells["K" + _sRow].Value = _item.IsDontContact;                //不打擾接觸
                        _tempWS.Cells["L" + _sRow].Value = _item.DoNotDistrubList;            //會籍部不打擾名單
                        _tempWS.Cells["M" + _sRow].Value = _item.DoNotDistrubReason;            //會籍部不打擾原因
                        _tempWS.Cells["N" + _sRow].Value = _item.LangCName;               //語言
                        _tempWS.Cells["O" + _sRow].Value = _item.NationalityCName;               //國籍(地區)
                        _tempWS.Cells["P" + _sRow].Value = _item.ProviceCName;               //省(直轄市)
                        _tempWS.Cells["Q" + _sRow].Value = _item.CityCName;               //市
                        _tempWS.Cells["R" + _sRow].Value = _item.BirthDate;         //生日日期
                        _tempWS.Cells["S" + _sRow].Value = _item.PassptExpiry;         //證件到期日 
                        _tempWS.Cells["T" + _sRow].Value = _item.IsActivated;         //查數易激活 
                        _tempWS.Cells["U" + _sRow].Value = _item.HasAgentCard;         //是否已開會員卡  
                        _tempWS.Cells["V" + _sRow].Value = _item.AuthCnt;                 //授權人數目
                        _tempWS.Cells["W" + _sRow].Value = _item.SubAgentCardCnt;                 //附屬卡張數
                        _tempWS.Cells["X" + _sRow].Value = _item.CrtCageCName;                 //開戶地點
                        _tempWS.Cells["Y" + _sRow].Value = _item.CreateDate;                //開戶日期  
                        _tempWS.Cells["Z" + _sRow].Value = _item.MainCageCName;                //主場館
                        _tempWS.Cells["AA" + _sRow].Value = _item.ExpAutoTransfer;                //消費自動轉帳
                        _tempWS.Cells["AB" + _sRow].Value = _item.HasCardExpWithin180Days;                //180天內有卡消費
                        _tempWS.Cells["AC" + _sRow].Value = _item.HasCCRMExpWithin180Days;                //180天內有訂務消費
                        _tempWS.Cells["AD" + _sRow].Value = _item.wExpCredit.ToString(ConstantString.STR_AMT_FORMAT);                //消費批額
                        _tempWS.Cells["AE" + _sRow].Value = _item.HasMthInterest;                //是否有月息
                        _tempWS.Cells["AF" + _sRow].Value = _item.HighDepositAmt.ToString(ConstantString.STR_AMT_FORMAT);           //存卡加月息總額
                        _tempWS.Cells["AG" + _sRow].Value = _item.IsHighDeposit_5000;            //大額5000	 
                        _tempWS.Cells["AH" + _sRow].Value = _item.IsHighDeposit_3000;           //大額3000	 
                        _tempWS.Cells["AI" + _sRow].Value = _item.IsHighDeposit_1000;           //大額1000	
                        _tempWS.Cells["AJ" + _sRow].Value = _item.IsNearlyUp;           //將升級
                        _tempWS.Cells["AK" + _sRow].Value = _item.IsNearlyDown;           //將降級 
                        _tempWS.Cells["AL" + _sRow].Value = _item.ReceiveSMSDT;       //收到SMS時間
                        _tempWS.Cells["AM" + _sRow].Value = _item.RelateAgentStr;       //相關戶口
                        _tempWS.Cells["AN" + _sRow].Value = _item.OtherAgentStr;       //其他戶口
                        _tempWS.Cells["AO" + _sRow].Value = _item.AgentTypeStr;       //基本會籍類別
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
