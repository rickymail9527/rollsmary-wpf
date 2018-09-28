using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// ExportAtRptCounterBalSettleV2
    /// </summary>
    public class AtRptCounterBalSettleV2Report : BaseActiveReport, IActiveReport {

        public AtRptCounterBalSettleV2Report(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            bool pIsOffline = false;

            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
            if (__valCollect["pCages"] is string) pCages = __valCollect["pCages"].ToString();
            if (__valCollect["pDate"] is string) DateTime.TryParse(__valCollect["pDate"].ToString(), out pDate);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pIsAllLine"] is string) pIsAllLine = __valCollect["pIsAllLine"].ToString();
            if (__valCollect["pShowType"] is string) pType = __valCollect["pShowType"].ToString();
            if (__valCollect["pIsViewAll"] is string) pIsViewAll = __valCollect["pIsViewAll"].ToString();
            if (__valCollect["pIsOffline"] is string) bool.TryParse(__valCollect["pIsOffline"], out pIsOffline);

            //pCompaniesStr = GetCompanyName(pCompanies);
            var _info = new ReportInfo();
            //pCompaniesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompanies, StatusType.ALL);
            pCompaniesStr = _info.GetRptFnCagesStr(String.Empty, String.Empty, pCages, StatusType.ALL);

            //Get CurrCode Available
            List<GetCounterChipCompNoResult> _Chip = _info.GetCounterChipCompNo(Convert.ToInt32(pCompanies), pType);

            AtRptCounterBalSettleV2 rptCounterBalSettleMain = new AtRptCounterBalSettleV2();

            // Loop and Gen report
            int tmpcheck = 0;
            if (pType == "EAB") {
                __compGroupName = __compGroupName + RollsMary.Share.Resources.Lang.txtTelbV2;
            } else {
                __compGroupName = pType == "B" ? __compGroupName + RollsMary.Share.Resources.Lang.txtBNumber : __compGroupName;
            }


            foreach (var _data in _Chip) {
                AtRptCounterBalSettleV2 rptCounterBalSettle = new AtRptCounterBalSettleV2();

                if (tmpcheck == 0) {
                    rptCounterBalSettle = rptCounterBalSettleMain;
                }

                //Start GetRptCounterBalV2

                List<GetRptCounterBalV2Result> _rptCounterBalSettle = _info.GetRptCounterBalV2(pCompanies, pCages, pDate, pLineGrp, pIsAllLine, pIsViewAll, _data.wCounterChipCode, pType, pIsOffline: pIsOffline).ToList();
                List<GetRptCounterBalRollInfoV2Result> _rptCounterBalSettleRollInfo = _info.GetRptCounterBalRollInfoV2(pCompanies, pCages, pDate, pLineGrp, pIsAllLine, pIsViewAll, _data.wCounterChipCode, pType, pIsOffline: pIsOffline).ToList();

                //End GetRptCounterBalV2

                if (_rptCounterBalSettleRollInfo.Count() > 0 || _rptCounterBalSettle.Count() > 0) {

                    rptCounterBalSettle.SetParam(_rptCounterBalSettle, pType);

                    rptCounterBalSettle.DataSource = _rptCounterBalSettleRollInfo;

                    //if (pType == "B")

                    // __compGroupName = __compGroupName + RollsMary.Share.Resources.Lang.txtBNumber;
                    rptCounterBalSettle.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = pDate.ToString(ConstantString.STR_DATE), PromptUser = false });
                    rptCounterBalSettle.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });
                    rptCounterBalSettle.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                    rptCounterBalSettle.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                    rptCounterBalSettle.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pChipCode", Value = _data.wCounterChipCode, PromptUser = false });
                    rptCounterBalSettle.Run(false);

                    if (tmpcheck != 0) {
                        rptCounterBalSettleMain.Document.Pages.AddRange(rptCounterBalSettle.Document.Pages);
                    }

                    tmpcheck++;
                }
            }

            if (rptCounterBalSettleMain.Document.Pages.Count == 0) {
                PrintNotRecord();
            } else {
                return ExportPDF(rptCounterBalSettleMain.Document);
            }
            return EmptyPDFDocument;
        }

        /*
        private string GetCompanyCurrCode(string pCompanies) {
            //如果q.wCurrCode == q.wCurrCodeAvailable 全出,因為澳門 RMB = HKD
            string pCompaniesCurrStr = "";
            int pCompNo;

            //Wcf _wcf = new Wcf();
            var _info = new ReportInfo();
            int[] _compNoAry = { };
            try {
                if (pCompanies.IndexOf(',') >= 0) {
                    _compNoAry = StringArrayToIntArray(pCompanies.Split(','));
                    int _length = _compNoAry.Length;
                    //if (_wcf.GetMCompany().Where(q => q.wStatus == "A" && (_compNoAry.Contains(q.wCompNo) || _length == 0) && q.wCurrCode != q.wCurrCodeAvailable).Any()) {
                    //    pCompaniesCurrStr = string.Join(",", _wcf.GetMCompany().Where(q => q.wStatus == "A" && (_compNoAry.Contains(q.wCompNo) || _length == 0) && q.wCurrCode != q.wCurrCodeAvailable).Select(q => q.wCurrCodeAvailable).ToArray<string>());
                    //}
                    if (_length == 0) {
                        pCompaniesCurrStr = _info.GetRptFnCompaniesCurrStr(0, "A", "", "", "", true);
                    }
                    else {
                        pCompaniesCurrStr = _info.GetRptFnCompaniesCurrStr(0, "A", "", "", pCompanies, true);
                    }
                }
                else {
                    if (string.IsNullOrEmpty(pCompanies)) {
                        pCompaniesCurrStr = string.Empty;
                    }
                    else {
                        int.TryParse(pCompanies, out pCompNo);
                        //if (_wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0) && q.wCurrCode != q.wCurrCodeAvailable).Any()) {
                        //    pCompaniesCurrStr = string.Join(",", _wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0) && q.wCurrCode != q.wCurrCodeAvailable).Select(q => q.wCurrCodeAvailable).ToArray<string>());
                        //}
                        pCompaniesCurrStr = _info.GetRptFnCompaniesCurrStr(pCompNo, "A", "", "", "", true);
                    }
                }
            }
            catch (Exception ex) {
                //SysUtil.WriteEvtLog("error", "ActiveReport-rMarkerReport pCompaniesCurrStr", ex);
               AcsUtils.WriteEvtLog(ex.Message, ex);
            }

            var grouped = pCompaniesCurrStr.Split(',')
                .GroupBy(s => s)
                .Select(group => group.Key);

            return string.Join(",", grouped);
        }
         */
    }
}