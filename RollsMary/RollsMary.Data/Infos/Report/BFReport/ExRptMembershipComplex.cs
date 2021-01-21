using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 會籍部綜合報表
    ///  ExRptMembershipComplex
    /// </summary>
    public class ExRptMembershipComplex : BaseExcelReport, IExcelReport {

        public ExRptMembershipComplex(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();


            string _templatePath = __currDirectory + "ExcelTemplate\\RptMembershipComplex.xlsx";


            try {
                //*wcf start
                ReportInfo _info = new ReportInfo();
                List<GetRptMembershipComplexResult> _allLst = new List<GetRptMembershipComplexResult>();
                Dictionary<string, List<GetRptMembershipComplexResult>> _dict = new Dictionary<string, List<GetRptMembershipComplexResult>>();
                if (pYearMth != "" && pYearMth.Length == 6) {
                    _allLst = _info.GetRptMembershipComplex(pYearMth, pAgentCodeIn, pLineGrp, pIncludeInactiveAccount);
                }

                char[] _ALChars = "DEFGHI".ToCharArray();

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                //會籍部綜合報表                
                _tempWS.Cells["A1"].Value = __compGroupName + Lang.typeRMEMBERSHIPCOMPLEXRPT_Report;
                _tempWS.Cells["B2"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _tempWS.Cells["F2"].Value = pYearMth.Substring(0, 4) + "-" + pYearMth.Substring(4, 2);

                int _tempStartRow = 4;

                if (_allLst != null && _allLst.Count > 0) {
                    string _sRow = "";

                    foreach (var _item in _allLst) {
                        _sRow = _tempStartRow.ToString();
                        _tempWS.Cells["A" + _sRow].Value = _item.wAgentCode_Display;                //戶口
                        _tempWS.Cells["B" + _sRow].Value = _item.wCName;                            //姓名
                        _tempWS.Cells["C" + _sRow].Value = _item.wIsShareGrpDesc;                   //股東
                        _tempWS.Cells["D" + _sRow].Value = _item.wAccountTypeDesc;                  //身份  
                        _tempWS.Cells["E" + _sRow].Value = _item.wAgentTypeDesc;                    //(玩家 / 代理)   
                        _tempWS.Cells["F" + _sRow].Value = _item.wCreateDate.ToString("yyyy-MM-dd");//開戶日期
                        _tempWS.Cells["G" + _sRow].Value = _item.wMainCardNo;                       //卡號               //2019-09-02,OP#32217,[新會籍] 新增報表內的內容
                        _tempWS.Cells["H" + _sRow].Value = _item.wMacau_BFWynnNonShare_HKD;         //澳門 永利累數HKD   --------------------------積分累數 begin
                        _tempWS.Cells["I" + _sRow].Value = _item.wMacau_BFWynnNonShare_CNY;         //澳門 永利累數CNY
                        _tempWS.Cells["J" + _sRow].Value = _item.wMacau_BFShare_HKD;                //澳門 通用館累數HKD
                        _tempWS.Cells["K" + _sRow].Value = _item.wMacau_BFShare_CNY;                //澳門 通用館累數CNY
                        _tempWS.Cells["L" + _sRow].Value = _item.wMacau_BFWynnShare_HKD;            //澳門 通用館累數HKD
                        _tempWS.Cells["M" + _sRow].Value = _item.wMacau_BFWynnShare_CNY;            //澳門 通用館累數CNY
                        _tempWS.Cells["N" + _sRow].Value = _item.wPhilip_BFShare_HKD;               //菲律賓 通用館累數
                        _tempWS.Cells["O" + _sRow].Value = _item.wPhilip_BFShare_CNY;               //菲律賓 通用館累數
                        _tempWS.Cells["P" + _sRow].Value = _item.wPhilip_BFShare_PHP;               //菲律賓 通用館累數
                        _tempWS.Cells["Q" + _sRow].Value = _item.wPhilip_BFShare_TWD;               //菲律賓 通用館累數 NTD  OP#16443
                        //_tempWS.Cells["R" + _sRow].Value = _item.wPhilip_BFShare_TELEB_HKD;         //菲律賓 通用電投累數
                        //_tempWS.Cells["S" + _sRow].Value = _item.wPhilip_BFShare_TELEB_CNY;         //菲律賓 通用電投累數
                        //_tempWS.Cells["T" + _sRow].Value = _item.wPhilip_BFShare_TELEB_PHP;         //菲律賓 通用電投累數
                        //_tempWS.Cells["U" + _sRow].Value = _item.wPhilip_BFShare_TELEB_TWD;         //菲律賓 通用電投累數 NTD  OP#16443
                        _tempWS.Cells["R" + _sRow].Value = _item.wAust_BFShare_CNY;                 //澳洲累數CNY
                        _tempWS.Cells["S" + _sRow].Value = _item.wAust_BFShare_HKD;                 //澳洲累數HKD
                        _tempWS.Cells["T" + _sRow].Value = _item.wAust_BFShare_AUD;                 //澳洲累數AUD
                        _tempWS.Cells["U" + _sRow].Value = _item.wKorea_BFShare_KRW;                //韓國累數KRW  OP#18330
                        _tempWS.Cells["V" + _sRow].Value = _item.wKorea_BFShare_CNY;                //韓國累數CNY
                        _tempWS.Cells["W" + _sRow].Value = _item.wViet_BFShare_HKD;                 //越南累數HKD
                        _tempWS.Cells["X" + _sRow].Value = _item.wViet_BFShare_CNY;                 //越南累數CNY
                        _tempWS.Cells["Y" + _sRow].Value = _item.wCamb_BFShare_USD;                //柬埔寨累數USD  OP#16443
                        _tempWS.Cells["Z" + _sRow].Value = _item.wCamb_BFShare_HKD;                //柬埔寨累數HKD
                        _tempWS.Cells["AA" + _sRow].Value = _item.wCamb_BFShare_CNY;                //柬埔寨累數CNY
                        _tempWS.Cells["AB" + _sRow].Value = _item.wMacau_CurExpired_HKD;            //通用館到期 HKD --------------------------本月到期積分 begin
                        _tempWS.Cells["AC" + _sRow].Value = _item.wMacau_CurExpired_CNY;            //本月到期積分 澳門 通用館到期 CNY
                        //_tempWS.Cells["AD" + _sRow].Value = _item.wMacau_CurExpired_MthInt_HKD;     //本月到期積分 澳門 通用館到期 HKD
                        //_tempWS.Cells["AE" + _sRow].Value = _item.wMacau_CurExpired_MthInt_CNY;     //本月到期積分 澳門 通用館到期 CNY
                        _tempWS.Cells["AD" + _sRow].Value = _item.wPhilip_CurExpired_HKD;           //本月到期積分 馬尼拉 通用館到期 HKD
                        _tempWS.Cells["AE" + _sRow].Value = _item.wPhilip_CurExpired_CNY;           //本月到期積分 馬尼拉 通用館到期 CNY
                        _tempWS.Cells["AF" + _sRow].Value = _item.wPhilip_CurExpired_PHP;           //本月到期積分 馬尼拉 通用館到期 PHP
                        _tempWS.Cells["AG" + _sRow].Value = _item.wPhilip_CurExpired_TWD;           //本月到期積分 馬尼拉 通用館到期 NTD OP#18330
                        //_tempWS.Cells["AL" + _sRow].Value = _item.wPhilip_CurTeleExpired_HKD;       //本月到期積分 馬尼拉 電投到期 HKD
                        //_tempWS.Cells["AM" + _sRow].Value = _item.wPhilip_CurTeleExpired_CNY;       //本月到期積分 馬尼拉 電投到期 CNY
                        //_tempWS.Cells["AN" + _sRow].Value = _item.wPhilip_CurTeleExpired_PHP;       //本月到期積分 馬尼拉 電投到期 PHP
                        //_tempWS.Cells["AO" + _sRow].Value = _item.wPhilip_CurTeleExpired_TWD;       //本月到期積分 馬尼拉 電投到期 NTD OP#18330
                        _tempWS.Cells["AH" + _sRow].Value = _item.wAust_CurExpired_CNY;             //本月到期積分 澳洲 通用館到期 CNY
                        _tempWS.Cells["AI" + _sRow].Value = _item.wAust_CurExpired_HKD;             //本月到期積分 澳洲 通用館到期 HKD
                        _tempWS.Cells["AJ" + _sRow].Value = _item.wAust_CurExpired_AUD;             //本月到期積分 澳洲 通用館到期 AUD
                        _tempWS.Cells["AK" + _sRow].Value = _item.wKorea_CurExpired_KRW;            //本月到期積分 韓國 通用館到期 KRW OP#18330
                        _tempWS.Cells["AL" + _sRow].Value = _item.wKorea_CurExpired_CNY;            //本月到期積分 韓國 通用館到期 CNY
                        _tempWS.Cells["AM" + _sRow].Value = _item.wViet_CurExpired_HKD;             //本月到期積分 越南 通用館到期 HKD
                        _tempWS.Cells["AN" + _sRow].Value = _item.wViet_CurExpired_CNY;             //本月到期積分 越南 通用館到期 CNY
                        _tempWS.Cells["AO" + _sRow].Value = _item.wCamb_CurExpired_USD;             //本月到期積分 柬埔寨USD OP#16443
                        _tempWS.Cells["AP" + _sRow].Value = _item.wCamb_CurExpired_HKD;             //本月到期積分 柬埔寨HKD
                        _tempWS.Cells["AQ" + _sRow].Value = _item.wCamb_CurExpired_CNY;             //本月到期積分 柬埔寨CNY
                        _tempWS.Cells["AR" + _sRow].Value = _item.wMacau_PointToCash_HKD;           //折現積分 澳門 HKD   ---------------------------折現積分 begin
                        _tempWS.Cells["AS" + _sRow].Value = _item.wMacau_PointToCash_CNY;           //折現積分 澳門 CNY
                        _tempWS.Cells["AT" + _sRow].Value = _item.wPhilip_PointToCash_HKD;          //折現積分 菲律賓 HKD
                        _tempWS.Cells["AU" + _sRow].Value = _item.wPhilip_PointToCash_CNY;          //折現積分 菲律賓 CNY
                        _tempWS.Cells["AV" + _sRow].Value = _item.wPhilip_PointToCash_PHP;          //折現積分 菲律賓 PHP
                        _tempWS.Cells["AW" + _sRow].Value = _item.wPhilip_PointToCash_TWD;          //折現積分 菲律賓 TWD
                        _tempWS.Cells["AX" + _sRow].Value = _item.wAust_PointToCash_CNY;            //折現積分  澳洲 CNY OP#16443
                        _tempWS.Cells["AY" + _sRow].Value = _item.wAust_PointToCash_HKD;            //折現積分  澳洲 HKD
                        _tempWS.Cells["AZ" + _sRow].Value = _item.wAust_PointToCash_AUD;            //折現積分  澳洲 AUD OP#16443
                        _tempWS.Cells["BA" + _sRow].Value = _item.wKorea_PointToCash_KRW;           //折現積分 韓國 KRW OP#18330
                        _tempWS.Cells["BB" + _sRow].Value = _item.wKorea_PointToCash_CNY;           //折現積分 韓國 CNY
                        _tempWS.Cells["BC" + _sRow].Value = _item.wViet_PointToCash_HKD;            //折現積分 越南 HKD
                        _tempWS.Cells["BD" + _sRow].Value = _item.wViet_PointToCash_CNY;            //折現積分 越南 CNY
                        _tempWS.Cells["BE" + _sRow].Value = _item.wCamb_PointToCash_HKD;            //折現積分  柬埔寨 HKD 
                        _tempWS.Cells["BF" + _sRow].Value = _item.wCamb_PointToCash_CNY;            //折現積分  柬埔寨 CNY 
                        _tempWS.Cells["BG" + _sRow].Value = _item.wCamb_PointToCash_USD;            //折現積分  柬埔寨 USD OP#16443
                        _tempWS.Cells["BH" + _sRow].Value = _item.wMacau_MthIntExpired_HKD;         //殺分 澳門 HKD      
                        _tempWS.Cells["BI" + _sRow].Value = _item.wMacau_MthIntExpired_CNY;         //殺分 澳門 CNY
                        //_tempWS.Cells["BR" + _sRow].Value = _item.wPhilip_TeleExpired_HKD;          //殺分 菲律賓 HKD---------------------------殺分 begin    
                        //_tempWS.Cells["BS" + _sRow].Value = _item.wPhilip_TeleExpired_CNY;          //殺分 菲律賓 CNY
                        //_tempWS.Cells["BT" + _sRow].Value = _item.wPhilip_TeleExpired_PHP;          //殺分 菲律賓 PHP OP#S16443
                        //_tempWS.Cells["BU" + _sRow].Value = _item.wPhilip_TeleExpired_TWD;          //殺分 菲律賓 TWD OP#16443      
                        //****刪除 _tempWS.Cells["AV" + _sRow].Value = _item.wAust_Expired_CNY;     //OP#16443 刪除 殺分 澳洲 CNY
                        //***刪除 _tempWS.Cells["AW" + _sRow].Value = _item.wAust_Expired_AUD;      //OP#16443 刪除 殺分 澳洲 AUD
                        _tempWS.Cells["BJ" + _sRow].Value = _item.wAust_Expired_CNY;         //殺分 澳洲 CNY
                        _tempWS.Cells["BK" + _sRow].Value = _item.wAust_Expired_HKD;         //殺分 澳洲 HKD 
                        _tempWS.Cells["BL" + _sRow].Value = _item.wAust_Expired_AUD;         //殺分 澳洲 AUD 
                        _tempWS.Cells["BM" + _sRow].Value = _item.wKorea_Expired_KRW;         //殺分 韓國 KRW
                        _tempWS.Cells["BN" + _sRow].Value = _item.wKorea_Expired_CNY;         //殺分 韓國 CNY 
                        _tempWS.Cells["BO" + _sRow].Value = _item.wViet_Expired_HKD;         //殺分 越南 HKD 
                        _tempWS.Cells["BP" + _sRow].Value = _item.wViet_Expired_CNY;         //殺分 越車 HKD 
                        _tempWS.Cells["BQ" + _sRow].Value = _item.wCamb_Expired_HKD;         //殺分 柬埔寨 HKD 
                        _tempWS.Cells["BR" + _sRow].Value = _item.wCamb_Expired_CNY;         //殺分 柬埔寨 HKD 
                        _tempWS.Cells["BS" + _sRow].Value = _item.wCamb_Expired_USD;         //殺分 柬埔寨 HKD 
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
