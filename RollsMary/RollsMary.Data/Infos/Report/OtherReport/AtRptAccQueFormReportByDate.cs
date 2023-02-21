using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    public class AtRptAccQueFormReportByDate : BaseActiveReport, IActiveReport {
        private string _agentCodeIn = string.Empty;

        public AtRptAccQueFormReportByDate(NameValueCollection valCollect) {
            __valCollect = valCollect;

            base.InitParam();
        }

        public byte[] ExportPDFReport() {

            int? pVersion = null;
            string pQ1Ans = "";
            string pQ2Ans = "";
            string pQ3Ans = "";
            string pQ4Ans = "";
            string pQ5Ans = "";

            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pAgentCodeIn"] is string) _agentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pVersion"] is string && __valCollect["pVersion"].ToString() != "") pVersion = Convert.ToInt16(__valCollect["pVersion"].ToString());
            if (__valCollect["pQ1Ans"] is string) pQ1Ans = __valCollect["pQ1Ans"].ToString();
            if (__valCollect["pQ2Ans"] is string) pQ2Ans = __valCollect["pQ2Ans"].ToString();
            if (__valCollect["pQ3Ans"] is string) pQ3Ans = __valCollect["pQ3Ans"].ToString();
            if (__valCollect["pQ4Ans"] is string) pQ4Ans = __valCollect["pQ4Ans"].ToString();
            if (__valCollect["pQ5Ans"] is string) pQ5Ans = __valCollect["pQ5Ans"].ToString();

            var _info = new ReportInfo();
            var _document = new Document();

            switch (pVersion) {
                case 1:
                    List<GetRptAccQueFormDataByDateResult> _AccQueFormLst = _info.GetRptAccQueFormByDate(pFDate, pTDate, pVersion, pCompanies, pLineGrp, pQ1Ans, pQ2Ans, pQ3Ans, pQ4Ans, pQ5Ans);

                    if (_AccQueFormLst == null || _AccQueFormLst.Count <= 0) {
                        return EmptyPDFDocument;
                    }

                    AtRptQuestionnaireForm rptAccQueForm = new AtRptQuestionnaireForm();
                    rptAccQueForm.DataSource = _AccQueFormLst.FirstOrDefault();
                    rptAccQueForm.SetParam(_AccQueFormLst.FirstOrDefault());
                    rptAccQueForm.Run(false);

                    for (var i = 1; i < _AccQueFormLst.Count; i++) {
                        AtRptQuestionnaireForm additionalForm = new AtRptQuestionnaireForm();
                        additionalForm.DataSource = _AccQueFormLst[i];
                        additionalForm.SetParam(_AccQueFormLst[i]);
                        additionalForm.Run(false);

                        rptAccQueForm.Document.Pages.Add(additionalForm.Document.Pages[0]);
                    }
                    _document = rptAccQueForm.Document;
                    break;

                case 2:
                    List<GetRptAccQueFormDataByDateV2Result> _AccQueFormLstV2 = _info.GetRptAccQueFormByDateV2(pFDate, pTDate, pVersion, pCompanies, pLineGrp, pQ1Ans, pQ2Ans, pQ3Ans, pQ4Ans, pQ5Ans);

                    if (_AccQueFormLstV2 == null || _AccQueFormLstV2.Count <= 0) {
                        return EmptyPDFDocument;
                    }

                    AtRptQuestionnaireFormV2 rptAccQueFormV2 = new AtRptQuestionnaireFormV2();
                    rptAccQueFormV2.DataSource = _AccQueFormLstV2.FirstOrDefault();
                    rptAccQueFormV2.SetParam(_AccQueFormLstV2.FirstOrDefault());
                    rptAccQueFormV2.Run(false);

                    for (var i = 1; i < _AccQueFormLstV2.Count; i++) {
                        AtRptQuestionnaireFormV2 additionalFormV2 = new AtRptQuestionnaireFormV2();
                        additionalFormV2.DataSource = _AccQueFormLstV2[i];
                        additionalFormV2.SetParam(_AccQueFormLstV2[i]);
                        additionalFormV2.Run(false);

                        rptAccQueFormV2.Document.Pages.Add(additionalFormV2.Document.Pages[0]);
                    }
                    _document = rptAccQueFormV2.Document;
                    break;
            }

            return ExportPDF(_document);
        }

    }
}