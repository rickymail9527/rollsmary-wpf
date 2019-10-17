using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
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

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();                   //戶口
            if (__valCollect["pMemberShipCardGrp"] is string) pMemberShipCardGrp = __valCollect["pMemberShipCardGrp"].ToString(); //會籍卡
            if (__valCollect["pQueryIsCompAcc"] is string) pQueryIsCompAcc = __valCollect["pQueryIsCompAcc"].ToString();          //公司戶口
            if (__valCollect["pwExtGrpProfitAcc"] is string) pwExtGrpProfitAcc = __valCollect["pwExtGrpProfitAcc"].ToString();    //外團戶口
            if (__valCollect["pTypeARestAcc"] is string) pTypeARestAcc = __valCollect["pTypeARestAcc"].ToString();                //尊盈卡休息戶口
            if (__valCollect["pTypeGRestAcc"] is string) pTypeGRestAcc = __valCollect["pTypeGRestAcc"].ToString();                //尊悅卡休息戶口
            if (__valCollect["pNotCategoryAcc"] is string) pNotCategoryAcc = __valCollect["pNotCategoryAcc"].ToString();          //未分類戶口
            if (__valCollect["pExpenseAcc"] is string) pExpenseAcc = __valCollect["pExpenseAcc"].ToString();                      //消費戶口
            if (__valCollect["pUpDownLevelGrp"] is string) pUpDownLevelGrp = __valCollect["pUpDownLevelGrp"].ToString();          //將升降級戶口
            if (__valCollect["pHighDepositGrp"] is string) pHighDepositGrp = __valCollect["pHighDepositGrp"].ToString();          //大額
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());             //開戶時間
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());             //開戶時間

            string _templatePath = __currDirectory + "ExcelTemplate\\RptMembership.xlsx";

            try {
                //*wcf start
                ReportInfo _info = new ReportInfo();
                List<GetRptMembershipComplexResult> _allLst = new List<GetRptMembershipComplexResult>();
                Dictionary<string, List<GetRptMembershipComplexResult>> _dict = new Dictionary<string, List<GetRptMembershipComplexResult>>();
                pYearMth = "201803";
                if (pYearMth != "" && pYearMth.Length == 6) {
                    _allLst = _info.GetRptMembershipComplex(pYearMth, pAgentCodeIn, pLineGrp, pIncludeInactiveAccount);
                }
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                _tempWS.Cells["A1"].Value = __compGroupName + Lang.typeRMEMBERSHIPRPT_Report;
                _tempWS.Cells["F1"].Value = pYearMth.Substring(0, 4) + "年" + pYearMth.Substring(4, 2) + "月";  //週期
                _tempWS.Cells["I1"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm");                    //最后更新日期

                int _tempStartRow = 4;

                if (_allLst != null && _allLst.Count > 0) {
                    string _sRow = "";

                    foreach (var _item in _allLst) {
                        _sRow = _tempStartRow.ToString();
                        _tempWS.Cells["A" + _sRow].Value = _item.wAgentCode_Display;                //戶口
                        _tempWS.Cells["B" + _sRow].Value = _item.wCName;                            //姓名
                        _tempWS.Cells["C" + _sRow].Value = _item.wIsShareGrpDesc;                   //身份
                        _tempWS.Cells["D" + _sRow].Value = _item.wAccountTypeDesc;                  //會籍  
                        _tempWS.Cells["E" + _sRow].Value = _item.wAgentTypeDesc;                    //身份最后更改日期   
                        _tempWS.Cells["F" + _sRow].Value = _item.wCreateDate.ToString("yyyy-MM-dd");//股東
                        _tempWS.Cells["G" + _sRow].Value = _item.wMainCardNo;                       //層級
                        _tempWS.Cells["H" + _sRow].Value = _item.wMacau_BFWynnNonShare_HKD;         //級別最后更改日期
                        _tempWS.Cells["I" + _sRow].Value = _item.wMacau_BFWynnNonShare_CNY;         //上線
                        _tempWS.Cells["J" + _sRow].Value = _item.wMacau_BFShare_HKD;                //是否高級過上線
                        _tempWS.Cells["K" + _sRow].Value = _item.wMacau_BFShare_CNY;                //不打擾接觸
                        _tempWS.Cells["L" + _sRow].Value = _item.wMacau_BFWynnShare_HKD;            //會籍部不打擾名單
                        _tempWS.Cells["M" + _sRow].Value = _item.wMacau_BFWynnShare_CNY;            //會籍部不打擾原因
                        _tempWS.Cells["N" + _sRow].Value = _item.wPhilip_BFShare_HKD;               //語言
                        _tempWS.Cells["O" + _sRow].Value = _item.wPhilip_BFShare_CNY;               //國籍(地區)
                        _tempWS.Cells["P" + _sRow].Value = _item.wPhilip_BFShare_PHP;               //省(直轄市)
                        _tempWS.Cells["Q" + _sRow].Value = _item.wPhilip_BFShare_TWD;               //市
                        _tempWS.Cells["R" + _sRow].Value = _item.wPhilip_BFShare_TELEB_HKD;         //生日日期
                        _tempWS.Cells["S" + _sRow].Value = _item.wPhilip_BFShare_TELEB_CNY;         //證件到期日 
                        _tempWS.Cells["T" + _sRow].Value = _item.wPhilip_BFShare_TELEB_PHP;         //查數易激活 
                        _tempWS.Cells["U" + _sRow].Value = _item.wPhilip_BFShare_TELEB_TWD;         //是否已開會員卡  
                        _tempWS.Cells["V" + _sRow].Value = _item.wAust_BFShare_CNY;                 //授權人數目
                        _tempWS.Cells["W" + _sRow].Value = _item.wAust_BFShare_HKD;                 //附屬卡張數
                        _tempWS.Cells["X" + _sRow].Value = _item.wAust_BFShare_AUD;                 //開戶地點
                        _tempWS.Cells["Y" + _sRow].Value = _item.wKorea_BFShare_KRW;                //開戶日期  
                        _tempWS.Cells["Z" + _sRow].Value = _item.wKorea_BFShare_CNY;                //主場館
                        _tempWS.Cells["AA" + _sRow].Value = _item.wViet_BFShare_HKD;                //消費自動轉帳
                        _tempWS.Cells["AB" + _sRow].Value = _item.wViet_BFShare_CNY;                //180天內有卡消費
                        _tempWS.Cells["AC" + _sRow].Value = _item.wCamb_BFShare_USD;                //180天內有訂務消費
                        _tempWS.Cells["AD" + _sRow].Value = _item.wCamb_BFShare_HKD;                //消費批額
                        _tempWS.Cells["AE" + _sRow].Value = _item.wCamb_BFShare_CNY;                //是否有月息
                        _tempWS.Cells["AF" + _sRow].Value = _item.wMacau_CurExpired_HKD;            //存卡加月息總額
                        _tempWS.Cells["AG" + _sRow].Value = _item.wMacau_CurExpired_CNY;            //大額5000	 
                        _tempWS.Cells["AH" + _sRow].Value = _item.wPhilip_CurExpired_HKD;           //大額3000	 
                        _tempWS.Cells["AI" + _sRow].Value = _item.wPhilip_CurExpired_CNY;           //大額1000	
                        _tempWS.Cells["AJ" + _sRow].Value = _item.wPhilip_CurExpired_PHP;           //將升級
                        _tempWS.Cells["AK" + _sRow].Value = _item.wPhilip_CurExpired_TWD;           //將降級 
                        _tempWS.Cells["AL" + _sRow].Value = _item.wPhilip_CurTeleExpired_HKD;       //收到SMS時間
                        _tempWS.Cells["AM" + _sRow].Value = _item.wPhilip_CurTeleExpired_CNY;       //相關戶口
                        _tempWS.Cells["AN" + _sRow].Value = _item.wPhilip_CurTeleExpired_PHP;       //其他戶口
                        _tempWS.Cells["AO" + _sRow].Value = _item.wPhilip_CurTeleExpired_TWD;       //基本會籍類別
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
