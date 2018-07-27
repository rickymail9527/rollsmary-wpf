using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using System;
using RollsMary.Data.Helpers;
using RollsMary.Data.RequestModels.Report;
using System.Data.Linq;
using System.Windows.Media.Imaging;
using System.IO;
using DataDynamics.ActiveReports.Document;

namespace RollsMary.Data.Infos.Report {

    public class AtRptAccQueFormAllReport : BaseActiveReport, IActiveReport {
        private string _agentCodeIn = string.Empty;

        public AtRptAccQueFormAllReport(NameValueCollection valCollect) {
            __valCollect = valCollect;

            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            if (__valCollect["pAgentCodeIn"] is string)
                _agentCodeIn = __valCollect["pAgentCodeIn"].ToString();

            var _info = new ReportInfo();
            var _document = new Document();

            GetRptAccQueFormDataResult _AccQueFormLst = _info.GetRptAccQueForm(_agentCodeIn);
            AtRptQuestionnaireForm rptAccQueForm = new AtRptQuestionnaireForm();

            if (_AccQueFormLst != null) {
                rptAccQueForm.DataSource = _AccQueFormLst;
                rptAccQueForm.SetParam(_AccQueFormLst);

                rptAccQueForm.Run(false);

                _document.Pages.Add(rptAccQueForm.Document.Pages[0]);
            }

            GetRptAccQueFormDataV2Result _AccQueFormLstV2 = _info.GetRptAccQueFormV2(_agentCodeIn);
            AtRptQuestionnaireFormV2 rptAccQueFormV2 = new AtRptQuestionnaireFormV2();

            if (_AccQueFormLstV2 != null) {
                rptAccQueFormV2.DataSource = _AccQueFormLstV2;
                rptAccQueFormV2.SetParam(_AccQueFormLstV2);

                rptAccQueFormV2.Run(false);
                _document.Pages.Add(rptAccQueFormV2.Document.Pages[0]);
            }


            return ExportPDF(_document);
        }

    }
}